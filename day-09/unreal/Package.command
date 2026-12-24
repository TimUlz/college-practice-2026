#!/bin/bash
set -eu
cd "$(dirname "$0")"
E="${UE:-/Users/Shared/Epic Games/UE_5.9/Engine}"
"$E/Build/BatchFiles/Mac/Build.sh" RelayEditor Mac Development -Project="$PWD/Relay.uproject" -WaitMutex
bash "$E/Build/BatchFiles/RunUAT.sh" BuildCookRun -WaitForUATMutex \
    -project="$PWD/Relay.uproject" -nop4 -utf8output -unattended \
    -platform=Mac -clientconfig=Shipping -build -cook -map=/Engine/Maps/Entry \
    -nozenstore -stage -pak -noeditorcompile -nocompileeditor -unversionedcookedcontent
APP="Relay-Mac-Shipping.app"
TEMP=$(mktemp -d)
mkdir -p ../dist
ditto --norsrc --noextattr "Saved/StagedBuilds/Mac/$APP" "$TEMP/$APP"
codesign --verify --deep --strict "$TEMP/$APP"
ditto -c -k --norsrc --noextattr --keepParent "$TEMP/$APP" "$TEMP/Relay-UE-Mac.zip"
unzip -tq "$TEMP/Relay-UE-Mac.zip"
mv "$TEMP/Relay-UE-Mac.zip" ../dist/
