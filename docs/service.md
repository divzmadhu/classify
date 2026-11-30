# Choose a model and speed up startup

Classify downloads a small language model called Compact on your first call. The download is about 1.6 GB and can take a few minutes. Later calls reuse the files on your computer.

## Keep the model ready between runs

If you run the same script repeatedly, it can spend several seconds loading the model each time it starts. Set this variable before starting your app to keep the model in memory between runs. Your code can keep calling the library as usual.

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

To see whether a larger model handles your categories better, try Standard on text where you know the answer. Its first download is about 2.5 GB. Set this variable before starting your app.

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

<a id="standard-on-apple-silicon"></a>

<details>
<summary>If you need to reproduce earlier results on an Apple silicon Mac</summary>

Standard uses Apple’s GPU when available. A score close to the minimum for a match can change slightly between CPU and GPU. Set `NATIVELANG_CLASSIFY_ACCELERATION=cpu` before starting your app to use the CPU. Use the same setting when checking or stopping the service. Run `unset NATIVELANG_CLASSIFY_ACCELERATION` to restore automatic selection. [Measured differences](releases/0.6.1.md)

</details>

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

## Model IDs and aliases

Use `compact` or `standard` to select a model by name. If different installations must use the same model and the same rules for choosing a match, set an exact ID. For example, set `NATIVELANG_CLASSIFY_MODEL=nativelang-classify-4b-q4_k_m-r1` before starting your app. Both names reuse the same download.

| Exact ID | Aliases | Availability |
| --- | --- | --- |
| `nativelang-classify-0.6b-q8_0-r1` | `tiny` | Private review bundle |
| `nativelang-classify-1.5b-q8_0-r3` | `compact`, `small` | Public, default |
| `nativelang-classify-4b-q4_k_m-r1` | `standard` | Public |
| `nativelang-classify-32b-q4_k_m-r1` | `large` | Private distribution |

Run `classify models` with the service command-line tool to list the models your installed package recognizes. [Model registry](../app/models.json)

<details>
<summary>How to read an exact ID</summary>

An exact ID records the model size, how its numbers are stored (quantization), and its revision. The number before `b` counts the model’s parameters in billions. For example, `4b` means about four billion parameters. In `q4_k_m`, K identifies the K-quant family and M is its medium preset. Most weights use four bits and selected tensors use higher precision. [llama.cpp quantization formats](https://github.com/ggml-org/llama.cpp/pull/1684)

In `q8_0`, the 8 is the number of bits per quantized weight. The 0 identifies the format variant that stores 32 signed weights with one shared scale. [llama.cpp tensor formats](https://github.com/ggml-org/llama.cpp/wiki/Tensor-Encoding-Schemes)

</details>

<details>
<summary>If you have access to the private Tiny preview</summary>

For the private Tiny preview, stage the native runtime and its matching model under `~/.nativelang/classify/preview/nativelang-classify-0.6b-q8_0-r1/`. The directory contains the platform launcher (`classify` or `classify.exe`), its runtime libraries, and `model/profile.json` beside `model/model.gguf`. A source-built SDK accepts `NATIVELANG_CLASSIFY_MODEL=tiny` for direct inference. To review managed mode, build the service from `app/` with `go build -o <preview>/bin/classify-service .` (append `.exe` on Windows). Use that same executable for `service status` and `service stop`. An unstaged Tiny selection reports where the private bundle belongs.

</details>
