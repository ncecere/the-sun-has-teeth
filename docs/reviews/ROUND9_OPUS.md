# Round nine review: The Sun Has Teeth, HEAD 3accb4e

I changed nothing in the repository. All work was done in a scratch copy.

**What I did**
- **Checks:** ran `tools/test.sh` and all 16 parts of `tools/check.sh`. Everything passed.
- **Play:** one full region each with Vesper (seed r9ash) and Yew (seed r9oak), using the text player.
- **Simulator:** 640 voyages, 128 per hero, on seeds 9000–9127.
- **Audio and pictures:** measured all 157 sounds and looked at the pictures and motion strips myself.

**Bells:** none found in any picture I viewed or in a word search. By measurement, no effect holds a steady tone longer than 0.19 s.

## 1. Scores

| Category | Score | Reason |
|---|---|---|
| Gameplay depth | 9.4 | Feed, Memory and Hunger made real decisions almost every turn. Vesper killed the Dry Fleet with exactly 38 damage by ordering Orbit correctly. |
| Balance and pacing | **8.8** | Bosses, elites and pay are well judged. One region 3 trio still ends 27% of the voyages that meet it, hero win rates spread by 19.5 points, and the first fight costs almost nothing. |
| Onboarding and clarity | 9.1 | The lessons are short and the Feed question states cost, source and outcome. Four relics still use jargon. |
| UI and usability | 9.0 | Targets, long names and the Feed panel now hold at 150%. A wrong forecast flashes after every End turn. |
| Art quality | 9.4 | Heroes, bosses and changed boss forms are at commercial level. |
| Art style consistency | 9.3 | One hand throughout, from cards and chart to shops and endings. |
| Animation and feel | 9.1 | Distinct wind-up, strike and follow-through paintings, plus card flight. It is held-pose motion, not full animation. |
| Backgrounds and variety | 9.4 | Regions, hours, shops and refuges are all clearly different places. |
| Content variety | 9.2 | 238 cards, five heroes who play differently, and enemies with their own rules. |
| Writing | 9.3 | Dry, specific and funny; the seven stories I read are excellent. |
| Audio (measured) | 9.1 | 71 music pieces and 86 effects, none clipping. The highest peak is −1.03 dB (`hit_vesper`). Nobody has listened to it; that is a gate, not a deduction. |
| Accessibility | 9.0 | Large print, high contrast, pad and keyboard all work. Rule names under the moves are weak on pale backgrounds. |

## 2. What would bring balance and pacing to 9

It is the only category under 9.

1. **Soften Page of Suns + Starved Comet + Gold Usher.** It costs 15.8 HP on average and ended 6 of 22 voyages. Lower one opening attack or swap one member. The same applies to:
   - Moon Calf + Candle Thief: 17.6 HP, 5 of 14 ended.
   - Lens Bearer + Starved Comet: 5 ended, 16%.
2. **Lift Yew and re-measure on new seeds.** The win rates below have a margin of about ±8 points each. They do not prove that "within eleven points" is false, but they do not reproduce it. Yew is lowest.

| Hero | Cleared region 1 | Beat the third boss | Beat the First Hunger |
|---|---|---|---|
| Orrin | 95% | 71.1% | 57% |
| Sela | 96% | 64.8% | 50% |
| Yew | 98% | 59.4% | 54% |
| Vesper | 98% | 76.6% | 61% |
| Maren | 89% | 78.9% | 58% |

3. **Give the first fight a small price.** Mean loss is 0.45–1.32 HP, and 59–85% of first fights cost nothing. Aim for 2–3 HP in `tools/content/`.
4. **Move Knife Monger + Toll Gull off the forced early stop, or lower its first turn.** It showed 27 damage on turn 1 when my hand held no Shell, and I fell from 47 to 29. In the simulator it averaged 15.0 HP, though none of its 10 fights ended a voyage.

Pairs in the Night Underneath are also worth watching: they end 10.8% of voyages, more than that region's elites at 4.3%.

## 3. Bugs and wrong statements

**Worth fixing before release**

1. **A false forecast flashes after End turn.**
   - *Repro:* start the Tithe Crab fight, press End turn and watch the hero plate for about 110 ms. The real cost is 8 but it shows −11. Kelp Hound costs 18 and shows −21.
   - *Worst case:* at 10 HP against the crab you survive with 2, yet it flashes "End turn: you die".
   - *Evidence:* frames 1–2 of `strip_foe_tithe_crab.jpg`.
   - *Cause:* `submit()` ([combat.gd:1040](../../game/ui/screens/combat.gd)) calls `cancel(false)`, which refreshes the plate on the already advanced state. `_run_queue()` only sets `playing = true` afterwards, at line 1080.
   - *Fix:* set `playing` first, or skip the forecast in that refresh. This should also stop the plate running ahead of the tiles after a card (`strip_move_puller`).
2. **The lead store picture shows an old boss.** `store/screens/01_steal.jpg` shows The City That Swims at 126 maximum HP; the game's boss has 138. The source is `tests/fixtures/trailer.json`. Check the trailer too, as it probably uses the same state.
3. **Self-inflicted costs are not all named.** Red Wreath and Salted Wound log "The wound opens" instead of the relic or card ([core/combat.gd:582](../../game/core/combat.gd)). This contradicts the brief's claim that every cost names its source.
4. **Four relics still use rulebook wording**, in `tools/content/relics.txt`:
   - Red Thread: "after the initial reset"
   - Lopsided Sky: "after resolution"
   - Shed Tooth: "first third-feed penalty"; everywhere else this is "the sun's bite"
   - Green Flash: "if legal"

**Small**

5. The text player says "bites for 6" with Long Table, where the game correctly shows 5 for the bite and 1 for Long Table ([play.gd:114](../../tools/play.gd)). It also says "1 coins held" (line 103).
6. `docs/QA.md:18` says the check "kills and reopens the game at each save". It reloads within the same process. The hero win table there also predates the new balance.
7. On the raised card, the damage preview "−6" sits on the edge of the card's title (`r9_select_last_1280x720.png`, my capture).
8. With two enemies at 150%, the Pruner's plate covers the top of the neighbouring card's name, "Both Sides of the Pier" (`r9_select_pair_150_1280x720.png`, my capture).
9. Rule names under the moves are thin gold text with no plate, and are hard to read on stone or tan (`bond_trio_1600x900.png`). A dark plate would fix it.
10. "With the calm of someone who…" appears in both The Whale's Dentist and Overdue.

## 4. Round-eight findings

**First reviewer (ROUND8_OPUS.md)**

| Finding | Status |
|---|---|
| Raised card hides the target's health | Fixed. The body is still partly covered, by design. |
| Card totals in codex and store | Fixed: 238 |
| Controller focus gaps | Partly: 2 frames on reward, 1 on heroes, with no lockout |
| Raw data in the text player | Mostly fixed; see bug 5 |
| "Together" shown with one enemy | Fixed |
| Fragile turns test | Fixed; it passed |
| Stitches over the 7 in the store picture | Fixed |
| Offered card smaller than its neighbours | Fixed |
| Hover and selection missing from the moves check | Fixed |
| Hot enemy groups | Partly. Shard Stag groups improved; Quill Boar + Blot Toad still costs 13.9 HP. |
| Gentle opening | Partly: slightly harder, still soft |

**Second reviewer (ROUND8_ASTRA.md)**

| Finding | Status |
|---|---|
| New voyage over an unsaved ending | Fixed; every way to start a voyage now goes through the guard |
| Old-version voyage lost | Fixed; it is renamed and kept |
| Plate hidden during selection | Fixed |
| Long title in the Feed question | Fixed |
| Test coverage of long names and all rows | Partly; I did not verify trios with a lurker |
| Focus loss during reward | Partly, as above |
| Wrong source for HP loss | Partly. The Feed question is right; bugs 3 and 5 remain. |
| Ninth Wave wording | Fixed |
| Ambush pay | Fixed; it never pays less than a trio |
| Text player states and flags | Mostly fixed |
| QA wording | Not fixed; see bug 6 |
| Orchard outliers | Fixed or improved |
| Page + Comet + Usher | Not fixed: 27% ended |
| Lens Bearer + Gold Usher | Not fixed: 3 of 27 ended |
| Hero spread | Not confirmed: 19.5 points on new seeds |
| Duplicate icons | Fixed |
| "Save again" should take focus first | Not done; harmless, because sailing is blocked until the save is safe |
| Exit warnings | I did not check these |

## 5. What most hurts a first impression

1. **The false forecast on the first End turn.** The game's main promise is that its numbers are true, and this breaks it at the first press.
2. **A first fight with no stakes.** The opening film promises a deadly rescue, then most players lose nothing.
3. **The crab is half hidden in the first fight.** Its health is now readable, but raising the right-hand card still covers much of the first monster (`ask_100_hover_1600x900.png`).

**Not covered:** Windows, Linux and Steam Deck, listening to the audio, human playtests, higher ranks and the backup copy of saves.
