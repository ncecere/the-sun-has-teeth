#!/bin/bash
# Turns builds/<system>-<kind> into the six files people download, in builds/release. Run tools/export.py first.
set -euo pipefail; cd "$(dirname "$0")/../builds"; rm -rf release; mkdir release
for k in full demo; do n=TheSunHasTeeth; [[ $k == demo ]] && n+=Demo
  (cd windows-$k && zip -qr0 ../release/$n-windows.zip .)
  chmod +x linux-$k/$n.x86_64; tar -C linux-$k -czf release/$n-linux.tar.gz .
  cp macos-$k/$n.zip release/$n-macos.zip
done
cd release; if command -v sha256sum >/dev/null; then sha256sum * > SHA256SUMS.txt; else shasum -a 256 * > SHA256SUMS.txt; fi; ls -l
