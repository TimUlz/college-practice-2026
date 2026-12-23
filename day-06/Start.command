#!/bin/zsh
set -eu
cd "$(dirname "$0")"
# Scope the decimal point workaround to this Studio instance.
exec /usr/bin/open -n -a /Applications/RobloxStudio.app --env LC_NUMERIC=C --env LC_ALL=en_US.UTF-8 --env LANG=en_US.UTF-8 "$PWD/RobloxQuest.rbxl" --args -AppleLocale en_US -AppleLanguages '(en)'
