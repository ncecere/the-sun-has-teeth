# Building

Locked versions: **Godot 4.8 stable**, with the 4.8 release templates. Python 3.12 only for the asset and store scripts, packages pinned in `tools/requirements.txt`.

```
.tools/Godot.app                 the editor            (or set GODOT=/path/to/godot)
.tools/templates/                windows_release_x86_64.exe  linux_release.x86_64  macos.zip
```
Nothing in `.tools`, `.venv`, `.godot` or `builds` is committed.

| Job | Command |
|---|---|
| First import on a fresh checkout | `Godot --headless --path . --import` (run twice) |
| Run from source | `Godot --path .` (add `-- --demo` for the demo) |
| Rule tests | `tools/test.sh` |
| Checks through the real screens and save files | `tools/check.sh` |
| Lint | `tools/lint.sh` |
| **All six packages** | `python3 tools/export.py` |
| One package | `python3 tools/export.py windows --demo-only` |
| Prove the macOS packages run outside the editor | `tools/smoke.sh` |
| Screenshots and film strips | `tools/shots.sh fight road strips1` into `tests/out` |
| Balance report | `.venv/bin/python tools/sim.py --policy smart --n 40` |
| Play in a terminal | `tools/play.sh new /tmp/v.json breakwater seed1` |
| Measure how crowded the music is | `.venv/bin/python tools/audio_busy.py` |
| Rebuild content, art, sound, store images | `tools/build_content.py`, `build_art.py`, `build_audio.py`, `build_store.py` |

`export.py` writes `export_presets.cfg`, then `builds/<platform>-<full|demo>/` and `builds/MANIFEST.json` (commit, sizes, SHA-256). Development tools, tests, sources and documents are left out of every package; the demo also leaves out later regions' art and music.

Packages are unsigned (macOS is ad-hoc signed so that it runs locally). Shipping needs the owner's Windows certificate and Apple Developer ID with notarisation.

## GitHub
`main` on GitHub is a filtered copy of this project, without the raw image sheets and without the working history. `tools/publish.sh "what changed"` makes the next commit there; `tools/publish.sh "what changed" v0.1.1` also tags it, which publishes the downloads.
Every push runs `.github/workflows/build.yml`: the rule tests, all six packages, and a start of each on Windows, macOS and Linux. The packages of any run are kept for 14 days. GitHub sometimes has no Mac free; then the release goes out with a warning, and the macOS downloads should be started by hand with `tools/try_package.sh`. *Publish a finished run* releases the files of an earlier run unchanged. `tools/check.sh` needs a screen and is run by hand.

## Storefront depots (placeholders)
Upload is the owner's step. Layout: `builds/windows-full`, `linux-full`, `macos-full` as three depots of app `<APP_ID>`; the three demo folders as depots of `<DEMO_APP_ID>`.
Before promoting a branch: tests and checks pass; smoke check on each system; continue a save from the previous public build; start offline; finish one voyage with a controller; compare hashes with the manifest.
Rollback: keep the previous build on a `previous` branch and set it live again. Saves carry a version, and a newer save is refused, never damaged.
