"""Render native release pins and the package launchers from their shared sources."""
import re
import json
from pathlib import Path

def render_selectors(source, windows):
    catalog = json.loads(Path(__file__).with_name("models.json").read_text())
    begin, end = "# BEGIN MODEL SELECTORS", "# END MODEL SELECTORS"
    before, tail = source.split(begin, 1)
    _, after = tail.split(end, 1)
    default = catalog["default"]
    identifier = re.compile(r"[a-z0-9][a-z0-9._-]*\Z")
    seen = set()
    if windows:
        lines = ["$requested = $env:NATIVELANG_CLASSIFY_MODEL",
                 f"if (!$requested) {{ $requested = '{default}' }}", "switch -CaseSensitive ($requested) {"]
    else:
        lines = [f'requested=${{NATIVELANG_CLASSIFY_MODEL:-{default}}}', 'case "$requested" in']
    for entry in catalog["models"]:
        model = entry["id"]
        if not model.startswith("nativelang-classify-"):
            raise ValueError(f"canonical model ID must begin with nativelang-classify-: {model}")
        names = [model, *entry["aliases"]]
        package = entry.get("package", "")
        service = entry.get("service", model)
        state = entry["availability"]
        if any(not identifier.fullmatch(n) or n in seen for n in names) or len(set(names)) != len(names):
            raise ValueError(f"invalid or duplicate selector in {names}")
        if state not in ("public", "private", "preview") or bool(package) != (state == "public"):
            raise ValueError(f"invalid package or availability for {model}")
        if not identifier.fullmatch(service) or (package and not identifier.fullmatch(package)):
            raise ValueError("invalid release key")
        profile = entry.get("profile_sha256", "")
        if state == "preview" and not re.fullmatch(r"[0-9a-f]{64}", profile):
            raise ValueError(f"preview profile digest missing for {model}")
        seen.update(names)
        if windows:
            keys = ", ".join(f"'{n}'" for n in names)
            lines.append(f"    {{ $_ -cin @({keys}) }} {{ $modelId = '{model}'; $selection = '{package}'; $serviceModel = '{service}'; $availability = '{state}'; $expectedProfile = '{profile}'; break }}")
        else:
            lines.append(f"    {'|'.join(names)}) model_id='{model}'; selection='{package}'; service_model='{service}'; availability='{state}'; expected_profile='{profile}' ;;")
    if default not in {e["id"] for e in catalog["models"] if e["availability"] == "public"}:
        raise ValueError("default must name a public model")
    if windows:
        lines.extend(['    default { throw "Unknown NATIVELANG_CLASSIFY_MODEL: $requested" }', '}',
                      'if ($availability -eq "private") { throw "$modelId is private and has no SDK download" }'])
    else:
        lines.extend(['    *) echo "Unknown NATIVELANG_CLASSIFY_MODEL: $requested" >&2; exit 1 ;;', 'esac',
                      'if [ "$availability" = private ]; then echo "$model_id is private and has no SDK download" >&2; exit 1; fi'])
    return before + begin + "\n" + "\n".join(lines) + "\n" + end + after

APP = Path(__file__).resolve().parent
ROOT = APP.parent

def render():
    rows = (APP / "releases.csv").read_text().rstrip()
    sources = {}
    for path, start, end in (
        (APP / "native-bootstrap.sh", "<<'CLASSIFY_RELEASES'\n", "\nCLASSIFY_RELEASES"),
        (ROOT / "self-hosting/install.sh", "<<'CLASSIFY_RELEASES'\n", "\nCLASSIFY_RELEASES"),
        (APP / "native-install.ps1", "$releases = @'\n", "\n'@ | ConvertFrom-Csv"),
    ):
        before, rest = render_selectors(path.read_text(), path.suffix == ".ps1").split(start)
        _, after = rest.split(end, 1)
        sources[path.name] = before + start + rows + end + after
        yield path, sources[path.name].encode()

    pins = json.loads((APP / "pack/service-hashes.json").read_text())
    hosts = {"darwin-arm64": "Darwin/arm64", "darwin-amd64": "Darwin/x86_64",
             "linux-arm64": "Linux/aarch64|Linux/arm64", "linux-amd64": "Linux/x86_64"}
    cases = [f"        {host}) target={target}; sha={pins[target]} ;;"
             for target, host in hosts.items()]
    dispatch = (APP / "pack/launcher.sh").read_text().replace("@UNIX_TARGETS@", "\n".join(cases))
    control = render_selectors((APP / "pack/control.sh").read_text(), False)
    dispatch = dispatch.replace("@CONTROL_SCRIPT@", control.rstrip())
    shell = sources["native-bootstrap.sh"].replace('# Resolve the selected native bundle.', dispatch + '# Resolve the selected native bundle.', 1).encode()
    hosts = {"windows-arm64": 12, "windows-amd64": 9}
    cases = [f"        {cpu} {{ $target = '{target}'; $sha = '{pins[target]}' }}" for target, cpu in hosts.items()]
    dispatch = (APP / "pack/launcher.ps1").read_text().replace("@WINDOWS_TARGETS@", "\n".join(cases))
    control = render_selectors((APP / "pack/control.ps1").read_text(), True)
    dispatch = dispatch.replace("@CONTROL_SCRIPT@", control.rstrip())
    ps = sources["native-install.ps1"].replace("# Resolve the selected native bundle.", dispatch + "# Resolve the selected native bundle.", 1)
    yield APP / "bootstrap.sh", shell
    yield APP / "install.ps1", ps.encode()
    for name in ("go", "rust", "python/nativelang_classify"):
        yield ROOT / "bindings" / name / "bootstrap.sh", shell
    yield ROOT / "bindings/python/nativelang_classify/install.ps1", ps.encode()
    example = (ROOT / "examples/rust/README.md").read_text()
    yield ROOT / "bindings/rust/README.md", example.replace("../../docs/", "https://github.com/nativelang/classify/blob/main/docs/").encode()
    for name in ("go", "rust"):
        yield ROOT / "bindings" / name / "install.ps1", ps.encode()

if __name__ == "__main__":
    for path, data in render():
        path.write_bytes(data)
