#!/bin/bash
# Fetches the locked Godot and release templates into .tools and checks them against known sums. Used by GitHub Actions; works on any Linux machine.
set -euo pipefail; cd "$(dirname "$0")/.."; V=4.8-stable; mkdir -p .tools/templates; cd .tools
B=https://github.com/godotengine/godot/releases/download/$V
get() { curl -fsSL --retry 4 -o "$1" "$B/$1"; echo "$2  $1" | sha512sum -c -; }
if [[ ! -x godot ]]; then
  get Godot_v${V}_linux.x86_64.zip 3b56f9fe8f0ea24c9af9ed820d6f7897664aef4aa0fba5fa8cfc2ed6022782bba1a7a1ca69b940e680b0e942b3e154c651db1609c9eb9c96f31f2fad8352193b
  unzip -qo Godot_v${V}_linux.x86_64.zip; mv Godot_v${V}_linux.x86_64 godot; chmod +x godot; rm -f Godot_v${V}_linux.x86_64.zip
fi
if [[ ! -f templates/macos.zip ]]; then
  get Godot_v${V}_export_templates.tpz 1a9f118018565249d83751c9278940b08c1c00bf5c02951a55741a122cefed497fe7178832ec3818b3887f7adab03b0e4f07b0526080325292d2a08679f7e307
  unzip -qjo Godot_v${V}_export_templates.tpz templates/{version.txt,macos.zip,linux_release.x86_64,windows_release_x86_64.exe} -d templates; rm -f Godot_v${V}_export_templates.tpz
fi
./godot --version
