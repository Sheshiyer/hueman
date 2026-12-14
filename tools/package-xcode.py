"""Prepare a SwiftPM macOS archive, submit with Xcode, then export the notarized ZIP.

Run the three steps separately so a pending notarization can be resumed without
resubmitting. Xcode owns authentication, certificate selection and signing.
"""

import argparse
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CONTRACT = json.loads((ROOT / "release-contract.json").read_text())
VERSION = (ROOT / "VERSION").read_text().strip()
APP = CONTRACT["product"] + ".app"


def command(*args):
    return subprocess.check_output(args, cwd=ROOT, text=True, stderr=subprocess.STDOUT).strip()


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def check_bundle(app, commit):
    info = plistlib.loads((app / "Contents/Info.plist").read_bytes())
    require(info["HBGitCommit"] == commit, "Archive does not match the current clean commit.")
    require(info["CFBundleIdentifier"] == CONTRACT["bundleId"], "Unexpected bundle ID.")
    require(info["CFBundleShortVersionString"] == VERSION, "Unexpected app version.")
    subprocess.run(["codesign", "--verify", "--deep", "--strict", app], check=True)
    return info


def prepare(archive, commit):
    team = os.environ.get("DEVELOPMENT_TEAM", "")
    require(re.fullmatch("[A-Z0-9]{10}", team), "Set DEVELOPMENT_TEAM to your Xcode team ID.")
    require(not archive.exists(), "An archive already exists for this commit. Keep it for submission or export.")
    subprocess.run(["./build.sh", "--no-install"], cwd=ROOT, env={**os.environ, "SIGN_IDENTITY": "-"}, check=True)
    app = ROOT / "dist" / APP
    info = check_bundle(app, commit)
    subprocess.run(["tools/selftest.sh"], cwd=ROOT, check=True)
    require(not command("git", "status", "--porcelain"), "The build modified source files.")
    properties = {k: info[k] for k in ("CFBundleIdentifier", "CFBundleShortVersionString", "CFBundleVersion")}
    properties.update(ApplicationPath="Applications/" + APP, SigningIdentity="-", Team=team,
                      Architectures=command("lipo", "-archs", app / "Contents/MacOS" / info["CFBundleExecutable"]).split())
    meta = dict(ApplicationProperties=properties, ArchiveVersion=2, Name="Hueman",
                SchemeName=CONTRACT["product"], CreationDate=datetime.now(timezone.utc).replace(tzinfo=None))
    with tempfile.TemporaryDirectory(dir=archive.parent) as stage:
        temp = Path(stage) / archive.name
        shutil.copytree(app, temp / "Products/Applications" / APP, symlinks=True)
        (temp / "Info.plist").write_bytes(plistlib.dumps(meta))
        temp.rename(archive)
    print(f"Prepared {archive}. Distribution signing is pending.")


def xcode(*args):
    subprocess.run([sys.executable, ROOT / "tools/run-with-timeout.py", "--seconds", "1800",
                    "--", "xcodebuild", *args], cwd=ROOT, check=True)


def verify(app, team, commit):
    check_bundle(app, commit)
    signature = command("codesign", "-dvvv", app)
    require("Authority=Developer ID Application:" in signature and f"TeamIdentifier={team}" in signature,
            "A Developer ID Application signature from the chosen team is required.")
    require("runtime" in signature and "Timestamp=" in signature, "Missing hardened runtime or timestamp.")
    subprocess.run(["xcrun", "stapler", "validate", app], check=True)
    subprocess.run(["spctl", "--assess", "--type", "execute", "-vv", app], check=True)


def export(archive, team, commit):
    with tempfile.TemporaryDirectory(dir=archive.parent) as stage:
        stage = Path(stage)
        output = stage / "export"
        xcode("-exportNotarizedApp", "-archivePath", archive, "-exportPath", output)
        app = output / APP
        if not app.is_dir():
            zips = list(output.glob("*.zip"))
            require(len(zips) == 1, "Xcode has not exported a notarized app.")
            subprocess.run(["ditto", "-x", "-k", zips[0], output], check=True)
        verify(app, team, commit)
        package = stage / f"HuemanBar-{VERSION}.zip"
        subprocess.run(["ditto", "-c", "-k", "--keepParent", "--norsrc", "--noextattr", app, package], check=True)
        unpacked = stage / "check"
        subprocess.run(["ditto", "-x", "-k", package, unpacked], check=True)
        verify(unpacked / APP, team, commit)
        dist = ROOT / "dist"
        dist.mkdir(exist_ok=True)
        # Only replace the locally built app after the expanded ZIP passes Gatekeeper.
        if (dist / APP).exists():
            (dist / APP).rename(stage / "previous.app")
        (unpacked / APP).rename(dist / APP)
        package.replace(dist / package.name)
        print(f"Verified {package.name}. Only the ZIP is suitable for Xcode-managed distribution.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("step", choices=["prepare", "submit", "export"])
    args = parser.parse_args()
    require(not command("git", "status", "--porcelain"), "Use a clean checkout for release packaging.")
    commit = command("git", "rev-parse", "--short=12", "HEAD")
    folder = ROOT / ".local" / "xcode" / f"{VERSION}-{commit}"
    folder.mkdir(parents=True, exist_ok=True)
    archive = folder / "HuemanBar.xcarchive"
    if args.step == "prepare":
        prepare(archive, commit)
        return
    require(archive.is_dir(), "Run prepare first for this commit.")
    check_bundle(archive / "Products/Applications" / APP, commit)
    team = plistlib.loads((archive / "Info.plist").read_bytes())["ApplicationProperties"]["Team"]
    if args.step == "submit":
        options = folder / "ExportOptions.plist"
        options.write_bytes(plistlib.dumps(dict(method="developer-id", destination="upload",
                                                signingStyle="automatic", teamID=team)))
        xcode("-exportArchive", "-archivePath", archive, "-exportOptionsPlist", options,
              "-exportPath", folder / "submission", "-allowProvisioningUpdates")
        print("Submitted. Run export after Apple accepts the archive.")
    else:
        export(archive, team, commit)


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as error:
        if error.output:
            print(error.output, file=sys.stderr)
        raise SystemExit(error.returncode)
