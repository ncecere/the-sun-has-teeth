#!/bin/bash
# Integration checks through the real screens and save files, six processes at a time.
cd "$(dirname "$0")/.."; mkdir -p tests/out
one() { n=$(echo "$*" | tr ' ' _); perl -e 'alarm 200; exec @ARGV' .tools/Godot.app/Contents/MacOS/Godot --headless --path . -- --check "--save-root=user://check_$n" "$@" > tests/out/check_$n.txt 2>&1; rc=$?
  e=$(grep -E "SCRIPT ERROR|^ERROR" tests/out/check_$n.txt | grep -vcE "at exit|leaked"); grep -E "^(flow|pad|saves|meta|turns|moves) " tests/out/check_$n.txt || echo "$n: no result (exit $rc)"; [[ $e -gt 0 ]] && echo "   $n: $e script errors"; [[ $e -eq 0 && $rc -eq 0 ]]; }
export -f one
list="${*:-}"; if [[ -z $list ]]; then printf '%s\n' "flow breakwater f1" "flow mirror f2" "flow gardener f3" "flow astronomer f4" "flow puller f5" "pad one" "pad two" "saves breakwater" "saves puller" "meta" "turns the_last_shadow" "turns tithe_crab" "moves 1.0" "moves 1.5" "moves 1.0 1280x800" "moves 1.0 2560x1080" "moves 1.5 1280x800"; else echo "$list"; fi | xargs -P 6 -L1 bash -c 'one "$@"' _
