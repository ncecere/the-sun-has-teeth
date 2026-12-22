# Support and rollback

## What to ask for
Version (title screen, bottom right), system, whether it was the demo, the seed (pause menu), and what they were doing. The combat log (L) names every effect in order. The game sends nothing by itself.

## Where saves live
| System | Folder |
|---|---|
| Windows | `%APPDATA%\TheSunHasTeeth\` |
| macOS | `~/Library/Application Support/TheSunHasTeeth/` |
| Linux, Deck | `~/.local/share/TheSunHasTeeth/` |

`full/slot1..3` and `demo/` hold `profile.json` and `run.json`, each with older copies beside it. A damaged file is kept, never deleted, and the last good copy is loaded.

| They say | Do this |
|---|---|
| "My voyage is gone after an update" | It began under older rules. The file is kept as `run.vN.json`; everything it earned is in the logbook |
| "The save could not be read" | Ask for the slot folder. The untouched original is beside the new one |
| "Demo progress did not come across" | Logbook page, *Bring your demo logbook*. It only adds, and only once |
| "Text is too small", "it flickers", "motion makes me ill" | Settings, Look: text to 150%, softer flashes, reduced motion, shake off |
| "A move I stole did nothing" | The Memory lasts one turn. The log says *Your Memory fades unused* |
| "The controller stopped" | The game pauses on disconnect. Reconnect, press A |

## Rolling back a release
1. Set the previous build live again on its branch. Keep the last two public builds uploaded.
2. A save from the newer build is refused by the older one with a message, and is not changed.
3. Write down the seed and steps, add a failing test, fix it, run `tools/test.sh`, `tools/check.sh`, `tools/smoke.sh`, then publish.

If content changed, raise `CONTENT_VERSION` in `game/core/db.gd`. See [SAVE_MIGRATION.md](SAVE_MIGRATION.md).
