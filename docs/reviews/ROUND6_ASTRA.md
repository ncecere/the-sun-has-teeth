# The Sun Has Teeth · Round six

**Eight of twelve categories reach 9.0.** Reviewed checkout `25671b6` against leading shipped deckbuilders. The unseen-turn skip is fixed. The highest priority defect I found is a silent change of rules on resume. The clearest misleading number came up twice in an ordinary Vesper run.

| Category | /10 | Judgment |
|---|---:|---|
| Gameplay depth | 9.3 | Spending a Memory can change Orbit, deny a theft target, or make the next bite unnecessary, and the best order kept changing mid-hand. |
| Balance and pacing | 8.8 | Fight lengths and Maren's opening are healthy, but two ordinary Noon pairs punish the player more than most elites while Splinter Ray seldom makes its rule matter. |
| Onboarding and clarity | 8.7 | The Crab now teaches a line even after an early play, but a live multihit number and the last-Fang warning can teach false rules. |
| UI and usability | 8.8 | Study, comparisons, forecasts and turn handoff are strong, but loading the same saved deck can silently change what its cards do. |
| Art quality | 9.4 | The City reads as whale, settlement and threat at once, and the card prints preserve recognizable objects at hand size. |
| Art style consistency | 9.2 | The restored settlement, actor outlines, torn impacts and small paper objects now share convincing ink edges. |
| Animation and feel | 9.1 | The donor, tile and spirit have a clear sequence of ownership, and the five attackers have distinct anticipations and recoveries. |
| Backgrounds and variety | 9.4 | Regional shops, refuges, altered arenas and the rebuilt island make travel legible even without labels. |
| Content variety | 9.2 | Five engines, 238 non-token/non-curse cards, 84 relics, 67 enemies, 58 formations, 61 events and 25 contracts support different kinds of mastery. |
| Writing | 9.3 | The Signpost Painter makes rerouting a boss funny, and the two identical captains each secretly offering a purse land the joke just before the choice. |
| Audio, measured | 9.0 | The new dynamic arc and decoded effect margins are convincing, with a small remaining Market level inversion and a single pre-limiter overload. |
| Accessibility | 8.8 | Reduced motion retains readable contact and the Memory slot survives the long question, but enlarged layouts still obscure a practice control and combat information. |

## The three biggest first-impression problems

1. **The lead store picture demonstrates dying either way.** [01_steal.jpg](../../store/screens/01_steal.jpg) still has 4 HP, a locked 5, two zeroes and the old panel. The new scenario in [tour.gd:429](../../game/dev/tour.gd) correctly gives **0 versus 5 HP** when I run the 12 HP fixture. Export that frame to the shipped JPEG and inspect the eight deliverables. None of the eight tracked images changed since round five.
2. **The first large-print theft erases the person doing it.** [big_fight_c](../../tests/out/big_fight_c_1280x720.png) hides Orrin and his plate. The 16:9 ordinary version now works beautifully.
3. **The first reassuring warning can contradict the move it describes.** The Widow can promise to return your Fang while the same question says it is gone for the fight. This is particularly costly in a game built on trusting the comparison.

## What I played and checked

I used the real text player at rank zero and stopped after the first bargain with Maren and at the opening of the next fight with Vesper. I used numbered commands and made some sequencing mistakes, including passing up a ready Memory at the Winch. These are play observations, not estimates of human win rates.

| Voyage | Route | Fights / turns | Feeds / Memories / bites | Boss HP before → after | Turns / transformed |
|---|---|---:|---:|---|---:|
| Maren, `tideglass classic` | Salt Roads → Orchard | 6 / 25 | 17 / 15 / 5 | City That Swims, 67 → 61 of 76 | 7 / 3 |
| Vesper, `waxing` | Hanging Market → Orchard | 5 / 19 | 12 / 9 / 4 | Weather Seller, 45 → 33 of 60 | 5 / 2 |

Maren left both Keel Eater hits intact on turn two. The stolen Shell, Numb and Apron covered all 20, kept two teeth lit for Pliers and deferred the bite. At the City I deliberately paid 3 HP for the third different suit at the form floor. That canceled 12 enemy Guard, opened the windows for 8 Guard and supplied another 12 plus 5. Vesper used fog to trade Ephemeris for Shell, weakened an 18 to 14 with its Keepsake, blocked it and reflected 4 with Loaded Shell. A Dark draw later put Perihelion into Noon for exactly the Seller's final 12. Those are good reasons to keep the basic rules and phase lengths.

I ran the nine test groups in a copy under /tmp with a separate home. **62,374 checks passed** across golden 39, rules 352, cards 45,304, text 1,892, promises 1,039, run 2,508, save 1,217, charts 10,000 and voyages 23. Both turns flows passed separately, 2,622 checks for Last Shadow and 3,431 for Crab. Some headless screen probes and the Crab check reported object cleanup warnings on exit. I found no evidence from those alone of a growing in-play leak.

I examined the 20 opening frames, ordinary and enlarged combat, 720p, 800p and ultrawide layouts, all store images, island and endings, shops, refuges, charts, deck, Codex, contracts, rewards, card, actor, event and relic sheets. I read motion strips for all five heroes, enemy turns, guards, Feed, Memory, reduced motion, changes and chart travel. Frame sequences do not measure input latency.

## Defects and the shortest path to 9

### UI and usability

1. **High, saved rules change silently.** In `8c16bda` create Yew, seed `sea6`, add unupgraded Thorn Switch and save at the chart. Open that slot in `25671b6`. I got 62 maximum HP from the old run and 4 twice from the new card, previously 3 twice. A fresh Yew has 68 HP. Both builds write content version 3 and the load notice was empty. [db.gd:4](../../game/core/db.gd) and [app.gd:197](../../game/app/app.gd) already support the documented archive-and-notify policy. Increment the rules version, preserve progress, and test loading a prior-build fixture. Include a version check when shipping changed card and enemy behavior. [Old writer] and [new reader].
2. **Low, lit button eats the first click.** On the frame the new hand settles, End Turn is bright and enabled but [combat.gd:933](../../game/ui/screens/combat.gd) discards it for 350 ms. Enable it on expiry. Keep deliberate same-turn fast play. The brief overstates the lock on other actions. I sent Memory through the viewport 0–2 ms after `seen == 2` and the Crab went from 38 to 34 through 4 Guard. The hand was present. [Probe]. Only End Turn has the extra delay. The frame test calls the method directly and checks 250 ms, not every input path for 350 ms.

### Onboarding and clarity

1. **Medium, Noon overstates multihit damage.** As Vesper, upgrade Two Bodies and play it at Noon on an unguarded target. [The live line and hits] are “Deal 6+2 twice” and **8, 6**. The same thing happened again on turn four. [Describe:36–61](../../game/core/describe.gd) inserts the bonus into the repeated amount. [Combat:486](../../game/core/combat.gd) consumes it once. Say “Deal 6 twice. First hit +2.” Use that qualification for multiple targets too. Test the card face and tip against the hit sequence.
2. **Medium, last-Fang warning is sometimes false.** Give Yew Sounding as the only Fang, Salt Walls, Rook Post and Cuttings. Offer Sounding to a fresh 42 HP Net Widow. [Combat screen:810–813](../../game/ui/screens/combat.gd) subtracts one even when Catch and Release returns it. In my fixture the count stayed at one and after Cuttings the Widow fell to 39 without a stolen attack. Suppress the warning for a returned donor, count persistent Fangs after the action, and say only how many remain. Briar, retaliation and other non-Fang damage exist. The warning also stops at 25 total enemy HP. [Reproduction].
3. **Low, two remaining play counts and inconsistent donor help.** Against Gold Usher with Shell Memory ready, play it, then Refraction as the first actual card. The Usher takes 5 instead of 3 and the first tile unlocks. The tooltip still says “per card” and the Usher and refusal say two cards. Use “play” and explain that Memories count in [Describe:32](../../game/core/describe.gd), [Gold Usher](../../game/content/enemies.json) and [Combat:181](../../game/core/combat.gd). With Patchwork Sail in hand, click Crab's Fang before selecting a card. [The click message](../../game/ui/screens/combat.gd) omits the alternate donor named by the tip. Use one eligibility formatter, say “any eligible deck card” in fog and state “half the capped amount, rounded up” in the Memory glossary.

### Balance and pacing

I ran two sequential smart-policy batches with all heroes on seeds 427–490 and 910–981. The second logged entry HP as well. **680 voyages, 9,535 fights.** The same seed can expose several heroes to the same route. Small formation samples are tuning leads. [Matched results] and [additional results].

| Hero | Cleared first region / 136 | Beat third boss / 136 | Beat First Hunger / 136 |
|---|---:|---:|---:|
| Orrin | 129 | 75 | 65 |
| Sela | 133 | 80 | 64 |
| Yew | 135 | 74 | 68 |
| Vesper | 131 | 86 | 76 |
| Maren | 129 | 97 | 80 |

The third column includes players who went on and lost at First Hunger. [QA](../../docs/QA.md) should drop “and goes home” from that measure. Only four of 412 third-boss clears actually went home without attempting the final fight. Both batches gave medians of 3, 5, 7 and 9 turns. The reported hero ordering is broadly plausible. I did not repeat the maker's exact 144-seed set.

1. **Redistribute pressure in two Noon pairs first.** Lens Bearer with Starved Comet cost 15.67 HP with 8 losses in 27. Lens Bearer with Gold Usher cost 16.29 with 6 in 21. Other third-region pairs averaged about 8.5, elites 10.25. The Usher deaths in my extra batch all share seed 963, entering with 26, 31 and 23 HP. Replay those plus Orrin seed 936, who entered Comet at 40. In [formations.json](../../game/content/formations.json), test a bond that blunts the partner when stealing instead of stacking Blood Price or Overlooked on Focus. Compare by entry HP and opening hand before changing the solos.
2. **Make one gentle enemy's rule worth seeing.** Splinter Ray cost 0.98 HP, with 95 of 126 free. Its single opening Fang is an obvious theft and its consolation Shards rarely have a chance to matter. Test splitting its 8 into 5 and 3 in [balance.json](../../tools/content/balance.json) and recheck its pairs. Keep the tutorial Crab. Avoid a region-wide increase. I took 23 from Winch, and the bot selected its second elite with high HP.

### Accessibility

1. **Keep notices off actionable controls.** In [big_heroes](../../tests/out/big_heroes_1280x720.png), trigger “Something to Chew On” while practice is locked. I measured Meet everyone at x48–294, y906–962 and the notice at x30–508, y861–968 on the virtual canvas. It hides the entire button for several seconds. Reserve the upper row in [heroes.gd:42](../../game/ui/screens/heroes.gd) and [main.gd:77](../../game/ui/main.gd). Move chart notices off the nodes too.
2. **Keep the live plate and opponent labels during large-print Feed.** In [big_long_feed](../../tests/out/big_long_feed_1280x720.png) Tow Line covers Ink Bailiff's name, the thread runs through Catch and Release, and the entire hero plate disappears. The comparison repeats outcomes but omits current Guard and Surge, which matter to Riptide. At [combat.gd:838–855](../../game/ui/screens/combat.gd) keep a compact current-stat line and tuck the explanatory material behind an expandable control before scaling it down. Route the thread behind the badge and label. At [line 581](../../game/ui/screens/combat.gd) reserve the donor width in an eight-card proposal too. In the full-hand fixture offer fourth-card Rook Post. Moon Hook and Sounding centers are 99 units apart while the preceding text box alone is 114 wide. Use the actual gap for each tab. [Measured bounds].

## Round-five disposition

| Prior finding | Result in this build |
|---|---|
| Unseen ordinary turn, Last Shadow and Fleet change, End Turn over Feed | **Fixed.** The frame checks passed. I also repeated the actual key event with warnings on at the old empty-hand Crab and empty-tile Fleet windows. Both remained on turn two. The Feed question greys the button and intercepts End Turn. |
| Gold during same-turn attacks | **Partly.** It fades to 60% but remains actionable by design. I favor keeping the shortcut and differentiating the handoff delay. |
| Bailiff +55, hidden +2, Lion and Sleepless crowding, repeated impact burst | **Fixed in the sampled strips.** Gains sit below the moves, hits separate and the smaller burst leaves the posture readable. |
| Hero hidden by proposal, ultrawide, thread and adjacent faces | **Partly.** Ordinary and ultrawide are clear, and Sounding is visible. Large print still masks the hero, and the thread crosses the selected badge and caption. |
| Memory under the long proposal, missing explanation, positive HP qualifier | **Fixed for reported cases.** Long Slack plus Full Stomach ends at y676, Memory starts at 720. Return and carried Hunger are explained. Positive proposals now say “If you feed.” The size clamp still has a lower bound, so this does not prove every possible combination fits. |
| Top bars, hero tabs, full hand, practice button, notices | **Partly.** Larger stats and tabs, legible ordinary eight-card strips and an enlarged practice button. See the notice and proposal cases above. Two-card comparison still fit at both scales. |
| Codex focus and missing tutorial captures | **Fixed.** Enemies has both selection and ring. Both tutorial PNGs are present. |
| False defeat lesson, fallback and tutorial after a play | **Fixed.** The two lethal thefts no longer earn a survival claim. The old sequence correctly points back to turn two. Salt Wall then Sounding now recommends Riptide for 15 using one Surge. [Lesson output]. |
| Printed zero, cap, wild donor and plays | **Partly.** Printed cost, selected small-meal cap, Patchwork Sail tip, Winch, Quarter Moon and Untrue Knife are corrected. See the remaining glossary, click and count cases. |
| Text player raw Memory and counters | **Partly.** Ready and playable Memory use the same human text and “hurt 1” is gone. Raw dictionaries and internal keys still appear in owed effects, counts and limits in [play.gd](../../tools/play.gd). |
| Maren collapse, Yew and bot stalls | **Fixed for the reported early collapse.** The policy penalizes exhausting Fangs. Maren and Yew now start at 76 and 68. Maren cleared region one 129/136. Her later lead merits watching. |
| Ignored overrides, second elite | **Partly.** The nested source and shipped data agree on Keel 12/8 locked second and Auctioneer 8/8 locked second. The builder still silently ignores unexpected root keys. On the matched seeds the second elite cost rose from 5.69 to 6.75, with 0/119 deaths. Across both batches 7.27 and 1/320. |
| Gentle opening singles | **Partly.** Matched free fights fell from 330/569 to 269/565. Across both batches Giant, Broker, Gull and Saint cost 3.33–3.79. Bailiff 1.70, Monger 1.84, Widow 2.12, Hound and Walker 2.20, Eel 2.71. Ray remains the outlier. I counted 42 changed enemy records. |
| Letter, Librarian, Sleepless, Orchard and short second forms | **Fixed or no repeat of the named extremes.** Letter 5/98 deaths, Librarian 8/79, Sleepless 1/41, Wolf 19/225 and Bride 13/196. Regional transformed medians center on three turns, final four. No case for delaying the change or raising all HP. |
| Puzzle drift | **Fixed for move tables.** Every enemy in all 25 contracts has its own moves, passed into the reducer. Solutions passed. Other shared rules and card changes can still affect puzzles. |
| Island halo | **Fixed.** The narrow ink edge in hub_settled leaves the gaps in the silhouettes open. |
| Store images | **Not fixed in the delivered files.** The source scenario changed. The first JPEG remains the old fatal choice. |
| Decoded peaks, spectral check and victory pitch | **Fixed.** Block now −1.42 dBFS, Block take 3 −1.51, Maren take 3 −1.54. The boss victory reed moved down an octave. Ordinary win is unchanged. The decoded check and advisory spectral flag exist. |
| Thin section, elite dynamics, Marsh/Sun figures, boss lift and summed margin | **Partly.** Dynamics and the final figure improved materially. Market, ordinary Marsh and the combined Ink Tide peak remain exceptions below. |

## Sound and owner exclusion

I decoded all 71 music files and 86 effects. The largest individual peaks were −1.20 and −1.22 dBFS. Using the [live gains](../../game/app/sound.gd), stereo ambience starting at the same frame, unity sliders and −3 dB headroom, the transformed Ink Tide mix reached **+0.34 dBFS at 44.282 seconds**, one sample over unity. Defaults attenuate it and a master limiter follows. This alone does not demonstrate audible clipping. Add a summed-output check and trim that local crest.

Using the builder's own loudness estimator, Market fight measured −19.61 dB, Debt Collector −20.61, Seller −20.47. Lower the Market fight melody slightly before raising the bosses. The blanket claim of 1–2 dB lift does not hold. Ordinary Marsh's melody remained about 1.8 dB below the rest above 300 Hz in a left-channel comparison. The final figure was near parity. Elite stereo bar ranges were 5.0–6.3 dB and first forms 4.2–8.0. First Hunger bars 20–23 now sit about 1.6 dB down before transformation and 1.4 down after. [Bar and peak measurements] · [Builder loudness comparison].

**No definite bell, chime, prohibited player-facing word or sound source found.** I checked the art sheets and captures, searched the game and store copy, examined synthesis and ran the steady-tone test across all effects. No effect triggered it. Toll Gull charges a toll. The incidental text match in Ballast is “belly.” A spectrum cannot clear timbre. Human listening, human play and accessibility sessions, and Windows, Linux and Steam Deck checks remain gates and cost no points. I made no repository changes.
