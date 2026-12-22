# Saves and migration

`user://` is `%APPDATA%/TheSunHasTeeth`, `~/Library/Application Support/TheSunHasTeeth` or `~/.local/share/TheSunHasTeeth`.

```
settings.json                 shared by both editions
full/slot1..3/profile.json    progress      full/slot1..3/run.json    the voyage at sea
demo/slot1..3/...             the demo's own copies
*.bak  last good copy         *.broken  a damaged original, kept      *.tmp  a write in progress
```
Each file is one header line `{"version":1,"sum":"<md5 of the body>"}` and one line of JSON.

**Writing** (`game/app/store.gd`): write `.tmp`, flush, read it back and check the sum, move the current file to `.bak` only if it is itself readable, then rename. **Reading**: the file, else a complete `.tmp` left by an interrupted swap, else `.bak`. The player is told whenever a copy was used. The run is saved after every accepted command, so nothing replays.

**Changing the profile format.** Raise `Store.VERSION`, add one `match` step in `Store.migrate` from the old number, never edit an old step, and add a saved example of the old format to the `save` tests. New keys with a default need no migration: `App.fresh_profile()` is merged underneath. A file from a newer version is refused and left alone.

**Changing the rules.** Raise `DB.CONTENT_VERSION` whenever a card, enemy, relic, event or formula changes behaviour. A test (`tools/test.sh save`) keeps a fingerprint of every number and effect in `game/content` and fails when they change without a new version number. A number is stamped once, with `STAMP_RULES=1 tools/test.sh save`, and the test refuses to stamp over it: a build somebody already has must keep its meaning. (Rounds seven and eight broke this with version 5; version 6 mends it.) Voyages saved under another number are set aside as `run.vN.json` and the player is told. Replays store the number too.
