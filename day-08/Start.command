#!/bin/bash
set -e
cd "$(dirname "$0")"
if [[ -f dist/OrbitNightShift-macOS.zip ]]; then
  cache="$HOME/Library/Caches/ru.practice.orbitnightshift"
  mkdir -p "$cache"
  archive=dist/OrbitNightShift-macOS.zip
  key=$(shasum -a 256 "$archive" | cut -d' ' -f1)
  app="$cache/$key/Orbit Night Shift.app"
  if [[ ! -x "$app/Contents/MacOS/Orbit Night Shift" ]]; then
    unzip -qo "$archive" -d "$cache/$key"
  fi
  codesign -v --deep --strict "$app"
  if [[ "${1:-}" == "--check" ]]; then
    exec "$app/Contents/MacOS/Orbit Night Shift" --headless --fixed-fps 60 --quit-after 3200 -- auto
  fi
  open "$app"
else
  export DOTNET_ROOT="${DOTNET_ROOT:-/opt/homebrew/opt/dotnet/libexec}"
  for engine in /Applications/Godot.app/Contents/MacOS/Godot ../.releases/gd1/Godot_mono.app/Contents/MacOS/Godot godot; do
    if command -v "$engine" >/dev/null; then exec "$engine" --path "$PWD"; fi
  done
  echo 'Open project.godot in Godot 4.4.1 or later.'
  exit 1
fi
