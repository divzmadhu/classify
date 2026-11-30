# Compare request latency

To estimate how long your app will wait for an answer, choose your computer, language and model in the [timing tables](0.6.0/README.md). A **warm request** starts after the model is already in memory. A script that starts from scratch also has to load the model.

- For a typical call, read the **median** time for text close to your input length (100 or 500 characters). Times are in milliseconds. Where the study collected 20 samples, p95 is the 19th fastest call. Shorter batches report the observed range.
- For Compact, the default model, compare warm requests and startup on Windows ARM64, Windows x64 and Linux x64. [Compare the previous and 0.6.2 CPU runtimes](../releases/0.6.2.md)
- If you use Standard, the larger language model, on an Apple silicon Mac, [compare startup and warm calls on an M2 Max](../releases/0.6.1.md#startup-and-request-times).
- To compare Windows and Linux on the same x64 processor, see the [20-sample comparison for Tiny and Compact](0.6.0/x64-20-samples/README.md).

## What the benchmark times

Each client keeps one worker alive and sends one request at a time. The timer starts when the harness writes a request and stops when it receives the classification. This includes the language binding, local communication and native inference. It uses direct mode. The C client calls the shared library inside its process.

All three models and eight language clients run serially on the same machine for a given platform and input length. Windows and Linux x64 use one matching allocation per length, one warm-up and three timed calls. The other platforms alternate lengths, using two warm-ups and 20 timed calls per length on the same machine. All models on an OS pair see the same requests in the same order. Inputs contain exactly 100 or 500 Unicode characters. All calls use the same three category names. Text is drawn deterministically from the public MIT-licensed SDK fixtures and used only to measure latency. Downloading, building clients and loading the model are excluded from warm timings. The raw report includes a separate native model-open measurement.

The study covers Linux, macOS and Windows on x64 and ARM64, including Apple silicon. It calls C, C#, Go, Java, JavaScript, Python, Rust and TypeScript. JavaScript and TypeScript share the Node binding. Each client reports its architecture. The harness verifies the frozen model and decision profile, compares decisions across clients and records the runtime backend, hardware, SDK commit and individual timings. The workflow checks the processor and VM size before reserving an allocation. Input character counts are fixed, while token counts depend on the tokenizer and text.

The model IDs in this study are `nativelang-classify-0.6b-q8_0-r1`, `nativelang-classify-1.5b-q8_0-r3` and `nativelang-classify-4b-q4_k_m-r1`.


## Compare operating systems and languages

| Comparison | Selected processor | VM size | Logical CPUs per OS |
| --- | --- | --- | ---: |
| Windows Server 2022 x64 and Ubuntu 24.04 x64 | AMD EPYC 9V74 | Standard_D2ads_v6 | 2 |
| Windows 11 ARM64 and Ubuntu 24.04 ARM64 | Microsoft Azure Cobalt 100 | Standard_D2pds_v6 | 2 |

Each pair uses separate native VMs with the same processor model and size. Linux may report the Cobalt core as Neoverse-N2. The benchmark verifies the chip using the processor name, firmware or the published Azure VM configuration and records the VM size independently. Intel macOS and Apple silicon are measured on their own Macs. [Azure Cobalt VM specifications](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/general-purpose/dpdsv6-series)

For an OS comparison, select one processor, model, client and length in `windows-linux.csv`. A Windows/Linux ratio of 1.2 means the median Windows call took 20% longer. This includes the released native runtime and the kernels it selects on each OS. For a language comparison, select one platform, model and length in `latency.csv`. The `p50_over_c` column divides the client’s median by bare C’s median on the same allocation. All times are per request.

Maintainers can repeat the study from **Actions → Model request latency → Run workflow** in the model repository. The workflow saves the report on a Git branch for review.
