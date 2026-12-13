#!/bin/zsh
# Snapshots of every page in light and dark, with seed data, on a fresh test store.
set -eu
here=${0:A:h:h}
app="$here/dist/HuemanBar.app/Contents/MacOS/HuemanBar"
[[ -x "$app" ]] || app=~/Applications/HuemanBar.app/Contents/MacOS/HuemanBar
scratch=$(mktemp -d /tmp/HuemanBar-snap.XXXXXXXX)
trap 'rm -rf "$scratch"' EXIT
shots=${APP_SNAPSHOT:-"$here/docs/screenshots"}
mkdir -p "$shots"
APP_STORE="$scratch/test.store" APP_SEED=1 APP_SNAPSHOT="$shots" "$app"
