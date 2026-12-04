#!/usr/bin/env python3
"""Install the official Arduino CLI binary into a selected directory."""
import argparse
import os
import platform
import tarfile
import tempfile
import urllib.request
import zipfile
from pathlib import Path


def archive_name():
    system = platform.system()
    machine = platform.machine().lower()
    if machine in ("x86_64", "amd64"):
        if system == "Linux":
            return "Linux_64bit", ".tar.gz", "arduino-cli", False
        if system == "Windows":
            return "Windows_64bit", ".zip", "arduino-cli.exe", True
    if machine in ("aarch64", "arm64") and system == "Linux":
        return "Linux_ARM64", ".tar.gz", "arduino-cli", False
    raise SystemExit(f"Unsupported platform: {system} {machine}")


parser = argparse.ArgumentParser()
parser.add_argument("destination", help="Directory where arduino-cli will be installed")
args = parser.parse_args()
destination = Path(args.destination).expanduser().resolve()
destination.mkdir(parents=True, exist_ok=True)
platform_name, suffix, executable_name, is_zip = archive_name()
url = f"https://downloads.arduino.cc/arduino-cli/arduino-cli_latest_{platform_name}{suffix}"

with tempfile.TemporaryDirectory(prefix="arduino-cli-") as temp:
    archive_path = Path(temp) / f"arduino-cli{suffix}"
    print(f"Downloading official Arduino CLI from {url}")
    urllib.request.urlretrieve(url, archive_path)
    target = destination / executable_name
    temporary_target = destination / f".{executable_name}.tmp"
    if is_zip:
        with zipfile.ZipFile(archive_path) as archive:
            member = next((m for m in archive.infolist() if Path(m.filename).name == executable_name), None)
            if member is None:
                raise SystemExit("Arduino CLI archive did not contain the expected executable.")
            with archive.open(member) as source, temporary_target.open("wb") as output:
                output.write(source.read())
    else:
        with tarfile.open(archive_path, "r:gz") as archive:
            member = next((m for m in archive.getmembers() if Path(m.name).name == executable_name and m.isfile()), None)
            if member is None:
                raise SystemExit("Arduino CLI archive did not contain the expected executable.")
            source = archive.extractfile(member)
            if source is None:
                raise SystemExit("Could not read the Arduino CLI executable from the archive.")
            with source, temporary_target.open("wb") as output:
                output.write(source.read())
        os.chmod(temporary_target, 0o755)
    os.replace(temporary_target, target)

print(f"Installed {target}")
