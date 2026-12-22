#!/bin/bash
# Unpacks one download the way a player would, starts it with a throwaway save, visits every kind of screen and plays a voyage.
# tools/try_package.sh TheSunHasTeeth-linux.tar.gz      Fails if it does not report, art is missing or a script breaks.
set -uo pipefail; f=$1; T=$(mktemp -d); run=()
case $f in
  *windows.zip) powershell -NoProfile -Command "Expand-Archive -LiteralPath '$(cygpath -w "$f")' -DestinationPath '$(cygpath -w "$T")'" || exit 1; exe=$(ls "$T"/*.exe) ;;
  *linux.tar.gz) tar -xzf "$f" -C "$T"; exe=$(ls "$T"/*.x86_64); run=(xvfb-run -a -s "-screen 0 1600x900x24") ;;
  *macos.zip) ditto -x -k "$f" "$T"; app=$(ls -d "$T"/*.app); exe="$app/Contents/MacOS/$(ls "$app/Contents/MacOS" | head -1)" ;;
esac
S=$T/save; command -v cygpath >/dev/null && S=$(cygpath -m "$S")
try() { echo "== $(basename "$f") $*"
  ${run[@]+"${run[@]}"} "$exe" "$@" --audio-driver Dummy -- --smoke "--save-root=$S" >"$T/out" 2>"$T/err" & p=$!
  for i in $(seq 120); do kill -0 $p 2>/dev/null || break; sleep 1; done; kill $p 2>/dev/null && echo "still running after two minutes"
  grep SMOKE "$T/out"; grep -h "SCRIPT ERROR" -A3 "$T/out" "$T/err" | head -20; grep -ihE "opengl api|angle|d3d" "$T/out" "$T/err" | head -4
  grep -q "SMOKE.*missing_art=0" "$T/out" && ! grep -q "SCRIPT ERROR" "$T/out" "$T/err"; }
if try; then echo "PASS, with a window"; exit 0; fi
head -c 1500 "$T/err"; echo "FAILED"; exit 1
