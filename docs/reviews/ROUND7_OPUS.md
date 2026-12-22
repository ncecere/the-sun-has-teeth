# Round seven review: The Sun Has Teeth (`d27365f`)

I'm the independent round seven reviewer. Most round-six findings are fixed. Three visible problems remain: two at 150% text, and one in fights with three enemies. The biggest balance problem is that three-enemy fights in the Orchard kill more often than that region's elites and boss.

**What I did**
- **Tests:** golden, rules, text, promises, save, run, cards, charts, voyages and meta all passed. So did `moves` at four sizes, `turns` for two bosses and one `flow` (mirror f2).
- **Simulator:** 400 careful-bot voyages, 80 per hero, on seeds 5000–5039 and 6000–6039.
- **By hand:** one full region with each of two heroes. Every damage forecast I checked matched what happened.
  - Vesper, Hanging Market: beat The Weather Seller in 9 turns, going from 60 to 46 of 60 HP.
  - Yew, Salt Roads: beat The City That Swims in 8 turns, going from 55 to 34 of 68 HP.
- **Pictures and sound:** I looked at the captures, strips and art sheets, and measured all 157 audio files.

**Bells:** I found none in the pictures I viewed or in a word search. The ringing check flagged none of the 86 effects.

**Not checked**
- The other `flow` checks and the controller checks.
- The thin section of the final theme.
- Gates, not deductions: human playtests, hardware, and nobody has listened to the audio.

## 1. Scores

| Category | Score | Reason |
|---|---|---|
| Gameplay depth | 9.2 | Ordering for Noon, spending the third tooth before a boss, and choosing not to feed (Fallow) were all real decisions. |
| Balance and pacing | 8.6 | Fight lengths are good, but Orchard trios are deadlier than its elites and boss, and heroes range from 39% to 80%. |
| Onboarding and clarity | 9.0 | The rules now say what really happens, and the lesson no longer goes quiet. |
| UI and usability | 8.8 | Forecasts are excellent, but in trios the lifted card hides the target's name and HP. |
| Art quality | 9.4 | The bosses, stages and card prints are striking and easy to read. |
| Art style consistency | 9.2 | Ink edges and palette hold together across characters, cards and maps. |
| Animation and feel | 9.1 | The theft sequence and boss changes read clearly; the crushing blow still hides its victim for about three frames. |
| Backgrounds and variety | 9.4 | Regions, shops and refuges are recognisable without labels. |
| Content variety | 9.2 | Five distinct heroes, with plenty of enemies, groups and events. |
| Writing | 9.3 | It is funny and specific, and the jokes land just before the choice. |
| Audio (measured) | 9.1 | Boss levels and the fullest mix (-1.48 dBFS) both match the claims. |
| Accessibility | 8.6 | At 150% text, the move you are stealing can vanish on both Salt Roads bosses, and the third tooth is hidden on the map. |

## 2. Smallest changes to reach 9

**Balance and pacing**
1. **Ease four groups** in `tools/content/formations.txt` or `balance.json`:
   - `pruner+glass_locust+soot_moth`: 20.6 HP lost on average, 5 deaths in 31.
   - `fruit_thief+grave_hen+soot_moth`: 16.1 HP, 5 deaths in 38.
   - `brass_mantis+gold_usher+page_of_suns`: 17.5 HP, 5 deaths in 20.
   - `moth_broker+toll_gull`: 18.0 HP, no deaths in 20, but it is a first-region pair.
2. **Mark three-enemy stops on the map and pay more for them.** They look like ordinary fights and pay the ordinary 17–23 gold ([run.gd:451](../../game/core/run.gd)).
3. **Raise Yew slightly and lower Maren slightly.** One lead for Yew is wasted Briar (bug 4).

| Region | Trio: HP lost / deaths | Elite | Boss |
|---|---|---|---|
| Orchard | 15.4 / 12.7% | 8.7 / 2.8% | 12.0 / 5.8% |
| Noon | 12.1 / 11.6% | 11.0 / 7.3% | 12.6 / 9.5% |
| Under | 12.3 / 18.4% | 9.4 / 12.7% | 12.6 / 4.3% |

**UI and usability**
1. **Keep the lifted card off the target's plate.** Raise it less, or move the plate up while the question is open (r7_100_feed).
2. **Collapse relics past the first row on the map.** From the sixth relic they spill onto the map art (r7c_100).

**Accessibility**
1. **Keep the Feed question clear of the stolen move at 150%.** Narrow the panel or slide the moves right in `propose()` ([combat.gd:835](../../game/ui/screens/combat.gd)).
2. **Test that state.** `c_moves` in `game/dev/check.gd` only checks layouts at rest, so it cannot catch this.
3. **Let the region cloth shrink.** [chart.gd:36](../../game/ui/screens/chart.gd) creates it with a minimum width of 700, so the later resize does nothing. Lower its `custom_minimum_size`.

## 3. Bugs and wrong statements

1. **High: the stolen move is hidden at 150% text.** At 1280x720, start The City That Swims and offer Riptide to Fang 9. The panel covers that move and its order number completely (capture).
   - It also covers part of the move for The Dry Fleet, The First Hunger, Debt Collector, Glasshouse Wolf and the Pruner trio.
   - There were no cases at 100%.
2. **Medium: the third Hunger tooth is still hidden on the map at 150%.** The brief says the cloth "leaves room for the teeth", but [big_chart_1280x720](../../tests/out/big_chart_1280x720.png) shows it does not. 1280x800 and 1600x900 have the same problem.
3. **Medium: the target's name and HP are hidden in trios.** At 100% or 150%, offer the centre card to the leftmost enemy. Sounding covers all of Pruner's name and nearly all of its HP bar.
4. **Low: Briar over 12 is lost without a word.** The cap is explained in Yew's passive and the glossary, but not when you play the card.
   - Against The City at 6 Briar, I played Overgrowth, Fallow+ and Plant. That should have reached 22 but stopped at 12, so 10 were wasted.
   - From the code, the game still shows thorns and plays the sound when nothing is added ([combat.gd:759](../../game/core/combat.gd)). Showing "12, full" would fix it.
5. **Low: the brief's win rates are wrong.** It says 47–65% by hero, while `QA.md` says 43–67%. My sample of voyages that beat the third boss, each about ±10 points:

   | Orrin | Sela | Yew | Vesper | Maren |
   |---|---|---|---|---|
   | 51% | 66% | 39% | 71% | 80% |

6. **Low: the save test count is out of date.** `QA.md` says about 1,170 checks; I got 1,011.
7. **Low: the relic counts look inconsistent.** The Codex says 79 and the store says 84. The difference is probably the five companions, which should be stated.
8. **Low: the text player still prints internal data,** such as `counters: wS 1, wF 1, phase 1`.
9. **Nits:**
   - `icon_surge.webp` is identical to `icon_fang.webp`. I didn't confirm the Surge one is ever shown.
   - `hit_vesper.ogg` peaks at +0.4 dBTP when oversampled.
   - A `.pyc` file is tracked in git.

**Where the maker disagrees**
- **Second forms:** I side with the maker. Both of mine lasted about four turns and felt complete.
- **Regional shops:** I side with the maker here too. The six keepers and their shelves already feel local.

## 4. Round-six findings

**OPUS report**

| Finding | Result |
|---|---|
| Overlapping moves in trios | **Fixed** at rest |
| Long question hides the hero's plate | **Fixed**, but the panel now covers the stolen move |
| Cloth over the third tooth | **Not fixed** |
| Notice over the Merchant label | **Fixed** |
| Boss loudness and build check | **Fixed** (+0.7 to +1.5 dB) |
| Moves in groups at 150% | **Fixed** at rest |
| Enemy names behind the hand | **Fixed** at rest; the lifted card still covers one |
| Crushing blow too large | **Partly**: HP bar clear, victim still covered |
| Soft opening fights | **Partly**: Splinter Ray now costs 2.55 HP, but 47% of openers cost the bot nothing |
| Store pictures and press claim | **Fixed** |
| First lesson goes quiet | **Fixed** |
| Labels over numbers | **Fixed** |
| Forecast marker through the HP digits | **Fixed** |
| Raw data in the text player | **Partly** |

**ASTRA report**

| Finding | Result |
|---|---|
| Rules change silently on resume | **Fixed** |
| Lit End turn ignores a click | **Fixed** |
| Noon overstates multi-hit damage | **Fixed**, confirmed in play |
| False last-Fang warning | **Fixed**, from reading the code |
| Play counts and donor help | **Fixed**, from reading the code |
| Two Lens Bearer pairs | **Probably fixed**: 14.0 and 7.0 HP, but only 2 and 5 fights |
| Splinter Ray too soft | **Fixed** |
| Notices over controls | **Fixed** |
| Live plate during large-print Feed | **Partly**: plate details return, but the stolen move can be hidden |
| Neighbouring cards unreadable | **Fixed** |
| Fullest mix overloads | **Fixed** |
| Builder ignores unknown balance keys | **Fixed** |
| Store images | **Fixed** |
| Thin section of the final theme | **Not rechecked** |

## 5. What most hurts a first impression

1. **At large print, the first boss hides the key move.** On the Salt Roads, the question asks about a move the player can no longer see.
2. **The second region springs a trap.** A stop marked "Fight" can be deadlier than the boss, for ordinary pay.
3. **The opening is still gentle.** I lost 0 HP in both of my first fights. That suits teaching, but the danger behind the hook arrives late.

**Housekeeping:** my audio script created one stray `.pyc` in the repository's `tools/__pycache__`. I deleted it, and `git status` is clean. My extra probes and `r7` captures exist only in my scratch copy, which may be cleared.
