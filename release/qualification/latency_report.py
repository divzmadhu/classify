"""Validate a complete six-platform matrix and write human- and machine-readable results."""
import argparse
import csv
import json
from pathlib import Path

from build import LANGUAGES
from latency import LENGTHS, MODELS

RUNNERS = {"ubuntu-24.04": "Linux/x86_64", "ubuntu-24.04-arm": "Linux/aarch64",
           "macos-15": "Darwin/arm64", "macos-15-intel": "Darwin/x86_64",
           "windows-2022": "Windows/AMD64", "windows-11-arm": "Windows/ARM64"}


def aggregate(source, output):
    reports = [json.loads(path.read_bytes()) for path in sorted(source.rglob("*.json"))]
    expected = {(r, m) for r in RUNNERS for m in MODELS}
    if len(reports) != len(expected) or {(r["runner"], r["model"]) for r in reports} != expected:
        raise ValueError("18 distinct runner/model reports are required")
    for field in ("sdk_commit", "fixture_sha256", "run_id", "version"):
        if len({r[field] for r in reports}) != 1:
            raise ValueError(f"Mixed {field} in performance matrix")
    output.mkdir(parents=True, exist_ok=True)
    rows = []
    for r in reports:
        if r["platform"] != RUNNERS[r["runner"]] or set(r["clients"]) != set(LANGUAGES):
            raise ValueError("Missing platform or client")
        for language, client in r["clients"].items():
            for size in LENGTHS:
                m = client["lengths"][str(size)]
                if len(m["samples_ms"]) != m["n"] or min(m["samples_ms"]) <= 0:
                    raise ValueError("Invalid samples")
                rows.append(dict(model=r["model"], platform=r["platform"], language=language,
                                 chars=size, n=m["n"], p50_ms=m["p50_ms"], p95_ms=m["p95_ms"], mean_ms=m["mean_ms"]))
    rows.sort(key=lambda x: (x["model"], x["platform"], x["language"], x["chars"]))
    with (output/"latency.csv").open("w", newline="") as f:
        writer = csv.DictWriter(f, rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)
    (output/"samples.json").write_text(json.dumps(reports, indent=2)+"\n")
    lines = ["# Request latency by model and platform", "",
             f"Measured SDK {reports[0]['version']} at `{reports[0]['sdk_commit']}` on GitHub-hosted runners.",
             "Each value is the median / p95 warm round-trip time in milliseconds. Input lengths count text characters. The three choices are additional input.",
             "", "[All measurements as CSV](latency.csv) · [Raw samples, host hardware and artifact hashes](samples.json)"]
    for model in MODELS:
        lines += ["", f"## {model}", "", "| Platform | Language | 100 chars (ms) | 500 chars (ms) |",
                  "| --- | --- | ---: | ---: |"]
        subset = [row for row in rows if row["model"] == model]
        for short, long in zip(subset[::2], subset[1::2], strict=True):
            lines.append(f"| {short['platform']} | {short['language']} | {short['p50_ms']:.2f} / {short['p95_ms']:.2f} | {long['p50_ms']:.2f} / {long['p95_ms']:.2f} |")
    (output/"README.md").write_text("\n".join(lines)+"\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    aggregate(args.source, args.output)
