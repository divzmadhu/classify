# Upgrade Classify

Choose your language to update the package in your project. Classify can reuse models you already downloaded.

On Windows ARM64, Windows x64 and Linux x64, the first Compact call after upgrading to 0.6.2 downloads the updated bundle (about 1.6 GB). [Compare CPU request times](releases/0.6.2.md)

<details name="upgrade" open>
<summary>Python</summary>

<a id="upgrade-py"></a>

```sh
pip install --upgrade nativelang-classify
```

Restart your app or notebook kernel.

</details>

<details name="upgrade">
<summary>JavaScript</summary>

<a id="upgrade-js"></a>

```sh
npm install @nativelang/classify@latest
```

Restart your app.

</details>

<details name="upgrade">
<summary>TypeScript</summary>

<a id="upgrade-ts"></a>

```sh
npm install @nativelang/classify@latest
```

Rebuild and restart your app.

</details>

<details name="upgrade">
<summary>Java</summary>

<a id="upgrade-java"></a>

In `pom.xml`, set the version of `io.github.nativelang:classify` to the [release number on Maven Central](https://central.sonatype.com/artifact/io.github.nativelang/classify). Rebuild your app.

</details>

<details name="upgrade">
<summary>C#</summary>

<a id="upgrade-cs"></a>

```sh
dotnet add package NativeLang.Classify
```

Rebuild your app.

</details>

<details name="upgrade">
<summary>Go</summary>

<a id="upgrade-go"></a>

```sh
go get github.com/nativelang/classify/bindings/go@latest
```

Rebuild your app.

</details>

<details name="upgrade">
<summary>Rust</summary>

<a id="upgrade-rs"></a>

```sh
cargo add nativelang-classify@VERSION
```

Replace `VERSION` with the [release number](https://github.com/nativelang/classify/releases/latest) without the leading `v`, then rebuild.

</details>

<details name="upgrade">
<summary>C</summary>

<a id="upgrade-c"></a>

<a id="if-you-installed-the-c-sdk-or-standalone-server"></a>

Download the [SDK for your processor](../examples/c/BUILD.md), replace the SDK your project builds against, and rebuild. Keep using your existing model profile.

</details>

<details name="upgrade">
<summary>Standalone HTTP server</summary>

<a id="upgrade-http"></a>

Run the [server installer](../examples/api/) in an empty folder. Stop the old server with Ctrl+C, then start the new copy on the same port.

</details>

<details>
<summary>If you need the same model after an upgrade</summary>

[Pin the model by its exact ID](service.md#model-ids-and-aliases). On Apple silicon, Standard can also run on the GPU. When upgrading from 0.6.0, its first GPU call downloads a new 2.46 GB bundle. [Keep using the previous CPU bundle](releases/0.6.1.md#classification-differences) if you need to reproduce earlier decisions.

</details>

<a id="if-you-use-the-background-service"></a>

<details>
<summary>If you use the background service</summary>

A running service can keep serving the previous version after you upgrade the package. It exits after 15 minutes without a request. The next app to call Classify starts the service using its installed package.

To switch immediately, close apps using the service and run the stop command with the same `NATIVELANG_CLASSIFY_MODEL` setting as your app. If your apps use two different language models, stop the service for each one. Then start your updated app.

<details name="platform-1" open>
<summary>macOS or Linux</summary>

```sh
~/.nativelang/classify/bin/classify-service service stop
```

If your installation has no `classify-service` command, use `~/.nativelang/classify/bin/classify service stop`.

</details>

<details name="platform-1">
<summary>Windows (PowerShell)</summary>

Run this command in PowerShell.

```powershell
& "$env:USERPROFILE\.nativelang\classify\bin\classify.cmd" service stop
```

If your installation has no `classify.cmd`, use `classify.exe` in the same command.

</details>

</details>
