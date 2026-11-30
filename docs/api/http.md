# Local API reference

`POST /v1/classify` accepts a JSON object with `text`, `categories` and optional `settings`. Read `category` in the JSON response to find the match. [Start the server and send your first request with curl](../../examples/api/).

## Get scores for every category

With the server running, download [sentiment.json](https://raw.githubusercontent.com/nativelang/classify/main/examples/api/sentiment.json) into your working folder. The file gives each category two example reviews and asks for the scores of all three categories.

<details name="platform-1" open>
<summary>macOS or Linux</summary>

```sh
curl http://127.0.0.1:8080/v1/classify -H 'Content-Type: application/json' -d @sentiment.json
```

</details>

<details name="platform-1">
<summary>Windows (PowerShell)</summary>

```powershell
Invoke-RestMethod -Uri http://127.0.0.1:8080/v1/classify -Method Post `
  -ContentType application/json -InFile sentiment.json
```

</details>

The category is `negative`. The exact score can vary. See the [API reference](../API.md) to define categories, set a minimum score or request alternatives.

## Response codes

| HTTP status | Meaning |
| --- | --- |
| 200 | The request succeeded. Read `category` for the match. When no category fits, `status` is `unknown` and `category` is `null`. |
| 400 | The request is invalid, for example if the category list is empty. Read `error.message` for what to change. The error code is `invalid_argument`. |
| 503 | Classify couldn’t complete the request. The error code is `unavailable`. Read `error.message` for the reason. |

[Upgrade the standalone server](../upgrade.md#upgrade-http)
