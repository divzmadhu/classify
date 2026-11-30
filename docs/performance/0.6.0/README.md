# Classify 0.6.0 request latency

72 of 288 primary measurements have complete samples. Times below are median warm milliseconds per request. The separate 20-sample x86 study covers Tiny and Compact on both operating systems.

[All eight clients and observed ranges](latency.csv) · [Raw samples and hardware](samples.json) · [Additional paired x86 results](x64-20-samples/README.md) · [Method](../README.md)

| Platform | Model | Characters | Samples | Bare C (ms) | Python (ms) | Go (ms) | Rust (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Darwin/arm64 | `nativelang-classify-0.6b-q8_0-r1` | 100 | 20 | 280.67 | 279.46 | 276.10 | 280.67 |
| Darwin/arm64 | `nativelang-classify-0.6b-q8_0-r1` | 500 | 20 | 443.92 | 443.44 | 445.85 | 441.29 |
| Darwin/arm64 | `nativelang-classify-1.5b-q8_0-r3` | 100 | 20 | 431.47 | 428.09 | 428.90 | 429.20 |
| Darwin/arm64 | `nativelang-classify-1.5b-q8_0-r3` | 500 | 20 | 738.51 | 733.60 | 734.07 | 736.25 |
| Darwin/arm64 | `nativelang-classify-4b-q4_k_m-r1` | 100 | 20 | 3226.57 | 3356.69 | 3251.38 | 3212.55 |
| Darwin/arm64 | `nativelang-classify-4b-q4_k_m-r1` | 500 | 20 | 6555.98 | 6665.86 | 6560.17 | 6506.52 |
| Windows/AMD64 | `nativelang-classify-0.6b-q8_0-r1` | 100 | 3 | 1520.45 | 1346.77 | 1303.52 | 1297.04 |
| Windows/AMD64 | `nativelang-classify-1.5b-q8_0-r3` | 100 | 3 | 3835.17 | 3824.76 | 3876.22 | 3841.38 |
| Windows/AMD64 | `nativelang-classify-4b-q4_k_m-r1` | 100 | 3 | 124138.20 | 124936.22 | 124474.48 | 124187.06 |
