#!/bin/bash
set -eu
cd "$(dirname "$0")"
jdk="${JAVA_HOME:-$PWD/../../.day5gradle/amazon-corretto-17.jdk/Contents/Home}"
if [[ -x "$jdk/bin/java" ]]; then export PATH="$jdk/bin:$PATH"; fi
gdx="${GDX_JAR:-$(find "$HOME/.gradle/caches/modules-2/files-2.1/com.badlogicgames.gdx/gdx/1.14.0" -name 'gdx-1.14.0.jar' -print -quit)}"
mkdir -p build
javac -cp "$gdx" -d build RelayProbe.java
java -cp "build:$gdx" RelayProbe
