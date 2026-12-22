# The Sun Has Teeth — Independent review, round 2

## 1. Scorecard

| Category | Score | Assessment |
|---|---:|---|
| Gameplay depth | **8.8** | Enemy-specific theft rewards, conditional attacks, hero resources and consequential routes now produce genuinely interesting decisions, although feeding remains unusually efficient. |
| Balance and pacing | **8.3** | Normal encounters are brisk, elite losses matter and boss transformations generally last long enough, with some striking differences in encounter and hero difficulty still to resolve. |
| Onboarding and clarity | **8.4** | The new opening demonstrates the hook quickly and the crab lesson adapts to several choices, but some important exceptions and calculations receive misleading explanations. |
| UI and usability | **8.2** | The new previews, inspection tools, map labels and reward selection are substantial improvements, undermined by disagreements between different sources of combat information. |
| Art quality | **8.8** | The character paintings, scenery and illustrated cards are exceptional, but ten newly introduced starting cards still display placeholder symbols in actual play. |
| Art style consistency | **8.7** | The maritime printmaking aesthetic is impressively cohesive across a large collection, with a few crowded compositions and less distinctive interface surfaces. |
| Animation and feel | **8.4** | The painted wind-ups, weapons, individual impacts and new boss transformations are convincing improvements, but the defining melee Memory attack still travels in the wrong direction. |
| Backgrounds and variety | **9.1** | Regional destinations, restored island buildings, striking battle paintings and reactive environments give the voyage a strong sense of place and progression. |
| Content variety | **8.9** | Five increasingly distinct heroes, 238 ordinary cards, 67 enemies, 61 events and 20 contracts provide substantial replay value, with some repeated encounter structures remaining. |
| Writing | **9.3** | The combination of domestic detail, maritime absurdity, grief and restrained callbacks gives the game an unusually memorable voice. |
| Audio | **8.3** | The expanded score, individual boss figures, phase layers and improved effects show considerable craftsmanship, although the measured mix still risks losing definition on small speakers. |
| Accessibility | **8.2** | First-launch settings, control options, visual assists and expanded focus navigation are strong, while enlarged combat layouts and information available through focus remain uneven. |

**Overall assessment — 8.6/10.** This is a substantial improvement over the first-round build. The game's most distinctive idea now has the supporting enemy design, presentation and content to carry a commercial release. I would continue production before calling it a 9/10 across the board.

### Review coverage

I played two complete first regions manually using the real combat and voyage rules through [tools/play.sh](../../tools/play.sh).

| Result | Maren | Vesper |
|---|---:|---:|
| Seed | `seed7` | `seed1` |
| First region | Hanging Market | Salt Roads |
| Fights won | 5 | 7 |
| Elites defeated | 2 | 2 |
| Total combat turns | 27 | 26 |
| Cards fed | 13 | 16 |
| Memories played | 12 | 11 |
| Hunger bites | 4 | 5 |
| Enemy damage taken | 20 | 12 |
| Boss | Weather Seller | Dry Fleet |
| Boss turns | 6 | 5 |
| HP after boss | 69/80 | 25/62 |
| Bargain | Wolf Tax | Glass Stomach |
| HP entering Orchard | 72/80 | 35/62 |

Maren's first fight already demonstrated an improvement over round one. I defended against Toll Gull's first attack to avoid granting it Power, then stole its larger second attack. Against Moth Broker, stealing Shell denied its protection and supplied useful recovery.

Vesper's Dry Fleet fight was the highlight. On the third turn I stole Star 2 with two teeth lit, accepted the five-HP bite, and used Bottled Breath to reach the eight Guard required to cancel the remaining Fang through Broadside. The stolen Star supplied two draws, a Spark and the Fleet's additional damage on the following turn. That sequence justified the game's premise particularly well.

These were exploratory runs, including a few mistaken chained inputs in the text player. They are useful evidence of decisions and interaction quality, with limited value as precise difficulty measurements.

I also ran **160 matched-seed rank-zero voyages**, 32 per hero using the careful policy, and exercised specific questionable interactions in temporary headless combat fixtures.

I examined the supplied captures at multiple resolutions, enlarged layouts, opening sequence, hero and enemy attack strips, theft, Memory, travel, guard, reward and boss strips. I generated additional captures through the authorized shots tool and inspected the corresponding implementation.

The checkout changed during review. The manual voyages preceded the latest balance pass. The matched simulations and targeted rules checks cover `29c1c5a`, and I rechecked the latest animation, audio and interface work through `e63c836`. A temporary missing audio method encountered during integration was subsequently resolved and both affected boss captures completed successfully.

I made no repository edits beyond captures generated by the shots tool.

### Owner's exclusion rule

**No definite prohibited wording, picture or instrument found in the material examined.** The previously identified pitched cave and rain droplets have been replaced with filtered noise.

The `star`, `ready`, `relic` and `unlock` effects still warrant an explicit listening check for perceptual resemblance to the excluded sounds. I examined synthesis and decoded audio rather than listening through speakers, so I cannot certify those cues by ear.

### Remaining validation gates

I did not operate a physical controller, test Windows, Linux or handheld hardware, measure a complete real-time voyage, or conduct external human playtests. Those remain release validation gates and carry no score penalty here.

---

## 2. Changes needed to reach 9/10

Recommendations within each category are ordered by value.

### Gameplay depth — 8.8 → 9

**1. Make a few more cards reward actually finishing a turn without feeding.**

Where — [combat.gd:398](../../game/core/combat.gd), [cards.json](../../game/content/cards.json), `full_stomach`, `packed_lunch`, `long_slack`, `patient_star`, `fallow`, `unbroken_pane`, `clean_cloth`.

The twelve `unfed` cards mostly reward playing them before the theft. The player can collect the bonus and still remove a weak card, cancel an attack, earn a Memory and receive its Keepsake.

Retain several of these sequencing cards. Give each hero at least one common whose additional benefit resolves at the end of an entirely unfed turn. Examples include banking Surge, preparing a Facet, planting Briar or advancing the next Orbit. `long_table` already demonstrates the appropriate trigger.

**2. Extend the small-meal tradeoff to the most profitable disposable-card interactions.**

Where — [combat.gd:139](../../game/core/combat.gd), `milk_tooth`, `rope_burn`, `chew_the_rope`, `the_dry_fleet`, `lens_bearer`, `moon_calf`.

The new half-strength Memory is a good correction. A zero-cost Feed still cancels the entire attack, supplies the full Keepsake and, for Star 1, gives the same base reward as a paid card.

Test a small number of enemies that withhold their Keepsake after a small meal, return cheap donors to discard, or retain part of an exceptionally large single attack. Keep occasional completely stealable large attacks because they deliver the fantasy.

**3. Add interactions authored specifically for enemy formations.**

Where — [db.gd:114](../../game/core/db.gd), `barrel_saint`, `net_widow`, `kelp_hound`, `pocket_choir`.

Almost every ordinary enemy now has a meaningful personal rule. The next improvement is making particular combinations change how those rules work. Barrel Saint could protect a partner with excess Guard. Net Widow could return the donor only while its partner survives. A regional trio could advertise a shared attack that collapses when two different suits are interrupted.

**Round-one disposition.** The old complaint about identical ordinary enemies is resolved. Thirty-five of the 36 normals have rules, with the teaching crab appropriately simple. Sixty-six of 67 enemies have a theft reward. Star numbers matter, three-enemy fights exist, route commitments exist, and zero-cost donors now have a meaningful downside. The remaining issue is how frequently the optimum still includes a Feed.

### Balance and pacing — 8.3 → 9

**1. Concentrate the next balance pass on individual outliers.**

The latest matched simulations produced the following results.

| Hero | Cleared region 1 | Cleared region 2 | Cleared region 3 | Defeated First Hunger |
|---|---:|---:|---:|---:|
| Orrin | 25/32 | 20/32 | 15/32 | 14/32 |
| Sela | 26/32 | 20/32 | 11/32 | 6/32 |
| Yew | 29/32 | 20/32 | 9/32 | 7/32 |
| Vesper | 29/32 | 23/32 | 13/32 | 10/32 |
| Maren | 24/32 | 19/32 | 15/32 | 11/32 |
| **Total** | **133/160** | **102/160** | **63/160** | **48/160** |

The 15 additional voyages that reached the secret fight and lost are separated from secret victories.

| Encounter | Fights | Median turns | Median HP lost | Defeats |
|---|---:|---:|---:|---:|
| Region 1 normal | 464 | 3 | 4 | 1 |
| Region 1 elite | 197 | 5 | 6 | 15 |
| Region 1 boss | 144 | 7 | 10 | 11 |
| Region 2 normal | 412 | 3 | 5 | 4 |
| Region 2 elite | 119 | 5 | 9 | 14 |
| Region 2 boss | 115 | 6 | 11 | 13 |
| Region 3 normal | 302 | 3 | 5 | 19 |
| Region 3 elite | 76 | 5 | 11 | 6 |
| Region 3 boss | 77 | 7 | 13 | 14 |
| First Hunger | 63 | 9 | 21 | 15 |

These are policy-specific tuning signals. The bot actively prefers elites above a health threshold and makes its own draft and routing choices.

Where — [enemies.json](../../game/content/enemies.json), `auctioneer`, `granny_graft`, `longshore_judge`, `keel_eater`, `gold_usher+page_of_suns+lens_bearer`.

Auctioneer defeated 6 of 24 entrants, Keel Eater 2 of 68 and Longshore Judge 5 of 89. Granny Graft accounted for 12 losses. One Noon trio accounted for four losses in a much smaller sample.

Record entry HP, route alternatives, damage by source, donor cost and enemy rule triggers before changing raw HP. Examine whether Auctioneer and Granny are genuine build checks or disproportionately punish particular opening draws. Inspect the higher-risk Noon groups for simultaneous unavoidable damage.

**2. Make the new boss damage floor visible before the player spends a card.**

Where — [combat.gd:635](../../game/core/combat.gd), [combat.gd:1062](../../game/core/combat.gd), [combat screen:2067](../../game/ui/screens/combat.gd).

The threshold for changing form and the minimum HP the first form can reach are different. Only the former has a visible marker.

In a controlled Dry Fleet fight at 46/124 HP, Sounding dealt two damage, stopped at 44 and generated a `holds` event with zero blocked damage. The latest build announces the event after the action. A player considering a much larger attack needs this information beforehand.

Shade the protected portion of the HP bar and show the projected effective damage and minimum HP in inspection. Explain that the protection expires at the next reveal.

**3. Preserve the revised second-form duration and investigate the Dry Fleet specifically.**

Of 133 first-region boss victories, only six had a single recorded second-form turn. All six were Dry Fleet fights. The first-region median was three second-form turns. Both of my manual bosses registered two.

The earlier general complaint about short transformations has largely been resolved. Further global HP increases would risk making successful fights drag. Check whether Dry Fleet's first transformed row and its vulnerability to automatic beginning-of-turn damage produce too few actual player decisions.

**4. Validate the revised hero curve and Fasting achievement.**

Where — [db.gd:16](../../game/core/db.gd), [meta.gd:15](../../game/app/meta.gd).

Maren's additional HP, starting Ivory and bite discount appear to have addressed her previous disadvantage. Yew now survives the opening well and falls behind later. Record deck archetypes and region-three losses before adjusting either again.

Fasting now permits ten Feeds. That is a sensible revision. Demonstrate a successful low-Feed voyage with a deliberate strategy and retain it as a regression scenario.

**Round-one disposition.** The weak elite relic pair problem is addressed by the combat-oriented reward ordering. Several large elite hits are split or stitched. The victory pause is shorter and skippable. Early elite risk has increased substantially. Actual human elapsed time remains to be measured.

### Onboarding and clarity — 8.4 → 9

**1. Finish the branching crab lesson.**

Where — [combat screen:1745](../../game/ui/screens/combat.gd), [tutorial capture](../../tests/out/tut_b_1280x802.png).

The tutorial now correctly remembers which card was fed and whether Fang or Shell was stolen. The remaining advice still assumes a particular sequence.

Feed Salt Wall to Shell 4. The lesson acknowledges that the hit remains, then recommends Brace followed by Riptide without quantifying the two damage left over. Playing a card before feeding can also bypass the specific theft explanation.

Calculate the recommendation from the remaining hand and forecast. Explain the first important interaction explicitly once. Brace grants six Guard and two total Surge through Orrin's passive, raising Riptide to 18 damage. Mention the free Milk Tooth when it remains available.

**2. Teach the real cost of a theft in exceptional cases.**

Where — [combat screen:660](../../game/ui/screens/combat.gd), `the_first_hunger`, `net_widow`, `candle_thief`.

The confirmation is an excellent addition. Its numerical comparison needs to drive the surrounding prose too. Show the actual change to Hunger, the destination of the donor, and whether a pending Memory is at risk. Examples are documented in the bugs section.

**3. Make the opening demonstrate why the theft matters.**

Where — [intro.gd](../../game/ui/screens/intro.gd), `open_00`–`open_19`.

The revised opening successfully shows a crab attack changing hands and the fresh logbook offers Begin voyage. Add a visible low-HP indicator or threatened lethal result to the demonstration and retain the same numbered tile through its return. The narration's promise will become understandable with the sound muted.

**4. Correct the opening-deck description.**

Where — [heroes.gd:99](../../game/ui/screens/heroes.gd).

The new deck composition is better than the description. Show all four personal cards or distinguish the two signature cards from the two additional personal starters. Derive the counts from `DB.starter()`.

**Round-one disposition.** The long initial route through the hub is resolved. Newcomer hero selection is simpler. The Hunger warning, persistent teeth explanation, temporary removal explanation and numerical bite cost are present. Tutorial responsiveness is improved substantially, with the remaining exceptions above.

### UI and usability — 8.2 → 9

**1. Make all battle information come from the same calculation.**

Where — [piles.gd:110–170](../../game/ui/piles.gd), [combat screen:401](../../game/ui/screens/combat.gd), [combat.gd:1190](../../game/core/combat.gd).

The normal hover preview uses a simulated next turn and is much more useful. The separate Study panel still reconstructs its highlighted current row from the underlying pattern, losing current weather, thefts and some rule modifiers.

Display the exact live row, a simulated next row and a clearly labeled underlying routine. Include crossed-out actions and conditional modifiers. Apply the same calculation to every Feed tooltip, confirmation and Memory description.

**2. Complete the persistent boss displays.**

Where — [combat screen:1614](../../game/ui/screens/combat.gd), [City capture](../../tests/out/hero_gardener_1600x900.png), [Collector capture](../../tests/out/lay_feed_1280x804.png).

| Enemy | Current state | Needed change |
|---|---|---|
| City That Swims | Three generic window pips | Individual Fang, Shell and Star windows with the completed suits marked |
| Bride of Thorns | Remaining fruit | Preview the Guard remaining fruit will produce |
| Debt Collector | Coin count and collection time | Show added damage and distinguish already collected coins from the new balance |
| Glasshouse Wolf | Rule paragraph | Show the current reflection and exact result of ending the turn |
| First Hunger | Current lit card | Show the engraved sequence and upcoming activation |
| Unsent Letter | Fold count | Keep the counter and emphasize the consequence of the next fold |

The new Orbit display, Broadside warning, weather sequence and several elite counters are good models.

**3. Reserve space for the Feed comparison.**

Where — [enlarged Feed](../../tests/out/fight_c_1280x804.png), [ordinary Feed](../../tests/out/lay_feed_1280x804.png).

At 150%, the panel covers the sockets and the selected card's upper portion. Normal-size confirmation also obscures part of the donor. The two comparison bars alternate between remaining HP and HP lost, which requires an unnecessary mental conversion.

Use consistent remaining-HP labels on both rows and a separate immediate-cost line. Reserve a compact card inset and a three-tooth indicator inside the panel. Keep both enemy tiles exposed.

**4. Finish map and collection interaction detail.**

Where — [chart.gd:292](../../game/ui/screens/chart.gd), [codex.gd:76](../../game/ui/screens/codex.gd), [piles.gd:43](../../game/ui/piles.gd).

The chart labels and unobstructed travel are a success. Clicking a preselected reachable node can still commit travel immediately. Keep mouse node selection safe until Travel is pressed, or require a clear deliberate double-click. Add acquisition order, suit ordering and pinned comparison in the actual voyage deck, where the codex's improved search and filtering would also be useful.

**Round-one disposition.** Multi-option quick Feed safety, Struggle availability, upgraded reward selection, Vesper's Orbit, larger relic icons, disabled zero-healing Sleep and the overlapping map title are addressed. Formation tabs and adjusted encounter HP are present. Boss state and inspection require the additional work above.

### Art quality — 8.8 → 9

**1. Finish all ten newly introduced starter illustrations.**

Where — [runtime card art](../../assets/runtime/cards), [card_view.gd:172](../../game/ui/card_view.gd).

| Hero | Missing illustrations at review cutoff |
|---|---|
| Orrin | `tow_line`, `oilskin` |
| Sela | `offcut`, `hand_glass` |
| Yew | `thistle`, `leaf_litter` |
| Vesper | `star_pin`, `night_shawl` |
| Maren | `small_pliers`, `bitten_apron` |

These are visible as large flat suit symbols in [Orrin's hand](../../tests/out/fight_f_1280x804.png), [Vesper's hand](../../tests/out/lay_trio_1280x804.png) and [Maren's hand](../../tests/out/lay_feed_1280x804.png). The shots tool also reports the missing textures.

Commission or complete the ten prints and add a resource-existence check for every reachable card and relic. Several new boss relic illustrations arrived during review and were present at the final check.

**2. Finish the outstanding enemy hurt paintings, starting with the first region.**

Where — [runtime actors](../../assets/runtime/actors), `tithe_crab`, `net_widow`, `kelp_hound`, `ink_bailiff`, `splinter_ray`, `salt_giant`, `toll_gull`.

The latest pass has delivered many hurt poses. The first Salt Roads encounters still stand out among the missing ones. Prioritize the crab's protective recoil, the hound's stagger and the giant's fractured posture.

**Round-one disposition.** The actor shader multiplication defect is fixed. Horns, antennae, harpoon tips, pale masks and costume highlights survive movement again. The current art direction itself is already capable of a score above nine.

### Art style consistency — 8.7 → 9

**1. Protect foreground silhouettes in dense fights.**

Where — [three-enemy formation](../../tests/out/lay_trio_1280x804.png), [First Hunger](../../tests/out/final_a_1280x804.png), [City transformation](../../tests/out/strip_change_the_city_that_swims.jpg).

The latest trio resizing helps, but Soot Moth's outer wing still leaves the screen and its outline blends with Shard Stag. The First Hunger's orange extremities disappear against several stretches of the fiery sea. The City's lighthouse competes with the rule panel.

Place groups using actual painted bounds, including wings and antlers. Apply localized background value reduction at the edges of large fighters and make the rule panel respect important head and weapon landmarks.

**2. Carry the material design through mastery and secondary screens.**

Where — [mastery capture](../../tests/out/hub_home_1600x900.png), `custom`, `settings`, `feats`.

Bindings and stamped contracts were worth doing. Extend that treatment selectively to the mastery display using restored island objects and the relevant hero's possessions. Preserve the quieter settings surfaces for legibility.

**3. Continue the small-card silhouette audit.**

Where — `sounding`, `short_cast`, `splinter`, `shard`, `open_water`, `king_tide`, `riptide`, `backwash`.

The revised Sounding, Milk Tooth and Moon Hook provide meaningfully different silhouettes. Apply the same test to the remaining similar weapons and wave attacks at hand size. The new gold treatment for upgraded cards is effective.

**Round-one disposition.** The shader mismatch is resolved, the personal achievement marks are an improvement, and the logbooks and contracts have acquired the physical identity missing from the earlier review.

### Animation and feel — 8.4 → 9

**1. Fix the direction of melee Memory strikes.**

Where — [latest Memory strip](../../tests/out/strip_memory_strike.jpg), [combat screen:1302](../../game/ui/screens/combat.gd), [actor.gd:213](../../game/ui/actor.gd).

The new Kelp Hound spirit materializes clearly in front of Orrin. On the final strike it moves back over Orrin, while the damage and bite-shaped effect appear on the opponent across the stage.

The spirit has a negative horizontal scale and negative facing. The additional negative reach reverses the intended world-space motion. Pass positive reach and verify contact with each target position, including the outside enemy in a trio.

This is the highest-value animation correction in the game.

**2. Make the flying tile visibly change value.**

Where — [combat.gd:810](../../game/core/combat.gd), [combat screen:1237](../../game/ui/screens/combat.gd), [Feed strip](../../tests/out/strip_feed.jpg).

The carrying animation contains a value-change effect, but the event already contains the converted value. In my controlled City test, Fang 16 produced a Feed event with `n = 14`. The animation received 14 as both the original and the result.

Include the original tile value in the event. Animate the actual conversion through the sun, including a small meal's reduction. Preserve the final value on the pending tile, then unfold the same marked tile at the next turn.

**3. Complete contact, recovery and defensive acting.**

Where — [Yew strip](../../tests/out/strip_move_gardener.jpg), [Maren strip](../../tests/out/strip_move_puller.jpg), [Orrin strip](../../tests/out/strip_move_breakwater.jpg), [actor.gd:194](../../game/ui/actor.gd).

The latest stride and weapon-contact calculations improve ordinary attacks materially. The opposing body still crosses large distances in a very short interval, and most defending creatures rely on overlays.

Give the crab, Judge and Bride actual defensive poses. Hold the planted attacking pose through the damage number, use the new intermediate stride consistently, and return through a recovery pose instead of rapidly restoring the entire cutout. Vary timing according to the weight of the move.

**4. Make boss changes communicate their mechanical result.**

Where — [Mother of Tides strip](../../tests/out/strip_boss_changes.jpg), [Bride strip](../../tests/out/strip_change_the_bride_of_thorns.jpg), [combat screen:1399](../../game/ui/screens/combat.gd).

The new Mother of Tides sequence is excellent. She sinks, an enormous moon rises and breaks apart, and her second form emerges through the fragments. The City dive and Fleet's falling hulls also give the bosses individual identities.

The Bride still produces a fixed number of falling pieces regardless of how much fruit remains. Carry the pre-transition fruit count into the animation, drop that many actual fruit and visibly convert each into four Guard. Use the same principle for the Collector's coins and the City's illuminated suits.

Apply the speed setting to the new custom transformation tweens and delayed effects consistently.

**Round-one disposition.** Individual hero actions, detached tools, enemy wind-ups, projectiles, staged arrivals, typed impacts, Memory identity and individual boss transformations have all advanced significantly. The generic phase-change complaint is largely resolved in the latest revision. The remaining problems are spatial correctness and the last portion of physical acting.

### Content variety — 8.9 → 9

**1. Give each region its own formation list.**

Where — [db.gd:73–121](../../game/core/db.gd).

All regions still share the same pair and trio index combinations. Their enemies now have enough individual behavior to support formations chosen specifically for interesting interactions. Author a handful of combinations per region, including one or two that only appear on harder routes.

**2. Diversify the common contract structure further.**

Where — [contracts.json](../../game/content/contracts.json).

The collection now includes two one-turn puzzles, one three-turn puzzle, a paired encounter, a boss situation and the excellent `go_hungry` restriction. Seventeen of twenty still use two turns.

Add a puzzle with an intentionally expired Memory, a three-turn boss transition, a difficult two-target ordering problem and a puzzle requiring the third tooth to be triggered safely. Keep the authored solutions and escalating hints.

**3. Let the new route and story systems alter combat in more distinctive ways.**

Where — [run.gd:123](../../game/core/run.gd), [events.json](../../game/content/events.json), `hoard_orchard`, `hoard_marsh`, `hoard_under`.

The six hoards are individually written and illustrated, but their choices are essentially the same. Give one region an altered card, another a regional encounter advantage and another a companion-related tradeoff. Preserve at least one simple predictable treasure option.

**Round-one disposition.** Five chart shapes, lane commitments, hoards, ambushes, companions, debts, three-enemy fights and alternate satchels address most of the earlier structural complaints. Starting decks now have six shared and four personal cards. Eligible follow-ups receive priority, and all nine prerequisite threads have ending fallback text. There is no immediate need for another large batch of ordinary cards.

### Audio — 8.3 → 9

This score is provisional and based on decoded waveform and spectral analysis, synthesis and mixing implementation. I examined the updated collection of 57 music files and 86 effects.

**1. Improve the midrange identity of the remaining bass-heavy cues.**

Where — [build_audio.py:248–255](../../tools/build_audio.py).

| Effect | Energy below 150 Hz | Energy from 400 Hz to 3 kHz |
|---|---:|---:|
| Tooth | 79.1% | 14.0% |
| Heavy impact | 77.4% | 16.7% |
| Enemy turn | 77.1% | 18.0% |
| Bite | 76.9% | 15.7% |
| Block | 63.8% | 21.8% |
| Power | 56.5% | 12.3% |

The new paper, crack and knock layers have improved these effects considerably. Give Tooth a more distinct short material snap, Bite a dry tearing sound, and Enemy Turn a separate percussive silhouette. Check recognizability through a high-pass-filtered reference mix around 180 Hz.

**2. Leave more headroom in the densest boss arrangements.**

Where — [sound.gd:7](../../game/app/sound.gd), [build_audio.py:181](../../tools/build_audio.py).

Using the current stem coefficients and aligned decoded samples with ambience included, I measured nominal first-form peaks of approximately 1.05–1.47 and second-form peaks of 1.19–1.50 before user-volume attenuation and master limiting.

The new limiter is valuable. These numbers identify potential limiter activity at maximum settings and do not establish audible clipping. Reserve approximately 3–4 dB of additional peak headroom in the busiest arrangements, particularly Marsh and Orchard, and test simultaneous Bite, heavy impact and phase cues.

**3. Finish the transition between title, island and battle loudness.**

The measured Market melody is approximately −21.1 dB RMS against ambience at −25.4 dB. Orchard is −20.5 against −24.7. The earlier buried-melody complaint is resolved.

The island remains around −20.5 dB against the title's −14.8. Check their perceived loudness through the actual transition and narrow the difference if the island still sounds unexpectedly distant.

**4. Verify the owner exclusion by ear.**

Where — `ready`, `star`, `relic`, `unlock`, [audio synthesis](../../tools/build_audio.py).

The remaining short pitched reed gestures are the cues I would audition first. Replace any ambiguous sound with dry cloth, breath, rope tension or paper. The revised filtered-noise ambience addresses the specific concern from the previous round.

**Round-one disposition.** Ambience has an independent functioning bus, frequent effects have multiple takes, hero attacks and theft have individual cues, regional music has longer second sections, and the latest revision provides a distinct figure for each boss plus a second-form layer. All are substantial improvements.

### Accessibility — 8.2 → 9

**1. Make the 150% layout work throughout combat.**

Where — [enlarged combat](../../tests/out/fight_c_1280x804.png), [ui.gd](../../game/ui/ui.gd), [card_view.gd](../../game/ui/card_view.gd).

The enlarged card view and visible HUD improvements are useful. Numerous manually drawn labels and plate values still use fixed sizes or capped scaling. The confirmation panel competes with the hand and Hunger display.

Create a compact enlarged combat arrangement with a dedicated readable inspection area. Scale enemy HP, Briar, projected damage, pile counts and names together. Validate it against eight-card hands, three-enemy encounters, multiline Keepsakes and a boss rule at 1280×800.

**2. Add a persistent, focusable combat reference.**

Where — [combat screen](../../game/ui/screens/combat.gd), [piles.gd](../../game/ui/piles.gd).

The additional keyboard and controller focus zones address much of the earlier omission. Allow a player to pin enemy plans, an active passive or the effective Hunger cost while moving focus back to a card. Use the same text and numerical calculations as the live combat preview.

**3. Verify reduced motion against the latest custom sequences.**

Where — [actor.gd:387](../../game/ui/actor.gd), [combat screen:1399](../../game/ui/screens/combat.gd), [stage_view.gd](../../game/ui/stage_view.gd).

The centralized flash setter and reduced-lightning treatment address the previous full-white transformation bug. Check the newer repeated lightning, moving moon, folding paper, falling hulls and spirit strike as complete sequences. Provide a short static replacement for every important mechanical change.

**Round-one disposition.** First-launch accessibility choices are present, pseudo-localized test text has moved out of the ordinary language choice, notifications are better positioned, and the enlarged hero and story screens have improved. The largest remaining gap is combat reflow.

---

## 3. Bugs and correctness findings

### High priority

| Issue | Reproduction or source | Correction |
|---|---|---|
| **Winning forecast hides real HP damage** | Put the last Bark Witch at 4 HP with 4 Briar, the player at 40 HP and zero Guard. The forecast returns zero loss and predicts the kill. End turn. The player wins with 34 HP because Last Word still deals six. Reproduced in a combat fixture. [combat.gd:1199](../../game/core/combat.gd). | Preserve actual net HP loss on victory. Add equivalent tests for other `parting` enemies. |
| **Study displays an incorrect current row** | Inspect Weather Seller during Squall. The underlying Star 1, Fang 9 row becomes Star 1, Fang 11 in actual combat. Study reconstructs the former. The same problem affects modified and canceled moves. [piles.gd:166](../../game/ui/piles.gd). | Use the live tiles for Now and `next_tiles()` for the immediate forecast. Label remaining rows as the base routine. |
| **Engraved Feed predicts a nonexistent bite** | Against First Hunger on turn two, have two Hunger, a lit Sounding and Fang 16. Feeding Sounding results in two Hunger and zero immediate HP loss. The confirmation's arithmetic predicts a third tooth. [combat screen:681](../../game/ui/screens/combat.gd). | Derive the explanation from `pre.hunger` and the actual bite events. |
| **Inverted Court inspection remains contradictory** | On an even turn against `upside_down_king`, hover an unlocked Fang. The tooltip recommends a Fang card. Clicking it with no card selected correctly recommends Shell. [combat screen:407](../../game/ui/screens/combat.gd). | Use `feeds_on()` in the tooltip and share a single eligibility formatter across hover, click, fog and wild-card effects. |
| **Melee Memory attack travels backwards** | Run `tools/shots.sh strips1` and inspect the final frames of [strip_memory_strike.jpg](../../tests/out/strip_memory_strike.jpg). The Kelp Hound spirit moves over Orrin as the opponent takes damage. [combat screen:1302](../../game/ui/screens/combat.gd). | Remove the additional negative reach for the mirrored spirit. |
| **Ten starter cards have missing runtime art** | Run `tools/shots.sh big layout final`. The output includes missing-card warnings and the hand displays flat suit symbols. [art.gd:17](../../game/ui/art.gd). | Complete and import the ten resources listed under Art quality. Add an automated completeness check. |

### Medium priority

| Issue | Reproduction or source | Correction |
|---|---|---|
| **Memory conversion animation never receives the original value** | Steal City Fang 16. The Feed event carries 14 and `_carry()` receives 14 as both values. [combat.gd:811](../../game/core/combat.gd), [combat screen:1237](../../game/ui/screens/combat.gd). | Include original and converted values in the event. |
| **Net Widow confirmation gives the wrong donor destination** | During the first six profile fights, steal Net Widow's first eligible move. The panel says the card disappears for the fight. I verified that Sounding immediately entered discard. [combat.gd:799](../../game/core/combat.gd). | Describe the `cling` exception in the proposal and animate the card going to discard. |
| **Candle Thief promises an unsafe Memory** | On its Fang 12, Fang 13 row, steal the first move and leave the second unblocked. The proposal promises the next-turn Memory. The actual next turn has `ready = null`. [combat.gd:991](../../game/core/combat.gd). | Add the conditional warning and simulated outcome before commitment. The latest animation already communicates the theft afterward. |
| **Hungry Mirror's bonus is omitted from the displayed Memory reward** | Give Orrin `hungry_mirror`, steal the crab's Fang 8 and play it next turn. Stored and displayed reward is eight, while the actual Memory event is 14. [combat.gd:277](../../game/core/combat.gd). | Show the stored value plus effective passive damage in the proposal and ready inspection. |
| **Story options expose a placeholder** | Reach Small Claims, Pilot Wanted or The Gull Parliament. The first option contains literal `Fight {foe}.` I encountered this during Vesper's run. [story.gd:58](../../game/ui/screens/story.gd), [events.json:19](../../game/content/events.json). | Substitute the selected `s.story.foe` name in a shared display formatter. Small Claims should also address why the crabs' largest cousin can be a Net Widow. |
| **Hero selection describes an obsolete deck** | Open any usual starting deck. The text claims two personal and eight shared cards. The actual composition is four and six. [heroes.gd:99](../../game/ui/screens/heroes.gd). | Generate the description from the actual deck. |
| **Final regional boss promises an unavailable bargain** | Inspect the third region's boss, or the demo boss. The chart promises a bargain. Victory proceeds to the gate or ending. [chart.gd:132](../../game/ui/screens/chart.gd), [run.gd:425](../../game/core/run.gd). | Match the displayed reward to the post-victory branch. |
| **Salted Wound reports more HP loss than occurred** | Begin combat at three HP with `salted_wound`. Actual HP becomes one and the emitted loss event says four. Reproduced in a fixture. [combat.gd:558](../../game/core/combat.gd). | Emit the actual delta and state that the loss cannot bring the player below one. |
| **Loss advice still makes impossible claims** | Lose without feeding after blocking or otherwise canceling attacks. The lesson claims every move landed and any same-suit card could cancel one, including stitched or inverted situations. [run.gd:838](../../game/core/run.gd). | Base this branch on recorded eligible moves. Attribute Shell totals to the correct foe in groups. |
| **Second-form music can revert after resuming** | Code inspection. Resume an existing second-form boss battle. The actor restores its transformed pose while music initialization requests the ordinary boss mood. The `turned` mood is set by the transition event. [combat screen:120–134](../../game/ui/screens/combat.gd), [sound.gd:70](../../game/app/sound.gd). | Initialize music from the persisted boss phase. |

### Review-tool defects

The previous Lost Property crash is fixed. I successfully completed that draft. Broken tiles, upgraded Feed choices and the optional stop-eight healing action are also displayed.

Remaining issues in [tools/play.gd:48–99](../../tools/play.gd) include the following.

- The run header can report stale HP and Hunger during combat, alongside correct combat values.
- Vesper's current Orbit and Dark progress are absent. This materially complicates manual play.
- Map options expose ambush occupants before accepting the ambush.
- Story options share the unresolved `{foe}` placeholder.
- Feed options omit the converted reward, Keepsake and effective Hunger cost.
- Relic progress, active enemy counters and several specialized rule events are missing.

These affect manual review reliability and should be tracked separately from graphical-game defects.

### Round-one bug verification

| Earlier complaint | Current disposition |
|---|---|
| Actor texture multiplication and clipping | **Fixed.** |
| Ultrawide mirrored merchants and scenery | **Fixed.** |
| Lost Property text-player crash | **Fixed and reproduced successfully.** |
| Guarded Briar falsely predicts a kill | **Fixed through simulation.** A separate victory-loss bug remains. |
| Toothless Smile omitted from Feed costs | **Fixed.** The engraved Hunger exception remains. |
| Unsafe quick Feed with multiple options | **Fixed.** |
| Formation tabs and adjusted encounter HP | **Fixed.** Live Study rows remain inaccurate. |
| Inverted Court instructions | **Partially fixed.** Click guidance is correct and hover guidance is wrong. |
| Struggle unavailable with temporary cards | **Fixed by inspection.** |
| Ambience slider ineffective | **Fixed.** |
| Deterministic next-turn preview | **Fixed in the hover forecast.** |
| Ninefold Lion retaining its mane bonus | **Fixed.** |
| Chart gold and elite relic modifiers | **Fixed.** Final boss reward text remains inaccurate. |
| Letter Home misleading Skip | **Fixed.** |
| Detached reward-animation node | **Fixed by inspection.** |
| Burn cards sent toward discard | **Fixed by inspection.** |
| Attack reach ignores selected target | **Fixed for ordinary attacks.** Mirrored Memory direction remains wrong. |
| Reduced flashes bypassed during transformation | **Fixed in the actor shader path.** |
| First Hunger loss advice | **Improved.** The general no-Feed branch remains misleading. |
| Rare guarantee calculated before final offer | **Fixed by inspection.** |
| Shop consuming the draft RNG stream | **Fixed by inspection.** |
| Bride callout covers its rule paragraph | **Improved substantially.** Continue checking the fixed callout lane against varying tile positions. |
| Ending choices active while text types | **Fixed by inspection.** |
| Harbor Loaf spelling | **Fixed.** |
| Fasting requires zero Feeds | **Revised to ten or fewer.** |
| Enlarged hero and story screen overflow | **Improved.** Enlarged Feed placement remains problematic. |

---

## 4. The three things that most hurt a first impression

### 1. The missing starter illustrations

The game opens with an extraordinarily distinctive title, detailed creatures and beautiful hand-painted cards. A flat generic Shell or Fang symbol among the first five cards immediately breaks that standard. Every hero currently has two affected starters.

Complete those ten illustrations before producing further promotional captures.

### 2. The stolen attack visibly misses its defining moment

The revised Feed sequence builds anticipation successfully. The tile travels across the screen and the robbed creature appears in spectral form. Then the melee creature lunges back across the hero while the impact happens elsewhere.

Fix the direction and show the real value conversion during the flight. This should be the sequence a player remembers, describes to a friend and wants to perform again.

### 3. Combat information occasionally contradicts itself

The game invites precise, thoughtful play. A forecast promising safety before a six-damage parting blow, an incorrect Study row or a promised Memory that disappears without an advance warning makes subsequent decisions feel less trustworthy.

Unify the projections, tooltips and explanations around the existing simulated rules. The underlying game is strong enough that accurate information will make its depth immediately more apparent.

**Final judgment.** The most important round-one requests have received substantial, visible work. The regional art, restored island and writing already stand alongside excellent shipped games. The shortest route to the same standard elsewhere is to finish the first-hand artwork, correct the remaining combat-information discrepancies, perfect the Memory strike and tune the measured encounter outliers. Another large expansion of the card count would contribute less at this point.
