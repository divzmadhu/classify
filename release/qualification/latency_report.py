"""Report paired Windows/Linux and within-host language timings."""
import argparse
import csv
import json
import math
from pathlib import Path

from build import LANGUAGES
from latency import LENGTHS, MODELS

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
        if not host["admitted"] or not host["allocation"] or host != hosts.setdefault(runner, host):
            raise ValueError(f"The three models must run serially on one selected host for {runner}")
    for linux, windows, cpu, size in [
        ("ubuntu-24.04", "windows-2022", "AMD EPYC 9V74", "Standard_D2ads_v6"),
        ("ubuntu-24.04-arm", "windows-11-arm", "Microsoft Azure Cobalt 100", "Standard_D2pds_v6"),
    ]:
        for runner in (linux, windows):
            host = hosts[runner]
            if (host["cpu_model"], host["azure_vm_size"], host["logical_cpus"]) != (cpu, size, 2):
                raise ValueError(f"Unmatched processor or VM configuration on {runner}")
    return hosts


def aggregate(source, output):
    reports = [json.loads(path.read_bytes()) for path in sorted(source.rglob("*.json"))]
    expected = {(r, m) for r in RUNNERS for m in MODELS}
    if len(reports) != len(expected) or {(r["runner"], r["model"]) for r in reports} != expected:
        raise ValueError("18 distinct runner/model reports are required")
    for field in ("sdk_commit", "fixture_sha256", "run_id", "version"):
        if len({r[field] for r in reports}) != 1:
            raise ValueError(f"Mixed {field} in performance matrix")
    hosts = verify_hosts(reports)
    output.mkdir(parents=True, exist_ok=True)
    index = {}
    for report in reports:
        host = report["host"]
        for language, client in report["clients"].items():
            for length in LENGTHS:
                result = client["lengths"][str(length)]
                samples = result["samples_ms"]
                if len(samples) != result["n"] or result["n"] != 20 or not all(math.isfinite(x) and x > 0 for x in samples):
                    raise ValueError("Expected 20 finite positive measurements")
                c = report["clients"]["c"]["lengths"][str(length)]["p50_ms"]
                row = dict(model=report["model"], platform=report["platform"], language=language,
                           chars=length, cpu=host["cpu_model"] or host["cpu_name"], vcpus=host["logical_cpus"],
                           vm_size=host["azure_vm_size"], n=len(samples), p50_ms=result["p50_ms"],
                           p95_ms=result["p95_ms"], mean_ms=result["mean_ms"], p50_over_c=result["p50_ms"]/c)
                index[report["model"], report["runner"], language, length] = row
    ordered = [index[key] for key in sorted(index)]
    csv_table(output/"latency.csv", ordered)
    pairs = []
    for model in MODELS:
        for linux, windows in [("ubuntu-24.04", "windows-2022"), ("ubuntu-24.04-arm", "windows-11-arm")]:
            for lang in LANGUAGES:
                for length in LENGTHS:
                    lin = index[model, linux, lang, length]
                    win = index[model, windows, lang, length]
                    pairs.append(dict(model=model, cpu=lin["cpu"], vm_size=lin["vm_size"], vcpus=lin["vcpus"],
                                      language=lang, chars=length, linux_p50_ms=lin["p50_ms"],
                                      windows_p50_ms=win["p50_ms"], windows_over_linux=win["p50_ms"]/lin["p50_ms"]))
    csv_table(output/"windows-linux.csv", pairs)
    (output/"samples.json").write_text(json.dumps(reports, indent=2)+"\n")
    lines = ["# Warm request latency", "",
             f"Measured SDK {reports[0]['version']} at `{reports[0]['sdk_commit']}`. Times are median / p95 milliseconds per request.",
             "Each platform ran all models and clients sequentially on one selected machine. Windows and Linux used separate VMs with the same processor model, VM size and vCPU allocation within each architecture.",
             "", "[Windows vs Linux by processor](windows-linux.csv) · [Every language and its ratio to bare C](latency.csv) · [Raw timings, hardware and artifact hashes](samples.json)",
             "", "| Platform | Processor | vCPUs | VM size |", "| --- | --- | ---: | --- |"]
    for runner, host in sorted(hosts.items()):
        lines.append(f"| {RUNNERS[runner]} | {host['cpu_model'] or host['cpu_name']} | {host['logical_cpus']} | {host['azure_vm_size'] or '—'} |")
    for model in MODELS:
        lines += ["", f"## {model}", "", "| Platform | Language | 100 chars (ms) | 500 chars (ms) |",
                  "| --- | --- | ---: | ---: |"]
        for runner in RUNNERS:
            for language in LANGUAGES:
                short, long = [index[model, runner, language, size] for size in LENGTHS]
                lines.append(f"| {short['platform']} | {language} | {short['p50_ms']:.2f} / {short['p95_ms']:.2f} | {long['p50_ms']:.2f} / {long['p95_ms']:.2f} |")
    (output/"README.md").write_text("\n".join(lines)+"\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    aggregate(args.source, args.output)
