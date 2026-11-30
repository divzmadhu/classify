# Supported platforms

Find your operating system below, then check the requirement for your language. The language package chooses the files for your processor.

| Operating system | Supported processors |
| --- | --- |
| macOS 15 or later | Apple silicon and Intel |
| Linux compatible with Debian 12 | 64-bit Intel or AMD (x64), and ARM64 |
| Windows | 64-bit Intel or AMD (x64), and ARM64 |

Allow about 1.6 GB for the default download, a small language model called Compact. Apps running under the same user account can share that download. [Try the larger model](service.md#try-the-larger-model).

## Language requirements

<details name="requirements" open>
<summary>Python</summary>

Python 3.9 or later. [Install and run the example](../examples/python/).

</details>

<details name="requirements">
<summary>JavaScript</summary>

Node.js 22.18 or later. [Install and run the example](../examples/node/#javascript).

</details>

<details name="requirements">
<summary>TypeScript</summary>

Node.js 22.18 or later. [Install and run the example](../examples/node/#typescript).

</details>

<details name="requirements">
<summary>Java</summary>

Java 21 or later. [Install and run the example](../examples/java/).

</details>

<details name="requirements">
<summary>C#</summary>

.NET 10. [Install and run the example](../examples/csharp/).

</details>

<details name="requirements">
<summary>Go</summary>

Go 1.20 or later. [Install and run the example](../examples/go/).

</details>

<details name="requirements">
<summary>Rust</summary>

Cargo. [Install and run the example](../examples/rust/).

</details>

<details name="requirements">
<summary>C</summary>

A C compiler and the SDK for your processor. [Install and run the example](../examples/c/).

</details>

Compare request latency on the platform and language you deploy. [Performance measurements](performance/README.md)

<details>
<summary>Linux on a minimal installation</summary>

The first download uses `curl`, `tar`, `sha256sum` and `flock`. The model needs the C and C++ system libraries (`glibc` and `libstdc++`) provided by Debian 12 or a compatible distribution.

</details>

<details>
<summary>Windows reports a missing Visual C++ DLL</summary>

Install the [Microsoft Visual C++ Redistributable](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist) for your app’s processor (x64 or ARM64), then run your app again.

</details>
