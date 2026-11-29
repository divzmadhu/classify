# Classify 0.6.0 request latency

48 of 288 combinations have completed. Each value below is the median of 20 warm requests in milliseconds. [All completed language measurements](latency.csv) · [Raw samples and hardware](samples.json) · [Benchmark method](../README.md)

| Platform | Exact model ID | Bare C, 100 chars | Bare C, 500 chars | Python, 100 chars | Python, 500 chars |
| --- | --- | ---: | ---: | ---: | ---: |
| Darwin/arm64 | `nativelang-classify-0.6b-q8_0-r1` | 280.67 | 443.92 | 279.46 | 443.44 |
| Darwin/arm64 | `nativelang-classify-1.5b-q8_0-r3` | 431.47 | 738.51 | 428.09 | 733.60 |
| Darwin/arm64 | `nativelang-classify-4b-q4_k_m-r1` | 3226.57 | 6555.98 | 3356.69 | 6665.86 |
