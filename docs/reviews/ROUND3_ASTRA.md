Round 3, GPT-6.3 Astra (effort high), build feeab98.

# The Sun Has Teeth — Independent review, round 3

## 1. Scorecard

| Category | Score | Assessment |
|---|---:|---|
| Gameplay depth | **9.0** | The interaction between theft, Hunger, hero resources, enemy habits and delayed rewards now sustains genuinely difficult and satisfying decisions. |
| Balance and pacing | **8.5** | The overall difficulty curve works, although particular encounters, late elites and hero survival rates remain uneven. |
| Onboarding and clarity | **8.7** | The opening communicates the premise beautifully and the tutorial responds to the hand, but several exceptional rules still receive misleading explanations. |
| UI and usability | **8.4** | Excellent inspection and planning tools are undermined by a few incorrect forecasts, crowded formations and overlapping combat elements. |
| Art quality | **9.3** | The illustrated cards, creatures, environments and transformations have the craft and personality of an exceptional commercial release. |
| Art style consistency | **9.0** | The maritime printmaking aesthetic holds together across an unusually extensive collection, including the newly completed starter illustrations and island restoration. |
| Animation and feel | **8.8** | Individual attacks, distinctive impacts and spectacular boss changes deliver convincing character, with some abrupt movement and visual interference remaining. |
| Backgrounds and variety | **9.3** | Regional identity, individual battle locations, the changing island and the opening and ending illustrations give the voyage an extraordinary sense of place. |
| Content variety | **8.9** | The expanded enemy interactions, regional formations and bargains make the game highly replayable, although several structures still repeat unnecessarily. |
| Writing | **9.3** | The combination of strange maritime folklore, domestic detail, comedy and grief gives the game an exceptionally recognizable voice. |
| Audio | **8.6** | The measured score and effects demonstrate substantial improvements in musical identity and definition, with remaining headroom problems in the busiest arrangements. |
| Accessibility | **8.3** | The available accommodations are extensive, but enlarged hands lose information and reduced motion still permits substantial movement. |

**Overall assessment — 8.8/10.**

The game now has a distinctive mechanical identity supported by unusually accomplished art, writing and encounter design. Gameplay depth has crossed the threshold I would set for a 9. The biggest remaining obstacle to that standard across the game is the reliability and legibility of the information presented when making consequential decisions.

### Review coverage

I reviewed the checkout at `feeab98`, including the supplied screenshots and film strips, the combat and voyage implementation, content databases and audio synthesis.

I played two complete first regions manually through [tools/play.sh](../../tools/play.sh).

| Result | Sela | Yew |
|---|---:|---:|
| Seed | `seed7` | `seed1` |
| Region | Hanging Market | Salt Roads |
| Fights won | 5 | 6 |
| Elites defeated | 2 | 1 |
| Combat turns | 26 | 25 |
| Cards fed | 12 | 9 |
| Memories played | 12 | 8 |
| Hunger bites | 3 | 3 |
| Boss | Weather Seller | Dry Fleet |
| Boss turns | 7 | 5 |
| Second-form turns | 3 | 1 |
| HP after boss | 53/66 | 23/60 |
| Bargain chosen | Glass Stomach | Black Candle |
| HP entering Orchard | 57/66 | 33/60 |

**Sela's Weather Seller fight** was a good demonstration of the revised forecasting system. I stole Shell during Fog, used the resulting protection before stealing Star, and drew into a winning turn against a dangerous pair of Fangs. The weather affected my decisions.

**Yew's Dry Fleet fight** was my favorite. Full Stomach and Salt Wall supplied enough Guard to break Broadside. On the following turn I accepted a five-HP bite to steal Fang 20. The Memory supplied 14 damage and its five-damage Keepsake. Pinch Out+, Undertaker's Discount and Sounding supplied the remaining 26 damage for an exact 45-point finish.

That was a thoroughly earned victory even though the second form never got to attack.

The manual runs included a few mistaken chained numerical inputs. I used them to assess decisions and interactions, with the larger simulations supplying the balance evidence.

I also ran **240 matched rank-zero voyages**, 48 per hero, using the supplied smart policy. I separately tested a restricted-Feed decision policy and reproduced questionable interactions in temporary headless combat fixtures. All review scripts and saves were outside the repository.

### Owner's exclusion rule

**No definite prohibited wording, picture or instrument found in the material examined.** The previously questioned reward cues now use substantially more appropriate breath, cloth, rope, wood and noise-based synthesis.

I examined decoded audio and its synthesis rather than listening through speakers. A human listening check remains necessary to certify the owner's absolute no-bells requirement.

### Validation gates

Physical controller operation, Windows, Linux, handheld hardware, external human playtests and listening through actual speakers remain release validation gates. I applied no score deduction for their absence.

The checkout was changing during review. New enemy guard paintings were appearing in the source directory. My completeness findings refer to the runtime resources present at the review cutoff.

---

## 2. Changes needed to reach 9/10

Recommendations are ordered by value within each category.

### Balance and pacing — 8.5 → 9

The matched simulations produced the following results.

| Hero | Cleared region 1 | Cleared region 2 | Cleared region 3 | Defeated First Hunger |
|---|---:|---:|---:|---:|
| Vesper | 39/48 | 30/48 | 23/48 | 22/48 |
| Orrin | 37/48 | 31/48 | 21/48 | 17/48 |
| Yew | 45/48 | 36/48 | 19/48 | 13/48 |
| Sela | 35/48 | 26/48 | 17/48 | 11/48 |
| Maren | 34/48 | 26/48 | 21/48 | 18/48 |
| **Total** | **190/240** | **149/240** | **101/240** | **81/240** |

| Encounter | Fights | Median turns | Median HP lost | Defeats |
|---|---:|---:|---:|---:|
| Region 1 normal | 719 | 3 | 4 | 1 |
| Region 1 elite | 278 | 5 | 6 | 20 |
| Region 1 boss | 219 | 7 | 10 | 29 |
| Region 2 normal | 597 | 3 | 5 | 5 |
| Region 2 elite | 157 | 5 | 9 | 15 |
| Region 2 boss | 170 | 7 | 12 | 21 |
| Region 3 normal | 440 | 3 | 5 | 16 |
| Region 3 elite | 113 | 5 | 8 | 9 |
| Region 3 boss | 124 | 7 | 13 | 23 |
| First Hunger | 101 | 9 | 18 | 20 |

These are policy-specific tuning signals. The bot prefers certain routes and drafts, and the simulation includes classic voyages, so individual regional enemies have unequal sample sizes.

**1. Resolve the largest within-region discrepancies.**

Where — [enemies.json](../../game/content/enemies.json), `granny_graft`, `glassblower`, `weather_seller`, `debt_collector`.

Granny defeated 12 of 66 entrants. Glassblower defeated two of 78. Weather Seller defeated zero of 24, while Debt Collector defeated six of 22.

Record entering HP, deck strength, opening hand, thefts, rule activations and damage sources for these fights. Replay comparable decks against both members of each pair.

For Granny, examine the combination of repeated healing and the consecutive locked attacks. For Weather Seller, examine how frequently Fog's unrestricted theft and Squall's extra Spark remove the intended pressure. I would first experiment with a more demanding second-form Fog row.

**2. Strengthen the weakest late elite decisions.**

Where — `ninefold_lion`, `horizon_engine`, `excavator`.

The regional elite median rises from six to nine HP and then falls to eight. Ninefold Lion's median was seven across 49 encounters. Horizon Engine's was eight across 33.

The Lion's second row offers a particularly generous recovery opportunity. Test a smaller Fang alongside its Shell or Star. For Horizon Engine, test a consequence for ignoring Loose Gears beyond the ordinary Power gain. Preserve the opportunity to exploit its Star.

The earlier recommendation to increase every late elite's HP and damage would be excessive here.

**3. Investigate hero survival by build and deck composition.**

Where — [db.gd](../../game/core/db.gd), [cards.json](../../game/content/cards.json).

Yew cleared the opening region in 45 of 48 voyages and defeated First Hunger in 13. Vesper reached it less frequently and defeated it in 22. Sela finished with 11.

Separate Briar scaling, draw-heavy Orbit decks, Facet generation and multi-enemy effectiveness before changing starting HP. Sela's discrepancy is sufficiently persistent across review rounds to warrant dedicated testing.

**4. Preserve the general boss duration and examine Dry Fleet individually.**

The median victorious second forms lasted approximately three turns in each ordinary region and four against First Hunger. No victorious fight skipped the transformation entirely. Nine of the 73 Dry Fleet victories had a single second-form turn.

The visible HP floor and its explanation are good solutions. Dry Fleet already defeated 11 of 84 entrants. If its transformation needs more exposure, experiment with converting part of its five-damage theft reward into a visible effect on the transformed cannons. Preserve exceptional planned finishes.

**Round-two disposition.** First Hunger is now appropriately dangerous. The excessive healing gifts have been replaced, Judge's faded-Memory penalty is one Power, Grandfather Winch has substantial split attacks, and Auctioneer's earlier exceptional death rate did not recur. The previous general objection to short second forms is resolved.

I also demonstrated complete rank-zero Fasting victories using a temporary policy that prioritized stories, avoided unnecessary elites and budgeted thefts across the three regions. Vesper and Orrin won `fast5` with ten Feeds each. Sela won `fast23` with nine. I did not find a qualifying Yew or Maren victory in 65 attempts each with that policy. Keep the successful cases as regression scenarios.

### Onboarding and clarity — 8.7 → 9

**1. Make the first theft lesson shorter and numerically explicit.**

Where — [tutorial capture](../../tests/out/tut_b_1600x900.png), [combat screen:1865–1916](../../game/ui/screens/combat.gd).

The revised recommendation evaluates the remaining hand, explains Milk Tooth and calculates the damage that would pass through. Those are excellent improvements.

The seven-line explanation still interrupts the first combat sequence and leaves Orrin's important passive interaction implicit. Show the result alongside the cards.

> Brace gives 6 Guard and 2 Surge with Orrin's ability.  
> Riptide spends both Surge for 18 damage.

Present the Milk Tooth reminder when that card receives focus. Preserve the explanation of what was stolen even when the player played a card before feeding.

**2. Unify the rules behind hover, selection and confirmation.**

Where — [combat screen:460–470](../../game/ui/screens/combat.gd), `milk_tooth`, `the_first_hunger`, `candle_thief`, `net_widow`.

The confirmation is substantially more accurate than previously. The surrounding interface can still describe the full reward for a small meal, suggest the wrong suit in Fog, or identify the wrong enemy as the thief.

Use the selected donor and the actual simulated events throughout. When no donor is selected, label the displayed reward as the full-price reward and explain the small-meal exception.

**3. Make boss counters describe the result of the player's current choices.**

Where — [combat screen:1726–1749](../../game/ui/screens/combat.gd).

City windows, Bride fruit, Wolf reflections and Letter folds are markedly improved. The remaining counters require the same treatment. The specific incorrect cases are reproduced below.

**Round-two disposition.** The opening now shows threatened lethal damage and preserves the stolen move's value. The opening sound references resolve. The crab Memory has a visible identity. Hero selection shows the four personal starters, the unavailable Satchel control is gone, and the Postmistress has an empty socket at zero. The Small Claims placeholder and narrative mismatch are resolved.

### UI and usability — 8.4 → 9

**1. Make all HP predictions agree, including healing.**

Where — [combat.gd:1214–1255](../../game/core/combat.gd), [combat screen:1675–1684](../../game/ui/screens/combat.gd).

This is the highest-priority correction in the review. I reproduced a false lethal warning in a fight the player survives.

Return the actual projected HP and survival state at the relevant resolution boundary. Keep gross damage, healing, immediate Feed expenditure and subsequent enemy damage as separate values where useful.

The hero HUD should clearly identify whether it is reporting the current turn or the proposed Feed. Currently it can say “Safe this turn” while the proposal includes an immediate bite.

**2. Reserve a stable area for Feed information.**

Where — [ordinary confirmation](../../tests/out/fight_c_1280x800.png), [enlarged confirmation](../../tests/out/big_fight_c_1280x800.png), [bond confirmation](../../tests/out/bond_feed_1600x900.png).

The paired remaining-HP bars are now excellent. Both enemy tiles remain visible in the current ordinary crab capture. The confirmation still covers the selected card's title and, at enlarged settings, the tooth display. In multi-enemy fights the aiming thread can cross an unrelated tile.

Keep the proposed donor's name, cost, effect and three-tooth state visible within the confirmation itself. Route the aiming thread behind unselected tiles. Collapse repeated explanatory prose once the tutorial has been completed.

**3. Separate the actors and their labels in real three-enemy formations.**

Where — [Noon trio](../../tests/out/bond_trio_1600x900.png), [combat screen:2178–2193](../../game/ui/screens/combat.gd).

The Soot Moth's former clipping problem is corrected. The Dark Matron, Page of Suns and Starved Comet still form a remarkably tangled silhouette. The Matron's staff crosses the central figure, and three names and three habits compete on a single line.

Use individual spacing based on painted width, including weapons. Put each habit below its owner's name, or reveal the habit on focus while keeping the names permanently visible.

**4. Finish collection navigation and contract grouping.**

Where — [piles.gd](../../game/ui/piles.gd), [contracts capture](../../tests/out/contracts_1600x900.png).

The three voyage-deck sort orders are useful. Add the codex's text search, suit filtering and a persistent card comparison to that actual voyage deck. Group contracts consistently by crossing and replace the appended completion word with a separate stamp.

**Round-two disposition.** Study now distinguishes live, simulated and underlying rows. Normal Inverted Court guidance is corrected. The boss floor is visible and inspectable. Map labels, raven position, deliberate mouse travel, larger relics, reward inspection, travel notifications, combat pinning and the regular six-card hand are improved. Old Grief is readable in the current six-card capture, although its bottom edge remains tight.

### Animation and feel — 8.8 → 9

**1. Smooth the final portion of melee movement and recovery.**

Where — [Memory strike](../../tests/out/strip_memory_strike.jpg), [Sela attack](../../tests/out/strip_move_mirror.jpg), [actor.gd:195–230](../../game/ui/actor.gd).

The Kelp Hound now travels in the correct direction and contacts the enemy. The new strides and recovery paintings materially improve the pilgrims.

The final approach still uses a 70-millisecond exponentially accelerating movement across a potentially large distance. The Hound appears to jump through the last portion of the stage.

Scale the approach duration with distance and weight. Give longer attacks an additional readable advancing pose or a longer planted anticipation. Preserve the current contact hold and synchronize the hit with the leading edge of the weapon or jaws.

**2. Protect important silhouettes during boss changes.**

Where — [City change](../../tests/out/strip_change_the_city_that_swims.jpg), [Regent change](../../tests/out/strip_change_the_noon_regent.jpg), [Bride change](../../tests/out/strip_change_the_bride_of_thorns.jpg).

The individual transformations are a major achievement. The City's lighthouse still meets the rule panel, the Regent's spinning crown crosses it, and Mother's moon competes with it before breaking apart.

Temporarily collapse the rule panel during the noninteractive transformation. Restore it with the new rule state as the next intent row becomes actionable. The Bride's actual fruit count and four-Guard conversions are a particularly good model.

**3. Finish defensive painting coverage and exceptional donor movement.**

At the review cutoff, all 67 enemies had runtime wind-up, strike and hurt paintings. I counted 57 guard paintings. Six missing guard paintings belonged to enemies with actual Shell rows, including `lens_bearer`, `blind_cartographer`, `star_louse`, `moon_calf`, `well_keeper` and `coal_angel`. Several were already arriving in source.

Complete those runtime imports and verify the resulting poses in live groups. Correct Net Widow's returning donor animation as detailed below.

**Round-two disposition.** The old generic transformation, backward Memory, invisible first Memory, missing hero strides, missing hurt paintings, Mother's entrance below the floor, Sleepless reach and Postmistress projectile complaints are resolved. Impacts now have individual shapes. The conversion event carries the original tile value, damage-number separation is improved, and Quills uses a home-position anchor in the current code. Transformation effects now respect speed settings.

### Content variety — 8.9 → 9

**1. Complete the regional formation pass deliberately.**

Where — [formations.json](../../game/content/formations.json), [db.gd:130](../../game/core/db.gd), [run.gd:176](../../game/core/run.gd).

There are 58 authored formations. **38 have a bond and 20 have an explicitly empty bond.** The claim that every pair and trio has one is inaccurate.

The simpler opening combinations are useful. I would concentrate the next pass on `page_of_suns+starved_comet+gold_usher`, `coal_angel+well_keeper+candle_thief` and the ambush substitutions, which can lose their original formation behavior.

Give these groups specific interactions with their existing habits. A Candle Thief formation could redirect the stolen Memory to a vulnerable partner. A Noon trio could change which member is protected when a particular suit is stolen.

**2. Give the remaining contracts more distinct objectives.**

Where — [contracts.json](../../game/content/contracts.json).

The collection now contains 22 contracts, including several excellent staged situations. Nineteen still use two turns.

Add a challenge that deliberately lets a Memory expire, a three-turn phase transition, and a puzzle whose correct solution requires taking a bite while retaining enough HP to survive an enemy's last word. Preserve the authored solutions and escalating hints.

**3. Eliminate identical card functions where an established hero mechanic can distinguish them.**

Where — `offcut` and `chip` in [cards.json](../../game/content/cards.json).

Both cost one, deal five or eight upgraded, and gain three under the identical combo condition. I encountered Chip in a shop while carrying Offcut. The different illustrations suggest a more consequential choice than the rules supply.

Give Chip an interaction with breaking Guard, consuming a Facet or recovering a Shard.

**Round-two disposition.** A substantial amount has been addressed. The game contains 244 card records, including 238 ordinary cards, 84 relics, 19 boss bargains, 67 enemies and 61 events. Four personal starters, alternate decks, combat-oriented elite rewards, regional formations, new enemy habits and regional hoard options are present. The old repeated Brine and ordinary-enemy rule complaints have largely disappeared. The regional shop complaint remains unfounded.

### Audio — 8.6 → 9

This score is provisional. I examined the synthesis, decoded waveforms, spectra and playback coefficients for the current collection of 57 music files and 86 effects.

**1. Leave additional headroom in the busiest boss arrangements.**

Where — [sound.gd:7](../../game/app/sound.gd), [build_audio.py](../../tools/build_audio.py).

With decoded stems aligned at their beginning, ambience included and current mix coefficients applied, I measured the following nominal peaks before user-volume attenuation and limiting.

| Boss | First form | Second form |
|---|---:|---:|
| Ink Tide | +1.90 dBFS | +1.93 dBFS |
| Unsent Letter | +1.68 dBFS | +1.72 dBFS |
| Mother of Tides | +0.16 dBFS | +1.29 dBFS |
| Last Shadow | +0.86 dBFS | +0.88 dBFS |

Reserve approximately three additional decibels in these arrangements. Test simultaneous heavy impacts, Hunger bites and transformation effects.

These figures indicate possible limiter activity at maximum settings. The default attenuation and existing master limiter prevent me from concluding that audible clipping occurs.

**2. Trim the remaining over-unity effect and preserve definition on small speakers.**

The decoded `bite` effect reaches approximately +0.29 dBFS. `heavy` and `tooth` are now below unity. Reduce Bite slightly before encoding.

The revised effects have substantially more midrange information. Measured energy below 150 Hz is approximately 56% for Tooth, 62% for Heavy and 65% for Bite, compared with roughly 77–79% in the earlier report. Check their distinctness in a high-pass-filtered battle mix.

**3. Verify the revised musical transitions and owner exclusion through listening.**

The island has moved from approximately −20.5 to −17.5 dB RMS against the title's −14.8. Boss figures now measure around −23.2 to −20.3 dB RMS with their playback coefficient applied. The earlier severely buried boss identity is substantially addressed.

Audition the transition into the second form, particularly during the busiest effects. Check `ready`, `star`, `unlock` and `relic` through speakers and headphones for perceptual compliance with the owner's exclusion.

**Round-two disposition.** Both opening sound IDs resolve. All literal sound-effect calls examined resolve. Individual boss figures, second-form layers, resumed second-form music, independently controlled ambience and more substantial attack textures are present. I would retain the existing musical architecture.

### Accessibility — 8.3 → 9

**1. Make the enlarged hand readable at maximum size.**

Where — [eight-card enlarged hand](../../tests/out/big_full_hand_1280x800.png), [combat screen:510–542](../../game/ui/screens/combat.gd).

This remains the most visible accessibility failure. Night Shawl's last line falls below the viewport, Ephemeris loses its final instruction and the neighboring card obscures part of Star Pin's condition. The right side also competes with the Fed pile.

At 150%, remove the downward curve from the hand, clamp every card's lower painted bound above the viewport edge and reserve a full-width readable inspection area. For seven or more cards, offer a compact row with one enlarged, fully readable focused card.

**2. Make reduced motion suppress large translations.**

Where — [actor.gd:195–230](../../game/ui/actor.gd), [Memory sequence](../../game/ui/screens/combat.gd), [reduced-motion Memory capture](../../tests/out/strip_calm_memory.jpg).

Reduced motion correctly suppresses several idle, environmental and transformation effects. The ordinary attack path still performs the large lunge, including the spirit attack. The Feed sequence also retains considerable spinning and travel.

Use stationary anticipation and strike paintings, a local impact mark and a short fade between positions. Show the Memory owner and converted number without requiring a large animated crossing.

**3. Apply the enlarged layout to enemy information and overlapping panels.**

Where — [enlarged Feed](../../tests/out/big_fight_c_1280x800.png), [enlarged shop](../../tests/out/big_shop_1280x800.png), [enemy plate drawing](../../game/ui/screens/combat.gd).

Enemy names and habits can shrink to a fixed 16-unit font. HP, Briar and Power annotations use separate fixed sizes. Establish an enlarged minimum across these elements and use two-line plates for groups.

Reserve the merchant's explanation area when displaying enlarged relic details. The hero-select notification overlap is corrected.

**Round-two disposition.** The pinned live reference is implemented and refreshes while other controls receive focus. Chart labels are visible by default on available routes. Rebinding, softer flashes, first-launch settings, focus navigation and enlarged inspection remain strengths.

---

## 3. Bugs and correctness findings

### High priority

| Issue | Reproduction | Correction |
|---|---|---|
| **A surviving turn can display a lethal warning.** | Equip `marrow_spoon`. Start at four HP and zero Guard against `bark_witch` at four HP with four Briar and `fruit_thief` with its Fang reduced to two. Forecast reports five loss. End turn. Last Word deals three, Marrow Spoon heals two, Fruit Thief deals two and the player survives at one. Reproduced. [combat.gd:1223–1239](../../game/core/combat.gd), [warning:846](../../game/ui/screens/combat.gd). | Calculate actual HP at the end of resolution, including intervening healing. Determine lethality from the simulated outcome. |
| **Candle Thief's warning identifies the wrong enemy in groups.** | In `moon_calf+candle_thief`, steal Moon Calf's Shell 15 with Salt Wall. Leave Candle Thief's two Fangs unblocked. The warning names Moon Calf and its supposed other hit. The actual `snatch` event belongs to Candle Thief. Reproduced. [combat screen:744](../../game/ui/screens/combat.gd). | Return the stealing enemy's ID and relevant action in the preview. |
| **Noon Regent can advertise the wrong upcoming tax.** | Set turn four, first form, 99/204 HP. The displayed next tax is Fang. End turn to trigger the transformation. Turn five taxes Star. Reproduced. [combat.gd:1200](../../game/core/combat.gd), [combat screen:1733](../../game/ui/screens/combat.gd). | Derive the displayed next tax from the same simulated turn used by Study. |
| **The engraved-tooth display advances too early after consumption.** | Against First Hunger, set the engraved sequence to Sounding and Brace. On turn two with two Hunger, Feed the lit Sounding to Fang 16. The corrected proposal charges zero HP and retains two Hunger. The status then says Brace lights next turn. Turn three has no lit card. Brace lights on turn four. Reproduced. [combat screen:1734–1738](../../game/ui/screens/combat.gd). | Calculate the activation from the next eligible even turn and display its distance. Also derive the proposed tooth ghost and lethal treatment from the preview. |

### Medium priority

| Issue | Reproduction or source | Correction |
|---|---|---|
| **Small-meal hover and text-player rewards disagree with the actual reward.** | Select Milk Tooth against Toll Gull's Fang 8. The generic tile inspection describes the full reward and Spark Keepsake. Confirmation correctly offers four and no Keepsake. [combat screen:465](../../game/ui/screens/combat.gd), [play.gd:66–70](../../tools/play.gd). | Pass the selected donor into conversion and suppress the Keepsake for a small meal everywhere. |
| **Hungry Mirror's effective value remains absent from the tile itself.** | Equip `hungry_mirror`, Feed Milk Tooth to Fang 8 and play the resulting Memory. It stores four and deals ten. The confirmation accounts for the bonus, while the pending and ready tiles print four. [combat screen:2387](../../game/ui/screens/combat.gd). | Display four plus six, or the effective ten with an inspectable breakdown. |
| **Fog's click guidance contradicts the tile.** | During Weather Seller's Fog, click an unlocked tile with no card selected. The tile advertises any card, while the click response requests a specific suit. [combat screen:714](../../game/ui/screens/combat.gd). | Share eligibility formatting between hover, click and selection, including Fog, wild effects and roped moves. |
| **Dry Fleet can request Guard for a nonexistent Broadside.** | Set second form, row index one, turn six. The visible row contains Star 3 and Shell 8. The plate still requests eight Guard to stop Broadside. Reproduced. [combat screen:1744](../../game/ui/screens/combat.gd). | Check for an eligible remaining Fang before displaying the instruction. Apply the same live-state principle to Last Shadow after a Memory has already been played. |
| **Net Widow's donor flies toward the wrong destination.** | Steal from Net Widow for the first time. The confirmation and rules correctly return the card to discard. The Feed animation sends the card into the sun. [combat screen:1307](../../game/ui/screens/combat.gd). | Use the existing `kept` event field to send the donor to discard, while the stolen move travels through the sun. |
| **The third boss promises an unavailable continuation.** | Inspect the last regional boss on a voyage without secret eligibility. The chart offers going further in. Winning ends the voyage. [chart.gd:134](../../game/ui/screens/chart.gd), [run.gd:429](../../game/core/run.gd). | Use the actual gate eligibility or keep the promise conditional. The earlier incorrect bargain promise and demo case are fixed. |
| **Contract section headers repeat out of order.** | Open the full [contract list](../../tests/out/contracts_1600x900.png). The last crossing is followed by another middle crossing. Completed Paid Twice also reads awkwardly as “Paid Twice Paid.” [contracts.gd:25–32](../../game/ui/screens/contracts.gd). | Group by region slot while retaining stable contract IDs and use a separate completion stamp. |

### Capture and review-tool defects

- [tour.gd:742](../../game/dev/tour.gd) records the reduced-motion Glasshouse Wolf transformation under the ordinary transformation filename. Give the calm variant its own name.
- [Guard strip](../../tests/out/strip_guard_tithe_crab.jpg) ends before the intended defensive action is properly visible. Several guarded and calm strips also finish during anticipation. Synchronize capture to the relevant event and include the impact and recovery. Those strips cannot establish that the complete action was visually successful.
- The text player now reports live HP, Hunger, Orbit, concealed ambushes and resolved story names. Add live relic counts, named Auctioneer lots, engraving progression and the remaining specialized enemy counters. The invalid simulation-policy case is fixed.

### Other round-two issues rechecked

| Earlier complaint | Current disposition |
|---|---|
| Missing starter art and enemy hurt paintings | **Fixed.** All 244 card records have runtime art, as do all 84 relics and all 67 enemy hurt poses. |
| Original Bark Witch victory damage omitted | **Fixed in the ordinary case.** The healing-related forecast defect above remains. |
| Automatic feeding overwhelmingly preferable | **Substantially improved.** Genuine end-of-turn unfed rewards, small-meal penalties, Witness Fee, Full Barrel and formation interactions matter. The smart bot still fed on approximately 74% of turns. |
| Generic enemy habits and identical regional formations | **Substantially improved.** Regional lists and revised habits are present. Some combinations remain deliberately or inadvertently unbonded. |
| Same boss transformations and impact effect | **Fixed.** Individual sequences and typed hit marks are visible throughout the strips. |
| First Hunger blending into its scenery | **Improved.** The current painted body, lighter edges and teeth read well against the sea. |
| Island houses reflecting light while ruined | **Resolved in the examined capture.** The principal warm reflection belongs to the setting sun. |
| Island restoration outlines | **Improved.** Some faint contours remain during the transient restoration effect. I found no basis for treating them as a permanent broken background. |
| Mastery screen lacking a physical identity | **Fixed.** The illustrated home and restoration sheet are excellent. |
| Repeated small-card silhouettes | **Improved.** The revised everyday prints and starter illustrations are noticeably easier to distinguish. |
| Oversized island hero outlines | **Minor issue remains.** The cream cutout edges are heavier than the rest of the island illustration. |
| Grinding's ambiguous repeated damage | **Fixed.** The revised wording communicates repetition. |
| Salted Wound overstating lost HP | **Fixed.** |
| Impossible loss advice and group attribution | **Improved.** Eligibility and group-aware wording address the earlier cases. |
| Clipped title version | **Fixed in the current title capture.** |
| Enlarged hand, Feed panel and secondary information | **Partially fixed.** The remaining cases are documented above. |

I made no repository changes.

---

## 4. The three things that most hurt a first impression

**1. The first lesson explains too many things at once.** The moment the player understands that the crab's attack is theirs should feel exhilarating. The dense central paragraph competes with that discovery. Give the theft room to land, then teach one numerical interaction at a time.

**2. The interface occasionally contradicts itself about the most important decision in the game.** A player learning to trust the Feed comparison can encounter conflicting donor rewards, an incorrect enemy name or a false death warning. Reliable predictions should take precedence over additional content.

**3. The busiest fights sacrifice clarity just when the artwork becomes most impressive.** The Noon trio, enlarged eight-card hand and several transformation overlays demonstrate the same underlying problem. Give the paintings, intent tiles, rules and card text their own guaranteed space.

The game's central idea is strong enough. Its best individual fights, illustrations and writing already meet the requested standard. The highest-value next pass is combat-information correctness, enlarged-layout work, animation finishing and narrowly targeted encounter tuning.
