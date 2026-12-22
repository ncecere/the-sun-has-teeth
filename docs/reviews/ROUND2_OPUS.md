# The Sun Has Teeth: round 2 review

**What I did**
- I looked at the captures and film strips, including the three newest elite strips.
- I read the code behind anything I doubted, and measured the audio without hearing it.
- I ran 80 bot voyages (`--policy smart`, 16 per hero, rank 0).
- I played region 1 to its end twice. Orrin on the Salt Roads beat the Dry Fleet and finished at 43/72 HP. Maren in the Hanging Market beat the Weather Seller and finished at 71/80 HP.
- I changed no repository files.

**No bells:** none found in words, pictures or prompts. None measured in the sound either, but a person should confirm by ear.

**Gates, not marked down:** human playtests, Windows, Linux and Deck hardware, and a listen to the synthesised score.

## 1. Scores

| Category | Score | Why |
|---|---|---|
| Gameplay depth | 8.7 | Feeding is now a real choice; I declined it on several turns, but region 1 rarely punishes a wrong answer. |
| Balance and pacing | 7.9 | Second forms are long enough now, but elites get no harder later and the final boss is easier than region 3 bosses. |
| Onboarding and clarity | 8.6 | Clear opening, tutorial and Feed panel, but the first fight hides the game's best visual idea. |
| UI and usability | 8.3 | Most round 1 faults are gone; what remains is things covering other things. |
| Art quality | 9.3 | Title, stages, cards, bosses and endings stand with the best in the genre. |
| Art style consistency | 9.0 | One hand throughout; only the island's patches and yellow outlines break it. |
| Animation and feel | 8.3 | Strong wind-ups and signature moves, but most hits share one effect and all bosses share one change. |
| Backgrounds and variety | 9.1 | Each region has its own colour, stage and chart. |
| Content variety | 8.6 | Plenty of everything, but enemy rules repeat across regions. |
| Writing | 9.3 | Funny, sad and specific everywhere I sampled, down to the loss tips. |
| Audio | 7.7 | Longer songs with real second sections, but the boss theme is buried and two opening sounds are missing (measured, not heard). |
| Accessibility | 8.5 | Rebinding, large print, softer flashes, reduced motion and palettes; 150% text still causes overlaps. |

### Round 1 complaints
**Fixed:**
- Characters darkened by the shader.
- Hidden boss counters.
- Chart title over the map.
- Mirrored ultrawide edges.
- Similar map shapes.
- "Sleep heal 0".
- Missing opening theft.
- Tiny contract pool.
- Codex search.
- Missing wind-ups. All 67 enemies now have wind-up and strike art.

**Your two rebuttals:**
- **Second forms too short:** you are right on length. My bot runs give a median of 3 to 5 turns. A strong turn can still skip one entirely (see Balance).
- **Regional shops:** you are right. Stock, keeper and shelves do change.

**Partly open:** boss themes, boss transformations, one-piece hero lunges, repeated enemy rules, and the 150% Feed panel covering the fed card.

**Looks fixed in code, not tried on a device:**
- Keyboard and controller focus on piles and sockets.
- Softer flashes on boss changes (`actor.gd:176` now covers them).

## 2. What would bring each category to 9

### Balance and pacing (7.9)
Median HP lost by the bot, with loss rate in brackets:

| | Region 1 | Region 2 | Region 3 | Final |
|---|---|---|---|---|
| Normal | 3 (0%) | 5 (1%) | 4 (3%) | |
| Elite | 6 (9%) | 4 (6%) | 6 (2%) | |
| Boss | 10 (13%) | 12 (9%) | 13 (24%) | 15 (6%) |

1. **Region 2 and 3 elites (`enemies.json`):** raise first-row Fang about 15 to 20% and HP about 10%. Aim for a median loss of 9 in region 2 and 12 in region 3.
2. **The First Hunger (`the_first_hunger`, 258 HP):** it won 2 of 35 bot fights. Raise its second-form Fangs about 20%, or add a second locked tile, until its loss rate passes the region 3 bosses.
3. **Skipped second forms:** the change is only checked at the start of a turn (`_start_turn`, `combat.gd:1031`).
   - I took the Weather Seller from 65 to 10 HP in one turn. She changed, then died to my first Memory without acting.
   - Trigger the change as soon as HP crosses half, and cap that hit at the threshold.
4. **Region 1 elites:** my three cost 14, 6 and 3 HP. Give Grandfather Winch (88 HP, 5 turns) and the Auctioneer (80 HP, 5 turns) one heavier turn, around 18 to 20.
5. **Healing Memories:** the bot *gains* a median 6.5 HP against Granny Graft and 3.5 against the Mother of Tides. Limit their heal-4 gift to once or twice per fight.
6. **Hero spread:** Vesper wins 62%, Sela 31%, Orrin 37%, Yew and Maren 43%. Trim Vesper and help Sela until all sit within about 12 points.
7. **Longshore Judge:** deadliest elite at 8 losses in 50. Lower the 2 Power for a faded Memory to 1.

### Audio (7.7)
1. **The opening theft and killing blow are silent.** `intro.gd:108` plays `steal` and `intro.gd:116` plays `hit_big`; neither file exists. Use `stolen` and `heavy`, and add a test that every sound id resolves.
2. **Boss theme buried:** the melody sits 12 to 14 dB below the rest above 250 Hz, against 2 to 4 dB in normal fights. In `sound.gd`'s MIX table, raise boss melody from 0.3 to about 0.7 and lower the boss stem to about 0.8.
3. **Boss stems are mostly rumble:** 78 to 92% of their energy is below 150 Hz. In `build_audio.py`, double each boss figure an octave or two up with a reed or bowed voice.
4. **One figure per region:** both bosses in a region share it. Give each its own rhythm or answer phrase.
5. **Second form:** add a musical change, such as a new layer or a half-step lift. I found only a sound effect.
6. **Peaks:** boss mixes reach +1.9 to +3.4 dBFS before the limiter at full volume. Trim about 4 dB. Also trim `bite`, `tooth` and `heavy`, which decode above 0 dBFS.

### Animation and feel (8.3)
1. **Boss changes (`strip_boss_changes`, `boss_c`, `boss_d`):** every boss gets the same cream flash, ring and "X changes" banner. Give each its own two-second event using the existing second-form paintings: the Bride's veil closing, the Dry Fleet's hulls splitting, the Mother of Tides' moon cracking.
2. **Mother of Tides entrance (`strip_boss_entrance`, frames 4 to 7):** her body shows below the floor, through the hand and beside End turn. Clip her to the stage.
3. **Hits:** nearly every blow is the same crescent and starburst. Add bite, pierce, crush and splash marks chosen by enemy.
4. **Memory strike (`strip_memory_strike`):** the likeness sits on the hero's body, so small foes such as the Kelp Hound are muddled. Move it ahead of the hero and show it crossing the gap.
5. **Hurt poses:** only 24 of 67 enemies have one. Paint the seven missing bosses first (`the_city_that_swims`, `the_dry_fleet`, `the_bride_of_thorns`, `the_glasshouse_wolf`, `the_noon_regent`, `the_last_shadow`, `the_first_hunger`), then region 1 normals.
6. **Lunges:** Maren, Sela and Yew slide as one piece. Add a stepping frame or trailing cloth. Orrin's harpoon throw is the standard to match.
7. **Reach:** the Sleepless stretches out but stops far from Vesper (`strip_foe_sleepless`), and the Postmistress's letter is almost invisible (`strip_foe_postmistress`). Move the first closer; make the second about three times larger.

### UI and usability (8.3)
1. **Name titles cover the action:**
   - The boss title crosses the intent numbers (`strip_boss_entrance`, `boss_a`).
   - "Ninefold Lion" lies across the lion's face (`strip_foe_ninefold_lion`).
   - Place names low on the stage, clear of tiles, and drop them when the player acts.
2. **Change banner:** it wraps to two lines over the boss, and "The veil closes" covers tile 1 (`boss_d`). Keep it to one line and move the tag below the boss.
3. **Feed panel:** it covers the tile being stolen (`fight_c_1280x720`, `fight_c_1280x800`). Anchor it left of the sun whenever it would overlap the tile.
4. **Hands of six or more:** neighbours cover rules text (`lay_memory_1280x800`), and Old Grief's last line sits on the screen edge (`co_2`). Raise the hand about 20 px and tighten text margins.
5. **Damage numbers overprint** (`strip_foe_brass_mantis`; milder in `strip_foe_ninefold_lion`). See bug 4.
6. **Toast over the chart panel:** "Vesper, the Astronomer, will sail with you" hides the stop's title (`strip_jaws_transition`). Move toasts under the top bar.
7. **Chart:** the raven covers node labels (`co_chart`, `big_chart`). Stand it above the node.
8. **Small items:** fight relic icons are about 40 px, and shop relic text is small beside empty space. Enlarge both.
9. **Three enemies at 1280x800:** they are crammed, and the Soot Moth's wing leaves the screen. Scale trios down about 12%.

### Accessibility (8.5)
1. **150% overlaps:** the Feed panel covers the fed card (already in `KNOWN_ISSUES.md`), and toasts cover the hero row and relic panel (`big_heroes`, `big_shop`). Reserve space for both.
2. **Card text stops growing at 115%** (`card_view.gd:135`). The large print beside a focused card helps, but the hand stays small. Offer a larger-card layout with more overlap.
3. **Small text:** enemy names, trait names and counters should have a minimum size at 1280x800.
4. **Chart icons:** labels are off by default and there is no legend (`chart_1` to `chart_4`). Turn them on for the first voyage.

### Onboarding and clarity (8.6)
1. **The first Memory looks ordinary.** The Tithe Crab has no gift, so `to_memory` never records who the move came from. `_show_memory` then skips the burning likeness (`fight_f`, `fight_g`). Always record the owner.
2. **Unexplained button:** new players see a disabled "Satchel: the usual" on hero select. Hide it until there is a choice.
3. **Hero select:** the first voyage shows a bio, three build tips, the Satchel and Help seeds. Show the bio, one tip and Begin.
4. **Blank counter:** the Postmistress's "Memories this turn" shows nothing at zero. Print "0" or an empty socket.

### Content variety (8.6)
1. **Repeated enemy rules:** later regions often reuse a rule with larger numbers. Replace at least eight, starting with these:
   - "Fourth card gives Guard" (about six enemies)
   - "Each Feed gives Power" (about five)
   - "Brine when you steal" (Ink Bailiff, Glass Locust, Blot Toad, Wet Accountant)
   - "Draws blood, heals" and "second Fang hits harder" (about four each)
   
   Use rules only this game could have: a tile that changes suit when its neighbour is stolen, a move that grows if ignored, or an enemy that steals your Memory back.
2. **Weak elite relics:** my Maren was offered Harbor Loaf or Fisherman's Thumb. Keep Harbor Loaf, Fisherman's Thumb, Lost Shoe, Cold Kettle, Old Receipt, Folded Boat, Merchant's Eyelash, Rolled Chart and Second Pillow out of elite offers, or guarantee one combat relic.
3. **Boss relics:** there are only 12, and both my voyages were offered Toothless Smile. Add six to eight.
4. **Starting hands:** eight of ten starter cards are shared. Swap two Soundings or Salt Walls for a hero-specific version.

### Gameplay depth (8.7)
1. **Punish automatic feeding earlier.** Give two region 1 enemies a move that is better left alone, as the Keel Eater does. That was my best elite fight.
2. **Make the Weather Seller's forecast matter.** I beat her without planning around it once. Show the next two days, and make Fog or Squall change which suit can be stolen.
3. **Reuse Broadside's idea.** Ending turn 3 with 11 Guard to cancel the Dry Fleet's Fang was the clearest boss decision I met. Give more bosses a second way to stop a move.

## 3. Bugs
1. **Silent opening sounds:** `intro.gd:108` and `:116` (above).
2. **First-fight Memory has no likeness:** feed a card to the Tithe Crab, then play the Memory next turn. Cause: `to_memory` in `core/combat.gd` sets `from` only when the enemy has a gift, and `_show_memory` in `ui/screens/combat.gd` returns early without it.
3. **Mother of Tides drawn through the hand:** `strip_boss_entrance`, frames 4 to 7.
4. **Overprinted damage numbers:** `fx.gd:48` separates numbers only if the earlier one is under 0.4 s old, but numbers live 0.95 s. Compare against the full lifetime.
5. **Quills' "-3" floats in empty air:** `strip_foe_quill_boar`. It appears at the hero's lunge position; use the home position.
6. **Ruined island has lit reflections:** `hub_new` has dark windows but warm window light in the water.
7. **Restoration seams:** `hub_settled` and `hub_whole_3` show orange contour lines across sky, mountains and water. Feather or remask the patches.
8. **Misleading card text:** Grinding reads "Deal 3 twice. If two teeth are lit, deal 3 twice." The second should say "twice more".
9. **Version text clipped** at the right edge of the title screen.
10. **Tooling:** `tools/sim.py --policy careful` runs without error although no such policy exists, and gives meaningless results. Reject unknown names.

## 4. What most hurts a first impression
1. **The opening's two biggest moments make no sound.** The theft and the killing blow are the pitch of the game.
2. **The first stolen move a player uses looks like a normal attack.** The burning likeness is the best visual idea here, and the first fight leaves it out.
3. **The first big fights cover themselves up.** Titles, banners, panels and numbers sit on the tiles the player is trying to read, just when the art should be winning them over.
