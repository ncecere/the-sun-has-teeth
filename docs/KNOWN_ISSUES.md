# Known issues

**Not tested**
- No person outside this build has played it. The [playtest protocol](PLAYTEST.md) is written and unused.
- GitHub starts every Windows and Linux package on its own machines, opens each kind of screen and plays a voyage. Those machines have no graphics card and nobody watches. No person has yet played on real Windows or Linux hardware, and there is no Steam Deck result.
- Sleep and wake, several monitors, Windows display scaling and unplugging a controller while choosing a target have not been tried on real hardware.
- Music and effects were checked by measurement (loudness, spectrum, peaks), not by a listening panel.
- The changes made after the ninth and last review round have passed every automated check and have not been scored by a reviewer.
- The music was rewritten after the first person to play it found it strange and crowded. The new version is measured (`tools/audio_busy.py`: fewer notes, less beating) and its playback rules are tested, but it still needs that person's ears.

**Small and known**
- Maren clears the first region less often than the others (about nine in ten for a careful bot, against nearly always).
- The first fight is gentle: a careful bot loses about 1 HP. It is where stealing is taught.
- The layout checks place every group of enemies with one test hand, not with every hand.
- With a controller, the highlight is gone for two or three frames after a card is taken as a reward.
- When the game closes, the engine lists textures it did not free. It happens after the last save and harms nothing.

**Limits**
- English only. All text goes through one table and survives a 35% longer test language; nothing is translated.
- Packages are unsigned. Windows will warn on first start; macOS needs right-click, Open.
- Steam achievements, presence and Cloud sit behind `game/app/platform.gd` and work locally only. They need the owner's SDK access and app number.
- An update that changes the rules ends a voyage in progress kindly rather than resuming it; the logbook is kept. See [SAVE_MIGRATION.md](SAVE_MIGRATION.md).

**Needs a decision or a signature from the owner**
- The title and all names need clearance; the pictures were made with an image model and need a rights review before sale ([ledger](PROVENANCE.csv)).
- The content survey, prices, store page and any release are untouched.
