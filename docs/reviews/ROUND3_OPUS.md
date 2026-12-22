Round 3, Claude Opus 5.6 (effort high), build feeab98.

# Independent review, round 3: The Sun Has Teeth

**What I did**
- Read about 60 captures and strips at full size.
- Played one full region through the text player with each of two heroes. Both runs were Salt Roads and both ended at the Dry Fleet. Yew finished at 47/60 HP and Sela at 58/66.
- Ran 56 bot voyages per hero at rank 0.
- Measured the 57 music files and about 86 effects.
- Read the code behind anything I doubted.

**Limits**
- I measured the sound but did not hear it.
- I judged motion from frame strips, not live play.
- I played no second or third region by hand.
- Many 2560x1080 and 1280x720 captures date from 01:53, before the latest work. Every picture I fault below is from 03:40 or later.
- I changed nothing in the repository. The new guard paintings showing in git are not mine.

**No bells:** I found none in any picture I opened, in the text, or in the measured spectra. A human ear is still the final gate.

## (a) Scores

| Category | Score | Why |
|---|---|---|
| Gameplay depth | **8.9** | Steal, Memory and Hunger give real choices; I declined to feed on several turns for good reasons, though feeding is still right on most. |
| Balance and pacing | **8.6** | The difficulty curve now climbs properly, but heroes sit about 20 points apart and region 1 is gentle. |
| Onboarding and clarity | **8.7** | The opening and Feed panel teach the core idea well, but 15 keepsakes are worded one turn early. |
| UI and usability | **8.5** | Forecasts were exact every time I checked, but notices and banners still cover what the player is reading. |
| Art quality | **9.3** | The creatures, bosses and stages stand beside the best in the genre. |
| Art style consistency | **8.7** | The paintings agree with each other; the flat code-drawn effects and the hub patches do not. |
| Animation and feel | **8.6** | Every boss change I saw is its own event, but motion jumps between single poses and some labels float loose. |
| Backgrounds and variety | **9.2** | Regions are distinct, and several have more than one strong stage. |
| Content variety | **8.6** | 244 cards, 84 relics, 67 enemies and 61 events, but about half the normal enemy rules repeat. |
| Writing | **9.4** | Specific, funny and sad, and consistent in everything I sampled. |
| Audio | **8.3** | Songs now develop and boss themes are audible, but the mix gets quieter when a boss arrives. |
| Accessibility | **8.3** | Good range of options, but 150% text cuts off rules at 1280x800. |

**Your two disagreements**
- **Second forms:** you are right. The Dry Fleet's lasted two to three turns for me, and bot samples agree with 2 to 4.
- **Shops:** I accept that they change by region.

## Round 2 complaints

**Fixed**
- Silent opening sounds.
- Memory flying the wrong way.
- Missing starter art.
- Unclear boss counters, except the Postmistress.
- Identical boss changes and buried boss themes.
- Elites that never got harder, and a final boss easier than region 3.
- The study panel's next row.
- Chart labels lost in the Hanging Market map.
- Second-form music on resume (from the code only, `combat.gd:151`).

**Still open**
- Hub seams and hero outlines.
- Overlaps at 150% text.
- Notices over content, and the change banner over the boss.
- Repeated enemy rules.
- The Postmistress's empty counter.
- Detached damage numbers.
- The hero win-rate spread.

## (b) What would bring each category to 9

### Gameplay depth (8.9)
1. **Make declining to feed pay more often.** The best decisions I met came from Salted Twine, Ink Bailiff's Star, Dry Fleet's Broadside and the Covering Blow bond. Most normal enemies have nothing like them. Give `tithe_crab`, `salt_giant` and `splinter_ray` one move each that is worth letting happen, as the Bailiff has.
2. **Give the plain Fang cards a second question.** 28 Fang cards only deal damage. Start with the commons, and add a condition on Hunger, on an unfed turn, or on the suit last stolen.

### Balance and pacing (8.6)
1. **Close the hero gap.** Combined bot win rates over 56 voyages each:

   | Hero | Win rate |
   |---|---|
   | Vesper | about 61% |
   | Maren | about 57% |
   | Orrin | about 46% |
   | Sela | about 41% |
   | Yew | about 41% |

   Trim Vesper's Noon bonus or Dark reward by one step. Give Sela and Yew one stronger starter each (`Hand Glass`, `Thistle`). Aim for a spread of 10 points or less.
2. **Make region 1 bite.** Its elites cost the bot a median 5 HP. Sela beat the Dry Fleet with two added cards and one upgrade, and took no damage except the 5 HP bite. After its turn 5 blow it plays Star 3 and Shell 8 and threatens nothing. Put a Fang of about 8 in that row.
3. **Even out the bosses.** `ink_tide` caused 4 of 11 boss defeats in its sample, at a median cost of 17 HP. The Dry Fleet's median cost is 6.5. Remove one Brine cycle from Ink Tide's first form.

### Onboarding and clarity (8.7)
1. **Correct the keepsake wording.** The Feed panel shows "Next turn: Hit one enemy for 7, free", then "Keepsake: Next turn gain 8 Guard". The gift runs when the Memory is *played* (`game/core/combat.gd:287`), so the Guard comes one turn later than it reads. I misplayed because of this.
   - It affects `salt_giant`, `keel_eater`, `soot_moth`, `granny_graft`, `wax_sentinel`, `moon_calf`, `mother_of_tides`, `page_of_suns`, `stilt_walker`, `pocket_choir`, `toll_gull`, `auctioneer`, `debt_collector`, `reed_ferryman` and `candle_thief`.
   - In [describe.gd:181](../../game/core/describe.gd), write "When played: gain 8 Guard the turn after".
2. **Show the Postmistress's counter at zero.** "Memories this turn" shows essentially nothing in [strip_foe_postmistress](../../tests/out/strip_foe_postmistress.jpg). Show "0" with empty sockets.
3. **Make the loss advice name a decision.** The fallback line at [run.gd:848](../../game/core/run.gd) is generic. Name the last turn where an available Feed would have prevented the most damage.

### UI and usability (8.5)
1. **Move notices off content.** They cover the title "Take a card, or keep your deck lean" in [strip_kill_and_reward](../../tests/out/strip_kill_and_reward.jpg) and the merchant's quote in [big_shop_1280x800](../../tests/out/big_shop_1280x800.png). The comment at [main.gd:193](../../game/ui/main.gd) says "Low on the left", but the code aligns them top right. Do what the comment says.
2. **Grey out End turn when it is not the player's turn.** It stays bright gold through every enemy turn and boss change (`end_b`, `combat.gd:263`). Dim it from submission until the new hand arrives.
3. **Move the "X changes" banner off the boss.** It crosses the body in every change strip I opened, for example [the Upside-Down King](../../tests/out/strip_change_upside_down_king.jpg). Put it in the empty hand area (`_banner`, `combat.gd:1258`).
4. **Fix selected names in Custom voyage.** Gold "Palace of Noon" on a cream picture and gold "Orrin" on a gold tile barely read in [custom_1600x900](../../tests/out/custom_1600x900.png). Keep the text cream on a dark strip and let the frame show selection.
5. **Keep the HP number readable on death.** "0/39" disappears inside the cream drain bar. Draw the number above it with its dark outline.

### Art style consistency (8.7)
1. **Replace the flat code-drawn effects with inked ones.** They look like vector shapes beside engraving. In order of harm:
   - Ink Tide's plain teal discs ([strip](../../tests/out/strip_change_ink_tide.jpg)).
   - The yellow starburst and bent lines under the Upside-Down King.
   - The Bride's zigzag thorns.
   - The First Hunger's two-tone triangle teeth.
   - Mother of Tides' dotted moon.
   - The blue Guard fan.
2. **Finish the hub.** In [hub_settled_1280x800](../../tests/out/hub_settled_1280x800.png), smoky orange contours still ring each restored patch across sky, mountains and water. All five heroes have a thick yellow sticker outline. Repaint one whole restored hub and mask along roofs and shoreline. Swap the outline for a contact shadow, and show it only on hover.

### Animation and feel (8.6)
1. **Fill the hole in Ink Tide's change.** The boss is gone for roughly six of 20 frames, leaving a few wave lines on an empty stage. Bring up the new form as the old one sinks, or let masks and arms break the surface.
2. **Attach numbers to bodies.** The "-3" from Quills appears at the hero's home spot while the hero is still at the boar ([strip_move_gardener](../../tests/out/strip_move_gardener.jpg)). "+3 / Insomnia" hangs in the air during Sleepless's lunge. Read the actor's current position each frame.
3. **Draw the Guard number above the fan.** The scales cover it in [strip_guard](../../tests/out/strip_guard.jpg) and on Vesper's "+2" in [strip_move_astronomer](../../tests/out/strip_move_astronomer.jpg).
4. **Raise the fed card above both neighbours.** For about eight frames Riptide sits in front of the left card but behind the right one ([strip_feed](../../tests/out/strip_feed.jpg)). Set its z-order when Feed is chosen.
5. **Give Star moves a body action.** Ink Bailiff's Star resolves with no change of pose in [strip_guard_ink_bailiff](../../tests/out/strip_guard_ink_bailiff.jpg). Reuse the wind-up painting with a short lift.
6. **Finish the missing guard paintings.** `splinter_ray`, `envelope_bat`, `candle_thief`, `well_keeper`, `coal_angel` and `pocket_choir` had none. `lens_bearer`, `blind_cartographer`, `star_louse` and `moon_calf` appear to be under way.

### Content variety (8.6)
1. **Replace the repeated enemy rules.** Keep the first of each group and rewrite the others around their own fiction:

   | Rule | Enemies |
   |---|---|
   | Halves the first hit | `kite_eel`, `soot_moth`, `blind_cartographer` |
   | First Fang costs HP | `quill_boar`, `splinter_ray` |
   | First fed card returns | `net_widow`, `envelope_bat` |
   | Unfed turn gives it Guard | `stilt_walker`, `crane_knight`, `dark_matron` |
   | Guard on your 4th or 5th card | `grandfather_winch`, `pruner`, `librarian` |
   | Stronger Fangs below half HP | `wax_sentinel`, `starved_comet`, `matchbox_king` |
   | Parting blow | `bark_witch`, `moon_calf`, `grave_hen` |

   For example, Soot Moth could dim one of your cards, and Blind Cartographer could swap its two moves when hit.
2. **Finish the bonds.** About 19 of the 55 groups in `formations.json` have an empty bond, although the brief says every authored group has one. The rest share five types. Fill the gaps and add two types, such as "steal from both in one turn" and "the survivor takes over the other's next move".

### Audio (8.3)
1. **Make the boss arrival get louder.** Estimated from the mix table and stems:

   | Fight | Overall | Above 180 Hz |
   |---|---|---|
   | Normal | about -15.5 dB | -20.4 dB |
   | Elite | -14.9 dB | -19.5 dB |
   | Boss, first form | **-18.6 dB** | -22.4 dB |
   | Boss, second form | -17.4 dB | -20.8 dB |

   In `MIX` ([sound.gd:7](../../game/app/sound.gd)), raise boss pulse from .56 to about .8 and boss lead from .7 to about .9. Scale "turned" to match. Lower fight and elite by about 1.5 dB, because their peaks reach +0.3 to +2.1 dB before the limiter.
2. **Give bosses some middle register.** Only 7 to 25% of the boss figures' energy sits above 400 Hz, so small speakers lose them. Double each figure an octave up with bowed or reed tone, not struck metal.
3. **Vary the region music.** One song covers the map, fights and elites for a whole region. Add a second melody for elites, or alternate two fight melodies by stop.
4. **Separate the hits.** Hits, Guard and block hold 90 to 97% of their energy below 150 Hz, and `hit_maren`, `hit_vesper`, `strike` and `guard` have similar spectra. Give each a different attack above 1 kHz, such as wood, cloth, glass or iron scrape.

### Accessibility (8.3)
1. **Stop cutting card rules at 150%.** In [big_full_hand_1280x800](../../tests/out/big_full_hand_1280x800.png), Night Shawl's "gain 2 Guard" and Ephemeris's "Draw 2" run off the bottom. Neighbours cover the right edge of Moon Hook, Milk Tooth and Star Pin, and the last card covers the Fed pile. With seven or more cards, lift the hand by about 45 px and use the empty strip above it. Shrink art before text, and stop the fan before the piles.
2. **Uncover the choice at 150%.** The Feed panel hides the Hunger sockets and the fed card's top in [big_fight_c_1280x800](../../tests/out/big_fight_c_1280x800.png). Dock it to the left below the player plate.
3. **Finish reduced motion.** [strip_calm_feed](../../tests/out/strip_calm_feed.jpg) still flies the card and shatters the tile. Use a fade and a drawn strike-through.

## (c) Bugs

1. **Keepsake timing is misstated.** Feed any Fang to Salt Giant and read the panel. The Guard arrives the turn after the Memory is played (`describe.gd:181`, `game/core/combat.gd:287`).
2. **Contracts headings repeat.** Open Contracts and scroll: "The middle crossing" appears again after "The last crossing". [contracts.gd:25](../../game/ui/screens/contracts.gd) prints a heading on each change, but the list is not sorted. Sort by region slot.
3. **Notices appear on the wrong side** (`main.gd:36-41` against the comment at line 193).
4. **The Bride's rule box is early.** It says "The veil is closed. No fruit left" while the fruit are still falling (`combat.gd:1740`; [strip](../../tests/out/strip_change_the_bride_of_thorns.jpg)).
5. **Boss change effects cover HP.** The Bride's thorns and the King's starburst hide the boss's number, and the City's beam crosses the player's plate.
6. **Wrong plural on the end screen.** "3, with 1 elites and 0 bosses" (`end.gd:190`).
7. **The text player promises a keepsake for a small meal.** Feeding a 0-cost card lists one that is never given. The real panel is right.
8. **The text player hangs on a missing save.** `tools/play.sh /tmp/none.json` never returned. It should print an error and exit.

## (d) What most hurts a first impression

1. **Important moments are covered.** A notice hides the first reward's title, the banner crosses the boss as it transforms, and End turn glows while it cannot be used.
2. **Flat effects and visible patches sit beside excellent paintings.** Teal discs, zigzag thorns, orange hub seams and yellow hero outlines make finished art look unfinished.
3. **The first boss arrives with quieter music.** The game's biggest entrance measures about 3 dB below an ordinary fight.

**Outside gates, not scored:** human playtests, a human listening pass, and Windows, Linux and Steam Deck testing.
