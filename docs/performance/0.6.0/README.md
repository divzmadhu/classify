# Warm request latency

Find your model, then your processor and programming language. Each time is the median number of milliseconds that Classify 0.6.0 took to answer one request with the model already loaded.

Each row compares models and clients on one selected allocation for its input length. Windows and Linux use the same processor model, VM size and CPU count within each architecture. Three-sample batches report a median and range. Twenty-sample batches also report p95 in the CSV.

[Windows vs Linux by processor](windows-linux.csv) · [Every language and its ratio to bare C](latency.csv) · [Raw timings, hardware and artifact hashes](samples.json)

| Platform | Processor | vCPUs | VM size |
| --- | --- | ---: | --- |
| Linux/x86_64 | AMD EPYC 9V74 | 2 | Standard_D2ads_v6 |
| Linux/aarch64 | Microsoft Azure Cobalt 100 | 2 | Standard_D2pds_v6 |
| Darwin/arm64 | Apple M2 Pro (Virtual) | 5 | — |
| Darwin/x86_64 | Intel(R) Core(TM) i7-8700B CPU @ 3.20GHz | 4 | — |
| Windows/AMD64 | AMD EPYC 9V74 | 2 | Standard_D2ads_v6 |
| Windows/ARM64 | Microsoft Azure Cobalt 100 | 2 | Standard_D2pds_v6 |

## nativelang-classify-0.6b-q8_0-r1

| Platform | Language | 100 chars (ms) | 500 chars (ms) |
| --- | --- | ---: | ---: |
| Linux/x86_64 | python | 1326.92 | 2700.36 |
| Linux/x86_64 | javascript | 1338.46 | 2715.60 |
| Linux/x86_64 | typescript | 1315.17 | 2723.62 |
| Linux/x86_64 | go | 1307.57 | 2735.75 |
| Linux/x86_64 | rust | 1307.86 | 2712.99 |
| Linux/x86_64 | java | 1346.31 | 2697.57 |
| Linux/x86_64 | csharp | 1313.52 | 2697.77 |
| Linux/x86_64 | c | 1319.26 | 2729.53 |
| Linux/aarch64 | python | 707.47 | 1400.19 |
| Linux/aarch64 | javascript | 708.88 | 1400.38 |
| Linux/aarch64 | typescript | 710.38 | 1395.12 |
| Linux/aarch64 | go | 710.15 | 1403.45 |
| Linux/aarch64 | rust | 710.44 | 1404.29 |
| Linux/aarch64 | java | 710.94 | 1404.89 |
| Linux/aarch64 | csharp | 717.09 | 1407.06 |
| Linux/aarch64 | c | 717.85 | 1413.85 |
| Darwin/arm64 | python | 279.46 | 443.44 |
| Darwin/arm64 | javascript | 278.88 | 440.06 |
| Darwin/arm64 | typescript | 281.39 | 446.06 |
| Darwin/arm64 | go | 276.10 | 445.85 |
| Darwin/arm64 | rust | 280.67 | 441.29 |
| Darwin/arm64 | java | 277.82 | 441.84 |
| Darwin/arm64 | csharp | 280.61 | 449.78 |
| Darwin/arm64 | c | 280.67 | 443.92 |
| Darwin/x86_64 | python | 3186.82 | 5221.04 |
| Darwin/x86_64 | javascript | 1030.47 | 2068.93 |
| Darwin/x86_64 | typescript | 1799.05 | 3669.44 |
| Darwin/x86_64 | go | 1442.59 | 2678.94 |
| Darwin/x86_64 | rust | 1586.61 | 3241.88 |
| Darwin/x86_64 | java | 1666.30 | 3241.10 |
| Darwin/x86_64 | csharp | 1156.58 | 2585.90 |
| Darwin/x86_64 | c | 1067.44 | 2135.29 |
| Windows/AMD64 | python | 1346.77 | 2722.11 |
| Windows/AMD64 | javascript | 1317.91 | 3017.27 |
| Windows/AMD64 | typescript | 1316.20 | 2691.68 |
| Windows/AMD64 | go | 1303.52 | 2696.70 |
| Windows/AMD64 | rust | 1297.04 | 2726.67 |
| Windows/AMD64 | java | 1338.15 | 2686.60 |
| Windows/AMD64 | csharp | 1323.18 | 2757.86 |
| Windows/AMD64 | c | 1520.45 | 2691.82 |
| Windows/ARM64 | python | 1134.89 | 2304.18 |
| Windows/ARM64 | javascript | 1135.93 | 2307.86 |
| Windows/ARM64 | typescript | 1130.21 | 2312.08 |
| Windows/ARM64 | go | 1135.88 | 2318.84 |
| Windows/ARM64 | rust | 1144.10 | 2298.64 |
| Windows/ARM64 | java | 1133.04 | 2313.69 |
| Windows/ARM64 | csharp | 1142.84 | 2316.96 |
| Windows/ARM64 | c | 1149.36 | 2308.72 |

## nativelang-classify-1.5b-q8_0-r3

| Platform | Language | 100 chars (ms) | 500 chars (ms) |
| --- | --- | ---: | ---: |
| Linux/x86_64 | python | 4006.20 | 8278.46 |
| Linux/x86_64 | javascript | 4000.83 | 8164.57 |
| Linux/x86_64 | typescript | 4097.03 | 8131.16 |
| Linux/x86_64 | go | 3993.89 | 8128.61 |
| Linux/x86_64 | rust | 4031.46 | 8217.11 |
| Linux/x86_64 | java | 3984.14 | 8240.93 |
| Linux/x86_64 | csharp | 3937.32 | 8169.50 |
| Linux/x86_64 | c | 3967.98 | 7966.83 |
| Linux/aarch64 | python | 1338.70 | 2717.52 |
| Linux/aarch64 | javascript | 1315.84 | 2700.47 |
| Linux/aarch64 | typescript | 1317.26 | 2690.64 |
| Linux/aarch64 | go | 1324.93 | 2701.59 |
| Linux/aarch64 | rust | 1324.54 | 2697.23 |
| Linux/aarch64 | java | 1302.94 | 2684.75 |
| Linux/aarch64 | csharp | 1319.50 | 2681.20 |
| Linux/aarch64 | c | 1310.67 | 2680.54 |
| Darwin/arm64 | python | 428.09 | 733.60 |
| Darwin/arm64 | javascript | 428.64 | 733.08 |
| Darwin/arm64 | typescript | 429.17 | 736.35 |
| Darwin/arm64 | go | 428.90 | 734.07 |
| Darwin/arm64 | rust | 429.20 | 736.25 |
| Darwin/arm64 | java | 430.84 | 733.47 |
| Darwin/arm64 | csharp | 429.80 | 732.08 |
| Darwin/arm64 | c | 431.47 | 738.51 |
| Darwin/x86_64 | python | 2960.74 | 6031.67 |
| Darwin/x86_64 | javascript | 2946.97 | 6138.50 |
| Darwin/x86_64 | typescript | 4607.24 | 8390.31 |
| Darwin/x86_64 | go | 3282.65 | 6243.42 |
| Darwin/x86_64 | rust | 3046.73 | 6004.34 |
| Darwin/x86_64 | java | 3203.69 | 6491.69 |
| Darwin/x86_64 | csharp | 3054.69 | 6155.17 |
| Darwin/x86_64 | c | 4220.21 | 8375.19 |
| Windows/AMD64 | python | 3824.76 | 7999.10 |
| Windows/AMD64 | javascript | 3844.99 | 7947.27 |
| Windows/AMD64 | typescript | 3707.70 | 8119.68 |
| Windows/AMD64 | go | 3876.22 | 7946.03 |
| Windows/AMD64 | rust | 3841.38 | 8256.31 |
| Windows/AMD64 | java | 3718.01 | 8374.85 |
| Windows/AMD64 | csharp | 3854.42 | 7875.06 |
| Windows/AMD64 | c | 3835.17 | 8039.13 |
| Windows/ARM64 | python | 3263.72 | 6598.77 |
| Windows/ARM64 | javascript | 3260.44 | 6569.18 |
| Windows/ARM64 | typescript | 3251.30 | 6597.45 |
| Windows/ARM64 | go | 3247.30 | 6600.90 |
| Windows/ARM64 | rust | 3250.41 | 6635.38 |
| Windows/ARM64 | java | 3229.33 | 6569.86 |
| Windows/ARM64 | csharp | 3266.17 | 6658.48 |
| Windows/ARM64 | c | 3251.85 | 6558.28 |

## nativelang-classify-4b-q4_k_m-r1

| Platform | Language | 100 chars (ms) | 500 chars (ms) |
| --- | --- | ---: | ---: |
| Linux/x86_64 | python | 182981.09 | 385831.37 |
| Linux/x86_64 | javascript | 182924.38 | 400302.51 |
| Linux/x86_64 | typescript | 183011.65 | 387107.62 |
| Linux/x86_64 | go | 183040.65 | 386214.02 |
| Linux/x86_64 | rust | 183067.22 | 384813.23 |
| Linux/x86_64 | java | 182994.46 | 386459.03 |
| Linux/x86_64 | csharp | 183188.05 | 391737.52 |
| Linux/x86_64 | c | 182911.21 | 391967.30 |
| Linux/aarch64 | python | 15757.86 | 32084.19 |
| Linux/aarch64 | javascript | 15725.20 | 32074.09 |
| Linux/aarch64 | typescript | 15751.45 | 32098.17 |
| Linux/aarch64 | go | 15712.32 | 31942.34 |
| Linux/aarch64 | rust | 15682.40 | 31993.56 |
| Linux/aarch64 | java | 15755.22 | 32026.36 |
| Linux/aarch64 | csharp | 15714.43 | 32007.02 |
| Linux/aarch64 | c | 15675.61 | 31990.30 |
| Darwin/arm64 | python | 3356.69 | 6665.86 |
| Darwin/arm64 | javascript | 3279.15 | 6671.40 |
| Darwin/arm64 | typescript | 3193.07 | 6522.37 |
| Darwin/arm64 | go | 3251.38 | 6560.17 |
| Darwin/arm64 | rust | 3212.55 | 6506.52 |
| Darwin/arm64 | java | 3231.74 | 6578.29 |
| Darwin/arm64 | csharp | 3196.07 | 6487.20 |
| Darwin/arm64 | c | 3226.57 | 6555.98 |
| Darwin/x86_64 | python | 20646.53 | 41725.97 |
| Darwin/x86_64 | javascript | 21302.67 | 43739.09 |
| Darwin/x86_64 | typescript | 28531.66 | 52769.52 |
| Darwin/x86_64 | go | 25396.45 | 52941.10 |
| Darwin/x86_64 | rust | 34917.29 | 69762.77 |
| Darwin/x86_64 | java | 31377.39 | 62050.13 |
| Darwin/x86_64 | csharp | 22028.33 | 45145.22 |
| Darwin/x86_64 | c | 27113.79 | 59234.05 |
| Windows/AMD64 | python | 124936.22 | 257887.93 |
| Windows/AMD64 | javascript | 124104.98 | 258949.34 |
| Windows/AMD64 | typescript | 124188.15 | 257817.44 |
| Windows/AMD64 | go | 124474.48 | 256954.84 |
| Windows/AMD64 | rust | 124187.06 | 257353.99 |
| Windows/AMD64 | java | 125280.25 | 257388.41 |
| Windows/AMD64 | csharp | 124227.02 | 261711.26 |
| Windows/AMD64 | c | 124138.20 | 257497.60 |
| Windows/ARM64 | python | 14243.56 | 29005.44 |
| Windows/ARM64 | javascript | 14250.12 | 28998.06 |
| Windows/ARM64 | typescript | 14249.35 | 29021.40 |
| Windows/ARM64 | go | 16238.90 | 32656.07 |
| Windows/ARM64 | rust | 14406.50 | 28908.31 |
| Windows/ARM64 | java | 14206.11 | 29073.99 |
| Windows/ARM64 | csharp | 14294.98 | 29217.89 |
| Windows/ARM64 | c | 14294.24 | 29025.11 |

[Six-platform run](https://github.com/nativelang/classify-core/actions/runs/46318065231) · [Length-specific x64 continuation](https://github.com/nativelang/classify-core/actions/runs/46323598919)

[Additional twenty-sample x64 measurements for Tiny and Compact](x64-20-samples/README.md)
