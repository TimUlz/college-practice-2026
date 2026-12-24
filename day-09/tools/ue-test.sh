#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p .local docs
editor="${UE:-/Users/Shared/Epic Games/UE_5.9/Engine}/Binaries/Mac/UnrealEditor.app/Contents/MacOS/UnrealEditor"
args=(-nullrhi -nosound -unattended -NoSplash -NoSteam -NoLiveCoding -NoAnalytics -NoCrashDialog -RelayTest -ExecCmds="t.MaxFPS 35")
pids=()
trap 'for pid in "${pids[@]}"; do kill -TERM "$pid" 2>/dev/null || true; done' EXIT
run() {
  local name=$1
  shift
  "$editor" "$PWD/unreal/Relay.uproject" "$@" "${args[@]}" -abslog="$PWD/.local/$name.log" >".local/$name.out" 2>&1 &
  pids+=("$!")
}
run server /Engine/Maps/Entry -server -port=17879 -MULTIHOME=127.0.0.1
for i in {1..100}; do
  if grep -qi 'listening on port\|listening on.*17879' .local/server.log 2>/dev/null; then break; fi
  sleep 1
done
run first 127.0.0.1:17879 -game
run second 127.0.0.1:17879 -game
for i in {1..100}; do
  if grep -q 'RELAY snapshot' .local/first.log 2>/dev/null && grep -q 'RELAY snapshot' .local/second.log 2>/dev/null; then break; fi
  sleep 1
done
for name in server first second; do
  grep 'LogTemp:.*RELAY ' ".local/$name.log" |sed -E 's/^.*RELAY /RELAY /' >"docs/ue-$name.txt"
  tail -4 "docs/ue-$name.txt"
done
for name in first second; do
  test "$(grep -c 'snapshot .*hp=100 kits=0' "docs/ue-$name.txt")" -eq 2
  test "$(grep -c 'receipt accepted=0' "docs/ue-$name.txt")" -eq 2
done
echo PASS
