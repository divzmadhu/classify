"""Run each language package without a service or a previously installed model."""
import argparse
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

from build import client

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "app/tests"))
from binding_service import example

LANGUAGES = ("csharp", "go", "java", "rust", "python", "node")


def check(language, work, version):
    home = work / "home"
    home.mkdir()
    env = {"HOME": str(home), "USERPROFILE": str(home), "NATIVELANG_CLASSIFY_SERVICE": "0"}
    if version:
        name = "javascript" if language == "node" else language
        command = client(name, version, ROOT, work, None)
        result = subprocess.run(command, input="This is a terrible movie\tpositive\tnegative\tneutral\n",
                                text=True, stdout=subprocess.PIPE, check=True, timeout=600,
                                env=dict(os.environ, **env))
        if result.stdout.splitlines()[1:] != ["negative"]:
            raise ValueError(f"Unexpected {language} result: {result.stdout}")
    else:
        project = work / language
        project.mkdir()
        example(language, project, client_env=env)
    if not list((home / ".nativelang/classify").glob("*/*/model/model.gguf")):
        raise ValueError(f"{language} did not install the model in the empty profile")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", help="use this public registry version instead of the checkout")
    args = parser.parse_args()
    failed = []
    for language in LANGUAGES:
        try:
            tmp = tempfile.TemporaryDirectory()
            try:
                check(language, Path(tmp.name), args.version)
            finally:
                # A Windows worker can still be releasing its mapped model after its client exits.
                deadline = time.monotonic() + 15
                while True:
                    try:
                        tmp.cleanup()
                        break
                    except OSError as error:
                        if getattr(error, "winerror", None) not in (5, 32) or time.monotonic() >= deadline:
                            raise
                        time.sleep(0.2)
            print(f"{language}: cold install returned negative", flush=True)
        except (OSError, subprocess.SubprocessError, ValueError, RuntimeError, AssertionError) as error:
            failed.append(language)
            print(f"{language}: {error}", file=sys.stderr, flush=True)
    if failed:
        sys.exit("Cold install failed: " + ", ".join(failed))
