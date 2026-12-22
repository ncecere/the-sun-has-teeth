#!/bin/bash
# Real captures of the running game, one process per scenario, six at a time.
# tools/shots.sh [--size=1280x800] scenario...      Output: tests/out/*.png
cd "$(dirname "$0")/.."; opts=(); todo=(); for a in "$@"; do [[ $a == --* ]] && opts+=("$a") || todo+=("$a"); done
one() { s=$1; shift; fx=(); [[ $s == strips* || $s == moves* || $s == changes* || $s == calm || $s == guards ]] && fx=(--fixed-fps 30); perl -e 'alarm 70; exec @ARGV' .tools/Godot.app/Contents/MacOS/Godot --path . "${fx[@]}" -- --shots "--save-root=user://shots_$s" "$@" "$s" 2>&1 | grep -vE "leaked|at exit" | grep -E "ERROR|WARNING: art|at: .*res://|res://game|shot|Alarm" | head -${LINES_MAX:-16} | sed "s/^/[$s] /"; }
export -f one
printf '%s\n' "${todo[@]}" | xargs -P 6 -I{} bash -c 'one "$@"' _ {} "${opts[@]}"
