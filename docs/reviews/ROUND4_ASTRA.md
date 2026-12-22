# The Sun Has Teeth — Independent review, round 4

Build `07ca16e` · December 22, 2026

## 1. Scorecard

| Category | Score | Assessment |
|---|---:|---|
| Gameplay depth | **9.1** | Theft, Hunger, hero resources, enemy habits and delayed rewards produce genuinely difficult decisions with satisfying consequences. |
| Balance and pacing | **8.6** | The difficulty curve is considerably healthier, although the opening region remains forgiving and the value of taking additional elites needs examination. |
| Onboarding and clarity | **8.7** | The opening and numerical tutorial communicate the premise effectively, with several remaining exceptions where the explanation disagrees with the rules. |
| UI and usability | **8.4** | Excellent inspection, planning and collection tools are undermined by reproducible preview errors, inconsistent HP predictions and an input path that can skip a turn. |
| Art quality | **9.4** | The illustrations, character silhouettes, enemy poses and environmental compositions comfortably meet the standard of exceptional commercial deckbuilders. |
| Art style consistency | **9.1** | The painted transformation effects and revised island integrate an unusually large collection into a coherent visual world. |
| Animation and feel | **8.8** | Distinctive attacks and spectacular transformations give battles exceptional character, with a few abrupt approaches, recoveries and layering errors remaining. |
| Backgrounds and variety | **9.3** | The regional locations, changing island, opening and endings create a remarkably convincing sense of travel and place. |
| Content variety | **9.1** | Revised enemy habits, complete formation bonds, distinctive heroes and increasingly inventive contracts support substantial replayability. |
| Writing | **9.3** | The combination of maritime folklore, domestic absurdity and understated melancholy gives the game a memorable voice. |
| Audio | **8.7** | The measured arrangements and transient definition are substantially improved, with remaining headroom and small-speaker concerns in particular tracks. |
| Accessibility | **8.7** | The enlarged hand and reduced-motion changes address major earlier failures, although secondary information and ranged attacks still bypass parts of those accommodations. |

**Six of twelve categories meet the requested standard.** The game has reached the point where the most valuable work is making its promises to the player completely reliable.

### Review coverage

I examined the fresh captures, including full-size combat screens, enlarged layouts, the island, contracts, deck management, story screens, and film strips from all five requested motion categories. I examined the underlying implementation where the pictures left questions unresolved.

I independently played two rank-zero voyages through [the text player](../../tools/play.sh), making individual combat, route, reward, upgrade and bargain decisions.

| Result | Maren | Vesper |
|---|---:|---:|
| Seed | `coast4` | `seed1` |
| First region | Hanging Market | Salt Roads |
| Fights won | 5 | 7 |
| Elites defeated | 2 | 2 |
| Combat turns | 17 | 23 |
| Cards fed | 11 | 9 |
| Memories played | 10 | 9 |
| Hunger bites | 3 | 3 |
| Boss | Debt Collector | Dry Fleet |
| Boss turns | 5 | 5 |
| Second-form turns | 2 | 2 |
| HP entering boss | 76/86 | 48/60 |
| HP after boss | 73/86 | 43/60 |
| Bargain | Empty Cradle | Hungry Mirror |
| Second region | Paper Marsh | Orchard of Glass |
| First enemy defeated there | Envelope Bat | Fruit Thief |

**Maren's Grandfather Winch fight** illustrated why the resource system works. With two teeth lit, Grinding's four hits removed nine Guard and dealt another three damage. I played Dentures and Sounding before feeding Open Water to cancel a twelve-point attack. Accepting a three-HP bite left enough Guard for the locked seven. The order of those actions mattered.

**Vesper against Dry Fleet** was even better. I deliberately declined theft on turn three, used Orbit to assemble eight Guard for Broadside, and forced the transformation. The next turn I accepted a five-HP bite to steal Fang 18. Bottled Breath protected me from the locked Fang 8. Perigee dealt twenty. On turn five, Tide Clock brought the boss to eighteen HP, and the stolen Memory delivered fourteen plus two from Noon, followed by the finishing Keepsake damage.

That is an excellent expression of the game's central idea.

I also completed a separate matched sample of **320 careful-bot voyages**, 64 per hero, using seeds 427–490. I ran the rules, golden, text, cards, run and charts suites. All **60,095 checks passed**. Additional isolated headless tests reproduced the defects below.

I measured all **71 music files and 86 effects**, examined their synthesis and reconstructed the nominal music mixes using the current playback coefficients. Audio scores are provisional because I could not audition them through speakers or headphones.

I made no repository edits. An unrelated untracked source-generation document appeared during the review and was left untouched.

### Owner's exclusion rule

I found no definite prohibited object in the examined artwork, no prohibited wording in the player-facing material searched, and no clear prohibited sound source in the synthesis examined.

The revised reward effects use breath, paper, rope, wooden knocks and other short textures. Their construction is reassuring. A listening pass remains necessary to certify perceptual compliance, particularly for `ready`, `star`, `relic` and `unlock`.

Human playtesting and Windows, Linux and Steam Deck verification remain release gates. I have not deducted points for missing external testing.

---

## 2. Changes needed to reach 9/10

### Balance and pacing — 8.6 → 9

Independent careful-bot results follow. The third-region column includes the two ordinary victories that ended without entering First Hunger.

| Hero | Cleared region 1 | Cleared region 2 | Cleared region 3 | Defeated First Hunger |
|---|---:|---:|---:|---:|
| Orrin | 54/64 | 43/64 | 32/64 | 27/64 |
| Sela | 56/64 | 43/64 | 33/64 | 26/64 |
| Yew | 60/64 | 50/64 | 33/64 | 28/64 |
| Vesper | 62/64 | 53/64 | 41/64 | 32/64 |
| Maren | 54/64 | 42/64 | 40/64 | 33/64 |
| **Total** | **286/320** | **231/320** | **179/320** | **146/320** |

| Encounter | Fights | Median turns | Median HP lost | Defeats |
|---|---:|---:|---:|---:|
| Region 1 normal | 982 | 3 | 3 | 1 |
| Region 1 elite | 365 | 5 | 5 | 15 |
| Region 1 boss | 304 | 6 | 10 | 18 |
| Region 2 normal | 808 | 3 | 5 | 7 |
| Region 2 elite | 284 | 5 | 9 | 15 |
| Region 2 boss | 264 | 6 | 12 | 33 |
| Region 3 normal | 687 | 3 | 5 | 16 |
| Region 3 elite | 186 | 5 | 10 | 10 |
| Region 3 boss | 205 | 7 | 12 | 26 |
| First Hunger | 177 | 9 | 17 | 31 |

These are policy-specific tuning signals. They include classic voyages and unequal exposure to individual enemies.

**1. Make the second optional opening elite a more consequential route decision.**

Where — [enemies.json](../../game/content/enemies.json), `auctioneer`, `grandfather_winch`, `keel_eater`, and [run.gd](../../game/core/run.gd).

Among voyages reaching the first boss, the median cumulative combat HP cost was 23 with zero elites, 27 with one and 26 with two. Route selection contributes to this result, but the additional reward appears unusually affordable.

My two manual voyages each took both elites. Neither first boss dealt a point of enemy damage. Both HP reductions came entirely from planned bites.

Test a slightly stronger second elite encounter, concentrating pressure in its later rows. For Auctioneer, test a more demanding fourth row or a larger consequence for retaining the named lot. For Grandfather Winch, test making the fourth-card response carry into the next row.

Keep the introductory Tithe Crab simple.

**2. Investigate the remaining Orchard discrepancies with comparable decks.**

Where — `the_glasshouse_wolf`, `the_bride_of_thorns`, `granny_graft`, `glassblower`.

Wolf defeated 17 of 99 entrants. Bride defeated nine of 91. Their median costs were twelve and eleven respectively. Granny defeated seven of 114, Glassblower three of 100.

Record entering HP, available Shell cards, final suit played, forced locked damage and the turn on which each transformation occurs. Check whether Wolf's first transformed row disproportionately punishes particular decks.

The evidence supports targeted investigation before another broad numerical adjustment.

**3. Preserve the improved hero balance and boss durations.**

The First Hunger victory spread in this sample is approximately eleven percentage points. The previous recommendation to weaken Vesper and strengthen Sela and Yew uniformly is no longer well supported. Maren achieved the most final victories in this sample.

Separate the remaining survival differences by hero, route and draft composition. Concentrate on why Orrin and Sela convert fewer third-region entries into victories than Maren.

**Round-three disposition.**

- The late elite pressure problem is substantially resolved. Ninefold Lion cost a median ten HP, Horizon Engine twelve and Excavator eight.
- Weather Seller and Debt Collector each caused one defeat in their respective 24 and 20 encounters. Their earlier discrepancy did not recur.
- Ink Tide caused three defeats in 31 encounters at a median twelve HP. I would retain its present Brine cycle.
- Dry Fleet's recovery row now includes Fang 9 and Star 3. Its median transformed duration was two turns. Eight of 147 victories finished in one transformed turn.
- Across bosses, victorious second forms lasted a median of two to four turns. Preserve exceptional planned finishes and the existing transformation floor.

### Onboarding and clarity — 8.7 → 9

**1. Finish the Keepsake timing correction.**

Where — [describe.gd:87](../../game/core/describe.gd) and [describe.gd:186](../../game/core/describe.gd).

The earlier concern about all fifteen delayed Keepsakes has narrowed to five Spark gifts.

`toll_gull`, `auctioneer`, `debt_collector`, `reed_ferryman` and `candle_thief` can produce the following sentence.

> When played: Gain 1 Spark next turn the turn after.

I encountered this in the Hanging Market. The formatter removes a leading timing phrase, while the Spark template places it at the end.

Give delayed rewards an explicit template using their operation and resource.

> Gain 1 Spark on the turn after you play this Memory.

Apply the same construction to Guard and draw. This also avoids relying on English word order in translated text.

**2. Explain the actual small-meal calculation and suit exceptions.**

Where — [conversion rules](../../game/core/combat.gd), [tile inspection](../../game/ui/screens/combat.gd), `milk_tooth`, `hungry_mirror`, `motley_net`, `patchwork_sail`.

The rules use a card's printed cost. The explanation refers to a free card. An Auctioneer discount can make a printed one-cost card free while preserving its full reward. A taxed Milk Tooth can cost one and still yield a small meal.

Hungry Mirror makes “half of that” incorrect as well. My Fruit Thief's Fang 9 offered fifteen with a full donor and eleven with Milk Tooth. Five came from the rounded-up half and six from Hungry Mirror.

Use wording such as:

> A printed 0-cost card steals half the capped amount, rounded up. Your bonuses still apply. No Keepsake.

Show the numerical breakdown whenever a matching donor is selected. Use the same eligibility function to describe Fog, Motley Net and independently wild cards.

**3. Explain Orrin's extra Surge in the first lesson.**

Where — [tutorial capture](../../tests/out/tut_b_1600x900.png), [combat screen:1943](../../game/ui/screens/combat.gd).

The shortened lesson is a major improvement. It correctly forecasts Brace's six Guard and two Surge, followed by Riptide's eighteen damage.

The printed Brace says one Surge. Someone who began directly from a blank logbook has little reason to know where the second came from.

I would use:

> Brace gives 6 Guard and 1 Surge. Orrin adds 1 more for reaching 5 Guard.  
> Riptide spends both Surge for 18 damage.

Retain the current dynamic calculation. Let the theft explanation appear even if a player played another card first.

**4. Make defeat advice identify a genuinely beneficial missed action.**

Where — [combat.gd:944–950](../../game/core/combat.gd), [run.gd:844–850](../../game/core/run.gd).

The advice now records a turn and a legal Fang. It still records the largest printed hit, including attacks that Guard or Broadside would already prevent and thefts whose bite would kill the player.

Record the largest positive change in projected surviving HP. Name the donor and enemy move. Exclude lethal proposals and preserve the general advice when no beneficial theft was available.

**Round-three disposition.** The Postmistress now displays zero. The selected small-meal reward, Candle Thief attribution, Fog guidance, Regent tax, engraved-tooth timing, Last Shadow pact and conditional Broadside instructions have been corrected. The ordinary delayed Guard and draw Keepsakes now identify their timing.

### UI and usability — 8.4 → 9

**1. Repair the preview path for cards containing a second choice.**

Where — [forecast](../../game/core/combat.gd), [preview](../../game/core/combat.gd), [target inspection](../../game/ui/screens/combat.gd).

Four targeted cards reproducibly cause a GDScript error when the proposed action opens another choice.

Return a consistent forecast structure for pending decisions. Include an explicit unresolved state. Show damage already determined by the action and defer subsequent projections until the player completes the choice.

Add regression tests for all four cards. This is the highest-priority technical correction.

**2. Make Feed confirmation and the hero plate share one surviving-HP prediction.**

Where — [Feed comparison](../../game/ui/screens/combat.gd), [HUD refresh](../../game/ui/screens/combat.gd), [hero plate](../../game/ui/screens/combat.gd).

The earlier false-lethal Marrow Spoon example is fixed. The underlying forecast now correctly returns actual HP after intervening healing.

The interface still reconstructs HP from nonnegative loss, discarding healing above starting HP. An immediately lethal Feed can also produce a safe hero plate alongside the lethal confirmation.

Return and render the projected `left` value in both cases. Keep immediate payment and later enemy damage separately available for explanation. During a proposal, label the hero prediction explicitly as the proposed outcome.

**3. Prevent unintended End Turn commands.**

Where — [end_turn](../../game/ui/screens/combat.gd), [shortcut handling](../../game/ui/screens/combat.gd).

The button generally dims during enemy playback now. The shortcut can still end an unseen turn or discard a pending Feed proposal.

Give End Turn a single eligibility check shared by the button, keyboard and controller. While playback is active, the shortcut may accelerate playback and immediately return. While Feed confirmation is open, require the confirmation or cancellation action first.

**4. Finish the confirmation layout.**

Where — [ordinary Feed](../../tests/out/fight_c_1600x900.png), [large Feed](../../tests/out/big_fight_c_1280x720.png), [bond Feed](../../tests/out/bond_feed_1600x900.png).

The donor, enemy intent and Hunger sockets now remain visible. That is the right priority.

The ordinary panel covers virtually all of Orrin except his boots. At 150% the same panel also covers Memory and Oilskin's title. The aiming thread crosses Witness Fee and the neighboring Star in the bonded encounter.

Shorten repeated explanations after the first successful theft lesson, put the paired HP predictions above expandable detail, and draw the thread behind unrelated intent tiles and habit labels. Reserve the Memory slot's bounds when calculating the panel's maximum height.

**5. Complete navigation and notification reliability.**

Where — [contracts](../../tests/out/contracts_1600x900.png), [main.gd:193](../../game/ui/main.gd), [piles.gd](../../game/ui/piles.gd), [contract completion](../../game/ui/screens/combat.gd).

The toast now waits during combat, rewards and shopping. On Contracts, the “Signed” notification covers the next two entries beneath Both Banks. Reserve space below the scroll container or use the right-side paper for completion feedback.

The voyage deck now has search, suit filtering and three sort orders. Add a persistent comparison between two different deck cards, retaining the current base-versus-upgraded inspection.

Use the grouped contract order for the Next Contract button as well as the list.

**Round-three disposition.** The Noon trio is markedly clearer, names and habits are separated, Custom voyage selection reads properly, the reward title and merchant quote are clear, the boss banner has moved away from the body, zero HP has a dark outline, contract headings and completion stamps are corrected, and the last regional boss's continuation wording is conditional.

### Animation and feel — 8.8 → 9

**1. Finish the momentum of longer melee attacks.**

Where — [Memory strike](../../tests/out/strip_memory_strike.jpg), [Sela attack](../../tests/out/strip_move_mirror.jpg), [Ninefold Lion](../../tests/out/strip_foe_ninefold_lion.jpg), [actor.gd:215–252](../../game/ui/actor.gd).

The distance-based dash, weight allowance, painted strides and smears materially improve the approach.

The Hound still crosses much of the last gap between sampled frames. Several enemies begin their retreat in the ordinary idle painting, producing a visible slide home. The Lion's second attack makes the change particularly easy to see.

Give the longest spirit charges an intermediate advancing pose. Keep the strike or recoil painting through the first portion of the return. Transition to idle once the feet have nearly regained their resting position.

**2. Correct the donor's depth throughout commitment.**

Where — [ordinary Feed strip](../../tests/out/strip_feed.jpg), [calm Feed strip](../../tests/out/strip_calm_feed.jpg), [combat screen:1310](../../game/ui/screens/combat.gd).

Riptide is correctly raised during confirmation. After committing, it can briefly sit behind the neighboring Sounding before the flight raises its depth.

Assign the departing view its flight depth before clearing selection and relaying out its neighbors. Maintain it until the card has disappeared.

Net Widow's exceptional discard destination is now correct.

**3. Resolve the last detached or colliding feedback.**

Where — [Sleepless](../../tests/out/strip_foe_sleepless.jpg), [Yew](../../tests/out/strip_move_gardener.jpg), [effects](../../game/ui/fx.gd).

Quills now follows Yew. Sleepless's power gain follows its body. Guard gains remain readable above the fan.

The Insomnia callout stays behind during the lunge, and successive `−18` and `−12` labels nearly touch during the second contact. Attach the rule label to the same moving anchor as its number. Resolve number collisions against the current animated positions and measured text widths.

**4. Improve capture coverage before signing off defensive timing.**

Where — [tour.gd:728–766](../../game/dev/tour.gd).

Some dedicated guard strips still finish before the intended action. The ordinary Tithe Crab enemy strip does show a successful Shell pose and readable gain. The dedicated guard strip stops during the preceding Fang.

Anchor recording to `fguard`, `dmg` and the beginning of recovery. Include the settled pose. The calm enemy scenario currently steals the Crab's Fang before recording its turn, so it cannot demonstrate a reduced-motion enemy melee attack.

**Round-three disposition.**

- The Ink Tide transition now has a substantial painted wave carrying the change through the submerged frames. The former empty-stage impression is gone.
- The Bride's fruit, City's lighthouse, Regent's crown, King's inversion, Mother's moon and First Hunger's jaws read much more clearly. The hidden rule box and relocated banner solve the most intrusive overlaps.
- I counted 67 wind-up, strike and hurt sets and 63 guard paintings. The remaining four enemies lack Shell rows. The previously missing defensive coverage is resolved.
- Ordinary Star actions now request the wind-up pose. The short dedicated strip gives limited evidence of its full result.
- The standard and calm Wolf changes have distinct capture names.

### Audio — 8.7 → 9

I reconstructed the decoded stems with ambience, the current `MIX` values and the additional −3 dB playback adjustment. The results below represent nominal unity-slider mixes before the master limiter.

| Mood | Mean RMS | Approximate RMS above 180 Hz | Highest sample peak |
|---|---:|---:|---:|
| Ordinary combat | −18.62 dBFS | −22.74 dBFS | −0.34 dBFS |
| Alternate combat | −18.64 | −22.58 | −0.65 |
| Elite | −17.84 | −21.24 | −0.18 |
| Boss | −18.30 | −22.22 | +0.02 |
| Transformed boss | −17.97 | −21.44 | −0.20 |

The old boss-arrival level drop is resolved. The alternate fight and elite figures are present in every region examined.

**1. Reserve actual peak room for simultaneous combat sounds.**

Where — [sound.gd:7–8](../../game/app/sound.gd), [build_audio.py](../../tools/build_audio.py).

| Arrangement | Measured peak |
|---|---:|
| Ink Tide, first form | +0.02 dBFS |
| Unsent Letter, first form | −0.04 dBFS |
| Palace of Noon elite | −0.18 dBFS |
| Paper Marsh ordinary combat | −0.34 dBFS |
| Glasshouse Wolf, first form | −0.36 dBFS |

The additional playback attenuation has largely solved the previous excess. The busiest arrangements still leave almost no room for a simultaneous impact.

Reduce peaks locally in the Marsh and Noon stems. Test the resulting mixes with simultaneous heavy hits, transformation effects and Hunger bites. Retain the present relative loudness across moods.

**2. Trim the remaining over-unity effect.**

The decoded `bite` now peaks around −0.95 dBFS. The first `block` take reaches approximately **+0.62 dBFS**. Its third take and `hit_maren~3` also approach unity.

Reduce Block by approximately two decibels before encoding and check the decoded output for every variation. Include the decoded peak check in the build process.

The existing squared volume sliders and −0.6 dB master limiter mean these measurements do not establish audible clipping at default settings.

**3. Improve the weakest boss figures on small speakers.**

The doubled figures help. Approximately 11% of Noon Regent's figure energy, 13% of Glasshouse Wolf's and 15% of First Hunger's lies above 400 Hz. Mother's figure reaches roughly 40%.

Bring a little more of the existing upper bowed or reed voice forward in the first three. Test through a high-pass-filtered mix with the combat effects active.

**Round-three disposition.** The earlier uniform low-frequency hit problem has improved substantially. Measured energy below 150 Hz is approximately 38% for Block, 47% for Guard, 30% for Maren's hit and 59% for Vesper's. Their upper-frequency transients differ sufficiently to justify retaining the present architecture.

The remaining music and effect measurements are available in [the analysis output](/tmp/r4audio.txt).

### Accessibility — 8.7 → 9

**1. Make comparing a large hand possible without memorizing each previously focused card.**

Where — [1280×800 enlarged hand](../../tests/out/big_full_hand_1280x800.png), [1280×720 enlarged hand](../../tests/out/big_full_hand_1280x720.png), [hand layout](../../game/ui/screens/combat.gd).

The previous severe clipping is corrected. The lifted Night Shawl is fully readable, Ephemeris retains its final instruction, and the Fed pile remains accessible.

Several neighboring names and conditions are still hidden. Moon Hook, Star Pin and Milk Tooth require repeated focus changes to compare.

At seven or eight cards, provide readable compact name and cost tabs, optionally in two rows, with the existing full focused card beside them. Allow one card to remain pinned while moving focus to another.

**2. Finish reduced motion and synchronize its timings.**

Where — [actor.gd:216–224](../../game/ui/actor.gd), [enemy projectile playback](../../game/ui/screens/combat.gd), [Memory projectile playback](../../game/ui/screens/combat.gd), [fx.gd:85](../../game/ui/fx.gd).

The calm Feed fades in place, and the spirit attack no longer performs the large crossing. Those earlier complaints are resolved.

Ranged attacks can still send multiple moving objects across the stage. The Postmistress and her stolen Memory are appropriate test cases.

Replace these journeys in reduced motion with a stationary release mark and localized target impact. Scale the stationary attack's initial `contact()` interval through `App.t()` and retain a stationary recovery painting where available.

**3. Apply enlarged sizing consistently to enemy numbers and secondary information.**

Where — [enemy plates](../../game/ui/screens/combat.gd), [HP labels](../../game/ui/widgets.gd), [enlarged Feed](../../tests/out/big_fight_c_1280x800.png).

The separate enemy name and habit lines help considerably. Guard, Power, Briar and HP annotations still use independent fixed limits. The enlarged Feed panel also consumes the adjacent Memory space.

Apply the enlarged minimum to those numbers, reserve the Memory slot and test a three-enemy formation carrying Guard, Power and Briar simultaneously at 1280×720.

**Round-three disposition.** The merchant notification overlap is fixed. First-launch settings, rebinding, softer flashes, pinned inspection and focus navigation remain strengths.

---

### Categories already at 9 or above

**Gameplay depth.** I disagree with the earlier suggestion to give every introductory enemy an additional reason to decline theft. Salt Giant now rewards breaking its Guard and Splinter Ray offers Shards for taking damage. Tithe Crab serves a useful teaching purpose.

The careful bot still fed on approximately 72–79% of turns, depending on hero. There were nevertheless good reasons to decline in both manual voyages. Vesper's Broadside turn, Ink Bailiff's Witness Fee and Maren's decision to preserve two teeth against Envelope Bat are particularly good examples.

The earlier count of 28 plain Fang cards overstates the problem. There are 27 single-operation Fang records, and many scale with resources, conditions or repeated hits. Only `sounding`, `odd_oar` and `shard` have the simplest unmodified damage instruction.

**Art quality and consistency.** The newly painted jaws, moon, cracks, thorns, waves, ink and shield fan address the earlier mismatch between engraved characters and geometric effects. The [settled island](../../tests/out/hub_settled_1280x800.png) no longer has the conspicuous orange restoration seams or bright yellow outlines described in round three. Some dark hero borders remain heavy, especially around Vesper, but the island now reads as a unified illustration.

**Backgrounds and variety.** The Salt Roads ribcage, Paper Marsh shelving, glass orchard, suspended market and Palace of Noon provide exceptionally distinct battle settings. The opening and restoration sequences extend that identity beyond combat.

**Content variety.** I verified 244 card records, 84 relics, 67 enemies, 61 events and 25 contracts. All 58 authored formations have bonds, with seven available bond types. The earlier empty-bond complaint is resolved, including the ambush handling.

The seven repeated-habit groups identified in the previous Opus report have been substantially differentiated. A few related mechanics still recur, including the Knot family, but their contexts now support meaningful differences.

`offcut` rewards combo play and `chip` scales with Facets. The original duplicate function is gone.

Nineteen contracts still use two turns, four use three and two use one. The new transformation, Briar finish and expiring-Memory objectives give the collection substantially more character. The regional shop objection remains unfounded. The keeper, shelves and stock differ visibly between locations.

**Writing.** Lost Property's three left gloves and forgotten possession, Kite School's adults hanging from the instructor, Small Claims and the quieter ending material give the world a specific emotional identity. The technical rules-text defects belong to onboarding. The narrative writing itself is excellent.

---

## 3. Bugs and correctness findings

### High priority

| Issue | Reproduction and correction |
|---|---|
| **Four targeted card previews generate a script error.** | Start against a healthy Tithe Crab with `cut_the_line`, `sounding`, `milk_tooth`, `brace`, `salt_wall` and sufficient Spark. Select Cut the Line and preview the enemy. Repeat with `compost` and `leaf_mold`. For `deep_dig`, first play Brace and Salt Wall to provide two discard choices. All four produced `Invalid access to property or key 'dies' on a base object of type 'Dictionary'`. The action itself can still open its chooser. [Forecast:1265](../../game/core/combat.gd) omits `dies` during a pending choice and [preview:1300](../../game/core/combat.gd) reads it unconditionally. Return a consistent unresolved forecast. |
| **An immediately lethal Feed can be described as safe by the hero plate.** | Set Orrin to four HP and two lit teeth against Tithe Crab's Fang 8. Propose feeding Sounding. The isolated preview returned `over = loss`, `hp = -4`, `loss = 0`, `dies = false`. The actual Feed killed Orrin. The confirmation detects the loss, while [HUD refresh:1714](../../game/ui/screens/combat.gd) and [hero plate:2113](../../game/ui/screens/combat.gd) derive the safe message from subsequent damage alone. Include immediate death and payment in the proposed outcome. |
| **Repeated End Turn input can submit the unseen next turn.** | End a turn with no pending Memory and a survivable next turn. While the old turn is displayed and the model has advanced, activate End Turn twice more. The first sets `rush` and returns. The second bypasses the playback check and submits another end command. I reproduced this in a headless combat-screen probe with end warnings enabled. Make every playback-time End Turn input return after requesting acceleration. [combat screen:858–874](../../game/ui/screens/combat.gd). |
| **End Turn bypasses Feed confirmation.** | Select Sounding against the opening Crab, propose its Fang and invoke End Turn while deciding. With no ready Memory and survivable incoming damage, the handler submits `end` without resolving the proposal. Reproduced in the same headless probe. Reject End Turn while `prop` is populated. [Shortcut dispatch:2023](../../game/ui/screens/combat.gd). |

### Medium priority

| Issue | Reproduction and correction |
|---|---|
| **The HP comparison discards net healing.** | Equip Marrow Spoon at 30 HP with 30 Guard. Give Tithe Crab four HP and four Briar alongside Fruit Thief. Propose Sounding against Fruit Thief's Fang 9. Forecast correctly returned `left = 32`, `loss = 0`. Actual HP after resolution was 32. The [comparison bars](../../game/ui/screens/combat.gd) reconstruct 30 from zero loss. Render the actual projected remaining HP. |
| **Five delayed Spark Keepsakes have malformed timing.** | Inspect a full-price theft from Auctioneer, Toll Gull, Debt Collector, Reed Ferryman or Candle Thief. The generated sentence duplicates the timing phrase. Replace string trimming with a resource-specific delayed template in [describe.gd:186](../../game/core/describe.gd). |
| **Displayed cost and small-meal wording disagree.** | Set an Auctioneer lot on Sounding. Its current cost is zero and `small_meal` is false. Tax Milk Tooth's suit and its cost becomes one while `small_meal` remains true. Both cases reproduced. Specify printed cost in [the explanation](../../game/ui/screens/combat.gd), matching [the rule](../../game/core/combat.gd). |
| **Wild theft guidance still requests a specific suit.** | Play Motley Net, then inspect or click an unlocked mismatched move. The rules allow any matching wild donor while [inspection:478](../../game/ui/screens/combat.gd) and [click guidance:735](../../game/ui/screens/combat.gd) special-case Fog alone. Use the shared eligibility description. |
| **Next Contract follows the original file order.** | Complete Before the Light Goes and select Next Contract. The displayed list places Blade and Kite next. The completion code advances to Hot Work. Completing All Hands Aground advances directly to Let It Go Out. Share the grouped ordering computed by [contracts.gd:24](../../game/ui/screens/contracts.gd) with [combat.gd:1869](../../game/ui/screens/combat.gd). |
| **Reduced-motion strike timing diverges at Fast speed.** | Enable reduced motion and Fast, then perform a melee attack. [actor.gd:220](../../game/ui/actor.gd) waits the unscaled contact interval. [Combat playback:594](../../game/ui/screens/combat.gd) halves its wait. Damage can arrive before the strike painting. Apply `App.t()` consistently. |
| **Rope Mother's rule overpromises a response to stealing her second move.** | On her Star 1/Fang 5 row, steal Fang 5. The rule says the first move hits for four more. [The actual implementation](../../game/core/combat.gd) excludes Stars. Explain that only a remaining Fang or Shell changes, including the corresponding Well Keeper wording. |

### Review-tool defects

- The text player correctly suppresses the Keepsake for a small meal and now exits on a missing save. Both earlier defects are fixed.
- [play.gd:65–82](../../tools/play.gd) prints raw ready and pending Memory dictionaries. Its action listing also prints the stored value. In Orchard, my Hungry Mirror Memory stored five and dealt eleven. The Feed proposal itself showed eleven correctly.
- The text player's specialized counter reporting still omits nested `f.flag` values such as Debt Collector's coins and Bride's fruit. It also omits the named Auctioneer lot, active tax, presently illuminated engraving and boss HP floor. I encountered the Debt Collector floor while playing and could only infer why further attacks produced zero.
- Dedicated guard recordings still need event-relative timing. The quiet Wolf filename collision is fixed.

### Explicit recheck of round-three correctness complaints

| Previous finding | Current disposition |
|---|---|
| Marrow Spoon incorrectly predicts certain death | **Fixed** for the original case. Net healing still needs the comparison correction above. |
| Candle Thief names the wrong enemy | **Fixed.** |
| Regent advertises the wrong post-transformation tax | **Fixed.** |
| Engraving advances one turn early | **Fixed.** |
| Small-meal hover gives a full reward | **Fixed** for a selected donor. Printed-price wording remains misleading. |
| Hungry Mirror bonus absent from the graphical Memory tile | **Fixed.** Text player still prints the stored amount. |
| Fog click requests a suit | **Fixed.** Broader wild-card guidance remains incomplete. |
| Broadside appears without an eligible Fang | **Fixed.** |
| Last Shadow continues advertising its pact after Memory use | **Fixed.** |
| Net Widow sends a returning donor into the sun | **Fixed.** |
| Last regional boss promises an unavailable continuation | **Fixed.** |
| Contract headings repeat and completion names are awkward | **Fixed.** Next Contract ordering remains inconsistent. |
| Notices obscure reward and shop text | **Fixed** on those screens. Contracts still has an overlap. |
| Bride's rule appears before its fruit resolves | **Fixed** by hiding the rule during transformation. |
| Transformation effects hide HP | **Substantially fixed** in the examined sequences. |
| Zero HP disappears in the drain bar | **Fixed** in [the kill sequence](../../tests/out/strip_kill_and_reward.jpg). |
| End-screen elite plural | **Fixed.** |
| Enlarged hand clips the focused card and final instruction | **Fixed** in the supplied layouts. Simultaneous comparison remains difficult. |
| Reduced-motion Feed and spirit still cross the screen | **Fixed.** Ranged shots remain. |
| Missing defensive paintings | **Fixed** for enemies with Shell rows. |
| Missing formation bonds and identical Offcut/Chip | **Fixed.** |
| Boss music is substantially quieter than ordinary combat | **Fixed.** |
| Bite effect exceeds unity | **Fixed.** Block now requires trimming. |

---

## 4. The three things that most hurt a first impression

**1. The game can contradict itself about whether the player will survive.**

The central pleasure of this game is making a calculated theft. A lethal confirmation beside a safe hero plate, an incorrectly reconstructed HP total or a broken targeting preview damages the confidence that makes those decisions enjoyable. Fix these before adding another mechanic.

**2. The first successful theft still contains an unexplained numerical jump.**

Brace says one Surge. The lesson says two. The answer is Orrin's defining passive, which makes this an ideal opportunity to demonstrate that the chosen hero changes familiar cards. Two short lines would teach the interaction more effectively.

**3. The first region can make the opposition look less dangerous than the artwork promises.**

Both of my heroes defeated two elites and their first boss. The two bosses together inflicted zero enemy HP damage. The tactics were satisfying, particularly against Dry Fleet, but the route risk was modest. Preserve the accessible opening and make the later optional encounters demand a little more commitment.

**Overall judgment:** The art, world, writing, content and central combat system have reached the requested standard. The next pass should prioritize forecast correctness, input safety, enlarged-layout comparisons, narrowly targeted early encounter tuning and finishing the remaining animation and audio details.