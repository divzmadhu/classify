# Twenty-sample x64 measurements

Linux and Windows used AMD EPYC 9V74 processors on two-vCPU Standard_D2ads_v6 VMs. Each OS ran the same eight clients on the same allocation. Read across a row to compare how long the same request took with the model already loaded. Times are in milliseconds. A Windows / Linux value of 1 means the two median times were equal. [All eight languages, p95s and ratios](windows-linux.csv) · [Individual observations and CPU records](samples.json)

| Model | Client | Characters | Linux median (ms) | Windows median (ms) | Windows / Linux |
| --- | --- | ---: | ---: | ---: | ---: |
| `nativelang-classify-0.6b-q8_0-r1` | c | 100 | 1343.68 | 1294.58 | 0.96× |
| `nativelang-classify-0.6b-q8_0-r1` | c | 500 | 2686.37 | 2607.00 | 0.97× |
| `nativelang-classify-0.6b-q8_0-r1` | go | 100 | 1327.86 | 1289.06 | 0.97× |
| `nativelang-classify-0.6b-q8_0-r1` | go | 500 | 2679.08 | 2619.69 | 0.98× |
| `nativelang-classify-0.6b-q8_0-r1` | python | 100 | 1351.29 | 1321.95 | 0.98× |
| `nativelang-classify-0.6b-q8_0-r1` | python | 500 | 2713.08 | 2643.91 | 0.97× |
| `nativelang-classify-0.6b-q8_0-r1` | rust | 100 | 1325.28 | 1300.73 | 0.98× |
| `nativelang-classify-0.6b-q8_0-r1` | rust | 500 | 2676.45 | 2613.33 | 0.98× |
| `nativelang-classify-1.5b-q8_0-r3` | c | 100 | 4023.77 | 3756.92 | 0.93× |
| `nativelang-classify-1.5b-q8_0-r3` | c | 500 | 8140.96 | 7601.71 | 0.93× |
| `nativelang-classify-1.5b-q8_0-r3` | go | 100 | 4052.93 | 3762.83 | 0.93× |
| `nativelang-classify-1.5b-q8_0-r3` | go | 500 | 8219.03 | 7661.66 | 0.93× |
| `nativelang-classify-1.5b-q8_0-r3` | python | 100 | 4113.35 | 3736.85 | 0.91× |
| `nativelang-classify-1.5b-q8_0-r3` | python | 500 | 8305.11 | 7542.85 | 0.91× |
| `nativelang-classify-1.5b-q8_0-r3` | rust | 100 | 4059.75 | 3836.23 | 0.94× |
| `nativelang-classify-1.5b-q8_0-r3` | rust | 500 | 8178.09 | 7759.39 | 0.95× |

Standard exceeded the original 180-second response timeout on both operating systems. The release measures Standard in a separate batch per length.
