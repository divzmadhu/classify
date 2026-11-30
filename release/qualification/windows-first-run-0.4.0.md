# Windows first-run failure in Classify 0.4.0

If you use 0.4.0 and your first call fails after the download, [upgrade your language package](../../docs/upgrade.md). Later releases include the Windows installer fix.

A developer restored NativeLang.Classify from NuGet, built the C# sentiment example, and launched it from a VS Code PowerShell terminal. The first call downloaded the model and then threw a generic installation exception.

## What failed

The installer launched Windows PowerShell. When a client inherited its environment from PowerShell 7, the child searched the PowerShell 7 module directory ahead of the Windows PowerShell directory. It could not resolve `Get-FileHash` to verify the downloaded archive. The install stopped before extraction. The same child launched from Git Bash resolved the command from the Windows PowerShell utility module. [Shell comparison](https://github.com/nativelang/classify/actions/runs/46215648200)

Fresh installations of the published C#, Go, Java, Rust, Python, and Node packages reproduced the failure on Windows x64 and ARM64. An existing model cache bypassed the failing check. The separate Windows HTTP quickstart also used the cmdlet to verify the installer script and failed before downloading the model. [Package reproductions](https://github.com/nativelang/classify/actions/runs/46215588606) · [HTTP installer reproduction](https://github.com/nativelang/classify/actions/runs/46215819619)

## Why the checks passed

- The desktop quickstart ran Node and Python from Git Bash. Node installed the model and Python reused it. [0.4.0 desktop checks](https://github.com/nativelang/classify/actions/runs/46186867527)
- The managed-service tests installed the service executable into the cache before exercising language bindings. C# used the service and skipped its default first-run installation. [Managed-service test at 0.4.0](https://github.com/nativelang/classify/blob/v0.4.0/app/tests/binding_service.py)
- Release verification downloaded the packages and checked their contents. The major-release benchmark separately staged a verified model before measuring inference. Neither check exercised a customer's first model install. [Registry verification](https://github.com/nativelang/classify/blob/v0.4.0/release/verify.py) · [Benchmark setup](https://github.com/nativelang/classify/blob/v0.4.0/release/qualification/models.py)

## Corrections

The shared Windows installer now hashes the archive with the .NET SHA-256 API and compares it against the same release pin. C# includes the underlying installer failure in its exception. Its Windows test forces a download failure and checks that a retry succeeds. The HTTP installer also uses .NET SHA-256 and has its own test of the pinned public quickstart. [Language installer fix](https://github.com/nativelang/classify/pull/64) · [HTTP installer fix](https://github.com/nativelang/classify/pull/67)

The release workflow builds and runs all six packages with independent empty model caches on x64 and ARM64 Windows, Linux, and macOS. Each package must install its own model and classify the review as `negative`. After publication, the workflow repeats the check with the exact public registry versions. Windows runs these checks from PowerShell 7. [Release changes](https://github.com/nativelang/classify/pull/66)
