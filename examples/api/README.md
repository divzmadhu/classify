# Local API with curl

Send a movie review to a server running on your computer and read its category from the response.

## 1. Start the server

Run the installer in an empty folder. By default it downloads the server with the 1.5B Q8_0 language model (Compact) (about 1.6 GB). To try the 4B Q4_K_M model (Standard, about 2.5 GB), select it before installing.

**macOS or Linux**

For Standard, run `export NATIVELANG_CLASSIFY_MODEL=standard` first.

```sh
curl -fLO https://raw.githubusercontent.com/nativelang/classify/d0a4766c68bbc70440396389cfe8455970f6e311/self-hosting/install.sh && sh install.sh
./classify-server/start
```

<details>
<summary>Windows</summary>

Open PowerShell. For Standard, run `$env:NATIVELANG_CLASSIFY_MODEL = 'standard'` first.

```powershell
curl.exe -fLO https://raw.githubusercontent.com/nativelang/classify/56244805eb48c0f1067bc35f7e8a483767aeba47/self-hosting/install.cmd
if ($LASTEXITCODE -eq 0) { .\install.cmd }
.\classify-server\start.cmd
```

If Windows reports a missing Visual C++ DLL, install the [Microsoft Visual C++ Redistributable](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist) for your processor.

</details>

Leave this terminal open. When the [health page](http://127.0.0.1:8080/health) shows `ok`, the server is ready. If port 8080 is busy, add `--port 9090` to the start command and use port 9090 in the URLs below and in the health check.

## 2. Send a review

In a second terminal, send the text and your categories to `POST /v1/classify`.

**macOS or Linux**

```sh
curl -sS http://127.0.0.1:8080/v1/classify \
  -H 'Content-Type: application/json' \
  -d '{"text":"This is a terrible movie","categories":["positive","negative","neutral"]}'
```

<details>
<summary>Windows</summary>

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
