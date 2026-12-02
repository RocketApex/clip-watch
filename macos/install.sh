#!/bin/sh
set -eu
cd "$(dirname "$0")"
app_dir="${HOME}/Applications/Clip Watch.app"
mkdir -p "$app_dir/Contents/MacOS"
swiftc -O ClipboardState.swift main.swift -o "$app_dir/Contents/MacOS/ClipWatch"
cp Info.plist "$app_dir/Contents/Info.plist"
open "$app_dir"
