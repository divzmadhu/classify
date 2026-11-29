# Build the background service

The language packages download a service executable when a user enables faster startup. To build it for macOS, Linux and Windows on x64 and ARM64, run this from the repository root.

```sh
python3 app/pack/build.py dist
```

This verifies each archive against the checksums used by the language packages. Each archive contains the executable and license notices for Classify and the Go toolchain.

When preparing a new service release, update the tag in `app/pack/launcher.sh` and `app/pack/launcher.ps1`. Regenerate the checksums and package launchers.

```sh
python3 app/pack/build.py dist --write-pins
python3 app/sync_releases.py
```

Commit the changes for review. The [release workflow](../../.agents/skills/nativelang-release/SKILL.md) builds and publishes the archives from the reviewed source.

## Register a model in the SDK

Give each weights-and-profile pair an exact ID of the form `nativelang-classify-<size>b-<quant>-r<revision>`. Allocate a new revision within that size and quantization when the base, weights or decision profile changes. Retain the older exact entry so existing pinned selections can be resolved. Short aliases belong to a particular catalog version. [Selector catalog](../models.json)

For a private preview, record its profile SHA-256 and use the local review bundle. For a public model, add its platform archives and hashes to `app/releases.csv`, and assign the matching package and service keys. Each distinct artifact needs its own service registration. The currently pinned public helper understands the original `compact` and `standard` service keys. A newly downloadable model also needs a helper that understands its key.

Run `python3 app/sync_releases.py` from the repository root to generate the platform launchers. Run `python3 -m unittest discover -s app/tests` to verify the generated copies. The Windows HTTP download wrapper pins the same native PowerShell installer by Git commit and SHA-256.
