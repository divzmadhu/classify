# Choose a model and speed up startup

Classify downloads the 1.5B Q8_0 model (Compact, about 1.6 GB) by default. You can try the 4B Q4_K_M model (Standard, about 2.5 GB) with the same text, categories and classification calls.

## Model IDs and aliases

The SDK accepts exact IDs of the form `nativelang-classify-<size>b-<quantization>-r<revision>` and the aliases below. The number before `b` is the approximate parameter count in billions, followed by the GGUF quantization and the model revision. For example, `4b` means about four billion parameters. In `q4_k_m`, K identifies the K-quant family and M is its medium preset. Most weights use four bits and selected tensors use higher precision. [llama.cpp quantization formats](https://github.com/ggml-org/llama.cpp/pull/1684)

In `q8_0`, the 8 is the number of bits per quantized weight. The 0 identifies the format variant that stores 32 signed weights with one shared scale. [llama.cpp tensor formats](https://github.com/ggml-org/llama.cpp/wiki/Tensor-Encoding-Schemes)

An exact ID pins a model and its decision profile. An alias selects the version registered by your package.

| Exact ID | Aliases | Availability |
| --- | --- | --- |
| `nativelang-classify-0.6b-q8_0-r1` | `tiny` | Private review bundle |
| `nativelang-classify-1.5b-q8_0-r3` | `compact`, `small` | Public, default |
| `nativelang-classify-4b-q4_k_m-r1` | `standard` | Public |
| `nativelang-classify-32b-q4_k_m-r1` | `large` | Private distribution |

To pin the 4B artifact, set `NATIVELANG_CLASSIFY_MODEL=nativelang-classify-4b-q4_k_m-r1` before starting your process. The pinned ID and its alias use the same download, cache and service. The package and runtime release numbers are versioned independently. Run `classify models` with the Classify service CLI to list the exact selectors and availability offline. [Model registry](../app/models.json)

For the private Tiny preview, stage the native runtime and its matching model under `~/.nativelang/classify/preview/nativelang-classify-0.6b-q8_0-r1/`. The directory contains the platform launcher (`classify` or `classify.exe`), its runtime libraries, and `model/profile.json` beside `model/model.gguf`. A source-built SDK accepts `NATIVELANG_CLASSIFY_MODEL=tiny` for direct inference. To review managed mode, build the service from `app/` with `go build -o <preview>/bin/classify-service .` (append `.exe` on Windows). Use that same executable for `service status` and `service stop`. An unstaged Tiny selection reports where the private bundle belongs.

Compare warm request times for each model on your target operating system, processor and language. [Request latency](performance/README.md)

## Keep the model ready between runs

Your first call downloads the model once, which can take minutes depending on your connection. Even after the download, loading the model from disk can take several seconds each time your script starts. Enable the background service to keep it in memory for the next run.

<details name="platform-1" open>
<summary>macOS or Linux</summary>

```sh
export NATIVELANG_CLASSIFY_SERVICE=1
```

</details>

<details name="platform-1">
<summary>Windows (PowerShell)</summary>

Run this command in PowerShell.

```powershell
$env:NATIVELANG_CLASSIFY_SERVICE = '1'
```

</details>

Start your app from that terminal. The first call starts the service and loads the model. Other apps under your account can reuse it. After 15 minutes without a request, the service exits and frees the memory.

## Try the larger model

Set the model before starting your app. This works with or without the background service.

<details name="platform-2" open>
<summary>macOS or Linux</summary>

```sh
export NATIVELANG_CLASSIFY_MODEL=standard
```

</details>

<details name="platform-2">
<summary>Windows (PowerShell)</summary>

```powershell
$env:NATIVELANG_CLASSIFY_MODEL = 'standard'
```

</details>

Run your usual classification code. To switch back to the smaller model, change `standard` to `compact` and restart your app.

### Standard on Apple silicon

With 0.6.1, Standard selects Metal when available. A different processor implementation can change scores near the decision threshold. To use the 0.6.0 CPU implementation, run `export NATIVELANG_CLASSIFY_ACCELERATION=cpu` before starting your app. Run `unset NATIVELANG_CLASSIFY_ACCELERATION` to return to automatic selection. Use the same acceleration setting when checking or stopping a Standard service. [Measured latency and decision changes](releases/0.6.1.md)

## Check or stop the service

Run these commands with the same model setting as your app. Compact and Standard have separate services and can run at the same time. After your first call, use `status` to see whether the model is ready and how many requests it has handled. Use `logs` if startup fails, `stop` to free memory now, or `start` to load the model before running your app.

<details name="platform-3" open>
<summary>macOS or Linux</summary>

```sh
~/.nativelang/classify/bin/classify-service service status
```

</details>

<details name="platform-3">
<summary>Windows (PowerShell)</summary>

```powershell
& "$env:USERPROFILE\.nativelang\classify\bin\classify.cmd" service status
```

</details>

Replace `status` with the command you need. Stopping the service keeps the downloaded model on disk. [Switch a running service to an upgraded package](upgrade.md#if-you-use-the-background-service).

## Choose a port (optional)

Classify finds a free port on your computer. Apps find the service automatically. If you need a fixed port, stop the running service and set `NATIVELANG_CLASSIFY_PORT` before your next call.

<details name="platform-4" open>
<summary>macOS or Linux</summary>

```sh
export NATIVELANG_CLASSIFY_PORT=9090
```

</details>

<details name="platform-4">
<summary>Windows (PowerShell)</summary>

```powershell
$env:NATIVELANG_CLASSIFY_PORT = '9090'
```

</details>

If you run both models, let Classify choose their ports or assign a different port to each. If another program is using that port, remove the port setting and let Classify choose a free one.
