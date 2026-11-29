# Upgrade Classify

Update the Classify dependency in your project, then rebuild or restart your app. In a Python notebook, restart the kernel. Keep your model settings and the `.nativelang` folder. On the next call, Classify reuses the model and binaries it already has and downloads any new files the release requires.

| Language | How to upgrade |
| --- | --- |
| Python | Run `pip install --upgrade nativelang-classify` in the environment your app uses. |
| JavaScript / TypeScript | Run `npm install @nativelang/classify@latest`. |
| C# | Run `dotnet add package NativeLang.Classify`. |
| Go | Run `go get github.com/nativelang/classify/bindings/go@latest`. |
| Rust | Run `cargo add nativelang-classify@VERSION`, replacing `VERSION` with the [release number](https://github.com/nativelang/classify/releases/latest) without the leading `v`. |
| Java | In `pom.xml`, set the version of `io.github.nativelang:classify` to the [release number on Maven Central](https://central.sonatype.com/artifact/io.github.nativelang/classify). |

To pin a particular model across SDK updates, set its exact ID in your environment. [Model selection](service.md#model-ids-and-aliases)

## If you use the background service

A running service can keep serving the previous version after you upgrade the package. It exits after 15 minutes without a request. The next app to call Classify starts the service using its installed package.

To switch immediately, close apps using the service and run the stop command with the same `NATIVELANG_CLASSIFY_MODEL` setting as your app. If your apps use two different language models, stop the service for each one. Then start your updated app.

**macOS or Linux**

```sh
~/.nativelang/classify/bin/classify-service service stop
```

If your installation has no `classify-service` command, use `~/.nativelang/classify/bin/classify service stop`.

<details>
<summary>Windows</summary>

Run this command in PowerShell.

```powershell
& "$env:USERPROFILE\.nativelang\classify\bin\classify.cmd" service stop
```

If your installation has no `classify.cmd`, use `classify.exe` in the same command.

</details>

## If you installed the C SDK or standalone server

- **C SDK.** Download the [SDK for your processor](../examples/c/BUILD.md), replace the SDK your project builds against, and rebuild your app. Keep using your existing model profile.
- **Standalone HTTP server.** Run the [server installer](../examples/api/) in a new, empty folder. Stop the old server with Ctrl+C, then start the new copy with the same port your app uses.
