#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
E="${UE:-/Users/Shared/Epic Games/UE_5.9/Engine}"
P="$PWD/PaperPractice.uproject"
U="$E/Binaries/Mac/UnrealEditor.app/Contents/MacOS/UnrealEditor"
bash "$E/Build/BatchFiles/Mac/Build.sh" PaperPracticeEditor Mac Development -Project="$P" -NoHotReloadFromIDE
if [[ ! -e Content/Orbit/BP_Hero.uasset ]]; then
    "$U" "$P" -run=PreparePaper -unattended -nop4 -NullRHI -NoSound -NoSplash
fi
test -s Content/Orbit/WBP_HUD.uasset
case "${1:-}" in
  --build) exit 0 ;;
  --bench) exec "$U" "$P" -game -windowed -ResX=1280 -ResY=720 -ForceRes -unattended -OrbitBench -ExecCmds="t.MaxFPS 60" -abslog="$PWD/Saved/benchmark.log" ;;
  --film) exec "$U" "$P" -game -windowed -ResX=1280 -ResY=720 -ForceRes -unattended -OrbitFilm -UseFixedTimeStep -FPS=24 -NoSound ;;
  *) exec "$U" "$P" -game -windowed -ResX=1280 -ResY=720 ;;
esac
