# Choose a model and speed up startup

Classify uses a small language model called **Compact** by default. Its download is about 1.6 GB. You can try **Standard**, a larger language model (about 2.5 GB), on the same text and categories. Your classification code stays the same.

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
