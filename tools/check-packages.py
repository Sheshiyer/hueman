"""Validate local archives against VERSION and their sources before writing SHA256SUMS."""

import argparse
import hashlib
import json
from pathlib import Path
import plistlib
import subprocess
import tarfile
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"
CONTRACT = json.loads((ROOT / "release-contract.json").read_text())
VERSION = (ROOT / CONTRACT["versionSource"]).read_text().strip()


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def check_desktop(path):
    windows = path.suffix == ".zip"
    bundle = path.name.removesuffix(".zip" if windows else ".tar.gz")
    site = bundle + "/runtime/" + ("Lib" if windows else "lib/python3.12") + "/site-packages"
    sources = {f"{site}/VERSION": ROOT / "VERSION",
               f"{site}/Resources/AppIcon-preview.png": ROOT / "Resources/AppIcon-preview.png",
               f"{bundle}/LICENSE": ROOT / "LICENSE",
               f"{bundle}/README.md": ROOT / "desktop/README.md"}
    for license_name in ("LGPL-3.0-only.txt", "GPL-3.0-only.txt"):
        sources[f"{bundle}/licenses/{license_name}"] = ROOT / "desktop/licenses" / license_name
    for source in [*(ROOT / "desktop").glob("*.py"), ROOT / "desktop/catalog.json",
                   *(ROOT / f"desktop/sky-{phase}.png" for phase in ("day", "night", "sleep"))]:
        sources[f"{site}/desktop/{source.name}"] = source

    if windows:
        with zipfile.ZipFile(path) as archive:
            archive.getinfo(f"{bundle}/Hueman.cmd")
            archive.getinfo(f"{bundle}/runtime/pythonw.exe")
            archive.getinfo(f"{bundle}/runtime/python.exe")
            for name, source in sources.items():
                require(archive.read(name) == source.read_bytes(), f"Stale {name}")
    else:
        with tarfile.open(path, "r:gz") as archive:
            for name in ("Hueman", "runtime/bin/python3.12"):
                entry = archive.getmember(f"{bundle}/{name}")
                require(entry.isfile() and entry.mode & 0o111, f"Invalid launcher {name}")
            for member in archive:
                if member.issym():
                    require(not member.linkname.startswith("/"), f"Absolute link {member.name}")
                if "/_sysconfigdata_" in member.name and member.name.endswith(".py"):
                    require(b"sys.base_prefix" in archive.extractfile(member).read(),
                            f"Non-portable Python configuration in {member.name}")
            for name, source in sources.items():
                require(archive.extractfile(name).read() == source.read_bytes(), f"Stale {name}")


def check_macos(path, xcode=False):
    if path.suffix == ".dmg":
        subprocess.run(["hdiutil", "verify", "-quiet", str(path)], check=True)
        return
    app = DIST / "HuemanBar.app"
    subprocess.run(["codesign", "--verify", "--deep", "--strict", str(app)], check=True)
    with zipfile.ZipFile(path) as archive:
        files = {str(f.relative_to(DIST)) for f in app.rglob("*") if f.is_file()}
        entries = [e.filename for e in archive.infolist() if not e.is_dir()]
        require(sorted(entries) == sorted(files), "Unexpected or duplicate files in macOS ZIP")
        for file in app.rglob("*"):
            if file.is_file():
                name = str(file.relative_to(DIST))
                require(archive.read(name) == file.read_bytes(), f"Stale {name}")
        info = plistlib.loads(archive.read("HuemanBar.app/Contents/Info.plist"))
        require(info["CFBundleShortVersionString"] == VERSION, "macOS build version mismatch")
        require(info["CFBundleIdentifier"] == CONTRACT["bundleId"], "Wrong macOS bundle ID")
    if xcode:
        with tempfile.TemporaryDirectory() as scratch:
            subprocess.run(["ditto", "-x", "-k", str(path), scratch], check=True)
            extracted = Path(scratch) / app.name
            subprocess.run(["codesign", "--verify", "--deep", "--strict", extracted], check=True)
            signature = subprocess.check_output(["codesign", "-dvvv", extracted], text=True, stderr=subprocess.STDOUT)
            require("Authority=Developer ID Application:" in signature and "runtime" in signature
                    and "Timestamp=" in signature, "Expected timestamped Developer ID signature and hardened runtime")
            subprocess.run(["xcrun", "stapler", "validate", extracted], check=True)
            subprocess.run(["spctl", "--assess", "--type", "execute", "-vv", extracted], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--xcode", action="store_true", help="Require the notarized Mac ZIP and exclude disk images")
    args = parser.parse_args()
    lines = []
    mac = CONTRACT["xcodeDistribution"] if args.xcode else CONTRACT
    for section in (mac, CONTRACT["desktop"]):
        for name in section["artifacts"]:
            require(Path(name).name == name and name.startswith(f"HuemanBar-{VERSION}"),
                    f"Check the version in release-contract.json for {name}")
            path = DIST / name
            require(path.is_file(), f"Missing {path}")
            digest = hashlib.sha256()
            with path.open("rb") as stream:
                for part in iter(lambda: stream.read(1024 * 1024), b""):
                    digest.update(part)
            line = f"{digest.hexdigest()}  {name}\n"
            if section is mac:
                check_macos(path, args.xcode)
            else:
                require(path.with_name(name + ".sha256").read_text() == line, f"Checksum mismatch for {name}")
                check_desktop(path)
            lines.append(line)
            print(f"Verified {name}")
    (DIST / "SHA256SUMS").write_text("".join(lines))


if __name__ == "__main__":
    main()
