#!/bin/bash
# Plays through the app on an iOS simulator and screenshots every screen.
#
#   tool/walkthrough.sh <simulator-id> [output-dir]
#
# Runs integration_test/walkthrough_test.dart, which prints SHOT:<name> at each
# screen; this script captures the simulator whenever such a line appears.
set -euo pipefail
DEVICE=${1:?usage: tool/walkthrough.sh <simulator-id> [output-dir]}
OUT=${2:-build/walkthrough}
mkdir -p "$OUT"
LOG="$OUT/test.log"
: > "$LOG"

tail -n +1 -F "$LOG" 2>/dev/null | while read -r line; do
  case "$line" in
    *SHOT:*)
      name=${line##*SHOT:}
      name=${name%%[[:space:]]*}
      xcrun simctl io "$DEVICE" screenshot "$OUT/$name.png" >/dev/null 2>&1 &&
        echo "captured $name"
      ;;
  esac
done &
WATCHER=$!
trap 'kill $WATCHER 2>/dev/null' EXIT

flutter test integration_test/walkthrough_test.dart -d "$DEVICE" > "$LOG" 2>&1
echo "Screenshots in $OUT"
