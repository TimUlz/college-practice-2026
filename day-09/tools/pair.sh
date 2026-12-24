#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p docs .local
bin="${GD:-godot}"
project=(--path "$PWD/godot")
if [[ "${EXPORTED:-0}" == 1 ]]; then project=(--windowed); fi
opt=(--headless)
if [[ "${1:-}" == capture ]]; then opt=(--audio-driver Dummy --resolution 960x540); fi
pids=()
trap 'for pid in "${pids[@]}"; do kill -TERM "$pid" 2>/dev/null || true; done' EXIT
for role in host client; do
  arg=--server
  if [[ $role == client ]]; then arg=--join=127.0.0.1; fi
  RELAY_IMAGE="$PWD/docs/$role.jpg" "$bin" "${project[@]}" "${opt[@]}" -- "$arg" --test "--${1:-headless}" >".local/$role.log" 2>&1 &
  pids+=("$!")
  if [[ $role == host ]]; then
    for i in {1..80}; do grep -q 'HOST port' .local/host.log && break; sleep 0.1; done
  fi
done
for i in {1..320}; do grep -q 'REMAINING 1' .local/host.log && break; sleep 0.1; done
for role in host client; do
  sleep 0.3
  log=".local/$role.log"
  if grep -E 'ERROR|SCRIPT ERROR' "$log" | head -5 | grep .; then exit 1; fi
  if [[ "${1:-}" == capture ]]; then grep "CAPTURE 0" "$log"; fi
  grep -E '^(HOST|JOIN|SPAWN|MOTION|SHOT|REJECT|FINAL|WIN|DISCONNECT|REMAINING|CAPTURE)' "$log" >"docs/$role.txt"
  test "$(grep -c '^MOTION' "$log")" -ge 2
  grep 'FINAL LINK STABLE stage=8 hits=24' "$log"
done
grep 'REMAINING 1' .local/host.log
grep 'REJECT cooldown' .local/host.log | head -1
grep 'REJECT malformed' .local/host.log | head -1
echo PASS
