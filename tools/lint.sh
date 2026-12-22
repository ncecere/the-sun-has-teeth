#!/bin/bash
cd "$(dirname "$0")/.."; .tools/Godot.app/Contents/MacOS/Godot --headless --path . -s tests/lint.gd 2>&1 | grep -E "Parse Error|Compile Error|at: GDScript|^BAD|^lint" | grep -v "backtrace"
