#!/bin/bash
set -eu
cd "$(dirname "$0")/../godot"
mkdir -p ../dist .local
for target in macOS Windows Linux; do
  case "$target" in
    macOS) out=../dist/OrbitRelay-macOS.zip ;;
    Windows) out=../dist/OrbitRelay-Windows.zip ;;
    Linux) out=../dist/OrbitRelay-Linux.zip ;;
  esac
  "${GD:-godot}" --headless --path "$PWD" --export-release "$target" "$PWD/$out" >".local/$target.log" 2>&1 || { tail -16 ".local/$target.log"; exit 1; }
  if [[ "$target" == macOS && "$(uname)" == Darwin ]]; then
    temp=$(mktemp -d)
    unzip -q "$out" -d "$temp"
    (cd "$temp" && codesign -fs - "Orbit Relay.app" && codesign -v --strict --deep "Orbit Relay.app" && zip -qrX signed.zip "Orbit Relay.app")
    mv "$temp/signed.zip" "$out"
  fi
  unzip -tq "$out"
done
