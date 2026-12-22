# Round 8 independent review: The Sun Has Teeth

Reviewed `build/full-game` at `bad99a2`. All work was done in a copy at `g`; the repository is unchanged.

**Verdict:** ten of twelve categories are at 9 or above. UI and accessibility fall just short, and for the same reason. The Feed question is now clear of the enemies, but a card you merely hover or select still covers them.

## 1. Scores

| Category | Score | Reason |
|---|---|---|
| Gameplay depth | 9.3 | Feeding is a real choice every turn. I often gained by not feeding, by taking a bite on purpose, or by feeding a debt card. |
| Balance and pacing | 9.0 | Trios now cost less than elites. A few groups still spike and the first region is soft. |
| Onboarding and clarity | 9.0 | The tutorial and forecasts are honest: every text-player forecast I relied on came true. The first fight's selected card can hide the target. |
| UI and usability | 8.7 | A hovered card covered part of an enemy plate in 125 of 125 groups tested. |
| Art quality | 9.4 | Strong figures and all 13 changed boss forms, with no weak sheet among those I viewed. |
| Art style consistency | 9.3 | One hand across title, fights, shops, chart and store pictures. |
| Animation and feel | 9.1 | Distinct strikes. The crushing blow now hides its victim for only about 1–3 frames. Judged from frame strips. |
| Backgrounds and variety | 9.4 | Regions, shops and refuges are clearly different places. |
| Content variety | 9.2 | 238 cards, 84 relics, 67 enemies, 61 stories and five heroes that play differently. |
| Writing | 9.4 | Dry, specific and consistent, and it is also clear as rules text. |
| Audio (measured) | 9.1 | 71 music and 86 effect files. The highest true peaks are -1.40 and -1.21 dBFS. Not listened to. |
| Accessibility | 8.9 | Large print, controller focus and warnings are good. The covering problem is worst at 150%. |

## 2. What would bring the two low categories to 9

**UI and usability (8.7)**
1. In `game/ui/screens/combat.gd`, `_fan()` (about lines 582–640), `_under_plates` runs only while aiming or offering. Apply it to hovered and selected cards too, with a readable minimum size. If that makes them too small, slide the card sideways instead.
   - Evidence: `r8_100_hover_last_1600x900.png`, `r8_100_select_last_1600x900.png`, `r8_150_select_trio_1280x720.png`.
2. Add hover and selected states to the `moves` check in `game/dev/check.gd`. It currently tests only the Feed question, so it passes while this fault exists.

**Accessibility (8.9)**
1. The same fix at 150%, where the overlap reaches 88 px against 74 px at 100%. Evidence: `r8_150_select_last_1280x720.png`.
2. Keep the offered card's print at least as large as its neighbours'. About half of offered cards are drawn at roughly 0.8 scale, so the card being decided on can be the hardest to read. Evidence: `ask_150_trio`.

My captures are in ``.

## 3. Bugs and wrong statements

1. **Raised card hides the target (main finding).** Start a new voyage and meet the Tithe Crab. Hover or select the rightmost card. The enemy's name, HP and damage preview disappear behind it. In a trio, selecting the centre card hides the Pruner's whole plate and figure. This is an older fault, not a regression.
2. **Card totals disagree.** The Codex cards tab counts toward 240, while the README and store copy say 238. The Codex includes the Shard and Milk Molar tokens. Skip tokens in `codex.gd` (about line 167).
3. **Controller focus.** `check.sh "pad one"` passes but still logs two frames on the rewards screen with nothing focused.
4. **Text player only.**
   - It prints raw data such as `cling 1`, `hurt` and `power 2` as "counters".
   - It keeps showing "Together: Roped Together" with one enemy left.
5. **Fragile test.** `turns the_last_shadow` failed 1 of 3,094 once, on a 230 ms timing, while six processes ran. It passed 3 of 3 alone. I do not count it as a game bug.
6. **Store picture nit.** In `store/screens/01_steal.jpg`, the stitched lock marks cross the "7".

**Bells:** none found in a word search or in the pictures I viewed, and no effect measured like one. "Toll Gull" refers to a fee. The longest steady tones to check by ear are `salt_melody` (3.04 s at 592 Hz) and `market_melody` (2.76 s at 549 Hz).

## 4. Round-seven findings

**Opus**

| Finding | Status |
|---|---|
| Stolen move hidden at 150% | Fixed: 0 overlaps in four runs of 2,720 questions |
| Plate hidden during Feed | Fixed for Feed; not for hover or select |
| Chart tooth behind the cloth; relic overflow | Fixed |
| Trios too dear and underpaid | Fixed; a few groups remain dear (below) |
| ×3 label on the chart | Fixed in code; I saw only ×2 on screen |
| Briar cap not announced | Fixed in code; not seen on screen |
| Brief's win rates, save count, relic count | Fixed; the card count is now the odd one out |
| Text player raw data | Partly |
| `hit_vesper` peak; tracked `.pyc` | Fixed (peak now -1.23 dBFS) |
| Hero win-rate spread | Partly; within noise, with Yew lowest |
| Gentle opening | Not changed, by the maker's choice |
| `icon_surge` duplicate | Not verified |

**Astra**

| Finding | Status |
|---|---|
| Finished voyage lost on a failed save; unsafe archive move | Fixed: code read, `saves breakwater` passes 232 |
| Plates under the raised donor card | Fixed for Feed; not for hover or select |
| Harvest Supper and Parallax wording | Fixed |
| False last-Fang warning; End turn count | Fixed, by code reading |
| Gold Usher's roped-off move | "Roped off" tag seen in code; tooltip not verified |
| Feed panel at 150%; Briar in the question | Fixed |
| Controller focus | Mostly fixed (see bug 3) |
| Pruner trio | Fixed |
| Lens Bearer groups | Partly: its pairs are fine, but its trio ended 3 of 11 voyages |
| Grave Hen ambushes | Not isolated |
| Glass Locust Shell | Fixed |

## 5. What most hurts a first impression

1. In the very first fight, raising the right-hand card covers the crab's health and the damage preview.
2. The opening asks little. 66% of the bot's first fights cost no HP. My own two first fights also cost none.
3. At the key moment, the card offered to the sun can be smaller than the cards you are not using.

## Evidence

**Play.** I finished the Salt Roads with two heroes.

| Hero | Seed | Boss | Turns | HP at the end |
|---|---|---|---|---|
| Maren | `r8ropes` | The Dry Fleet | 5 | 60/76 |
| Sela | `r8teeth` | The City That Swims | 7 | 51/66 |

**Simulator.** 480 careful-bot voyages at rank 0, 96 per hero. Win rates carry about ±10 points.

| Hero | Beat third boss | Beat First Hunger |
|---|---|---|
| Orrin | 60% | 52% |
| Sela | 68% | 50% |
| Yew | 51% | 43% |
| Vesper | 76% | 68% |
| Maren | 77% | 59% |

| Fight | HP lost | Voyages ended |
|---|---|---|
| Region 2 trio | 9.1 | 4.7% |
| Region 2 elite | 9.3 | 3.6% |
| Region 3 trio | 9.8 | 6.7% |
| Region 3 elite | 10.4 | 8.5% |

The maker's trio claim broadly holds. These groups still run hot, on small samples:

| Group | HP lost | Deaths |
|---|---|---|
| `shard_stag+soot_moth+fruit_thief` | 14.6 | 6 of 33 |
| `star_louse+moon_calf` | 17.1 | 4 of 14 |
| `quill_boar+blot_toad` | 16.6 | 1 of 15 |

**Tests.** These all passed: `tools/test.sh`, `moves` at both print sizes (22,183 each), `meta`, `saves breakwater`, two `flow` runs and `pad one`.

**Not checked**
- The cards, charts and voyages test groups.
- `moves` at 1280x800 and 2560x1080.
- `saves puller`.
- Boss loudness and full-mix claims.

**Gates, not deductions:** human playtests, Windows, Linux and Deck hardware, and a listening pass.
