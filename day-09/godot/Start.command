#!/bin/bash
set -eu
cd "$(dirname "$0")"
zip=../dist/OrbitRelay-macOS.zip
if [[ -f "$zip" ]]; then
  cache="$HOME/Library/Caches/ru.practice.orbitrelay/$(shasum -a256 "$zip"|cut -d' ' -f1)"
  app="$cache/Orbit Relay.app"
  if [[ ! -x "$app/Contents/MacOS/Orbit Relay" ]]; then mkdir -p "$cache"; unzip -qo "$zip" -d "$cache"; fi
  codesign -v --deep --strict "$app"
  open -n "$app"
else
  export DOTNET_ROOT="${DOTNET_ROOT:-/opt/homebrew/opt/dotnet/libexec}"
  for engine in /Applications/Godot.app/Contents/MacOS/Godot ../../.releases/gd1/Godot_mono.app/Contents/MacOS/Godot godot; do
    if command -v "$engine" >/dev/null; then exec "$engine" --path "$PWD"; fi
  done
  echo 'Open project.godot in Godot 4.4.1'
  exit 1
fi
