#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
temp=$(mktemp -d)
unzip -q dist/OrbitRelay-macOS.zip -d "$temp"
codesign -v --deep --strict "$temp/Orbit Relay.app"
mkdir -p "$temp"/{docs,tools,godot}
cp tools/pair.sh "$temp/tools/"
EXPORTED=1 GD="$temp/Orbit Relay.app/Contents/MacOS/Orbit Relay" bash "$temp/tools/pair.sh" capture >docs/release-test.txt 2>&1 || { cat docs/release-test.txt; tail -8 "$temp/.local/host.log"; exit 1; }
cat docs/release-test.txt
