#!/bin/bash
# Play a voyage in text. See tools/play.gd.
cd "$(dirname "$0")/.."; .tools/Godot.app/Contents/MacOS/Godot --headless --path . -s tools/play.gd -- "$@" 2>&1 | grep -v "^Godot Engine" | sed '/^$/N;/^\n$/D'
