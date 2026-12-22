# The Sun Has Teeth · Round seven

**Eight of twelve categories reach 9.0.** The game is excellent, particularly its combat design and visual identity. The most important remaining defect is a reproducible loss of a completed voyage when saving fails. I also found a large-print combat overlap that the new layout tests miss and two cards whose descriptions still disagree with their effects.

Reviewed checkout `d27365f`. All work was performed in a temporary copy. I made no repository changes.

## 1. Scores

| Category | /10 | Judgment |
|---|---:|---|
| Gameplay depth | **9.3** | Choosing when to steal, which card to sacrifice and when to spend the Memory repeatedly produced different optimal lines in both voyages. |
| Balance and pacing | **8.8** | Fight lengths are excellent, but several ordinary formations remain substantially more punishing than their region’s elites. |
| Onboarding and clarity | **8.7** | The Crab lesson and forecasts are strong, but Harvest Supper, Parallax and a last-Fang warning still teach incorrect rules. |
| UI and usability | **8.6** | Strong inspectors, comparisons and turn handling are undermined by two reproducible save-loss paths and information hidden during Feed. |
| Art quality | **9.4** | The City That Swims, island restoration, card illustrations and personal endings stand alongside premium commercial deckbuilders. |
| Art style consistency | **9.3** | Actors, scenery, consumable objects, effects and interface ornament consistently share the same carved-paper visual language. |
| Animation and feel | **9.1** | Distinct anticipations, weapon releases, thefts and transformations communicate cause and effect clearly, including in reduced motion. |
| Backgrounds and variety | **9.4** | Six distinct regional shops, refuges, altered arenas and the gradually restored island make travel memorable. |
| Content variety | **9.2** | Five hero economies, 238 regular cards, 84 relics, 67 enemies, 58 formations, 61 stories and 25 contracts support substantial replay. |
| Writing | **9.3** | Small Claims, the Signpost Painter and Yew’s ending deliver humor and tenderness economically without losing the world’s strangeness. |
| Audio, measured | **9.1** | Decoded peaks, boss dynamics, regional contrast and effect variation now support the intended musical progression. |
| Accessibility | **8.7** | Large-print proposals still obscure actionable combat information in real formations, despite substantial improvements elsewhere. |

## 2. What I played and measured

I completed one region with each of two heroes, taking both available elites in each voyage. I replayed all 283 commands through the original numbered text player and obtained identical serialized results.

| Voyage | Fights | Turns | Feeds / Memories / bites | Boss HP before → after |
|---|---:|---:|---:|---|
| Yew, `thorns`, Salt Roads | 6 | 27 | 13 / 13 / 4 | Dry Fleet, 45 → 31 of 68 |
| Vesper, `waxing`, Hanging Market | 5 | 18 | 6 / 6 / 2 | Debt Collector, 44 → 33 of 60 |

Yew’s best moment was against the Dry Fleet. I deliberately kept the third turn unfed, using Topsoil to meet the Broadside requirement while Briar dealt damage. Two turns later I stole an 18, played Second Helping to bring the Memory forward, and dealt 19 immediately including its Keepsake.

Vesper took no damage from Stilt Walker without feeding. Two Bodies weakened the opening attack twice, and later I used Moon Hook in Dark to recover Spark. Against the Collector, holding Orbit with Two Bodies let Star Pin benefit from the same Noon. These are compelling reasons to preserve the central mechanics.

Numbered commands · Yew transcript · Vesper transcript

**Automated checks:** 62,199 checks passed across all nine test groups. The four supplied move-layout checks each passed 16,877 assertions. Both End Turn flows and the controller flow passed. I also tested staggered enemy rows and ambush trios at three display settings, with 40,879 assertions passing per setting.

The controller check nevertheless logged two unsuccessful focus restorations and two frames without focus on rewards. Several headless checks emitted cleanup warnings at exit. I found no evidence from those warnings alone of persistent memory growth.

### Balance sample

Two sequential careful-bot batches, seeds 900–995 and 401–520, produced **1,080 voyages and 15,094 fights** at rank zero.

| Hero | Cleared region one | Beat third boss | Beat First Hunger |
|---|---:|---:|---:|
| Orrin | 204/216 | 113/216 | 88/216 |
| Sela | 213/216 | 130/216 | 104/216 |
| Yew | 215/216 | 101/216 | 85/216 |
| Vesper | 211/216 | 146/216 | 122/216 |
| Maren | 199/216 | 152/216 | 119/216 |

Median turns were 3 ordinary, 5 elite, 7 regional boss and 9 final boss. Transformed regional bosses lasted a median of three turns and First Hunger four. I would leave phase duration alone.

The same seed can expose several heroes to the same route. These are tuning signals, not human win-rate estimates.

Combined measurements · First batch · Second batch including entry HP

## 3. Smallest changes needed to reach 9

### UI and usability — 8.6

**1. High severity — preserve a completed voyage when the profile cannot be saved.**

[app.gd:269–272](../../game/app/app.gd) deletes the run even if saving its final rewards failed.

I reproduced this using the recorded `gardener_win` voyage.

1. Replay through the penultimate command and save the profile and run.
2. Set the existing test hook `Store.fail_at = "validate"`.
3. Execute the winning command through `App.act`.
4. Clear the hook and reopen the slot.

The game reported a secret victory and recorded one Yew win in memory. On reopening, there were **zero wins and no resumable voyage**.

Make `save_profile()` return success. Retain the last playable run until the completed profile has been successfully written and verified. Include a retry path and a regression test for all three injected failures.

Reproduction output

**2. High severity — preserve the original during unsuccessful rules migration.**

The ordinary v3-to-v4 migration worked. However, [app.gd:197–201](../../game/app/app.gd) ignores the result of writing the archive.

Create a valid v3 Yew run with 62 maximum HP, inject either `write` or `validate` failure, and call `App.load_slot`. Both the original and archive disappear. The player still receives the reassuring migration message.

Only erase the original after verifying the archive. If archiving fails, retain the original and explain that migration could not be completed.

Migration results

**3. Keep enemy plates clear of the raised donor.**

The new hand spacing solves the neighboring-card problem in the supplied full-hand fixture. A raised donor can still cover the opponent’s HP and name at ordinary text size, as shown in the seven-card Unpaid Bill capture.

In [combat.gd:579–626](../../game/ui/screens/combat.gd), constrain the raised donor against the actual opponent plates, including their labels, before settling its destination.

### Onboarding and clarity — 8.7

**1. Harvest Supper promises an Orrin resource to Yew.**

Both versions say “Gain 2 Guard per Surge.” In my actual Keel Eater fight, upgraded Harvest Supper removed three Briar and granted six Guard with zero Surge.

The cause is [describe.gd:151–155](../../game/core/describe.gd). The formatter examines only the preceding effect, which is damage, then defaults to Surge.

Find the preceding spend operation or explicitly identify the resource in the dependent effects. The card should say **“Gain 2 Guard per Briar removed.”**

**2. Parallax retains the old Noon error.**

Play a Shell Memory in Dawn, then Parallax in Noon against an unguarded enemy.

| Card | Printed | Actual hits |
|---|---|---|
| Parallax | Deal 5+2. If you played a Memory this turn, do that again. | 7, 5 |
| Parallax+ | Deal 7+2. If you played a Memory this turn, do that again. | 9, 7 |

[Describe:47–70](../../game/core/describe.gd) recognizes repeated hits inside one effect but misses two separate damage effects. Extend the qualification to conditional repeated damage. Test both upgrade states with the condition active.

Two Bodies and Dawn Raid passed the equivalent comparison.

Card text and hit probe

**3. The last-Fang warning still subtracts an uncounted donor.**

Give Yew one Sounding, Unpaid Bill, two Salt Walls, Rook Post, Mulch and Leaf Litter. Offer the Bill to the Crab’s Fang.

The question warns that no Fang cards remain. Sounding is plainly visible in the hand.

!Incorrect last-Fang warning

[Bot.attacks_left](../../game/core/bot.gd) excludes junk. [Combat:852](../../game/ui/screens/combat.gd) subtracts one regardless. Count persistent attacking cards after the proposed action, excluding temporary Shards and junk consistently.

**4. Correct two remaining misleading prompts.**

- At [combat.gd:993–994](../../game/ui/screens/combat.gd), give Orrin one Spark, five Soundings and a ready Memory. End Turn says “You can still play 5 cards.” He can afford one. Say “5 cards are affordable individually” or “You still have playable cards.” Reproduction.
- Gold Usher’s first tile correctly displays “Roped off,” yet its tooltip still recommends stealing it with a Shell before the required plays. At [combat.gd:519–538](../../game/ui/screens/combat.gd), show the actual eligibility restriction before donor advice.

### Accessibility — 8.7

**1. Reserve space for the Feed question as part of enemy layout.**

This is the clearest remaining visual defect.

At 1280×720, 150% text, begin a Yew fight against Pruner, Glass Locust and Soot Moth. Offer Sounding to the Locust’s first Fang.

!Large-print Feed hides the Pruner's move and plate

The panel covers **53.2 of the first tile’s 96.3 virtual pixels**, including its number. It clips Tidy Rows, and the raised Sounding covers the Pruner’s plate. The Lens Bearer, Dark Matron and Brass Mantis trio also had a smaller intersection.

The existing test checks the tiles against one another, teeth, rule box and buttons. It never opens a proposal.

In [combat.gd:839–889](../../game/ui/screens/combat.gd), constrain the panel’s right edge to the first occupied move group. Move supplementary explanation into an expandable section where necessary. Add proposals and donor bounds to [check.gd:156](../../game/dev/check.gd).

Measured intersections

**2. Preserve the hero’s complete decision information.**

The enlarged question now repeats current HP, Guard and four heroes’ resources. Yew’s field Briar count is absent from `_standing()` at [combat.gd:894](../../game/ui/screens/combat.gd). Restore that number. Shorten the large-print question enough to preserve some hero silhouette when space allows.

**3. Restore controller focus safely.**

[main.gd:155](../../game/ui/main.gd) attempts to restore focus to controls that can no longer accept it. Check visibility, effective focus mode and disabled state before grabbing focus, then fall back to the first usable control.

Controller warnings

### Balance and pacing — 8.8

**1. Reduce the worst ordinary Orchard encounter first.**

| Encounter | Fights | Mean HP lost | Deaths |
|---|---:|---:|---:|
| Pruner + Glass Locust + Soot Moth | 57 | 20.68 | 8 |
| Grave Hen + Fruit Thief + Soot Moth | 33 | 23.52 | 7 |
| Grave Hen + Soot Moth + Fruit Thief | 69 | 16.06 | 11 |
| All second-region elites | 879 | 10.39 | 38 |
| All second-region trios | 429 | 15.58 | 44 |

The first trio is an ordinary authored fight. Even restricting the second batch to entries at 40 HP or higher, it cost 17.62 HP across 24 encounters.

In [formations.txt:27](../../tools/content/formations.txt), replace Covering Blow on `pruner glass_locust soot_moth` with a less punishing interaction. The current opening can make stealing a Fang increase incoming damage, while Pruner also consumes the third card played. My capture shows 41 HP remaining without the theft versus 39 with it.

Test the two Grave Hen ambush orderings separately. The same enemies open on different rows, creating an unusually large difficulty difference. Preserve the ambush premium.

**2. Finish redistributing pressure in Noon.**

Lens Bearer with Comet averaged 13.54 HP lost with 10 deaths in 37 encounters. Lens Bearer with Usher averaged 14.73 with seven deaths in 37. Other third-region pairs collectively averaged 9.50.

Their bonds have changed successfully. The second batch also shows low entry HP, particularly against Usher, so I would replay those losses by route and opening hand before further weakening the individual enemies. Test a gentler opening row or bond in those two formations.

**3. Make Glass Locust’s advertised rule available in ordinary solo combat.**

[Glass Locust](../../game/content/enemies.json) announces Bitter Husk, which grants a Shard when its Guard breaks. Its entire solo pattern is Fang and Star. It starts with zero Guard.

The existing [test](../../tests/suite.gd) manually supplies four Guard. Give it that initial Guard in real combat, or restore a Shell to its pattern and retune the affected formations.

I would keep the gentle first encounters. Opening solos cost the bot nothing in 912 of 2,020 fights. Splinter Ray improved from roughly 1.0 to 1.42 HP lost, although 151 of 244 were still free. Its revised split attack is a worthwhile improvement.

## 4. Round-six disposition

| Previous finding | Round-seven result |
|---|---|
| Silent change of saved rules | **Fixed in normal operation.** Version 4, content fingerprint and archive notice work. Archive failure remains unsafe. |
| End Turn lit during the handoff delay | **Fixed.** Button and action share the 350 ms gate. Both turn checks passed. |
| Same-turn action shortcut | **Fixed as intended.** It remains dimmed and usable during same-turn resolution. |
| Noon multihit wording | **Partly.** Two Bodies and Dawn Raid pass. Parallax still fails. |
| Net Widow returning the last Fang | **Fixed for Widow.** The broader warning is partly fixed because Unpaid Bill still produces a false count. |
| Last Fang below 25 enemy HP | **Fixed** for a genuine final persistent Fang. |
| Gold Usher and earlier-play wording | **Partly.** Rules and refusal count Memories correctly. The tile tip still contradicts the rope. |
| Wild donors, printed-zero cost, capped small meals | **Fixed** in the reviewed card, tip and glossary paths. |
| Crab lesson quiet after an early attack | **Fixed.** The new fallback branch is present. |
| Seven overlapping trios and enlarged pairs | **Fixed at rest.** All supplied and additional staggered-row checks passed. Proposal overlap remains. |
| Feed covering the hero and current stats | **Partly.** Ordinary layouts work. Enlarged questions preserve most stats, but hide the hero and omit Yew’s total. |
| Large-print enemy names under the hand | **Partly.** Resting hands improved. Raised donors can still cover entire plates. |
| Eight-card donor neighbors | **Fixed** in the supplied Rook Post fixture. |
| Thread over badges and names | **Fixed** in the inspected captures. |
| Memory beneath the long question | **Fixed** in the supplied long-question fixture. |
| Practice button and chart notices | **Fixed** in the inspected captures. |
| Region banner, relics and teeth | **Fixed** in the inspected chart layouts. |
| Excessive crushing burst | **Fixed.** The smaller impact preserves the pose and health information in the sampled strips. |
| Insomnia, Witness Fee and Gull guard numbers | **Fixed.** Frame-by-frame crops show distinct labels and numbers. |
| HP forecast line through digits | **Fixed** in code and reviewed captures. |
| Store images still stale | **Fixed.** All eight JPEGs changed. The lead picture shows 12 HP, then 0 versus 5. |
| Press sheet falsely calling all eight recorded | **Fixed.** It identifies the two staged fights correctly. |
| Lens Bearer pairs | **Partly.** Improved bonds, continuing outliers in my sample. |
| Splinter Ray and gentle singles | **Partly.** Split opener implemented. Ray, Monger and Hound remain inexpensive. |
| Lidless | **Improved.** Across 70 encounters, 12.67 HP lost and seven deaths. |
| Ignored root balance overrides | **Fixed.** Builder rejects unsupported root keys, enemy IDs and properties. |
| Second opening elite | **Partly.** 7.14 HP average and one death in 487, with generally healthy entry HP. |
| Maren collapse and Yew stalls | **Fixed.** Both clear region one consistently. Later hero performance still differs materially. |
| Short boss phases and earlier boss extremes | **Fixed or not reproduced.** No broad phase extension warranted. |
| Boss loudness inversion and overload | **Fixed** by decoded measurement. |
| Marsh melody and thin passages | **Improved.** Marsh remains slightly recessed in a high-band comparison. |
| Text-player raw bookkeeping | **Partly.** Owed effects are readable. `half true`, `phase 1` and `broad 1` still appear. Once-per-turn relic usage is silently omitted. |
| Previously fixed puzzle tables, Codex focus, island halos, tutorial captures and defeat advice | **Retained** in the tests and inspected material. |

The text-player omission has a concrete cause. [play.gd:87–94](../../tools/play.gd) looks up complete limit keys in the relic registry, while [combat.gd:908–934](../../game/core/combat.gd) stores keys such as `gravel_tooth:0`. Resolve the ID before looking up the name. The player also fails to print the replacement boss and moves promised by the Signpost Painter, which the graphical story screen does show.

## 5. Sound and the owner’s exclusion

I decoded 71 music files and 86 effects, inspected the synthesis code and measured the mixes using the shipped gain tables.

- Loudest decoded music stem was −1.41 dBFS.
- Loudest decoded effect was −1.22 dBFS.
- Fullest tested music-plus-weather mix was −1.48 dBFS, transformed Last Shadow.
- Transformed Ink Tide reached −1.58 dBFS, correcting the previous overload.
- Every boss entrance exceeded its ordinary fight by 0.7–1.5 dB under the builder’s estimator.
- Elite bar ranges were approximately 5.0–6.3 dB.
- No effect triggered the steady-high-tone detector.

Decoded measurements · Additional dynamics and spectral measurements

**No definite bell, chime, prohibited player-facing word or corresponding sound source found.** I examined the actor, card, prop, relic, event and background sheets, promotional art and captures. The incidental text match remains “belly.” Toll Gull charges a fee.

The strongest sustained music candidates worth listening to are `market_melody` at approximately 560 Hz for 2.48 seconds, `under_byway` at 528 Hz for 1.60 seconds and `sun_byway` at 700 Hz for 1.44 seconds. They are consistent with the authored instruments. Spectral analysis cannot establish perceived timbre.

## 6. Three things that most hurt a first impression

1. **The first crowded large-print theft can hide the very move being evaluated.** This looks broken at the moment the game needs to earn trust.
2. **The first demonstrably incorrect card description damages confidence in the entire forecast system.** Harvest Supper names a resource its intended hero does not have.
3. **The opening can undersell the danger of the central bargain.** The store picture now communicates the hook beautifully, but nearly half the bot’s introductory solo fights cost nothing. Keep the gentle tutorial while making subsequent enemy habits consistently meaningful.

**Release gates:** human playtests, human listening including the owner’s sound exclusion, accessibility sessions and Windows, Linux and Steam Deck verification remain outstanding. None received a score deduction.

The highest-value next pass is save integrity, combat wording and proposal layout. I would prioritize those before adding more content or animation.
