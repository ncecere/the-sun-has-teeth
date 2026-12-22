#!/bin/bash
# Run the packaged macOS builds outside the editor, with throwaway saves. tools/smoke.sh
# Fails if the report line is missing, art is missing or a script breaks. What the engine says while closing is counted, not hidden.
cd "$(dirname "$0")/.."; T=$(mktemp -d); n=0
one() { k=$1; shift; z=$(/bin/ls builds/macos-$k/*.zip) || return 1; mkdir -p "$T/$k"; ditto -x -k "$z" "$T/$k"; app=$(/bin/ls -d "$T/$k"/*.app); exe="$app/Contents/MacOS/$(/bin/ls "$app/Contents/MacOS" | head -1)"
 (cd /; perl -e 'alarm 60; exec @ARGV' "$exe" "$@" -- --smoke "--save-root=$T/save_$k" >"$T/$k.out" 2>"$T/$k.err")
 grep SMOKE "$T/$k.out" | sed "s/^/[$k] /"; grep "SCRIPT ERROR" -A2 "$T/$k.err" | head -12 | sed "s/^/[$k] /"
 echo "[$k] $(grep -cE "^(ERROR|WARNING)" "$T/$k.err") engine messages, $(grep -cE "^(ERROR|WARNING).*(leaked|data.tree)" "$T/$k.err") of them about closing"
 grep -q "SMOKE.*missing_art=0" "$T/$k.out" && ! grep -q "SCRIPT ERROR" "$T/$k.err" && echo "[$k] PASS" || { echo "[$k] FAILED"; return 1; }; }
one full "$@" & a=$!; one demo "$@" & b=$!; wait $a; ra=$?; wait $b; rb=$?; exit $((ra+rb))
