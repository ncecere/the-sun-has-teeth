# Round five review: The Sun Has Teeth

**Verdict:** very close to a 9 everywhere, but not there yet. Seven of the twelve categories are at 9 or above. Two things hold it back most:
- The "End Turn can no longer end an unseen turn" fix does not work.
- Raising the first region made it much too deadly for Maren.

**What I ran**
- **Repository:** nothing in it was changed. All runs were in a clone at `/tmp/r5`.
- **Tests:** golden 39, rules 352, text 1892 and promises 1037 all pass. I did not run cards, run, save, charts, voyages or the `tools/check.sh` flows.
- **Simulator:** 336 careful-bot voyages. That is 48 per hero, plus 48 more each for Maren and Yew.
- **By hand:** the full Salt Roads with Yew (seed `opusfive`) and with Maren (seed `opus5b`). Maren beat the Dry Fleet and finished at 75/93 HP.
- **Pictures and sound:** I looked at most captures and strips and measured all the music.

**Gates, not deductions:** no human playtests, no Windows, Linux or Deck hardware tested, and nobody has listened to the audio.

## 1. Scores

| Category | Score | Reason |
|---|---|---|
| Gameplay depth | 9.2 | Feeding, declining and choosing to be bitten are all real choices, and relics changed my plans. |
| Balance and pacing | 8.5 | Overall win rates are healthy, but the bot's Maren dies in region one in 36% of voyages, while most single fights there cost 1–2 HP. |
| Onboarding and clarity | 9.0 | The tutorial, forecasts and defeat advice are specific, and every forecast I checked by hand was right. |
| UI and usability | 8.5 | End turn is lit when it should not be, numbers collide, and the Feed panel covers the hero. |
| Art quality | 9.4 | Bosses, shops, refuges and endings match the best in the genre. |
| Art style consistency | 8.9 | Hit marks and rings now belong to the world, but the island figures still have a rough brown halo. |
| Animation and feel | 9.0 | Attacks, thefts and boss changes read well, though one repeated starburst hides the victim. |
| Backgrounds and variety | 9.4 | Each region has its own fights, shop, keeper and refuge. |
| Content variety | 9.1 | Five distinct heroes, enemy rules that matter, and contracts, stories and endings. |
| Writing | 9.3 | Dry, consistent and short. "Postage due," says the heron. |
| Audio (measured only) | 8.9 | Length, low end and music headroom are fixed. Some bosses arrive quieter than ordinary fights, and one effect still peaks over full scale. |
| Accessibility | 8.9 | Reduced motion is now good, but large text still misses the top bars and part of a full hand. |

## 2. Smallest changes to reach 9

**Balance (8.5)**
1. Ease Maren's first region only. Her killers were Keel Eater (11 of 35 deaths), Longshore Judge (7) and the Dry Fleet (5).
   - Lower Keel Eater's early Fangs, or give her starter deck slightly more Guard.
   - Aim for at least 80% clearing region one. She is at 62–64% now, and the other heroes are at 81–93%.
2. Raise the softest region-one singles to the 3–5 HP target in `game/content/enemies.json`. Mean HP lost now:
   - Splinter Ray 0.8, Knife Monger 1.3, Moth Broker 1.4, Barrel Saint 1.5
   - Toll Gull 1.6, Ink Bailiff 1.6, Salt Giant 1.8, Stilt Walker 1.9
3. Check the Unsent Letter. It killed in 27% of its fights, but on only 26 samples.

**UI (8.5)**
1. Fix End turn (bug 1 below).
2. Offset successive numbers and keep them off the intent tiles (`strip_foe_ninefold_lion`, `strip_foe_sleepless`, `strip_guard_ink_bailiff`).
3. Move or narrow the Feed panel at 16:9 so the hero's upper body shows (`fight_c_1600x900`, `bond_feed_1600x900`). Ultrawide is already mostly right (`fight_c_2560x1080`).
4. Grey End turn while a card is resolving (`strip_guarded_tithe_crab`, `strip_move_astronomer`).

**Style consistency (8.9)**
- Recut the island figures or thin their rim. It is set at `game/ui/screens/hub.gd:27-29` (`trim` 2.0, rim `#1c0f0a`). It fills the gaps in hair and staff, worst on Sela, Yew and Vesper (`hub_settled_1600x900.png`).

**Audio (8.9)**
1. Raise the boss first forms by about 1.5 dB in market, noon and sun. They measure about -20.2 to -21.0, against -19.6 to -19.9 for those regions' fights.
2. Trim `block.ogg`, which peaks at +0.62 dBFS. `block~3`, `hit_maren~3`, `heavy` and `hit_vesper` also sit within 0.3 dB of full scale.
3. Widen the dynamics in the noon, sun and salt elite tunes, which only span 1.8–2.6 dB.

**Accessibility (8.9)**
1. Scale the name and HP in the shop, chart and story top bars at 150%.
2. Scale the hero tabs and "Meet everyone" (`big_heroes_1280x720`).
3. In a full hand of eight, stop neighbouring cards from cutting rules text (`big_full_hand_1280x720`).

## 3. Bugs and wrong statements

1. **High: End turn can still end a turn the player has not seen.**
   - **Boss change:** fight the Last Shadow at normal speed with the end-turn warning on, and end turn 1 so that it changes form. End turn is gold and works for **1,856 ms** while "The Last Shadow changes" is showing. No hand or intents are visible.
   - **Result:** pressing it ended turn 2 with no warning, leaving 16 of 60 HP.
   - **Ordinary fights:** the gap is 356 ms. Pressing Space every 0.15 s took the rules from turn 1 to turn 7 in 12 presses.
   - **Cause:** `game/ui/screens/combat.gd:885` compares turn numbers, but the `"turn"` event updates the shown turn before `"begin"` reveals the hand and intents. Boss changes play between the two.
   - **Fix:** lock the button, key and pad until `"begin"` has finished, and add a regression test. The gold button is also visible throughout `strip_change_debt_collector`.
2. **Medium: "+5" lands on a "5" tile and reads "+55"** (`strip_guard_ink_bailiff`, Sela's turn 1). In the same frames the "Witness fee" label covers "+2".
3. **Low: wrong Memory help text.** `game/core/describe.gd:164` says "a card that costs 0". The rule uses the printed cost, so a card made free this turn is described wrongly.
4. **Low: codex focus.** The focus ring sits on "Cards" while "Enemies" is selected.
5. **Low: text player output.** The "Play Memory" line prints a raw dictionary, and counters show flags such as `hurt 1`.
6. **Low: missing captures.** `tut_a` and `tut_b` are not in the delivered `tests/out`.

**No bells:** I found none in pictures, words or measurements. The most pitched effects are `win.ogg` (370 Hz) and `win_boss.ogg` (587 Hz), built from drum, reed and voice. A person should listen to those two.

## 4. Round-four findings

**My round-four report**

| Finding | Status |
|---|---|
| Region-one fights too gentle | Partly: singles barely moved, and Maren now dies too often |
| Weather Seller, Ink Tide too deadly | Fixed (11% and 10% deaths) |
| Elites too easy | Mostly fixed; Drowned Librarian is now the costliest at 16.6 HP |
| Trio "page of suns" | Not measured separately; trios overall cost 14.9 HP, 10% deaths |
| Keepsake wording, Orrin's Surge, defeat lesson, Wolf Tax | Fixed |
| Codex row, gate focus, boss names | Fixed |
| Toast covering things | Mostly fixed; still covers the hero's feet on hero choice and part of the map |
| Feed thread crossing things | Mostly fixed; still crosses a tile's number badge |
| Ultrawide Feed panel | Partly |
| End turn grey during plays | Not fixed |
| Hit marks, torn rings, Maren's white holes | Fixed |
| Island halos | Not fixed on Sela, Yew and Vesper; better on Maren and Orrin |
| Fed card on top, Memory strike, Star pose, "+N", rule names, HP on kill | Fixed |
| Boss-change debris over End turn | Fixed (Unsent Letter and Debt Collector) |
| Final boss loop length, low end, music headroom, marsh boss, second-form growth | Fixed |
| Music dynamics | Partly |
| `block.ogg` peak | Not fixed |
| Reduced motion: stolen tile, Memory strike | Fixed |
| 150% text | Tile spacing fixed; top bar partly |

**Astra's round-four report**

| Finding | Status |
|---|---|
| Repeated End turn | **Not fixed** (bug 1) |
| End turn during a Feed question | Fixed, by reading the code |
| Card previews and one shared projected HP | Regression tests pass; I did not re-create the original cases |
| Delayed Spark keepsakes | Fixed |
| Printed-cost wording | Partly (bug 3) |
| Any-card donors | Fixed, by reading the code |
| Rope Mother wording | Fixed ("Stars do not change") |
| Next contract order | Fixed, by reading the code |
| Reduced-motion throws | Fixed; timing at Fast speed not checked |
| Comparing two deck cards | Not checked |
| Text player counters | Mostly fixed (bug 5) |

## 5. What most hurts a first impression

1. **A lit End turn during the most dramatic moments.** A player who presses it during a boss change loses a whole turn they never saw.
2. **Rough brown halos on the island figures.** They are on the first screen after the title, next to otherwise excellent art.
3. **An uneven first region.** Many opening fights ask almost nothing, yet the bot's Maren dies there in about one voyage in three.

Fix End turn first, then Maren's first region. Those two matter most for the score.
