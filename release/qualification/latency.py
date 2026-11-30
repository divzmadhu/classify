"""Measure persistent SDK request latency at two exact input lengths."""
import argparse
import hashlib
import json
import math
import os
import platform
import random
import shutil
import statistics
import subprocess
import tempfile
import time
import zipfile
from pathlib import Path

from build import LANGUAGES, client
from measure import EVAL, cpu, native_load, worker
from models import platform_key, sha256, stage

ROOT = Path(__file__).resolve().parents[2]
MODELS = {
    "nativelang-classify-0.6b-q8_0-r1": ("tiny", "55f83cc1e18eabb6c996de7163ae6fda636e2e8d103bc35bb74b5e337986a7e8"),
    "nativelang-classify-1.5b-q8_0-r3": ("compact", "b91b72f9469f6b136b04c8855b1105151b12a333f9131e4b285d495736375cfd"),
    "nativelang-classify-4b-q4_k_m-r1": ("standard", "197faa5a00924c58ef0760aced44c111ee5be51a6adf08d632befec6a02c2922"),
}
MENU = ["positive", "negative", "neutral"]
LENGTHS = (100, 500)


def schedule(repeats):
    # Public MIT-licensed fixture text, reused only as an unlabelled workload.
    sentences = [text for group in json.loads(EVAL.read_bytes()) for text, _ in group["cases"]]
    rng = random.Random(600)
    calls = []
    for index in range(repeats + 2):
        lengths = LENGTHS if index % 2 == 0 else reversed(LENGTHS)
        for size in lengths:
            rng.shuffle(sentences)
            text = " ".join(sentences)[:size]
            if len(text) != size or any(c in text for c in "\t\r\n"):
                raise ValueError("Invalid benchmark fixture length or delimiter")
            calls.append((index < 2, text))
    return calls


def stage_model(model, work, tiny_zip):
    alias, expected = MODELS[model]
    install, artifacts = stage(ROOT, work, "compact" if alias == "tiny" else alias)
    if alias == "tiny":
        if tiny_zip is None:
            raise ValueError("Tiny requires the registered model ZIP")
        # Reuse the pinned Compact runtime and its C SDK with the Tiny model.
        destination = work / "home/.nativelang/classify/preview" / model
        entry = next(m for m in json.loads((ROOT / "app/models.json").read_bytes())["models"] if m["id"] == model)
        if entry.get("package"):
            import csv
            with (ROOT / "app/releases.csv").open() as manifest:
                row = next(r for r in csv.DictReader(manifest) if r["model"] == entry["package"] and r["platform"] == platform_key())
            destination = work / "home/.nativelang/classify" / row["tag"] / row["target"]
        destination.parent.mkdir(parents=True, exist_ok=True)
        install.rename(destination)
        install = destination
        shutil.rmtree(install / "model")
        (install / "model").mkdir()
        with zipfile.ZipFile(tiny_zip) as archive:
            for name in ("model.gguf", "profile.json"):
                with archive.open(name) as src, (install / "model" / name).open("wb") as dst:
                    shutil.copyfileobj(src, dst, 1024 * 1024)
        artifacts["tiny_zip_sha256"] = sha256(tiny_zip)
    profile = install / "model/profile.json"
    conf = json.loads(profile.read_bytes())
    if sha256(profile) != expected or sha256(profile.with_name("model.gguf")) != conf["sha256"]:
        raise ValueError("Selected model differs from its registered profile or weights")
    artifacts.update(profile=conf["id"], profile_sha256=expected, model_sha256=conf["sha256"])
    return install, artifacts


def benchmark(language, command, env, log, calls, response_timeout=180):
    samples = {size: [] for size in LENGTHS}
    predictions = []
    with worker(command, env, log, response_timeout=response_timeout) as (pipe, receive):
        arch = receive().lower()
        host = platform.machine().lower()
        if not any({arch, host} <= family for family in ({"amd64", "x64", "x86_64"}, {"arm64", "aarch64"})):
            raise RuntimeError(f"Client architecture {arch} differs from host {host}")
        for warmup, text in calls:
            request = json.dumps(dict(text=text, categories=MENU)) if language == "c" else "\t".join([text, *MENU])
            start = time.perf_counter_ns()
            pipe.write(request + "\n")
            pipe.flush()
            reply = receive()
            elapsed = (time.perf_counter_ns() - start) / 1e6
            label = json.loads(reply)["category"] if language == "c" else (reply or None)
            if label is not None and label not in MENU:
                raise ValueError(f"Invalid classification from {language}")
            predictions.append(label)
            if not warmup:
                samples[len(text)].append(elapsed)
    results = {}
    for size, values in samples.items():
        if not values:
            continue
        results[size] = dict(n=len(values), p50_ms=statistics.median(values), mean_ms=statistics.mean(values),
                             p95_ms=sorted(values)[math.ceil(len(values)*.95)-1], samples_ms=values)
    return dict(client_arch=arch, lengths=results), predictions


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", choices=MODELS, required=True)
    parser.add_argument("--runner", required=True)
    parser.add_argument("--host-file", type=Path, required=True)
    parser.add_argument("--tiny-zip", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--repeats", type=int, default=20, choices=range(3, 101), metavar="3..100")
    parser.add_argument("--length", choices=LENGTHS, type=int, help="Time a single input length on this machine")
    parser.add_argument("--response-timeout", type=int, default=180)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    calls = schedule(args.repeats)
    if args.length:
        calls = [(warm, text) for warm, text in calls if len(text) == args.length]
        # A single initial call warms a length-specific job. Keep the original measured texts.
        calls = calls[1:]
    if args.response_timeout <= 0:
        parser.error("response timeout must be positive")
    version = json.loads((ROOT / "bindings/node/package.json").read_bytes())["version"]
    report = dict(model=args.model, version=version, runner=args.runner, platform=platform_key(), cpu=cpu(),
                  os=platform.platform(), cores=os.cpu_count(), run_id=os.getenv("GITHUB_RUN_ID"),
                  sdk_commit=subprocess.check_output(["git", "-C", ROOT, "rev-parse", "HEAD"], text=True).strip(),
                  fixture_sha256=hashlib.sha256(json.dumps(calls).encode()).hexdigest(), menu=MENU, clients={})
    report["host"] = json.loads(args.host_file.read_bytes())
    if not report["host"]["admitted"] or report["host"]["logical_cpus"] != report["cores"]:
        raise ValueError("Host did not pass the processor selection check")
    report["binding_tree"] = subprocess.check_output(["git", "-C", ROOT, "rev-parse", "HEAD:bindings"], text=True).strip()
    report["client_tree"] = subprocess.check_output(["git", "-C", ROOT, "rev-parse", "HEAD:release/qualification/clients"], text=True).strip()
    report["measured_text_sha256"] = {size: hashlib.sha256(json.dumps([text for warm, text in calls if not warm and len(text) == size]).encode()).hexdigest() for size in LENGTHS}
    report["warmups"] = sum(warm for warm, _ in calls)
    path = args.output / f"{args.runner}-{args.model}.json"
    with tempfile.TemporaryDirectory() as directory:
        work = Path(directory).resolve()
        install, report["artifacts"] = stage_model(args.model, work, args.tiny_zip)
        env = dict(os.environ, HOME=str(work/"home"), USERPROFILE=str(work/"home"),
                   NATIVELANG_CLASSIFY_MODEL=args.model, NATIVELANG_CLASSIFY_SERVICE="0", PYTHONIOENCODING="utf-8")
        native_log = args.output / "native.log"
        report["native_load_ms"] = native_load(install, env, native_log)
        report["backend"] = [line for line in native_log.read_text(errors="replace").splitlines()
                             if "backend:" in line or "inference device:" in line]
        reference = None
        for language in LANGUAGES:
            command = client(language, version, ROOT, work, install, source_build=True)
            result, labels = benchmark(language, command, env, args.output / (language+".log"), calls, args.response_timeout)
            if reference is not None and reference != labels:
                raise RuntimeError(f"{language} decisions differ on the same requests")
            reference = labels
            report["clients"][language] = result
            path.write_text(json.dumps(report, indent=2)+"\n")
            print(args.runner, args.model, language, "OK", flush=True)


if __name__ == "__main__":
    main()
