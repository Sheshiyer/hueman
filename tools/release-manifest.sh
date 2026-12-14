#!/bin/zsh
# Writes .local/release-manifest.json after a verified local package.
# It does not create a tag, upload assets, or call GitHub.
set -euo pipefail
here=${0:A:h:h}
cd "$here"

[[ -z "$(git status --porcelain)" ]] || { echo "release manifest needs a clean worktree"; exit 1; }
version=$(tr -d '[:space:]' < VERSION)
commit=$(git rev-parse HEAD)
packaged=$(/usr/libexec/PlistBuddy -c 'Print :HBGitCommit' dist/HuemanBar.app/Contents/Info.plist)
[[ "$packaged" == "$(git rev-parse --short=12 HEAD)" ]] || { echo "rebuild the app from the current clean commit"; exit 1; }
python3 tools/check-packages.py "$@"
mkdir -p .local

python3 - "$version" "$commit" <<'PY'
import json
import pathlib
import subprocess
import sys

version, commit = sys.argv[1:3]
root = pathlib.Path.cwd()
contract = json.loads((root / "release-contract.json").read_text())
checksums = (root / "dist" / "SHA256SUMS").read_text().splitlines()
artifacts = []
for line in checksums:
    digest, name = line.split()
    path = root / "dist" / name
    trust = "unsigned"
    if name in contract["artifacts"]:
        target = root / "dist" / "HuemanBar.app" if name.endswith(".zip") else path
        valid = subprocess.run(["codesign", "--verify", "--strict", str(target)], capture_output=True)
        if not valid.returncode:
            # A single -v omits the certificate authority on current macOS.
            signature = subprocess.run(["codesign", "-dvvv", str(target)], capture_output=True, text=True, check=True)
            if "Authority=Developer ID Application:" in signature.stderr:
                ticket = subprocess.run(["xcrun", "stapler", "validate", str(target)], capture_output=True)
                trust = "stapled" if not ticket.returncode else "developer-id"
            else:
                trust = "ad-hoc" if "Signature=adhoc" in signature.stderr else "development"
    artifacts.append({"name": name, "bytes": path.stat().st_size, "sha256": digest, "trust": trust})

manifest = {
    "schema": "github-release-manifest.v1",
    "repository": contract["repository"],
    "commit": commit,
    "baseRef": "origin/main",
    "version": version,
    "tag": f"v{version}",
    "changelogPath": contract["changelogPath"],
    "dirty": False,
    "publication": "held",
    "artifacts": artifacts,
}
(root / ".local" / "release-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
print(".local/release-manifest.json")
PY
