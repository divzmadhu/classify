# Choose a model and speed up startup

Your first call downloads the model you select. Compact is the default (about 1.6 GB). Standard is larger (about 2.5 GB). Each model downloads once. This can take minutes depending on your connection. Loading either model from disk can take several seconds.

For repeated runs, enable the background service so your next script can reuse a model that’s already loaded. To use Standard, set both variables in the terminal where you launch your app. For Compact, set only `NATIVELANG_CLASSIFY_SERVICE=1` in a fresh terminal.

**macOS or Linux**

```sh
export NATIVELANG_CLASSIFY_MODEL=standard
export NATIVELANG_CLASSIFY_SERVICE=1
```

<details>
<summary>Windows</summary>

Open PowerShell and run both commands.

```powershell
$env:NATIVELANG_CLASSIFY_MODEL = 'standard'
$env:NATIVELANG_CLASSIFY_SERVICE = '1'
```

</details>

Run your usual classification code in Python, JavaScript/TypeScript, Java, C#, Go or Rust. To switch back, set `NATIVELANG_CLASSIFY_MODEL` to `compact` and restart your app.

With the service enabled, the first call starts it and loads your selected model. Other apps running under your account using the same model reuse it. After 15 minutes without a request, Classify frees the memory. The next call loads the model again.

## Check or stop the service

Run these commands with the same model setting as your app. Compact and Standard have separate services and can run at the same time. After your first call, use `status` to see whether the model is ready and how many requests it has handled. Use `logs` if startup fails, `stop` to free memory now, or `start` to load the model before running your app.

**macOS or Linux**

```sh
~/.nativelang/classify/bin/classify-service service status
```

<details>
<summary>Windows</summary>

```powershell
& "$env:USERPROFILE\.nativelang\classify\bin\classify.cmd" service status
```

</details>

Replace `status` with the command you need. Stopping the service keeps the downloaded model on disk. [Switch a running service to an upgraded package](upgrade.md#if-you-use-the-background-service).

## Choose a port (optional)

Classify finds a free port on your computer. Apps find the service automatically. If you need a fixed port, stop the running service and set `NATIVELANG_CLASSIFY_PORT` before your next call.

**macOS or Linux**

```sh
export NATIVELANG_CLASSIFY_PORT=9090
```

<details>
<summary>Windows</summary>

```powershell
$env:NATIVELANG_CLASSIFY_PORT = '9090'
```

</details>

If you run both models, let Classify choose their ports or assign a different port to each. If another program is using that port, remove the port setting and let Classify choose a free one.
