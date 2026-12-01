"""Install the pinned Android NDK from verified Google repository metadata.

CI fallback for sdkmanager wrappers that no longer accept legacy NDK package
arguments. Uses only Python's standard library and the runner's unzip utility.
Existing SDK installations are never replaced or removed.
"""

import hashlib
import os
from pathlib import Path, PurePosixPath
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.request
import xml.etree.ElementTree as ET
import zipfile


def ensure_ndk(sdk: Path, version: str) -> None:
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise ValueError("Invalid NDK revision")
    target = sdk / "ndk" / version
    properties = target / "source.properties"
    if properties.exists() and f"Pkg.Revision = {version}" in properties.read_text():
        print(f"NDK {version} already installed")
        return
    if target.exists():
        raise RuntimeError(f"Existing incomplete NDK requires inspection: {target}")
    if not sys.platform.startswith("linux"):
        raise RuntimeError("Automatic fallback extraction is configured for Linux CI only")

    root = ET.fromstring(urllib.request.urlopen(
        "https://dl.google.com/android/repository/repository2-1.xml", timeout=60
    ).read())
    package = next((p for p in root if p.tag.endswith("remotePackage")
                    and p.attrib.get("path") == f"ndk;{version}"), None)
    if package is None:
        raise RuntimeError("NDK revision missing from official Google metadata")
    archives = package.find("archives")
    archive = next((a for a in archives if a.findtext("host-os") == "linux"), None)
    if archive is None:
        raise RuntimeError("No Linux NDK archive in official metadata")
    complete = archive.find("complete")
    filename = complete.findtext("url")
    if not filename or not re.fullmatch(r"android-ndk-[A-Za-z0-9._-]+\.zip", filename):
        raise RuntimeError("Unexpected NDK archive URL")
    checksum = complete.find("checksum")
    algorithm = checksum.attrib.get("type", "sha1")
    if algorithm not in ("sha1", "sha256"):
        raise RuntimeError("Unsupported repository checksum")

    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="prinxora-ndk-", dir=target.parent) as temp:
        folder = Path(temp)
        download = folder / "ndk.zip"
        digest = hashlib.new(algorithm)
        with urllib.request.urlopen("https://dl.google.com/android/repository/" + filename, timeout=120) as source, download.open("wb") as output:
            while chunk := source.read(1024 * 1024):
                output.write(chunk)
                digest.update(chunk)
        if digest.hexdigest().lower() != checksum.text.strip().lower():
            raise RuntimeError("NDK checksum does not match official metadata")
        with zipfile.ZipFile(download) as zipped:
            for entry in zipped.namelist():
                path = PurePosixPath(entry)
                if path.is_absolute() or ".." in path.parts:
                    raise RuntimeError("Unsafe archive path")
        # unzip preserves executable bits and symlinks needed by the toolchain.
        subprocess.run(["unzip", "-q", str(download), "-d", str(folder / "unpacked")], check=True)
        candidates = list((folder / "unpacked").glob("android-ndk-*"))
        if len(candidates) != 1 or f"Pkg.Revision = {version}" not in (candidates[0] / "source.properties").read_text():
            raise RuntimeError("Extracted NDK revision mismatch")
        shutil.move(str(candidates[0]), str(target))
    print(f"Verified and installed Android NDK {version}")


if __name__ == "__main__":
    sdk_root = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
    if not sdk_root:
        raise RuntimeError("ANDROID_HOME is required")
    ensure_ndk(Path(sdk_root), sys.argv[1] if len(sys.argv) > 1 else "28.2.13676358")
