#!/bin/zsh
# Runs the in-app self-test against a fresh store in /tmp. Exit code 0 when every check passed.
set -u
here=${0:A:h:h}
app="$here/dist/HuemanBar.app/Contents/MacOS/HuemanBar"
[[ -x "$app" ]] || app=~/Applications/HuemanBar.app/Contents/MacOS/HuemanBar
store=/tmp/HuemanBar-self.store
rm -f $store $store-shm $store-wal
APP_STORE=$store "$app" --selftest
