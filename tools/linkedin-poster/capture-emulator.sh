#!/usr/bin/env bash
# Capture screenshots from a running Android emulator straight into content/images/.
# Usage: ./capture-emulator.sh
#   Navigate the app to the screen you want, press Enter to grab it, repeat.
#   Type q + Enter when done. Files are named shot-01.png, shot-02.png, ...
set -uo pipefail

DEVICE="${DEVICE:-emulator-5554}"
OUT="$(cd "$(dirname "$0")" && pwd)/content/images"
mkdir -p "$OUT"

if ! adb devices | grep -q "^${DEVICE}[[:space:]]*device"; then
  echo "device '$DEVICE' not found. Start an emulator or set DEVICE=<id>." >&2
  adb devices >&2
  exit 1
fi

n=$(ls "$OUT"/shot-*.png 2>/dev/null | wc -l | tr -d ' ')

while true; do
  printf 'Navigate to the screen, then press Enter to capture (q to stop): '
  read -r answer || break
  [[ "$answer" == "q" ]] && break

  n=$((n + 1))
  file="$OUT/shot-$(printf '%02d' "$n").png"
  adb -s "$DEVICE" exec-out screencap -p >"$file"
  if [[ -s "$file" ]]; then
    echo "saved $(basename "$file") ($(du -h "$file" | cut -f1))"
  else
    echo "capture failed" >&2
    n=$((n - 1))
  fi
done

echo
echo "Done. $(ls "$OUT"/shot-*.png 2>/dev/null | wc -l | tr -d ' ') screenshot(s) in content/images/"
