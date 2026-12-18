#!/bin/zsh
cd "$(dirname "$0")" || exit 1
if [[ -x "dist/Didi Celis.app/Contents/MacOS/didicelis" ]]; then
    exec open "dist/Didi Celis.app"
fi
if [[ -f dist/DidiCelis.jar ]]; then
    exec java -XstartOnFirstThread -jar dist/DidiCelis.jar
fi
exec ./gradlew :lwjgl3:run
