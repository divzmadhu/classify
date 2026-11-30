# Local API with curl

Send a review to Classify over HTTP when you want to use it from a program that can send web requests. Here you’ll use curl to read the answer from a server on your own computer.

## 1. Start the server

Run the installer in an empty folder. It downloads the server and Compact, the small language model (about 1.6 GB), the first time.

<details name="platform-1" open>
<summary>macOS or Linux</summary>

```sh
curl -fLO https://raw.githubusercontent.com/nativelang/classify/d2dae2277a16470ccbf04547f796f445359e2f89/self-hosting/install.sh && sh install.sh
./classify-server/start
```

</details>

<details name="platform-1">
<summary>Windows (PowerShell)</summary>

```powershell
curl.exe -fLO https://raw.githubusercontent.com/nativelang/classify/de487928c4b785852ab7820a5a0b111738350700/self-hosting/install.cmd
if ($LASTEXITCODE -eq 0) { .\install.cmd }
.\classify-server\start.cmd
```

If Windows reports a missing Visual C++ DLL, install the [Microsoft Visual C++ Redistributable](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist) for your processor.

</details>

Leave this terminal open. When the [health page](http://127.0.0.1:8080/health) shows `ok`, the server is ready. If port 8080 is busy, add `--port 9090` to the start command and use port 9090 in the URLs below and in the health check.

## 2. Send a review

In a second terminal, send the text and your categories to `POST /v1/classify`.

<details name="platform-2" open>
<summary>macOS or Linux</summary>

```sh
curl -sS http://127.0.0.1:8080/v1/classify \
  -H 'Content-Type: application/json' \
  -d '{"text":"This is a terrible movie","categories":["positive","negative","neutral"]}'
```

</details>

<details name="platform-2">
<summary>Windows (PowerShell)</summary>

In a second PowerShell window:

```powershell
$body = '{"text":"This is a terrible movie","categories":["positive","negative","neutral"]}'
(Invoke-WebRequest -UseBasicParsing -Uri http://127.0.0.1:8080/v1/classify `
  -Method Post -ContentType application/json -Body $body).Content
```

</details>

The server returns JSON. The category is `negative`. Its score can vary.

```json
{
  "status": "matched",
  "category": "negative",
  "score": 0.984,
  "source": "self_hosted"
}
```

## 3. Stop the server

Press **Ctrl+C** in the first terminal. To use it again, run the start command. The model stays on disk.

[Send category descriptions and examples, get scores, and handle errors](../../docs/api/http.md)

To try Standard, a larger language model (about 2.5 GB), set `NATIVELANG_CLASSIFY_MODEL=standard` before running the installer in a fresh folder. [How to set the variable on your operating system](../../docs/service.md#try-the-larger-model).
