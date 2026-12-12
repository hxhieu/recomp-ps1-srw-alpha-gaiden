"""Restore the compiler from pinned MSYS2 packages without a system MSYS2 install."""

import hashlib
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.request import urlopen

TOOLS = Path(__file__).resolve().parent
SDK = TOOLS.parent / "_working" / "msys2"
MIRRORS = ("https://mirror.msys2.org", "https://repo.msys2.org")


def sha256(path: Path) -> str:
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def package(cache: Path, name: str, digest: str) -> Path:
    archive = cache / name
    if archive.is_file() and sha256(archive) == digest:
        return archive
    print(f"Downloading {name}", flush=True)
    for mirror in MIRRORS:
        try:
            with tempfile.TemporaryDirectory(dir=cache) as tmp:
                part = Path(tmp) / name
                with urlopen(f"{mirror}/mingw/ucrt64/{name}", timeout=90) as response:
                    with part.open("wb") as out:
                        shutil.copyfileobj(response, out)
                if sha256(part) != digest:
                    raise OSError(f"SHA-256 mismatch for {name}")
                part.replace(archive)
                return archive
        except OSError as exc:
            print(f"{mirror}: {exc}", flush=True)
    raise RuntimeError(f"Could not fetch a verified copy of {name}")


def install(sdk: Path) -> None:
    pins = (TOOLS / "ucrt64.sha256").read_text(encoding="ascii")
    prefix = sdk / "ucrt64"
    if prefix.exists():
        marker = prefix / ".packages.sha256"
        if not marker.is_file() or marker.read_text(encoding="ascii") != pins:
            raise RuntimeError(f"Unexpected toolchain at {prefix}. Move it aside before restoring.")
        return

    cache = sdk / "cache"
    cache.mkdir(parents=True, exist_ok=True)
    tar = Path(os.environ["SystemRoot"]) / "System32" / "tar.exe"
    with tempfile.TemporaryDirectory(dir=sdk) as tmp:
        for line in pins.splitlines():
            digest, name = line.split()
            if Path(name).name != name or not name.startswith("mingw-w64-ucrt-x86_64-"):
                raise ValueError(f"Invalid package name {name!r}")
            archive = package(cache, name, digest)
            subprocess.run([tar, "-xf", archive, "-C", tmp], check=True)
        staged = Path(tmp) / "ucrt64"
        (staged / ".packages.sha256").write_text(pins, encoding="ascii")
        staged.rename(prefix)


def sync_launchers() -> None:
    # PSXRecomp's Windows packager expects the compiler and build tools in one bin.
    scripts = TOOLS / ".venv" / "Scripts"
    if Path(sys.prefix) != scripts.parent:
        raise RuntimeError("Run tools/activate.ps1 to use the project environment.")
    for name in ("cmake.exe", "ninja.exe", "python.exe"):
        source = scripts / name
        target = SDK / "ucrt64" / "bin" / name
        if name == "python.exe":
            # Git Bash scripts invoke python3, which otherwise opens the Store.
            target = scripts / "python3.exe"
        if not target.exists() or sha256(source) != sha256(target):
            shutil.copy2(source, target)


if __name__ == "__main__":
    install(SDK)
    sync_launchers()
