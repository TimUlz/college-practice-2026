#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p dist .local
touch dist/.gdignore
for target in macOS Windows Linux; do
  case "$target" in
    macOS) out=dist/OrbitNightShift-macOS.zip ;;
    Windows) out=dist/OrbitNightShift-Windows.zip ;;
    Linux) out=dist/OrbitNightShift-Linux.zip ;;
  esac
  "${GD:-godot}" --headless --path "$PWD" --export-release "$target" "$PWD/$out" >".local/$target.log" 2>&1 || { tail -16 ".local/$target.log"; exit 1; }
  if [[ "$target" == macOS && "$(uname)" == Darwin ]]; then
    temp=$(mktemp -d)
    unzip -q "$out" -d "$temp"
    (cd "$temp" && codesign -fs - "Orbit Night Shift.app" && codesign -v --strict --deep "Orbit Night Shift.app" && zip -qrX signed.zip "Orbit Night Shift.app")
    mv "$temp/signed.zip" "$out"
  fi
  unzip -tq "$out"
done
