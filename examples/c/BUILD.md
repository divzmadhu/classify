# Build the C example

## Get the example, SDK and model

```sh
git clone https://github.com/nativelang/classify.git
cd classify
```

Save [the Compact model ZIP][compact] in the cloned folder. Compact is the small language model used by default. The model reads the text you pass to the C library. From the table below, download the C development kit (SDK) for your processor. It contains the header and library your program needs.

| Computer | ARM64 | x64 |
| --- | --- | --- |
| macOS 15+ | [Apple Silicon][mac-arm] | [Intel][mac-x64] |
| Linux | [ARM64 SDK][linux-arm] | [x64 SDK][linux-x64] |
| Windows | [ARM64 SDK][win-arm] | [x64 SDK][win-x64] |

If the Compact download times out, save the [GitHub mirror][compact-mirror] as `nativelang-classify-1.5b-q8_0-r3.zip`.

[Download checksums](../../RELEASES.md#find-the-c-library-for-your-computer)

## Build and run

<details name="build-os" open>
<summary>Linux</summary>

<a id="linux"></a>

Use a C compiler and glibc and libstdc++ compatible with Debian 12 (Bookworm). On Debian, `apt install build-essential unzip` installs the build and extraction tools.

```sh
mkdir sdk
tar -xzf classify-c-sdk-0.2.2-*-unknown-linux-gnu.tar.gz -C sdk
unzip -q nativelang-classify-1.5b-q8_0-r3.zip -d model
cc -std=c11 -Isdk/include examples/c/sentiment.c -Lsdk/lib -lclassify_core \
  '-Wl,-rpath,$ORIGIN/sdk/lib' -o sentiment-example
./sentiment-example model/profile.json
```

Keep the single quotes around the linker flag so Linux looks for the library relative to the executable.

</details>

<details name="build-os">
<summary>macOS</summary>

<a id="macos"></a>

Install the Xcode Command Line Tools if you need a C compiler (`xcode-select --install`).

```sh
mkdir sdk
tar -xzf classify-c-sdk-0.2.2-*-apple-darwin.tar.gz -C sdk
unzip -q nativelang-classify-1.5b-q8_0-r3.zip -d model
cc -std=c11 -Isdk/include examples/c/sentiment.c -Lsdk/lib -lclassify_core \
  -Wl,-rpath,@executable_path/sdk/lib -o sentiment-example
./sentiment-example model/profile.json
```

</details>

<details name="build-os">
<summary>Windows</summary>

Open a Visual Studio 2022 Developer PowerShell targeting the SDK architecture. Install the matching [Microsoft Visual C++ v14 Redistributable](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist) on the machine that will run the app.

```powershell
$sdkZip = (Get-Item .\classify-c-sdk-0.2.2-*-pc-windows-msvc.zip).FullName
Expand-Archive -LiteralPath $sdkZip -DestinationPath sdk
mkdir model
tar.exe -xf nativelang-classify-1.5b-q8_0-r3.zip -C model
cl.exe /nologo /std:c11 /Isdk\include examples\c\sentiment.c /link sdk\lib\classify_core.lib /OUT:sentiment-example.exe
Copy-Item sdk\bin\*.dll .
.\sentiment-example.exe model\profile.json
```

Keep all SDK DLLs next to the executable so Windows can load it when the program starts.

</details>

The first output line is `negative`, followed by the scores for positive, negative, neutral and no match.

To try Standard, a larger language model, substitute its ZIP in the extraction command for your system. Both models include the `profile.json` the example opens. [Model downloads](../../RELEASES.md#choose-a-model).

[linux-arm]: https://github.com/nativelang/classify-artifacts/releases/download/c-sdk-v0.2.2/classify-c-sdk-0.2.2-aarch64-unknown-linux-gnu.tar.gz
[linux-x64]: https://github.com/nativelang/classify-artifacts/releases/download/c-sdk-v0.2.2/classify-c-sdk-0.2.2-x86_64-unknown-linux-gnu.tar.gz
[mac-arm]: https://github.com/nativelang/classify-artifacts/releases/download/c-sdk-v0.2.2/classify-c-sdk-0.2.2-aarch64-apple-darwin.tar.gz
[mac-x64]: https://github.com/nativelang/classify-artifacts/releases/download/c-sdk-v0.2.2/classify-c-sdk-0.2.2-x86_64-apple-darwin.tar.gz
[win-arm]: https://github.com/nativelang/classify-artifacts/releases/download/c-sdk-v0.2.2/classify-c-sdk-0.2.2-aarch64-pc-windows-msvc.zip
[win-x64]: https://github.com/nativelang/classify-artifacts/releases/download/c-sdk-v0.2.2/classify-c-sdk-0.2.2-x86_64-pc-windows-msvc.zip
[compact]: https://huggingface.co/nativelang/classify-models/resolve/38942482f0e769c471142c42702c23b14339bb73/models/nativelang-classify-1.5b-q8_0-r3.zip
[compact-mirror]: https://github.com/nativelang/classify-artifacts/releases/download/v0.1.0-dm-classify-compact-r3-model/dm-classify-compact-r3.zip
