#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
./gradlew :lwjgl3:jar :lwjgl3:packageMacM1
mkdir -p dist
cp lwjgl3/build/libs/DidiCelis.jar dist/
app="lwjgl3/build/construo/macM1/Didi Celis.app"
chmod +x "$app/Contents/MacOS/didicelis"
cmp "$app/Contents/MacOS/DidiCelis.jar" dist/DidiCelis.jar
ditto "$app" "dist/Didi Celis.app"
ditto -c -k --keepParent "$app" dist/DidiCelis-macOS-arm64.zip
