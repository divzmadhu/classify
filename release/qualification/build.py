"""Build independent, persistent benchmark clients against public release packages."""
import os
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

CLIENTS = Path(__file__).parent / "clients"
LANGUAGES = ("python", "javascript", "typescript", "go", "rust", "java", "csharp", "c")
EXE = ".exe" if os.name == "nt" else ""


def client(language, version, release, work, install, *, source_build=False):
    folder = work / language
    folder.mkdir()
    def run(*args):
        subprocess.run(args, cwd=folder, check=True)

    def source(name, dest=None):
        path = folder / (dest or name)
        path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(CLIENTS / name, path)
        return path

    if language == "python":
        run(sys.executable, "-m", "venv", "venv")
        python = folder / ("venv/Scripts/python.exe" if EXE else "venv/bin/python")
        run(python, "-m", "pip", "install", release / "bindings/python" if source_build else f"nativelang-classify=={version}")
        return [python, "-u", source("sentiment.py")]
    if language in ("javascript", "typescript"):
        package = f"@nativelang/classify@{version}"
        if source_build:
            subprocess.run([shutil.which("npm"), "pack", "--pack-destination", folder],
                           cwd=release / "bindings/node", check=True)
            package, = folder.glob("*.tgz")
        run(shutil.which("npm"), "install", "--no-audit", "--no-fund", package)
        return ["node", source("sentiment.mjs", "sentiment.mts" if language == "typescript" else "sentiment.mjs")]
    if language == "go":
        source("main.go")
        run("go", "mod", "init", "sentiment")
        module = "github.com/nativelang/classify/bindings/go"
        if source_build:
            run("go", "mod", "edit", "-replace", f"{module}={(release / 'bindings/go').as_posix()}")
        run("go", "get", f"{module}@v{version}")
        run("go", "build", "-o", "sentiment" + EXE, ".")
        return [folder / ("sentiment" + EXE)]
    if language == "rust":
        run("cargo", "init", "--bin", "--name", "sentiment", "--vcs", "none")
        source("main.rs", "src/main.rs")
        if source_build:
            run("cargo", "add", "--path", release / "bindings/rust")
        else:
            run("cargo", "add", f"nativelang-classify@={version}")
        run("cargo", "build", "--release", "--locked")
        return [folder / "target/release" / ("sentiment" + EXE)]
    if language == "java":
        pom = ET.parse(release / "bindings/java/central.pom")
        gson = next(d.findtext("{*}version") for d in pom.findall(".//{*}dependency")
                    if d.findtext("{*}artifactId") == "gson")
        central = "https://repo.maven.apache.org/maven2"
        for artifact, name in [(f"io/github/nativelang/classify/{version}/classify-{version}", "classify"),
                               (f"com/google/code/gson/gson/{gson}/gson-{gson}", "gson")]:
            if source_build and name == "classify":
                continue
            run("curl", "-fsSL", "--retry", "3", f"{central}/{artifact}.jar", "-o", name + ".jar")
        if source_build:
            bash = str(Path(os.environ["ProgramFiles"]) / "Git/bin/bash.exe") if EXE else "bash"
            run(bash, (release / "bindings/java/build.sh").as_posix(), "gson.jar", "pkg")
            jar, = (folder / "pkg").glob("*.jar")
            shutil.copyfile(jar, folder / "classify.jar")
        cp = os.pathsep.join(map(str, [folder, folder / "classify.jar", folder / "gson.jar"]))
        run("javac", "-cp", cp, source("Sentiment.java"))
        return ["java", "-cp", cp, "Sentiment"]
    if language == "csharp":
        source("Program.cs")
        project_file, = (release / "examples/csharp").glob("*.csproj")
        project = ET.parse(project_file)
        package = project.find(".//PackageReference[@Include='NativeLang.Classify']")
        if package is None:
            raise ValueError("The C# example no longer references NativeLang.Classify")
        if source_build:
            package.tag = "ProjectReference"
            package.attrib = {"Include": str(release / "bindings/csharp/NativeLang.Classify.csproj")}
        else:
            package.set("Version", f"[{version}]")
        project.write(folder / "Sentiment.csproj", encoding="utf-8")
        run("dotnet", "publish", "Sentiment.csproj", "-c", "Release", "-o", "out",
            "-p:NuGetAudit=false")
        return ["dotnet", folder / "out/Sentiment.dll"]
    if language != "c":
        raise ValueError(language)
    sdk = work / "sdk"
    src = source("sentiment.c")
    binary = folder / ("sentiment" + EXE)
    if EXE:
        run("cl", "/nologo", "/O2", "/std:c11", "/I" + str(sdk / "include"), src,
            sdk / "lib/classify_core.lib", "/Fe:" + str(binary))
        for dll in (sdk / "bin").glob("*.dll"):
            shutil.copy2(dll, folder)
    else:
        run("cc", "-O2", "-std=c11", "-I", sdk / "include", src, "-L", sdk / "lib",
            "-lclassify_core", f"-Wl,-rpath,{sdk / 'lib'}", "-o", binary)
    return [binary, install / "model/profile.json"]
