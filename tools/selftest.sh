#!/bin/zsh
# Runs the in-app self-test against a fresh store in /tmp. Exit code 0 when every check passed.
set -eu
here=${0:A:h:h}
app="$here/dist/HuemanBar.app/Contents/MacOS/HuemanBar"
[[ -x "$app" ]] || app=~/Applications/HuemanBar.app/Contents/MacOS/HuemanBar
scratch=$(mktemp -d /tmp/HuemanBar-self.XXXXXXXX)
trap 'rm -rf "$scratch"' EXIT
APP_STORE="$scratch/test.store" "$app" --selftest
