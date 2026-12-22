#!/bin/zsh
# Runs test groups side by side. tools/test.sh [groups...]
cd "$(dirname "$0")/.."; G=${GODOT:-.tools/Godot.app/Contents/MacOS/Godot}; mkdir -p tests/out
groups=($@); [[ ${#groups} -eq 0 ]] && groups=(golden text cards rules promises run save charts voyages sound)
for g in $groups; do t=suite; [[ $g == sound ]] && t=sound; ($G --headless --path . -s tests/$t.gd -- $g > tests/out/$g.txt 2>&1; echo "exit $?" >> tests/out/$g.txt) & done; wait
rc=0
for g in $groups; do
  f=tests/out/$g.txt; n=$(grep -cE "SCRIPT ERROR|^ERROR" $f); l=$(grep -E "^PASS|^FAILED" $f)
  if [[ $n -gt 0 || "$l" != PASS* || "$l" == "PASS of 0" ]] || ! grep -q "exit 0" $f; then rc=1; echo "$g: FAIL ($l, $n script errors)"; else echo "$g: $l checks"; fi
done
exit $rc
