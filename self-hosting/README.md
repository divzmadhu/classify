# Run Classify as an HTTP server

Use this server when your app sends HTTP requests to Classify. If you already call Classify through a language package and want faster startup between runs, [enable the background service](../docs/service.md).

From a review checkout, set `NATIVELANG_CLASSIFY_MODEL` to a public exact ID and run the checkout’s `self-hosting/install.sh` or `self-hosting/install.cmd` from an empty directory. [Model IDs and aliases](../docs/service.md#model-ids-and-aliases)

## Install and start

[Start the server, send a request with curl, and stop it](../examples/api/). The example includes Windows instructions.

## Use a different port

If port 8080 is busy, add `--port 9090` to the start command. Use `http://127.0.0.1:9090/v1/classify` for your requests.

To run Classify in a container or install from a downloaded archive, see [Docker and manual installation](manual.md).
