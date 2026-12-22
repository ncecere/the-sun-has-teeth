# Round six review: The Sun Has Teeth

**Not a 9 in every category yet.** Nine of the twelve reach 9 and three fall short: UI, audio and accessibility. The new problem that matters most is in three-enemy fights, where some enemy moves sit hidden behind others for the whole fight.

**What I did** (commit `25671b6`; nothing in the repository was changed, and all runs were in a copy)
- **Tests, all passing:** golden 39, rules 352, text 1892, promises 1039, cards 45,304, run 2508, save 1217, charts 10,000 and voyages 23. The `check.sh` flows for End turn on three bosses, a Maren voyage and the controller also pass. I did not run the other `check.sh` flows.
- **Simulator:** 320 careful-bot voyages, 64 per hero, seeds 900–963.
- **By hand, one full region each:**
  - Sela on the Salt Roads (seed `opussix`) beat the Dry Fleet in 6 turns and finished at 40/66 HP.
  - Vesper in the Hanging Market (seed `rsix3`) beat the Debt Collector in 6 turns and finished at 42/60 HP.
  - The forecasts I followed matched what happened.
- **Pictures and sound:** I looked at most captures, strips and contact sheets, and measured the audio from the decoded files.

## 1. Scores

| Category | Score | Reason |
|---|---:|---|
| Gameplay depth | 9.2 | Killing the crab to cancel the hound's bite, or using The Word for Tomorrow to play a stolen hit the same turn, are real puzzles. |
| Balance and pacing | 9.0 | All heroes clear region one 95–98% of the time and fight lengths are right, but 43% of opening solo fights still cost the bot nothing. |
| Onboarding and clarity | 9.0 | The first lesson adds up, defeat advice is now honest and forecasts are reliable. |
| UI and usability | 8.5 | End turn is fixed and the Feed panel is better, but 7 of 16 authored trios hide part of an enemy's moves. |
| Art quality | 9.4 | Creatures, bosses, shops and endings stand with the best in the genre. |
| Art style consistency | 9.2 | The island figures now have a clean ink edge, and effects belong to the same print world. |
| Animation and feel | 9.0 | Wind-ups, thefts and boss changes read well; the crush burst still hides its victim. |
| Backgrounds and variety | 9.4 | Regions, shops, refuges and boss stages are all distinct. |
| Content variety | 9.1 | Five different hero economies, 238 cards, 84 relics, 67 enemies, 61 stories and 25 contracts. |
| Writing | 9.3 | Dry, brief and odd in the right way: "They're only rehearsing where it was." |
| Audio (measured only) | 8.9 | Peaks and dynamics are fixed, but Market and Orchard bosses are still quieter than those regions' fights. |
| Accessibility | 8.9 | Large print is much better, but at 150% it hides moves in two pairs and slides enemy names under the hand. |

## 2. Smallest changes to reach 9

**UI and usability (8.5)**
1. **Fix the overlapping moves** (bug 1).
   - In `_place_tiles()`, `game/ui/screens/combat.gd:454`, move the later enemies' tiles along when the first group is pushed clear of the Hunger teeth. Or place that first group below the teeth.
   - Add a test that lays out every authored formation at 100% and 150% text and fails on any overlap.
2. **Keep the hero's name and HP visible during a long Feed question** (`bond_feed_1600x900`). The panel currently covers the whole plate.
3. **Move the red region banner and the achievement toast** in `big_chart_1280x720`. They cover the third Hunger tooth and the "Merchant" label.

**Audio (8.9)**
1. **Correct boss loudness.** Lower the Market fight tune by about 2 dB and Orchard by about 1 dB, or raise their bosses. The settings are `TUNE_DB` and `BOSS_UP`, `tools/build_audio.py:148-151`.
2. **Fail the build if a boss's first form is quieter than its region's fight.** The comment on line 151 promises this, but it isn't true.

**Accessibility (8.9)**
1. **Apply the same tile fix at 150% text.** It also affects `blot_toad` + `envelope_bat`, `reed_ferryman` + `envelope_bat`, and the trio `glass_locust` + `fruit_thief` + `soot_moth`.
2. **Keep the enemy's name above the hand** in `big_fight_b_1280x720` and `big_fight_c_1280x720`.
3. **Shorten the Feed panel at 150%** so some of the hero shows (`big_fight_c_1280x720`, `big_long_feed_1280x720`).

**Optional polish in categories already at 9**
- **Animation:** shrink `mark_crush` (`game/ui/fx.gd:446`, drawn at 2.3 times size). It covers the victim for about four frames in `strip_calm_melee`, and the HP bar too in `strip_kill_and_reward`.
- **Balance:** the softest opening solos are Splinter Ray (1.0 HP lost on average), Kelp Hound (1.7) and Knife Monger (1.9).

## 3. Bugs and wrong statements

1. **High: enemy moves hidden in trios.** Measured at 1600x900 and 100% text, at rest, on every turn:

   | Trio | Overlap (px on the 1920 canvas) |
   |---|---:|
   | bark_witch + pruner + glass_locust | 123 |
   | pruner + glass_locust + soot_moth | 111 |
   | coal_angel + well_keeper + candle_thief | 61 |
   | lens_bearer + dark_matron + brass_mantis | 38 |
   | candle_thief + star_louse + blind_cartographer | 33 |
   | brass_mantis + gold_usher + page_of_suns | 12 |
   | shard_stag + soot_moth + fruit_thief | 9 |

   - In the worst case the Bark Witch's second move is completely covered, and rule names run together as "Last WorTidy Rows".
   - To see it, open the delivered `lay_trio_1600x900.png`, or start any fight in the table.
2. **Medium: the store pictures were not retaken.**
   - `store/screens` was last committed at 04:34, before the change to the scene at 05:51.
   - `01_steal.jpg` still shows Orrin at 4 HP with "0 HP left" both with and without the Feed, so the theft saves nobody.
   - Running `tools/shots.sh --size=1920x1080 store` gives the right picture: 0 HP left without the Feed, 5 HP with it. It only needs exporting.
3. **Low: a wrong press claim.** `docs/store/PRESS.md` says all eight pictures are "real moments from recorded voyages". The first comes from the trailer fixture with its HP set by hand, and the second is a fight set up for the picture.
4. **Medium: "bosses are 1 to 2 dB above their region's fights" is false in two regions.**

   | Region | Boss first forms against the ordinary fight tune |
   |---|---:|
   | Market | -1.0 to -1.1 dB |
   | Orchard | -0.1 to -0.2 dB |
   | Sun | +0.8 dB |
   | Salt, Noon, Under | +1.0 to +1.3 dB |
   | Marsh | +2.3 to +2.4 dB |

5. **Low: the first lesson goes quiet after one natural move.** If a new player attacks first, without feeding or guarding, no hint branch matches (`combat.gd:2016-2028`). I found this by reading the code, not by playing it.
6. **Low: labels still cover numbers.** "Insomnia" lands on "+3" in `strip_foe_sleepless` and "Witness fee" on "+2" in `strip_guard_ink_bailiff`. Guard gains sit partly behind the shell fan in `strip_foe_toll_gull`.
7. **Low: the HP forecast marker runs through the HP digits** when the loss is near half.
8. **Low: the text player still prints raw data,** such as `Owed next turn: { "spark": 1 }  []` and `counters: hurt, half true`.

**No bells found** in pictures, words or measurements. "Toll Gull" is only a name for a fee collector. The steadiest tones in the music last 1.2–1.4 s near 700–730 Hz in `sun_byway`, `market_melody` and `under_byway`. They measure as held lead notes, but a person should listen to them.

## 4. Round-five findings

**Both reports**

| Finding | Status |
|---|---|
| End turn could end an unseen turn | Fixed; pressing it every frame on three bosses passes |
| Maren dying in region one | Fixed; she clears it 96% of the time |
| Soft opening solos | Partly; free fights down from about 58% to 43% |
| Feed panel covers the hero | Partly; clear at normal length, not when long or at 150% |
| `block.ogg` over full scale, encoded files unchecked | Fixed; the loudest effect is -1.2 dBFS |
| "Costs 0" Memory wording | Fixed |

**Opus report**

| Finding | Status |
|---|---|
| "+5" reading as "+55" | Fixed |
| Numbers under labels | Partly (bug 6) |
| End turn lit while a card resolves | Partly; it dims to amber, not grey |
| Bosses quieter than fights | Partly; Market and Orchard remain |
| Narrow elite dynamics | Fixed; now about 4.7–6.2 dB |
| Large print: top bars, hero tabs, full hand | Fixed |
| "Meet everyone" button | Fixed at 150%, though small at 100% (`heroes_new_1600x900`) |
| Island halos | Fixed |
| Codex focus | Fixed |
| Missing `tut_a` and `tut_b` | Fixed |
| Text player output | Partly (bug 8) |
| Unsent Letter deaths | Not checked separately |

**Astra report**

| Finding | Status |
|---|---|
| Defeat advice recommending a lethal line | Fixed; I reran the original case |
| "If you feed: +2 HP" wording | Fixed, by reading the code |
| Wild-donor tip | Fixed |
| First theft explained even after a play | Fixed, by reading the code |
| Ignored balance rows | Results are consistent with a fix: Auctioneer now costs 5.5 HP and Keel Eater 7.4. I did not trace the builder. |
| No deaths at the second opening elite | Improved; 1 death in 172, average cost 7.6 HP |
| Memory slot hidden at 150% | Fixed |
| Offered card hidden by its neighbours | Fixed |
| QA claim about steady high tones | Fixed; the claim is gone and the builder lists suspects |
| Final theme's thin passage too loud | Not rechecked bar by bar; overall contrast is wider |

**Other claims checked**
- The bot's third-boss wins were Orrin 54%, Sela 62%, Yew 54%, Vesper 64% and Maren 76%. The first four are close to the stated figures. Maren's is above the stated 65%, but 64 voyages is too few to call it wrong.
- The last-Fang warning is present in the code.

## 5. What most hurts a first impression

1. **The first store picture is the old one.** The game's hook is a theft that saves your life, and the picture shows one that doesn't.
2. **Trio fights look broken.** They come in regions two and three, just when a player has learned to trust the move tiles.
3. **A gentle opening.** My attentive play lost 0 to 5 HP in each opening solo, so the threat behind the hook arrives late.

**Still needed before release, not counted against any score:** human playtests, a person listening to the audio, and tests on Windows, Linux and Steam Deck.
