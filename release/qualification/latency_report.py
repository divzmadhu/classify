"""Report paired Windows/Linux and within-host language timings."""
import argparse
import csv
import json
import math
import hashlib
import statistics
import subprocess
from pathlib import Path

from build import LANGUAGES
from latency import LENGTHS, MODELS, MENU, schedule

RUNNERS = {"ubuntu-24.04": "Linux/x86_64", "ubuntu-24.04-arm": "Linux/aarch64",
           "macos-15": "Darwin/arm64", "macos-15-intel": "Darwin/x86_64",
           "windows-2022": "Windows/AMD64", "windows-11-arm": "Windows/ARM64"}


def csv_table(path, rows):
    with path.open("w", newline="", encoding="utf-8") as stream:
        writer = csv.DictWriter(stream, rows[0].keys(), lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


def verify_hosts(reports):
    hosts = {}
    for report in reports:
        runner, host = report["runner"], report["host"]
        if report["platform"] != RUNNERS[runner] or set(report["clients"]) != set(LANGUAGES):
            raise ValueError("Missing platform or client")
        lengths = report["clients"]["c"]["lengths"]
        if any(client["lengths"].keys() != lengths.keys() for client in report["clients"].values()):
            raise ValueError("Client length mismatch")
        for length in lengths:
            key = runner, int(length)
            if not host["admitted"] or not host["allocation"] or host != hosts.setdefault(key, host):
                raise ValueError(f"Models and clients must share a native host for {runner} at {length} characters")
    for linux, windows, cpu, size in [
        ("ubuntu-24.04", "windows-2022", "AMD EPYC 9V74", "Standard_D2ads_v6"),
        ("ubuntu-24.04-arm", "windows-11-arm", "Microsoft Azure Cobalt 100", "Standard_D2pds_v6"),
    ]:
        for runner in (linux, windows):
            for length in LENGTHS:
                host = hosts.get((runner, length), {})
                if (host.get("cpu_model"), host.get("azure_vm_size"), host.get("logical_cpus")) != (cpu, size, 2):
                    raise ValueError(f"Unmatched processor or VM configuration on {runner}")
    return hosts


def workload(report):
    lengths = report["clients"]["c"]["lengths"]
    repeats = 20 if len(lengths) == 2 else 3
    calls = schedule(repeats)
    if len(lengths) == 1:
        length = int(next(iter(lengths)))
        calls = [(warm, text) for warm, text in calls if len(text) == length][1:]
    digest = hashlib.sha256(json.dumps(calls).encode()).hexdigest()
    if digest != report["fixture_sha256"] or report["menu"] != MENU:
        raise ValueError("Benchmark inputs or category menu differ")
    return repeats


def verify_source(reports):
    # A retry can change the timing harness. Check the actual Git trees for the
    # product and workload clients whenever a release combines multiple runs.
    commits = {r["sdk_commit"] for r in reports}
    if len(commits) > 1:
        repo = Path(__file__).resolve().parents[2]
        for path in ("bindings", "release/qualification/clients"):
            trees = {subprocess.check_output(["git", "-C", repo, "rev-parse", f"{rev}:{path}"], text=True).strip() for rev in commits}
            if len(trees) != 1:
                raise ValueError(f"Mixed {path} implementations")
    if len({r["version"] for r in reports}) != 1:
        raise ValueError("Mixed product versions")


def aggregate(source, output):
    reports = [json.loads(path.read_bytes()) for path in sorted(source.rglob("*.json"))]
    verify_source(reports)
    hosts = verify_hosts(reports)
    output.mkdir(parents=True, exist_ok=True)
    index = {}
    for report in reports:
        host = report["host"]
        repeats = workload(report)
        if report["artifacts"]["profile_sha256"] != MODELS[report["model"]][1]:
            raise ValueError("Model profile does not match the registered release")
        for language, client in report["clients"].items():
            for size, result in client["lengths"].items():
                length = int(size)
                samples = result["samples_ms"]
                if len(samples) != result["n"] or len(samples) != repeats or not all(math.isfinite(x) and x > 0 for x in samples):
                    raise ValueError("Missing or invalid warm samples")
                median = statistics.median(samples)
                if median != result["p50_ms"]:
                    raise ValueError("Median differs from raw measurements")
                c = report["clients"]["c"]["lengths"][size]["p50_ms"]
                row = dict(model=report["model"], platform=report["platform"], language=language,
                           chars=length, cpu=host["cpu_model"] or host["cpu_name"], vcpus=host["logical_cpus"],
                           vm_size=host["azure_vm_size"], n=repeats, p50_ms=median,
                           p95_ms=result["p95_ms"] if repeats >= 20 else None, mean_ms=statistics.mean(samples),
                           min_ms=min(samples), max_ms=max(samples), p50_over_c=median/c)
                key = report["model"], report["runner"], language, length
                if key in index:
                    raise ValueError(f"Duplicate measurement for {key}")
                index[key] = row
    expected = {(m, r, lang, n) for m in MODELS for r in RUNNERS for lang in LANGUAGES for n in LENGTHS}
    if index.keys() != expected:
        raise ValueError(f"Incomplete matrix ({len(index)} of {len(expected)} unique rows)")
    ordered = [index[key] for key in sorted(index)]
    csv_table(output/"latency.csv", ordered)
    pairs = []
    for model in MODELS:
        for linux, windows in [("ubuntu-24.04", "windows-2022"), ("ubuntu-24.04-arm", "windows-11-arm")]:
            for lang in LANGUAGES:
                for length in LENGTHS:
                    lin = index[model, linux, lang, length]
                    win = index[model, windows, lang, length]
                    if lin["n"] != win["n"]:
                        raise ValueError("Windows/Linux pair used different sample counts")
                    pairs.append(dict(n=lin["n"], model=model, cpu=lin["cpu"], vm_size=lin["vm_size"], vcpus=lin["vcpus"],
                                      language=lang, chars=length, linux_p50_ms=lin["p50_ms"],
                                      windows_p50_ms=win["p50_ms"], windows_over_linux=win["p50_ms"]/lin["p50_ms"]))
    csv_table(output/"windows-linux.csv", pairs)
    (output/"samples.json").write_text(json.dumps(reports, indent=2)+"\n")
    lines = ["# Warm request latency", "",
             f"Find your model, then your processor and programming language. Each time is the median number of milliseconds that Classify {reports[0]['version']} took to answer one request with the model already loaded.", "",
             "Each row compares models and clients on one selected allocation for its input length. Windows and Linux use the same processor model, VM size and CPU count within each architecture. Three-sample batches report a median and range. Twenty-sample batches also report p95 in the CSV.",
             "", "[Windows vs Linux by processor](windows-linux.csv) · [Every language and its ratio to bare C](latency.csv) · [Raw timings, hardware and artifact hashes](samples.json)",
             "", "| Platform | Processor | vCPUs | VM size |", "| --- | --- | ---: | --- |"]
    for runner in RUNNERS:
        host = hosts[runner, 100]
        lines.append(f"| {RUNNERS[runner]} | {host['cpu_model'] or host['cpu_name']} | {host['logical_cpus']} | {host['azure_vm_size'] or '—'} |")
    for model in MODELS:
        lines += ["", f"## {model}", "", "| Platform | Language | 100 chars (ms) | 500 chars (ms) |",
                  "| --- | --- | ---: | ---: |"]
        for runner in RUNNERS:
            for language in LANGUAGES:
                short, long = [index[model, runner, language, size] for size in LENGTHS]
                lines.append(f"| {short['platform']} | {language} | {short['p50_ms']:.2f} | {long['p50_ms']:.2f} |")
    (output/"README.md").write_text("\n".join(lines)+"\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    aggregate(args.source, args.output)
