"""Offline first-install and recovery tests. Run with python3 -m unittest discover -s app/tests."""
import csv
import hashlib
import os
from pathlib import Path
import platform
import runpy
import signal
import subprocess
import tarfile
import tempfile
import time
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "bootstrap.sh"
TAG = "v0.1.1-dm-classify-compact-r3"
TARGETS = {
    ("Darwin", "arm64"): ("aarch64-apple-darwin", "666b9583ff4794f1537af8b6d2b60e98c383ebb87892b990066c68a1c02d219b"),
    ("Linux", "aarch64"): ("aarch64-unknown-linux-gnu", "2daf0fde2c1a663c31e9913b0563070087d6bc8e3a02e2bb3cd0bf3295c9894a"),
    ("Linux", "x86_64"): ("x86_64-unknown-linux-gnu", "f245e326547df8a090ea6a2d551c0658409346451f764528b6f837dd391d74c5"),
}


class EmbeddedBootstrapTests(unittest.TestCase):
    def test_embedded_release_data_and_package_copies(self):
        render = runpy.run_path(str(SCRIPT.with_name("sync_releases.py")))["render"]
        for path, expected in render():
            with self.subTest(path=path):
                self.assertEqual(path.read_bytes(), expected)


class BootstrapTests(unittest.TestCase):
    force_intel = False
    selection = "compact"

    def setUp(self):
        host = (platform.system(), platform.machine())
        intel = self.force_intel or host == ("Darwin", "x86_64")
        if os.name != "posix" or (not intel and host not in TARGETS):
            self.skipTest("requires a supported local app platform")
        if intel:
            target = "x86_64-apple-darwin"
            pin = "64f13c257f242d79348f75f8d5621ffb8a938d7ea4d88000a5dcf71ed0709988"
        else:
            target, pin = TARGETS[host]
        archive_id = "0.1.0-dm-classify-compact-r3" if intel else TAG[1:]
        tag = "v" + archive_id + ("-desktop" if intel else "")
        self.parts = 2 if self.force_intel else 1
        if self.selection == "standard":
            with SCRIPT.with_name("releases.csv").open() as stream:
                row = next(r for r in csv.DictReader(stream)
                           if r["target"] == target and r["model"] == "standard-r1")
            tag, pin, self.parts = row["tag"], row["sha256"], int(row["parts"])
            archive_id = tag[1:]
        directory = tempfile.TemporaryDirectory(prefix="classify app ")
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.home = self.root / "home"
        self.home.mkdir()
        self.installed = self.home / ".nativelang" / "classify" / tag / target
        self.archive = self.root / "fixture.tar.gz"
        self.calls = self.root / "calls"
        self.barrier = self.root / "hold-download"
        source = self.root / "contents"
        (source / "model").mkdir(parents=True)
        (source / "model" / "profile.json").write_text("{}")
        (source / "model" / "model.gguf").write_bytes(b"fixture")
        cli = source / "classify"
        cli.write_text('#!/bin/sh\n[ "$1" = infer ] && [ "$2" = --profile ] && [ -r "$3" ] || exit 2\ncat\n')
        cli.chmod(0o755)
        with tarfile.open(self.archive, "w:gz") as package:
            package.add(source, arcname=".")
        script = SCRIPT.read_text()
        if self.parts == 2:
            script = script.replace(f"{tag},1,{pin}", f"{tag},2,{pin}")
        self.assertEqual(script.count(pin), 1)
        self.script = self.root / "bootstrap.sh"
        self.script.write_text(script.replace(pin, hashlib.sha256(self.archive.read_bytes()).hexdigest()))
        utilities = self.root / "bin"
        utilities.mkdir()
        if intel:
            uname = utilities / "uname"
            uname.write_text('#!/bin/sh\nif [ "$1" = -s ]; then echo Darwin; else echo x86_64; fi\n')
            uname.chmod(0o755)
            if platform.system() != "Darwin":
                lockf = utilities / "lockf"
                lockf.write_text('#!/bin/sh\nexec flock -x "$1"\n')
                lockf.chmod(0o755)
        curl = utilities / "curl"
        curl.write_text("""#!/bin/sh
set -eu
while [ "$1" != --output ]; do shift; done
case "$3" in
    "$FIXTURE_URL") action=copy ;;
    "$FIXTURE_URL.part-0001-of-0002") action=first ;;
    "$FIXTURE_URL.part-0002-of-0002") action=second ;;
    *) exit 3 ;;
esac
echo download >> "$FIXTURE_CALLS"
while [ -f "$FIXTURE_BARRIER" ]; do sleep 0.05; done
case "$action" in
    copy) cp "$FIXTURE_ARCHIVE" "$2" ;;
    first) head -c 10 "$FIXTURE_ARCHIVE" ;;
    second) tail -c +11 "$FIXTURE_ARCHIVE" ;;
esac
""")
        curl.chmod(0o755)
        self.env = dict(os.environ, HOME=str(self.home), PATH=str(utilities) + ":" + os.environ["PATH"],
                        FIXTURE_ARCHIVE=str(self.archive), FIXTURE_CALLS=str(self.calls),
                        FIXTURE_BARRIER=str(self.barrier),
                        FIXTURE_URL=f"https://github.com/nativelang/classify-artifacts/releases/download/{tag}{'-manual' if self.parts == 2 else ''}/"
                                    f"classify-server-{archive_id}-{target}.tar.gz")
        self.env.pop("NATIVELANG_CLASSIFY_SERVICE", None)
        self.env.pop("NATIVELANG_CLASSIFY_MODEL", None)
        if self.selection != "compact":
            self.env["NATIVELANG_CLASSIFY_MODEL"] = self.selection
        self.cmd = ["/bin/sh", str(self.script)]

    def run_once(self):
        return subprocess.run(self.cmd, env=self.env, input=b"test\n", capture_output=True, timeout=12)

    def start(self):
        p = subprocess.Popen(self.cmd, env=self.env, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                             stderr=subprocess.PIPE, start_new_session=True)
        def cleanup():
            if p.poll() is None:
                os.killpg(p.pid, signal.SIGKILL)
            p.communicate()
        self.addCleanup(cleanup)
        return p

    def hold_first_download(self):
        self.barrier.touch()
        owner = self.start()
        deadline = time.monotonic() + 8
        while not self.calls.exists():
            self.assertIsNone(owner.poll())
            self.assertLess(time.monotonic(), deadline)
            time.sleep(0.025)
        self.assertFalse(self.installed.exists())
        return owner

    def test_concurrent_first_use_and_offline_reuse(self):
        owner = self.hold_first_download()
        clients = [owner] + [self.start() for _ in range(5)]
        self.barrier.unlink()
        for client in clients:
            stdout, stderr = client.communicate(b'test\n', timeout=12)
            self.assertEqual(client.returncode, 0, stderr)
            self.assertEqual(stdout, b'test\n')
        self.archive.unlink()
        warm = self.run_once()
        self.assertEqual((warm.returncode, warm.stdout, warm.stderr), (0, b'test\n', b''))
        self.assertEqual(self.calls.read_text().splitlines(), ["download"] * self.parts)

    def test_interrupted_owner_releases_lock(self):
        owner = self.hold_first_download()
        waiter = self.start()
        os.killpg(owner.pid, signal.SIGKILL)
        owner.communicate(timeout=5)
        self.barrier.unlink()
        stdout, stderr = waiter.communicate(b'test\n', timeout=12)
        self.assertEqual(waiter.returncode, 0, stderr)
        self.assertEqual(stdout, b'test\n')
        self.assertEqual(self.calls.read_text().splitlines(), ["download"] * (1 + self.parts))

    def test_public_model_ids_share_the_pinned_cache(self):
        self.assertEqual(self.run_once().returncode, 0)
        selectors = (("dm-classify-4b-q4_k_m-r1", "dm-classify-standard-r1")
                     if self.selection == "standard" else
                     ("dm-classify-1.5b-q8_0-r3", "dm-classify-compact-r3", "small"))
        before = self.calls.read_bytes()
        for selector in selectors:
            self.env["NATIVELANG_CLASSIFY_MODEL"] = selector
            result = self.run_once()
            self.assertEqual((result.returncode, result.stdout), (0, b'test\n'), result.stderr)
        self.assertEqual(self.calls.read_bytes(), before)

    def test_unavailable_models_never_fall_back_to_downloads(self):
        for selector in ("tiny", "dm-classify-0.6b-q8_0-r1", "large", "dm-classify-32b-q4_k_m-r1"):
            self.env["NATIVELANG_CLASSIFY_MODEL"] = selector
            self.assertNotEqual(self.run_once().returncode, 0)
            self.assertFalse(self.calls.exists())

    def test_mismatched_preview_profile_fails_before_inference(self):
        self.env["NATIVELANG_CLASSIFY_MODEL"] = "tiny"
        preview = Path(self.env["HOME"]) / ".nativelang/classify/preview/dm-classify-0.6b-q8_0-r1"
        (preview / "model").mkdir(parents=True)
        (preview / "model/profile.json").write_text("{}")
        (preview / "model/model.gguf").touch()
        (preview / "classify").symlink_to("/bin/cat")
        self.assertNotEqual(self.run_once().returncode, 0)
        self.assertFalse(self.calls.exists())

    def test_invalid_model_fails_before_download(self):
        for service in ("0", "1"):
            self.env.update(NATIVELANG_CLASSIFY_MODEL="other", NATIVELANG_CLASSIFY_SERVICE=service)
            result = self.run_once()
            self.assertNotEqual(result.returncode, 0)
            self.assertIn(b"Unknown NATIVELANG_CLASSIFY_MODEL", result.stderr)
            self.assertFalse(self.calls.exists())

    def test_corrupt_download_never_installs(self):
        original = self.archive.read_bytes()
        self.archive.write_bytes(b"invalid")
        bad = self.run_once()
        self.assertNotEqual(bad.returncode, 0)
        self.assertEqual(bad.stdout, b'')
        self.assertFalse(self.installed.exists())
        self.archive.write_bytes(original)
        self.assertEqual(self.run_once().returncode, 0)


class StandardBootstrapTests(BootstrapTests):
    selection = "standard"


class IntelMultipartTests(BootstrapTests):
    force_intel = True


if __name__ == "__main__":
    unittest.main()
