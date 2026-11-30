# Classify 0.6.0 request latency

216 of 288 primary measurements have complete samples. Times below are median warm milliseconds per request. Including the separate 20-sample x86 study, 232 distinct combinations have measured results. The study covers Tiny and Compact on both operating systems.

[Matched Windows/Linux medians and ratios](windows-linux.csv) · [All eight clients and observed ranges](latency.csv) · [Raw samples and hardware](samples.json) · [Additional paired x86 results](x64-20-samples/README.md) · [Method](../README.md)

| Platform | Model | Characters | Samples | Bare C (ms) | Python (ms) | Go (ms) | Rust (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Darwin/arm64 | `nativelang-classify-0.6b-q8_0-r1` | 100 | 20 | 280.67 | 279.46 | 276.10 | 280.67 |
| Darwin/arm64 | `nativelang-classify-0.6b-q8_0-r1` | 500 | 20 | 443.92 | 443.44 | 445.85 | 441.29 |
| Darwin/arm64 | `nativelang-classify-1.5b-q8_0-r3` | 100 | 20 | 431.47 | 428.09 | 428.90 | 429.20 |
| Darwin/arm64 | `nativelang-classify-1.5b-q8_0-r3` | 500 | 20 | 738.51 | 733.60 | 734.07 | 736.25 |
| Darwin/arm64 | `nativelang-classify-4b-q4_k_m-r1` | 100 | 20 | 3226.57 | 3356.69 | 3251.38 | 3212.55 |
| Darwin/arm64 | `nativelang-classify-4b-q4_k_m-r1` | 500 | 20 | 6555.98 | 6665.86 | 6560.17 | 6506.52 |
| Linux/aarch64 | `nativelang-classify-0.6b-q8_0-r1` | 100 | 20 | 717.85 | 707.47 | 710.15 | 710.44 |
| Linux/aarch64 | `nativelang-classify-0.6b-q8_0-r1` | 500 | 20 | 1413.85 | 1400.19 | 1403.45 | 1404.29 |
| Linux/aarch64 | `nativelang-classify-1.5b-q8_0-r3` | 100 | 20 | 1310.67 | 1338.70 | 1324.93 | 1324.54 |
| Linux/aarch64 | `nativelang-classify-1.5b-q8_0-r3` | 500 | 20 | 2680.54 | 2717.52 | 2701.59 | 2697.23 |
| Linux/aarch64 | `nativelang-classify-4b-q4_k_m-r1` | 100 | 20 | 15675.61 | 15757.86 | 15712.32 | 15682.40 |
| Linux/aarch64 | `nativelang-classify-4b-q4_k_m-r1` | 500 | 20 | 31990.30 | 32084.19 | 31942.34 | 31993.56 |
| Linux/x86_64 | `nativelang-classify-0.6b-q8_0-r1` | 100 | 3 | 1319.26 | 1326.92 | 1307.57 | 1307.86 |
| Linux/x86_64 | `nativelang-classify-1.5b-q8_0-r3` | 100 | 3 | 3967.98 | 4006.20 | 3993.89 | 4031.46 |
| Linux/x86_64 | `nativelang-classify-4b-q4_k_m-r1` | 100 | 3 | 182911.21 | 182981.09 | 183040.65 | 183067.22 |
| Windows/AMD64 | `nativelang-classify-0.6b-q8_0-r1` | 100 | 3 | 1520.45 | 1346.77 | 1303.52 | 1297.04 |
| Windows/AMD64 | `nativelang-classify-0.6b-q8_0-r1` | 500 | 3 | 2691.82 | 2722.11 | 2696.70 | 2726.67 |
| Windows/AMD64 | `nativelang-classify-1.5b-q8_0-r3` | 100 | 3 | 3835.17 | 3824.76 | 3876.22 | 3841.38 |
| Windows/AMD64 | `nativelang-classify-1.5b-q8_0-r3` | 500 | 3 | 8039.13 | 7999.10 | 7946.03 | 8256.31 |
| Windows/AMD64 | `nativelang-classify-4b-q4_k_m-r1` | 100 | 3 | 124138.20 | 124936.22 | 124474.48 | 124187.06 |
| Windows/AMD64 | `nativelang-classify-4b-q4_k_m-r1` | 500 | 3 | 257497.60 | 257887.93 | 256954.84 | 257353.99 |
| Windows/ARM64 | `nativelang-classify-0.6b-q8_0-r1` | 100 | 20 | 1149.36 | 1134.89 | 1135.88 | 1144.10 |
| Windows/ARM64 | `nativelang-classify-0.6b-q8_0-r1` | 500 | 20 | 2308.72 | 2304.18 | 2318.84 | 2298.64 |
| Windows/ARM64 | `nativelang-classify-1.5b-q8_0-r3` | 100 | 20 | 3251.85 | 3263.72 | 3247.30 | 3250.41 |
| Windows/ARM64 | `nativelang-classify-1.5b-q8_0-r3` | 500 | 20 | 6558.28 | 6598.77 | 6600.90 | 6635.38 |
| Windows/ARM64 | `nativelang-classify-4b-q4_k_m-r1` | 100 | 20 | 14294.24 | 14243.56 | 16238.90 | 14406.50 |
| Windows/ARM64 | `nativelang-classify-4b-q4_k_m-r1` | 500 | 20 | 29025.11 | 29005.44 | 32656.07 | 28908.31 |
