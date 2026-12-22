Round 4, Claude Opus 5.6 (effort high), build 07ca16e.

# Round 4 review: *The Sun Has Teeth*, build `07ca16e`

**Examined**
- About 60 captures and strips, and contact sheets of the scenes, cards and actors.
- Two hand-played voyages through `tools/play.sh`:
  - **Yew:** cleared the Hanging Market and the Debt Collector, then one full fight and part of a pair in the Orchard. Ended 49/62.
  - **Maren:** cleared the Hanging Market and the Weather Seller, then two fights and a hoard in the Paper Marsh. Ended 67/86.
- 200 voyages by the "smart" bot at rank 0.
- Audio by measurement, plus the code and content behind anything I doubted.

**Not examined**
- I heard nothing. The audio score rests on loudness, spectra and structure only.
- I did not play regions three and four or the First Hunger by hand; only the bot did.
- I did not test a controller, a live window, performance or the higher ranks.
- Nothing in the repository was changed.

**No-bells rule:** I found no bell in word, picture or measured sound. The tonal effects decay fast and have no long inharmonic ring. The final check needs a human ear.

## Scores

| Category | Score | Why |
|---|---|---|
| Gameplay depth | **9.1** | Feeding is a real question every turn. Declining was often right, and habits and bonds change the answer (Broken Crown, Fair Duel, Blood Price). |
| Balance and pacing | **8.7** | Heroes look close, but region one is very gentle and boss danger is uneven. |
| Onboarding and clarity | **8.8** | Forecasts matched every time I checked. One group of keepsakes prints a broken sentence, and Orrin's extra Surge is never explained. |
| UI and usability | **8.6** | Strong study, Feed and deck screens, but notices cover content and the aiming thread crosses other enemies' numbers. |
| Art quality | **9.3** | The scenes, bosses, endings and cards match the best in the genre. Two white cut-out holes in Maren are the visible flaw. |
| Art style consistency | **8.7** | Boss effects are painted now, but the most frequent hit marks are still flat vector shapes, and island heroes gained black halos. |
| Animation and feel | **8.7** | Boss changes are superb (the Unsent Letter folds itself). Routine feeds, guards, Star moves and Memories lag behind. |
| Backgrounds and variety | **9.4** | Every region, shop, refuge and ending has its own striking picture. |
| Content variety | **9.0** | 244 cards, 84 relics, 67 enemies, 61 events and about 58 bonds. Very few habits repeat. |
| Writing | **9.3** | Dry, strange and consistent. "Left Luggage" and "Dead Letter Office" are excellent. |
| Audio (measured only) | **8.5** | Elites and turned bosses have their own music now. The final loop is short and repeats itself, and the mix is bass-heavy and flat. |
| Accessibility | **8.7** | Reduced motion and 150% text really work, with a few holes that remove information. |

## Do round 3's complaints still hold?

**Fixed**
- Contract groups and the Paid stamp, and custom-voyage names.
- End turn greys out during enemy turns and boss changes.
- The change banner sits in the empty hand area.
- Boss effects are painted, and Ink Tide no longer leaves an empty stage.
- The Guard fan is painted, and the Quills number follows the hero.
- The tutorial panel is short, and the Feed panel is docked left.
- The deck has search, filter and order.
- Every group has a bond, and elites have their own music.
- The first-reward title and the merchant's quote are uncovered.
- Plurals, and the error for a missing save.

**Partly fixed**
- The loss lesson now names the turn, but the vague fallback remains.
- Boss music is now louder than fight music in most regions, though not in the marsh.
- Reduced motion is much better, but the stolen tile and Memory spirit are still wrong.

**Still open**
- Flat ordinary hit marks.
- The fed card sliding behind its neighbour.
- Two strips that end before the action they were recorded to show.

## What would bring each category to 9

### Balance and pacing (8.7)
1. **Raise region one's ordinary fights.** Average HP lost per fight was:

   | Enemy | HP lost |
   |---|---|
   | `knife_monger` | 0.4 |
   | `salt_giant` | 0.7 |
   | `kite_eel` | 1.0 |
   | `stilt_walker` | 1.2 |
   | `kelp_hound` | 1.4 |
   | `tithe_crab` | 1.5 |
   | `barrel_saint` | 1.9 |

   By hand, four of my six single normal fights there cost 0 HP. Aim for 3 to 5 by raising second- and third-turn Fangs by 2 or 3, not HP.
2. **Give the Weather Seller teeth.** It killed 0 of 26 bot runs, and I beat it losing 3 HP, all from one bite I chose. Add 2 to its turned Fangs, or shorten the calm day.
3. **Soften Ink Tide.** It cost 21.3 HP and killed 23%, the most costly boss and only in slot two. The Dry Fleet cost 11.1 HP and killed 7%. Cut about 10% from Ink Tide's turned form.
4. **Even out the elites.** `drowned_librarian` (6.4 HP, 0 deaths in 24) is too soft for slot two. `sleepless` (15.5 HP, 31%, 13 fights) is too sharp. Aim for about 10 to 13 HP.
5. **Check `page_of_suns + starved_comet + gold_usher`.** It killed 27%, against 5% for trios overall, but in only 11 fights.
6. **Leave the heroes alone for now.** My sample spread was 27 points. Combined with yours it is about 12, and noise is about ±8.

### Onboarding and clarity (8.8)
1. **Fix the broken keepsake sentence.** See bug 1; I met it on most turns of the Debt Collector fight.
2. **Explain Orrin's extra Surge.** The tutorial says Brace gives 2 Surge, but the card says 1. Add "1 from Brace, 1 from Orrin".
3. **Use one form for keepsakes in the Feed panel.** "Weaken the first Fang of every enemy by 3" does not say it happens when the Memory is played.
4. **Replace the fallback lesson in `run.gd` (about lines 837-850).** "N damage got past your Guard across N turns" teaches nothing. Name the worst turn and one card that was in hand. `end_loss_1600x900.png` also prints "Splinter Ray -0 HP"; drop zero rows.

### UI and usability (8.6)
1. **Move the notice toast.** It hides the stop title and enemy name in `big_chart_1280x800.png`, and list rows in `contracts_1600x900.png`. Reserve a strip in the top bar, or queue notices until the screen changes.
2. **Route the aiming thread around other enemies.** In `bond_feed_1600x900.png` it crosses the Bailiff's "+2" and "Witness Fee". Arc above the tiles, or draw behind them.
3. **Use the empty side space on ultrawide.** In `fight_c_2560x1080.png` the Feed panel covers Orrin's head and body while the gutters stand empty.
4. **Grey End turn as soon as a card is played.** In `strip_move_astronomer.jpg` it stays gold for 9 of the first 16 frames, then greys, then lights again.
5. **Fill the row in the Codex.** `codex_enemies_1600x900.png` leaves a column-wide gap before the scrollbar.
6. **Highlight one button at the gate.** `gate_1600x900.png` rings "Go home instead" and fills "Climb in", so neither reads as selected.

### Art style consistency (8.7)
1. **Paint the ordinary hit marks.** In `game/ui/fx.gd`, `slash` (about line 135) and `_mark` (about 325-380) draw flat polygons for bite, claws, pierce and crush. Four painted sprites like `floor_crack` would fix the most repeated effect in the game. The same red claws cut across the Last Shadow's painted change (`strip_change_the_last_shadow.jpg`).
2. **Remove the island halos.** `hub.gd:27-28` with `actor.gdshader:79` uses rim colour `#04100f`, which leaves a thick jagged edge on Vesper, Yew and Sela. Use a thin warm rim or a soft ground shadow.
3. **Replace the plain rings.** The expanding ring on Memories, orbit steps and the Unsent Letter's change is a bare vector circle.
4. **Fill Maren's two white holes.** `assets/runtime/actors/maren_idle.webp` has two pure-white patches of about 775 and 735 pixels between the arms and apron. They show in every Maren fight, for example `bond_trio_1600x900.png` near (285,385) and (390,385).

### Animation and feel (8.7)
1. **Lift the fed card above the hand.** It slides behind its right neighbour for 3 frames in `strip_feed.jpg`. This is the game's signature action.
2. **Give the Memory spirit its own space.** It overlaps and passes through the hero. Start it beside the hero, toward the enemy.
3. **Give Star moves a body action.** The Ink Bailiff only dims its tile. The Postmistress has a glow and a shift, which is the minimum to copy.
4. **Draw "+N" above the shell fan.** It is hidden in `strip_guard_ink_bailiff.jpg`, and "+2" is covered in `strip_move_astronomer.jpg`.
5. **Tie rule names to their enemy.** "Insomnia" floats alone mid-screen through the whole lunge in `strip_foe_sleepless.jpg`.
6. **Keep HP readable on kills.** "0/39" disappears inside the cream drain bar in `strip_kill_and_reward.jpg`.
7. **Keep change debris off the controls.** Letters and coins cross the banner, and the letters also cross End turn, in `strip_change_unsent_letter.jpg` and `strip_change_debt_collector.jpg`.

### Audio (8.5, measured)
1. **Lengthen the final boss music.** The loop is 32 s and its two halves are identical, in a fight with a median of 9 turns. Write a real second half and aim for 64 to 90 s.
2. **Take weight out of the low end.** Between 50 and 82% of energy sits below 150 Hz (sun 72-82%, noon 69-79%, market fight 82%). Laptop speakers will lose most of it. Cut 3 to 4 dB there and add body at 200 to 600 Hz.
3. **Bring melodies forward in ordinary fights.** The market lead sits 4.8 dB under the rest above 300 Hz. The orchard, noon and sun leads are 0.6 to 0.9 dB under. Bosses are at +2 to +3.7, which is right.
4. **Raise the marsh boss.** It measures −19.9/−20.2 dB against −19.8 for its ordinary fight. Aim for 1.5 dB above.
5. **Add dynamics.** Level stays within 1 to 2 dB across a loop. Thin one passage per loop by 4 to 6 dB.
6. **Let turned bosses grow.** Their lead drops up to 2 dB from the first form when it should rise.
7. **Leave headroom.** `block` peaks at +0.6 dBFS, and the marsh boss tracks reach about 0.0 dB before volume and limiter. Keep peaks at −1.5 dB or lower.

### Accessibility (8.7)
1. **Dim the stolen tile at once under reduced motion.** See bug 2. This hides the result of the main mechanic from the players who chose that setting.
2. **Stop the toast covering the chart at 150% text.** Same fix as UI item 1.
3. **Scale the top bar fully.** At 150% and 1280x800 the HP number and name stay small (`big_story_1280x800.png`), and so do the chart labels, although the shop has a large empty area.
4. **Shorten the calm Memory spirit.** It covers the hero for about 28 frames and remains after End turn lights again.
5. **Separate intent tiles from the Hunger sockets at 150%.** They touch in `big_full_hand_1600x900.png`.

## Bugs

1. **Broken keepsake text.** Fight the Debt Collector and aim a non-zero-cost card at a move it can steal.
   - **Shown:** "When played: Gain 1 Spark next turn the turn after."
   - **Cause:** `game/core/describe.gd:181-187` adds "the turn after" to text that already says "next turn".
   - **Affects:** `toll_gull`, `auctioneer`, `debt_collector`, `reed_ferryman` and `candle_thief`, in the Feed panel, tile tip and Memory tip.
2. **Stolen move stays lit under reduced motion.** Turn reduced motion on, feed a card, then press End turn quickly.
   - **Shown:** the cancelled tile stays bright through the enemy turn (`strip_calm_foe.jpg`, `strip_calm_memory.jpg`).
   - **Cause:** `combat.gd:1324` skips `tear_off()`, the only call that marks the tile stolen during the animation. Set the state there without the motion.
3. **Wolf Tax does more than it says.** Take Wolf Tax, then play a Fang Memory of 14.
   - **Shown:** it hits for 16, although the relic says "Every Fang **card**" (`relics.json:69`).
   - **Cause:** Memories go through the same `preplay` trigger (`combat.gd:278-300`). The Quill Boar's "first Fang card" rule did not count a Memory, so the word means two things.
   - **Fix:** say "Fang card or Memory", or exclude Memories. Check other `preplay` relics too.
4. **Boss name half bold.** The gate text goes through `UI.mark`, so "The First **Hunger**" is treated as a keyword (`gate.gd:9`).
5. **Two strips miss their subject.** `strip_guard_tithe_crab.jpg` ends before the guard, and `strip_memory_strike.jpg` ends at contact. The guard recorder stops after 24 frames at 0.06 s (`game/dev/tour.gd`, about line 762).

## What most hurts a first impression

1. **Flat hit marks on painted figures.** Nearly every blow puts a plain vector shape over excellent art, from the first turn on.
2. **The island heroes look pasted on.** The black halos appear on the first screen after the title, and Maren's white holes follow into fights.
3. **The first region asks too little.** Several opening fights cost 0 or 1 HP, so a new player can win them without learning why Feeding matters.
