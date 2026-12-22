# The Sun Has Teeth · Round 5 independent review

Build `8c16bda` · December 22, 2026 · Godot 4.8 · **Seven of twelve categories reach 9.0.**

The strongest moment came on the last turn of my Yew fight. The Weather Seller showed 36 damage. My seven cards were all defensive or utility cards. She had exactly 14 HP, the value of the Fang I had stolen on the preceding turn. That one free play ended the fight. This is the story the opening promises, and the ordinary rules delivered it.

The largest remaining problem is that **End Turn can still consume the unseen next turn**, particularly during a boss transformation. I reproduced this through the actual input path. The two other priorities are a false lesson after death and two balance changes that never reached the game.

## Scores

| Category | /10 | Judgment against leading commercial deckbuilders |
|---|---:|---|
| Gameplay depth | 9.2 | Choosing a donor, saving an unfed bonus, and sequencing a Memory alongside a hero passive repeatedly changed my best line. |
| Balance and pacing | 8.7 | Fight lengths work well, but most opening solo fights were free for the careful bot and all 118 second elites were survived. |
| Onboarding and clarity | 8.7 | Orrin's first lesson now adds up, while the loss screen can recommend a lethal line and several less common thefts still get misleading explanations. |
| UI and usability | 8.3 | Excellent inspection and accurate live comparisons lose considerable value when a shortcut can skip a full turn before the hand arrives. |
| Art quality | 9.4 | The mask silhouettes, small card illustrations, enormous creature designs and intimate ending scenes stay unusually legible across scales. |
| Art style consistency | 9.2 | Inked impacts, ragged circles, cleaner cutouts and a softer island rim now belong to the same print world as the cast. |
| Animation and feel | 9.0 | The sun closing on the donor, readable strike returns and individually staged transformations give everyday play a distinctive rhythm. |
| Backgrounds and variety | 9.4 | The six shops and refuges, shifting island, charts and transformed stages consistently make location matter. |
| Content variety | 9.1 | Five distinct economies, 238 shared or hero cards, 84 relics, 67 enemies, 61 events, 58 bonded formations and 25 puzzles sustain replay. |
| Writing | 9.2 | A seasick lighthouse keeper, Kite School's dangling instructor and the unattended suitcase each reveal the world in a few playable lines. |
| Audio, measured | 8.8 | Longer, evolving figures and stronger midrange are real gains, with remaining decoded peaks and little contrast in the final theme. |
| Accessibility | 8.7 | Reduced motion and the large hand are substantially better, but a long proposal can still completely conceal Memory at 150%. |

## What most hurts the first impression

1. **The first Feed hides the person performing it.** In `fight_c_1600x900.png` Orrin is down to boots. In `big_fight_c_1280x720.png` Riptide also hides practically all of Sounding despite an open gap on the left. The player should be able to compare what they are giving up.
2. **The opening can undersell the danger.** Three of my four opening solo fights cost nothing. Sela could also clear a pair without losing HP by killing one member at just the right time. The pair felt earned, the solos less so.
3. **A disabled End Turn button can still accept the shortcut.** Someone pressing Space to speed up the handoff can lose their first chance to use the next hand. This is especially damaging during the best-looking boss animations.

The first store image makes the pitch harder still. In `store/screens/01_steal.jpg` both branches leave 0 HP. A locked 5 remains against 4 HP, so the numbers make sense, but the picture never shows the save. Its wording also predates the current Feed panel. Retake it with a theft that changes a fatal forecast into survival, leaving the next-turn attack visible.

## Verification

I played rank zero with the real text player. Both voyages entered the Paper Marsh after the first bargain. I stopped at the next chart. Later regions were examined through simulation, captures and rules.

| | Sela, `wisteria` | Yew, `hawthorn` |
|---|---|---|
| Route | Salt Roads, one elite | Hanging Market, two elites |
| Fights / turns | 6 / 23 | 5 / 23 |
| Feeds / Memories played / bites | 11 / 11 / 3 | 12 / 10 / 4 |
| Boss | Dry Fleet, 5 turns, 2 transformed | Weather Seller, 7 turns, 3 transformed |
| HP before and after boss | 59 → 53 of 66 | 60 → 50 of 62 |
| Damage from boss attacks | 1 | 0 |
| Bargain | Wolf Tax | Hollow Sun |

Sela stole the Fleet's Star with Patchwork Sail on turn three. Silver Lining and two Facets covered Broadside, so taking the Fang would have wasted its cancellation. On turn four I left Fang 16 intact and took one damage after Guard, preserving two lit teeth and Gravel Tooth's bonus. Yew passed up theft against Knife Monger so Fallow could apply its second dose of Briar. The forecast correctly dropped from 25 to zero before either attack landed. These are strong reasons to leave the core rules alone.

I examined the opening sequence, combat and noncombat stills, 720p, 800p and ultrawide layouts, all eight store captures, card, relic, actor and event sheets, and motion strips including all five pilgrims, Feed, Memory, guard, reduced motion, attacks, boss changes, travel and kills. I also used real headless screen nodes to check input, forecasts and layout bounds.

I ran the groups directly through Godot to keep the logs out of `tests/out`. Golden 39, rules 352, text 1,892, promises 1,037, cards 45,304, run 2,508, charts 10,000 and voyages 23 all passed. **61,155 checks total.** The four new card preview tests and the HP tests exist. The promises suite does not exercise the live input timing or prove the defeat advice. The repository was clean before and after review.

## Changes needed for 9 and reproducible defects

### UI and usability

1. **Block the entire turn handoff.** In [combat screen lines 876–916](../../game/ui/screens/combat.gd), the key can proceed once the displayed turn counter equals the model. [Line 1303](../../game/ui/screens/combat.gd) advances that counter before the next hand, intents and even the boss change. Start Orrin against Tithe Crab with no ready Memory, End Turn, then trigger `end_turn` on the first playback frame with `disp.turn == 2`. The label still reads Turn 1, the hand is empty, Spark is zero, the old 8 tile remains and the button is disabled. The action advances the model to **turn 3** without a modal. I reproduced this with warnings enabled using [a real input event](/tmp/tsht5/key.gd). In [the Dry Fleet probe](/tmp/tsht5/boss.gd) I set the boss to 46 HP and waited 18 frames at 60 fps into the handoff. The button was enabled during the change with zero tiles and no hand. The same action skipped turn two. Keep a transition flag from accepting `end` until the new hand and intents have synchronized. Use it for keyboard, controller, button and Memory input. During that interval, allow acceleration only. Test both windows. Same-turn card animation can still allow End Turn.
2. **Reserve the actual Memory and hand bounds.** Apply the accessibility fix below. Use a compact pair of forecasts and buttons with details on demand, keeping the bite, immediate HP costs and exceptional consequences visible. The current position clamp refers to the screen bottom, with no allowance for the slot. Keep one side of the hero and all neighboring card titles visible during the first lesson.
3. **Finish the proposed-outcome label.** With the Marrow Spoon fixture in [the tests](../../tests/suite.gd), a Feed takes HP from 30 to 32. The bars are correct. [The hero plate](../../game/ui/screens/combat.gd) prioritizes the gain branch over the proposal and says “End turn: +2 HP”. Use “If you feed” for a positive change too. Retain the current lethal and zero-loss handling.

### Onboarding and clarity

1. **Calculate missed thefts by replaying the actual alternatives.** [Combat lines 946–959](../../game/core/combat.gd) choose the largest printed Fang. [Line 1117](../../game/core/combat.gd) caps it by gross damage and subtracts a bite. [The loss lesson](../../game/core/run.gd) presents that estimate as surviving HP. In [this reproducible fixture](/tmp/tsht5/death.gd), start with 17 HP, ten Soundings and Knife Monger. Steal the first 7, end, play the Memory and end again. At 10 HP the row is 12 and 11. Ending reports that Sounding would have kept **12 HP**. I separately tried both legal thefts and both left **0**. Store the pre-end position or evaluate legal alternatives once with advice recording disabled to avoid recursion. Compare final HP, include on-feed effects and bonds, reject lethal alternatives, and record only a positive difference. Also remove “Nothing left in your hand would have blocked it” unless evaluated. The fallback checks only affordable Shell cards, not actual effects.
2. **Use the same eligibility and conversion explanation everywhere.** [The Memory glossary](../../game/core/describe.gd) still says “costs 0”. A discounted Sounding gives a full Memory and a taxed Milk Tooth still gets a small one. Against Weather Seller's Fang 18, Milk Tooth buys **7**, not 9, before bonuses. [The conversion](../../game/core/combat.gd) caps before halving. Say “Printed 0. Halve the capped value, round up, then add bonuses. No Keepsake.” Show the cap when it matters. [The tile and click copy](../../game/ui/screens/combat.gd) should include independently wild donors. Select Shell card Patchwork Sail against Tithe Crab's Fang 8. It is eligible, but [the actual tip](/tmp/tsht5/wild.gd) asks for a Fang. Also qualify “Any card” by eligibility where temporary cards or other restrictions apply.
3. **Trigger the first explanation on theft even after a play.** Play Salt Wall first, then feed Sounding in the lesson. [Line 1964](../../game/ui/screens/combat.gd) requires zero plays. Show the remaining legal line once on first theft, retaining the new Orrin explanation. Use “fourth play” for [Grandfather Winch](../../game/content/enemies.json). A Memory plus three cards triggered Ratchet during Yew's fight because [the count includes Memory](../../game/core/combat.gd). Apply the same distinction to Quarter Moon and Untrue Knife. Quill Boar's card-only treatment and the revised Wolf Tax wording are clear.

### Balance and pacing

1. **Repair the data path before further tuning.** The two intended rows are [top-level keys](../../tools/content/balance.json), while [the builder](../../tools/build_content.py) reads only `B['enemies']`. Older definitions remain [inside that object](../../tools/content/balance.json). In play, Keel Eater's second row was 12 and a locked 6, and Auctioneer's was 7 and a locked 7 before Power. The intended rows are 12/8 and 7/9, both unlocked. Merge the intended patterns into the nested entries, preserve HP, reject unexpected root keys and compare generated rows against source. Check the changed locks deliberately, since the proposed fourth rows also give up locked hits.
2. **Move some opening pressure earlier and stop there for a retest.** In [enemy patterns](../../game/content/enemies.json) prioritize Knife Monger, Kite Eel and Kelp Hound. A later numerical increase misses fights that finish on turn two or when the only large hit is stolen. Test shifting a little of row three into a second threat on row two. Keep Tithe Crab simple. Compare zero-cost rates, deaths and meaningful non-Feed turns. Recheck Drowned Librarian by entry HP and deck before raising it again. Its 8 deaths in 35 now justify caution, not a global adjustment.

I repeated Astra's 320 careful-bot voyages on seeds 427–490, 64 per hero, alternating classic routes as the simulator does. These are tuning signals. Route selection, including the bot's preference for elites above 70% HP, affects the samples.

| Measure | Round 4 matched log | Current checkout |
|---|---:|---:|
| Entered region two | 286/320 | 288/320 |
| Entered region three | 231/320 | 228/320 |
| Cleared third boss | 179/320 | 180/320 |
| Defeated First Hunger | 146/320 | 139/320 |
| Opening solo normals costing zero HP, 12 named normal foes | 338/569 | 330/569 |
| Opening normal mean HP cost | 3.0 | 3.1 |
| Opening elite mean HP cost | 8.8 | 8.2 |
| Second opening elite mean HP cost and deaths | 7.3, 3/119 | 5.69, 0/118 |

Current median turns were 3, 5, 6 and 9 for normals, elites, bosses and First Hunger. Secret victories were Orrin 23, Sela 29, Yew 24, Vesper 35 and Maren 28 out of 64 each. Keep the heroes as they are pending a larger breakdown. The QA table's 144-seed results were not independently repeated. “Won” should distinguish third-boss victories from defeating First Hunger.

**Separate experiment, excluded from scores.** I ran only region one again on the same seeds, applying just the ignored patterns in memory. Mean loss at the second elite rose to **7.22**, with **3/118** deaths. Keel Eater rose from 6.87 to 8.12 and Auctioneer from 5.19 to 7.95. Region clears went from 288 to 276 of 320. That is enough movement to test this correction before any blanket buff. [Current runs](/tmp/tsht5/sim.jsonl) · [Experiment](/tmp/tsht5/ab.jsonl) · [Experimental script](/tmp/tsht5/ab.gd)

### Accessibility

1. **Bound variable-length Feed content.** At 1280×720 and 150% text, repeat [the bond scenario](../../game/dev/tour.gd). Play Long Slack and Full Stomach, then offer Riptide to Net Widow. [The headless layout check](/tmp/tsht5/layout.gd) measured the panel at x24–866, y256–937 and Memory at x30–344, y720–900 in the 1920×1080 canvas. **The entire slot is behind the panel.** The short Crab case clears it. Anchor the bottom above Memory and make the middle details scroll or expand separately. Do not remove the only explanation of donor sequestration and carried Hunger at large text, as [the current branches](../../game/ui/screens/combat.gd) do.
2. **Keep compact tabs in proposal mode too.** [The hand layout](../../game/ui/screens/combat.gd) reserves the focused width only for seven or more cards outside a proposal. In `big_fight_c_1280x720.png`, compare the wide gap after Oilskin with the almost invisible Sounding under Riptide. Reserve the donor width, distribute both sides independently and retain cost/name tabs. Keep the two-card inspection feature. The inspected pairs fit, and the normal eight-card enlarged layout is much better.

### Audio, measured

1. **Test encoded output.** In [the builder](../../tools/build_audio.py), the peak returned is the pre-encode array. At the end of the script a list is printed, without an enforced failure. Decode each file, trim offending takes and repeat until the loudest stay below a chosen margin such as −1.5 dBFS. Of 86 effects, `block` still reaches **+0.62 dBFS**, `block~3` −0.10 and `hit_maren~3` −0.11. In [the current mix](../../game/app/sound.gd) turned Ink Tide peaks at **−0.07** and Noon elite at **−1.34** before the limiter at unity sliders, including ambience and −3 dB playback gain. Trim locally and check a simultaneous strike. The squared defaults and master limiter preclude inferring audible clipping from these numbers alone.
2. **Make the thinner passage audible in level as well as texture.** [Bars 20–23, zero-based](../../tools/build_audio.py), have fewer notes, but First Hunger's first-form mix is **0.60 dB louder** there than elsewhere, and its transformed mix **1.27 dB louder**. The first-form full-loop bar range is only 2.46 dB. Ease the sustained backing there, then let the line climb back. Above 300 Hz the lead is still 2.17 dB under the rest for First Hunger and 2.03 under for ordinary Marsh. Bring those forward selectively. Leave the improved Market lead alone.
3. **Correct the QA claim.** [QA line 53](../../docs/QA.md) says long steady high partials are rejected. [The builder](../../tools/build_audio.py) has no such check. Add a decoded spectral review flag and describe its limits honestly. A sustained reed is a good example of why a flag alone cannot classify timbre.

I decoded the 71 music assets and 86 effects, summed stereo stems with weather using the live coefficients, and checked spectra, half-loop similarity, bar levels and sample peaks. Final material runs 64 seconds with distinct halves. Regional loops reach 116.4 seconds. Sub-150 Hz energy in Market combat is about 22%, First Hunger about 34% and turned First Hunger about 29%. Above 400 Hz, the Regent, Wolf and First Hunger figures reach approximately 37%, 37% and 28%. First-form Marsh bosses now sit about 1.4 dB above its ordinary fight. [Measurements](/tmp/tsht5/audio) · [Passage levels](/tmp/tsht5/thin.log)

## Round-four disposition

A denotes Astra and O denotes Opus. Related findings share a row. Fixed means the reported case is addressed in the examined build.

| Finding | Disposition and evidence |
|---|---|
| A/O ordinary opening cost | **Partly.** Seven actual opening normal patterns changed, with a small measured effect. Knife Monger averaged 0.6 HP in ten fights, Kite Eel 1.3 in 25 and Hound 1.8 in 101. |
| A second optional elite | **Not fixed.** Ignored overrides, and Grandfather Winch fell from 88 to 84 HP. See the separate experiment. |
| O Weather Seller and Ink Tide | **Fixed for the reported outliers.** Seller inflicted 16.7 mean HP with 3/25 defeats. Tide cost 12.8 with 2/26, near Fleet's 11.4 and 11/157. |
| O Librarian and Sleepless | **Partly.** Librarian now averages 13 HP with 8/35 deaths. Sleepless averages 9.4 with 0/10. Samples are too small for another broad swing. |
| A Orchard bosses and elites | **Partly.** Wolf 12/100 deaths versus Bride 5/82, down from 17/99 and 9/91. Granny 6/109, Glassblower 4/99. The matched sample does not isolate deck composition or the transformed row. |
| O Noon trio, A/O hero spread and pacing | **Fixed or no repeat.** Page, Comet and Usher had 0/18 defeats. Durations remain healthy. No consistent basis for class-wide changes. |
| A/O delayed Spark and immediate Keepsake wording | **Fixed.** Auctioneer's gift explicitly paid on the turn after play. A single “When played” prefix also covers the Widow's effect. |
| A small meals, bonuses, wild guidance, rope rules | **Partly.** Selected values, bonus split, Fog, Motley Net and both rope descriptions are fixed. Glossary, cap explanation and Patchwork Sail remain. |
| A/O Orrin's extra Surge | **Partly.** Correct in `tut_b_1600x900.png`. Playing before stealing still suppresses the lesson. |
| A/O loss advice, expensive turn, zero rows | **Partly.** Fallback and zero rows improved in `end_loss_1600x900.png`. Theft advice can promise impossible survival. |
| O Wolf Tax, gate name and focus | **Fixed.** The relic includes stolen Fangs, First Hunger has uniform weight and Climb in alone is highlighted. |
| A four targeted previews | **Fixed.** Cut the Line, Compost, Leaf Mold and Deep Dig now return an open choice and pass the regression tests. |
| A lethal Feed, net healing and plate | **Fixed numerically.** Immediate death and actual remaining HP agree. Positive Feed gains have the wrong qualifier. |
| A End Turn over a Feed | **Fixed.** The proposal remains and no end command is submitted. |
| A unseen turn, O button flicker | **Partly.** Early repeat presses and ordinary card flicker are addressed. The turn event and boss change reopen the command too soon. |
| A/O proposal, thread, ultrawide | **Partly.** The thread passes below Witness Fee and the other Star. Ultrawide clears Orrin. Standard width obscures him and the long enlarged panel still covers Memory. |
| A/O notices, Next Contract, Codex gap | **Fixed.** Contract notices queue, chart notification clears the stop panel, grouped order is shared and the enemy grid fills the row. |
| A two-card comparison | **Fixed.** Compare with another opens the chosen pair plus the alternate level in the measured layouts. |
| O ordinary marks, plain rings, Last Shadow | **Fixed.** Painted hit, lash, crack, jaw and torn-ring assets are visible. The change uses light. Shadow's ordinary attack can still claw, appropriately. |
| O island halos and Maren holes | **Fixed.** Thinner warmer trim, normal backdrop through the arm gaps and zero opaque near-white pixels in the idle texture. |
| A/O lunges, recovery, spirit position and donor depth | **Fixed in sampled actions.** The spirit starts ahead of Orrin, the Hound reaches and recovers, the Lion hops back in its attack shape and Riptide stays above Sounding. |
| O Star body action, guard gains, kill HP and change debris | **Fixed for reported cases.** Bailiff rears, +5 and Vesper's +2 clear the fan, 0/39 is readable and letters and coins stay off the controls. Minor polish remains where Bailiff's fading +5 meets its next tile. |
| A/O Insomnia and damage crowding | **Fixed in the sample.** The rule travels with Sleepless and measured widths separate gains and hits. The current strip is not the identical old two-hit sequence. |
| A/O short guard and Memory strips, calm attack coverage | **Fixed.** Crab's +4 and settled pose, Memory recovery and actual stationary melee and throw are present. [Frame details](/tmp/tsht5/focus.jpg) |
| O final loop, low end, ordinary leads | **Fixed, fixed, partly.** All special stems span their loops. Market is much clearer. Marsh and Sun retain weaker lead balance. |
| O Marsh boss, dynamics, transformed growth | **Fixed, partly, partly.** Marsh recovered. Thinning changes texture more than level. Turned figures have higher absolute gain but do not consistently improve relative to the backing. |
| A/O music and effect peaks, A upper figures | **Partly, not fixed, fixed.** The busiest mixes improved unevenly, Block still exceeds unity, and all three formerly dull figures have appreciably more upper content. |
| A/O reduced motion, Fast timing and stolen tile | **Fixed.** The tile dims promptly, the spirit fades beside the hero, shots resolve locally and stationary contact uses the speed multiplier. |
| A/O enlarged names, counters, chart, spacing and full hand | **Fixed in ordinary layouts, partly during Feed.** Tabs and lifted width work, sockets clear the tiles and more secondary numbers scale. See the long-panel reproduction. |
| A text player | **Partly.** Live summary, nested counters, lot, tax, lit tooth and HP floor are present. [Line 110](../../tools/play.gd) still prints the raw ready dictionary as the action. Use the same formatter as the summary, especially with Hungry Mirror. |

**Two additional claim checks.** Comparing generated data with `07ca16e`, I found 17 changed card records and three eased bosses, Ink Tide, Noon Regent and Last Shadow. Weather Seller became stronger and Grandfather Winch is an elite. I could not substantiate a fourth eased boss. The eight store pictures exist, but the first demonstrably uses older wording.

**Owner exclusion and gates.** I found no definite prohibited picture, player-facing word or sound source. In the effects scan the longest prominent steady bin above 600 Hz was around 603 Hz for roughly 0.63 seconds in `win_boss`. The patch uses sustained reed and voices with drums. I would audition that ending specifically. The measurement is not a finding of a bell or chime. I did not hear playback. Human listening, human playtesting, accessibility testing with players, and Windows, Linux and Steam Deck verification remain release gates. They did not lower these scores.
