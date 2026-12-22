# The Sun Has Teeth · Round 9 · 3accb4e

**Nine of twelve categories reach 9.0.** I would keep the theft system, the regional paintings and the length of the transformations. The most important correction is to restore the save boundary between builds. I loaded the very same map save in two builds and got different attacks without any warning.

## Scores

| Category | /10 | Reason |
|---|---:|---|
| Gameplay depth | 9.4 | Orbit timing let me leave Fang 18 alone without taking damage, while Yew could turn an unpaid debt into both a cancellation and setup for the next turn. |
| Balance and pacing | 8.8 | The ordinary, elite and boss lengths work well, but two ordinary trios still take about five more HP than comparable groups. |
| Onboarding and clarity | 8.9 | The normal Crab line teaches the arithmetic well, but playing before stealing can elicit an impossible instruction. |
| UI and usability | 8.7 | The hand, target plates and Feed comparisons now work together, but Continue silently applies different rules to a saved voyage. |
| Art quality | 9.4 | The Glass Locust’s translucent wing panels, the City’s beacon and the tiny teeth tied into Payment Plan reward close inspection. |
| Art style consistency | 9.3 | The same ink edges, grain, cloth and carved shapes carry from the capsule to the map, battles, cards and endings. |
| Animation and feel | 9.1 | The backswing, tool release, impact and recovery read clearly in strips, with a particularly effective sinking and resurfacing City. |
| Backgrounds and variety | 9.4 | The suspended Market, inverted caverns, paper boats and six different refuges give even quiet stops a regional identity. |
| Content variety | 9.2 | Five distinct hero economies, 238 deck cards, 84 relics, 67 enemies, 58 formations, 61 events and 25 contracts sustain different runs. |
| Writing | 9.3 | The choir rehearsing a sold tune and a corpse settling for being remembered as tall land in a few lines and make the subsequent choices matter. |
| Audio, measured | 9.1 | The decoded stems have headroom, all 13 boss entrances rise above their regions and the effects have multiple attack takes. |
| Accessibility | 9.0 | Large-print decisions stay legible across the stress cases, with redundant suit cues, remapping and reduced motion, though reward focus still briefly drops. |

## Changes to reach 9 and reproductions

### UI and usability

1. **High · A round-eight voyage silently changes rules.** In bad99a2 create a rank-zero Yew voyage with seed `r9hedge`, secret enabled, and save before the first travel. Open that slot in 3accb4e. There is no warning or archive. Travel to Ink Bailiff. The old build shows Shell 5 and Star 2. The new one shows Fang 8 and Star 2. I used separate Godot processes, Store.save and App.load_slot. The save says content 5 in both. See old result and new result. This is a change to future draws of enemy moves, with no evidence that a currently visible tile is rewritten on load.
   
   [db.gd:4](../../game/core/db.gd) still says 5. [rules.json:3](../../tests/fixtures/rules.json) replaced the old v5 stamp `8c2b9032447415faaf10fec88e20ea9d` with `fea3a86019098c29444d7642eaf287a9`. Restore the old stamp, issue a new version and regenerate the replays. Make [suite.gd:783](../../tests/suite.gd) reject a different stamp for an existing key even when stamping is requested. Include a genuine v5 fixture whose expected result is a warning and archive. The current 913 save assertions pass with the overwritten stamp.
2. **Low · Recovery focus.** On a loss with the profile write blocked, the summary still offers Sail again as first focus via [end.gd:190](../../game/ui/screens/end.gd). The new refusal protects the data. Give Save again first focus until the retry succeeds. On a separate test, a directory at `run.v1.json.bak` let the primary rename succeed before the backup failed. The warning said the voyage was left in place although only the backup remained there. Retry preserved both after the directory was removed. Report a pending backup move or move it first in [store.gd:74](../../game/app/store.gd).

### Onboarding and clarity

1. **Medium · The first lesson asks you to spend zero Spark.** Begin voyage, play Brace, Riptide and Milk Tooth, then Feed Sounding to Fang 8. Only Salt Wall remains, costing one, with zero Spark. The hint reads “Now spend your Spark on the cards you kept.” Reproduced on the combat screen. In [combat.gd:2156](../../game/ui/screens/combat.gd), an empty suggested line can mean either no play or a draw the coach declined to evaluate. Check for legal plays before writing the fallback. With none, explain the remaining Shell 4 and prompt End turn. If only Milk Tooth is legal, mention its zero cost and draw. Test both orders.
2. **Low · The opening clip makes the price easy to miss.** In [open_10](../../tests/out/open_10_1600x900.png) through [open_14](../../tests/out/open_14_1600x900.png), the theft reads clearly. [intro.gd:109](../../game/ui/screens/intro.gd) sends Sounding from the hero to the sun in 0.42 seconds, shrinking it as it goes. Briefly show a hand losing that Fang and leave a tooth lit on the same beat. Keep the quiet opener and the instant skip.

### Balance and pacing

Across 900 rank-zero smart voyages on seeds 8100–8279, I recorded entry HP, Hunger, stop, region and ambush status in a temporary copy. A match here means the same region number, group size and entry Hunger, another ordinary formation within five HP and one stop, excluding ambushes. I averaged each encounter’s controls before averaging encounters. Heroes and deck strength can still differ, and several heroes can share a seed. These comparisons guide tuning.

- [formations.txt:26](../../tools/content/formations.txt) · Shard Stag, Soot Moth and Fruit Thief cost 14.20 HP with 6 deaths in 44 encounters on 12 seeds. Survivors lost 13.7. Among 41 matched entries the cost was 14.37 versus 9.02. A new rope helps, but Moth starts with two Fangs that both scale with Hunger.
- [formations.txt:49](../../tools/content/formations.txt) · Page of Suns, Starved Comet and Gold Usher cost 13.51 HP with 6 deaths in 49 on 18 seeds. Survivors lost 12.9. Among 48 matched entries the cost was 13.56 versus 7.83. All six deaths occurred at stop 4 on three seeds. The Usher’s first move is protected just when Comet also opens with two Fangs.

**The two changes I would ship to testing, in priority order**

1. At [formations.txt:49](../../tools/content/formations.txt), switch only the Page trio from nerve to rope. On the same 49 entries this moved mean cost from 13.51 to 10.08 HP and deaths from six to four. Changing Usher’s row instead went further, to 8.12 HP, with the same four deaths.
2. In [foe_setup](../../game/core/run.gd), keep the Stag trio’s rope and give Soot Moth row zero only in this formation. Mean cost fell from 14.20 to 11.11 HP and deaths from six to five. Restoring nerve made it worse at 17.36 HP and seven deaths. Use the same setup for the chart and combat.

I forked 108 encounters at the first decision in a temporary copy. All unmodified forks reproduced both HP cost and outcome. The 15 Louse and Calf encounters were too few for another recommendation. Changing Calf to row zero cut cost to 6.13 with zero deaths. Check the two proposed changes on fresh seeds before committing them. Inputs · Replay code · Results in order of original, bond swap, second foe row zero, last foe row zero

## Play and verification

I played both first regions through the numbered text player, including an ambush, elite and boss in each. Neither was scripted. I replayed all 284 accepted commands, including the short follow-up in region two, against fresh saves. Both final files matched byte for byte.

| Hero | Region | Fights / turns | Feeds / Memories / bites | Boss | HP before and after boss, before healing |
|---|---|---:|---:|---|---|
| Vesper, r9eclipse | Hanging Market | 5 / 23 | 15 / 11 / 5 | Weather Seller, 6 turns, 3 transformed | 54 → 40 of 60 |
| Yew, r9hedge | Salt Roads | 4 / 17 | 14 / 13 / 4 | City That Swims, 6 turns, 2 transformed | 54 → 51 of 68 |

Vesper used Fog to trade a zero-cost Star for a small Shell. On the next turn, Night Shawl, Sounding, Moon Hook in Dark, the Shell Memory and a second Sounding in Noon got through Fang 18 for zero HP without lighting tooth three. Later I paid the bite to bank a finisher. With Yew I fed the Unpaid Bill to Rope Mother’s first Fang. Her own second Fang collapsed, the bond softened the Widow, and the Widow’s stolen hit helped finish the Mother. At the City, stealing Shell, Star, Fang in order earned the eight Guard. Dawn Raid+ hit twice after a Memory on consecutive turns. I healed four with Poultice on the kill turn.

| Hero | Cleared first region | Beat third boss | Beat First Hunger |
|---|---:|---:|---:|
| Orrin | 96.7% | 65.6% | 56.7% |
| Sela | 99.4% | 69.4% | 51.7% |
| Yew | 98.3% | 60.6% | 51.7% |
| Vesper | 98.3% | 75.0% | 62.8% |
| Maren | 88.3% | 72.2% | 54.4% |

The third-boss spread was 14.4 points on these seeds, down from 18.8 using round eight’s rounded results. Eleven is plausible for the maker’s different batch. It is not a stable upper bound. The first encounter averaged 0.78 HP lost with 72.4% at exactly zero, the next 5.74 HP. Second opening-region elites averaged 6.33 HP with 0/377 deaths. The bot prefers elites above 70% health. Maren’s 13 Salt boss losses started at 48–76 HP and lasted 8–19 turns. Inspect late hands on 8106, 8124 and 8226 before changing her base HP. Median turns across 12,976 fights were 3 ordinary, 5 elite, 7 boss, 9 final. Individual transformed boss medians were 2–4. Keep them.

All nine suite groups passed, 62,367 assertions. The stock 150% moves check passed 54,462, meta 780, saves breakwater 247 and turns the_last_shadow 3,446. In a separate test copy I added generated lurker trios, staggered the rows and traversed both boss patterns. The same layout assertions passed 69,466 at 100%, 69,448 at 150%, 69,426 at 150% 1280×800 and 69,036 at 150% 2560×1080. This exercises more layouts, still with the test hand and first eligible donor. It does not prove every hand, transition or effect stack fits.

## Other defects, corrections and round-eight disposition

| Finding from either review | Disposition and evidence |
|---|---|
| Failed profile write followed by another voyage | **Fixed** for the reported replacement path. Persistent write, validation and swap failures refuse three successive starts. Recovery focus still needs polish as above. |
| Old voyage lost on failed archive and later travel | **Fixed** for an actually different version. The new rename and retry guard work. The reused version 5 bypasses them entirely, as reproduced above. |
| Hover or selection erases the Crab or Pruner plate | **Fixed** for name and health. Selected solo target shows −6 and a lethal selection shows “falls”. The damage lettering touches the title strip. [Simple hover](../../tests/out/ask_100_hover_1280x720.png) has no damage prediction. [combat.gd:1926–1948](../../game/ui/screens/combat.gd) requires an active selection and a target. The claimed hover forecast is **not implemented**. The selected trio still hides most of the Pruner painting. |
| Offered donor smaller than other cards | **Fixed** for relative scale, including in my extended layouts. The game sometimes shrinks neighbours to match. |
| Long heading hides a move, habit and socket | **Fixed.** Corrected capture and lethal six-HP case leave all three clear. At large print, the panel still covers most of the pilgrim but repeats the resource and HP. |
| Layout generator misses states | **Partly fixed.** [check.gd:164–236](../../game/dev/check.gd) adds hover, selection and long names but still uses the last pattern, three rows in lockstep, lurker pairs, the first compatible donor and row-zero hover/selection. Early exits can skip a proposal. Add the extended cases above and count executed proposals. |
| Wrong card in evidence | **New capture defect.** [tour.gd:359](../../game/dev/tour.gd) changes a live ID after the view was built. [Supplied long capture](../../tests/out/ask_150_long_1280x720.png) offers Undertaker’s Discount but displays Sounding at cost 2. Set up before creating the view or rebuild it. The corrected test above rules out a gameplay mismatch in that case. |
| Controller restoration and cleanup | **Not fixed.** Both pad runs passed with two and three unfocused reward frames, respectively, below the 30-frame allowance. Both logged two CanvasItem RIDs and four ObjectDB instances at exit. No lasting lockout or accumulating leak established. Transfer focus before freeing the card in [reward.gd:120](../../game/ui/screens/reward.gd) or gate input through the flight. |
| Last Shadow timing | **Not reproduced** in the isolated run. No evidence of a gameplay fault or a specific repair of the loaded timing case. |
| Codex 240 versus 238, companion shelf | **Fixed.** [codex.gd:167](../../game/ui/screens/codex.gd) excludes tokens and junk. The registry contains 238 regular cards plus three tokens and three curses. The Companions shelf is visible. |
| Eight icons including duplicate Fang and Surge | **Fixed.** All eight are removed. A separate byte-identical pair remains, [harbor_loaf.webp](../../assets/runtime/relics/harbor_loaf.webp) and [harbour_loaf.webp](../../assets/runtime/relics/harbour_loaf.webp). Only the American spelling is in the registry. |
| Lock stitches across the 7 | **Fixed** in [01_steal.jpg](../../store/screens/01_steal.jpg). |
| Blaming donor for a relic price | **Fixed in game.** The lethal capture separates the five-point bite from Long Table’s one and focuses Keep it. Toothless Smile on two teeth returned only two HP attributed to the relic. |
| Text player charges | **Not fixed.** Follow Yew’s inputs from `r9hedge`, accept Long Table, take Salt Heart, enter Blot Toad and offer Sounding to Fang 9. The text says “bites for 6”, then reports losses of 5 and 1. At zero teeth it omits the fee. Format `pre.lost` and `pre.left` in [play.gd:114](../../tools/play.gd). |
| Raw flags and a bond after one survivor | **Partly fixed.** Cling, Power, hurt and windows were readable in play. The orphan bond disappeared after Rope Mother died. [play.gd:74–76](../../tools/play.gd) still filters by truthiness. On a Broadside turn that marks tile index 0, the condition suppresses the counter. Test key presence as [combat.gd:1000](../../game/core/combat.gd) does. |
| Ninth Wave | **Fixed.** [relics.txt:42](../../tools/content/relics.txt) explicitly includes Memories. |
| Ambush wording and reward floor | **Partly fixed.** The chart uses the actual range. At rank zero the base range is 31–40 versus 29–35 for a normal trio. Equip Crooked Crown and call [gold_range](../../game/core/run.gd) for normal/ambush and normal/plain with three foes. Measured 19–28 versus 21–27. The first three rolls pay less. If the guarantee is intended, clamp the ambush to the same-roll ordinary trio before applying rank, with tests for Crown and Giants. |
| Gentle opening and hero spread | **Partly fixed.** Seven enemies changed. Both manual openers cost zero HP, but the second fight applies pressure. Maren’s early weakness and Yew’s lower third-boss clear rate persist. |
| Pruner and Stag, Stag trio | **Fixed for the pair** at 8.61 HP and 4/41 deaths, versus 14.32 and 8/40. **Partly fixed for the trio** as above. |
| Star Louse and Moon Calf, Quill Boar and Blot Toad | **Partly fixed.** Both bonds changed. Louse and Calf fell from the other reviewer’s 17.1 to 12.6 HP, 2/15 deaths on five seeds. The Boar pair occurred only once, costing 15. I cannot establish a trend from that. |
| Lens Bearer and Noon routes | **Partly fixed.** Lens trio cost 7.35 HP, 1/26 deaths. Lens and Usher cost 10.04 with 6/26 deaths. Lens and Comet cost 10.59 with 7/32. Both pairs entered near 30 HP and every fatal entry had 23 or less. Matched excesses were just 0.65 and 1.03 HP. Check route health on 8118 and 8279 before cutting Lens again. The Page trio still needs attention. |
| Prior trio checks | **Mostly fixed.** Pruner, Locust and Moth cost 7.30 HP. Both Grave Hen configurations with Thief and Moth were near 10. Mantis, Usher and Page cost 13.21 with one death in 24. Gull and Broker cost 14.19 with one death in 26. |
| Shop differentiation and second forms | **Fixed visually, partly true for stock.** Six keepers, counters and sets of lines are distinct. Fork Yew seed `r9shop`, change only the region and call [run.gd:527](../../game/core/run.gd). All six inventories are identical. Stock varies by hero, deck and shop RNG. No extra shops or longer transformations needed. |
| QA descriptions and coverage | **Not fixed.** [QA.md:19](../../docs/QA.md) still describes process restarts and exhaustive layouts. The stock save loop reloads slots. [check.sh](../../tools/check.sh) defaults to three distinct aspect ratios and only one at 150% for moves. [BRIEF.md:17](../../docs/reviews/BRIEF.md) says two-ply. [bot.gd:157](../../game/core/bot.gd) searches up to five commands with width five. |
| Contract victory screenshot | **Capture defect.** [contract_won](../../tests/out/contract_won_1600x900.png) says “Not this time”. [tour.gd:226](../../game/dev/tour.gd) waits a fixed second between submissions. Waiting for the turn and animation before each submission produced a win and one paid Final Notice. Assert the result before naming the capture. |
| Crushing blow, Vesper peak and boss levels | **Fixed.** The Crab and Maren strips show short contact obscuration. The measured values below confirm the previous audio findings. |

## Sound and exclusion

I decoded all 71 music and 86 effect files, oversampled four times and ran the project’s sustained-tone and mix calculations. Highest measured peaks were −1.40 dBTP for Marsh pulse and −1.21 for strike, with Vesper’s hit at −1.23. The transformed Last Shadow music plus ambience peaked at −1.48 dBFS before effects. First-form boss lifts were 0.7–1.5 dB by the builder’s estimator. Measurements.

**No definite prohibited bell image, player-facing word or sound source found.** I checked the runtime contact sheets, store art and screenshots, opening, stills and representative film strips. The text search found “belly” in Ballast’s illustration brief. No effect met the sustained-tone criterion. Prioritize Salt melody at 592 Hz for 2.72 seconds, Market melody at 560 Hz for 2.48 and Under byway at 528 Hz for 1.60 in a listening pass. A steady note alone cannot identify a timbre or clear the prohibition. Listening, human play and accessibility sessions, and Windows, Linux and Deck hardware remain release gates. Their absence did not lower the scores.

## Three biggest first-impression costs

1. Play the obvious attacks before stealing and the coach can ask you to spend Spark you no longer have.
2. The opening makes the rescue clear but the shrinking card is easy to miss. The first offer has to teach card loss, a Memory, persistent Hunger and the HP comparison all at once.
3. The raised enemy plate can look like part of the card, especially “falls” touching its title. On a three-enemy board the action buttons still cover most of the nearest figure. Keep the new readable numbers and put the prediction inside the plate.

Review ran on Godot 4.8 under macOS in temporary copies. Only the copies received test instrumentation. Voyage summary · Encounter results · Entry matching · Extended layout checks
