#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
E="${UE:-/Users/Shared/Epic Games/UE_5.9/Engine}"
bash ./Start.command --build
bash "$E/Build/BatchFiles/RunUAT.sh" BuildCookRun -WaitForUATMutex \
    -project="$PWD/PaperPractice.uproject" -nop4 -utf8output -unattended \
    -platform=Mac -clientconfig=Shipping -build -cook -map=/Engine/Maps/Entry \
    -nozenstore -stage -pak -noeditorcompile -nocompileeditor -unversionedcookedcontent
APP="PaperPractice-Mac-Shipping.app"
SRC="Saved/StagedBuilds/Mac/$APP"
test -s "$SRC/Contents/UE/PaperPractice/Content/Paks/PaperPractice-Mac.ucas"
mkdir -p Packaged/Mac
TEMP=$(mktemp -d)
ditto --norsrc --noextattr "$SRC" "$TEMP/$APP"
codesign --verify --deep --strict "$TEMP/$APP"
ditto -c -k --norsrc --noextattr --keepParent "$TEMP/$APP" "$TEMP/Orbit-Mac-Shipping.zip"
unzip -tq "$TEMP/Orbit-Mac-Shipping.zip"
mv "$TEMP/Orbit-Mac-Shipping.zip" Packaged/
if [[ -d "Packaged/Mac/$APP" ]]; then
    mv "Packaged/Mac/$APP" "$TEMP/Previous.app"
fi
mv "$TEMP/$APP" Packaged/Mac/
shasum -a 256 Packaged/Orbit-Mac-Shipping.zip > Packaged/SHA256SUMS.txt
