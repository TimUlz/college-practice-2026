#!/bin/bash
set -eu
mkdir -p .local
if [ ! -s .local/packer.jar ]; then
 curl -fsSL https://repo.maven.apache.org/maven2/com/badlogicgames/gdx/gdx-tools/1.14.0/gdx-tools-1.14.0.jar -o .local/packer.jar
fi
python3 tools/forge.py
echo '{"maxWidth":2048,"maxHeight":2048,"duplicatePadding":true,"stripWhitespaceX":false,"stripWhitespaceY":false,"useIndexes":false,"alias":false}' >.local/sprites/pack.json
java -Djava.awt.headless=true -cp ".local/packer.jar:$1" com.badlogic.gdx.tools.texturepacker.TexturePacker .local/sprites assets salt
