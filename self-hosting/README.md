# Run Classify as an HTTP server

If your app can send an HTTP request, it can classify text using a server on your computer. Send the text and categories as JSON and read the category from the response.

## Install and start

[Start the server, send a request with curl, and stop it](../examples/api/). If you already call the library and want quicker startup, [let it start the background service for you](../docs/service.md#keep-the-model-ready-between-runs).

## Use a different port

If port 8080 is busy, add `--port 9090` to the start command. Use `http://127.0.0.1:9090/v1/classify` for your requests.

To run Classify in a container or install from a downloaded archive, see [Docker and manual installation](manual.md).
