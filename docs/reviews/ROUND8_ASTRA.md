# The Sun Has Teeth · Round eight · bad99a2

**Eight categories reach 9.0.** The central bargain is excellent. I would fix save replacement, test the hand before and during Feed, and correct two pieces of rules text before commissioning more content.

## Scores

| Category | /10 | Reason |
|---|---:|---|
| Gameplay depth | 9.3 | Sela can turn a stolen Shell into an Offcut setup while Maren can arrange for a bite to fund an attack and protect her on the same turn. |
| Balance and pacing | 8.8 | Excellent fight lengths and better trios overall still leave two punishing Orchard formations and very different early and late risk for Maren. |
| Onboarding and clarity | 8.8 | The Crab lesson and HP comparisons are strong, but a bargain blames the offered card for damage and Ninth Wave uses the wrong counting rule in its text. |
| UI and usability | 8.5 | The inspectors, deck tools and choice previews are strong, but starting another voyage after a persistent write failure can still lose the previous voyage or its ending. |
| Art quality | 9.4 | The City’s lighthouse, Yew’s shears and the tiny treatment of tools on card faces are memorable at quite different scales. |
| Art style consistency | 9.3 | The same cut edges, paper, vermilion and deep sea greens unify the combatants, map, shop objects, effects and endings. |
| Animation and feel | 9.1 | Anticipation, release, contact and recovery are distinct, and the theft remains traceable even in the quieter motion setting. |
| Backgrounds and variety | 9.4 | The market awnings, Marsh boat, inverted rooms and restored island give both battles and pauses a strong sense of place. |
| Content variety | 9.2 | Five economies, 238 regular cards, 84 relics, 67 enemies, 58 formations, 61 events and 25 contracts support substantially different runs. |
| Writing | 9.3 | The snail cart, the unclaimed goat and Maren’s house call make this world funny and intimate without slowing a choice. |
| Audio, measured | 9.1 | Decoded levels, attack variation, boss dynamics and effect peaks support a coherent score with room for emphasis. |
| Accessibility | 8.5 | Large print, remapping, redundant suit cues and reduced motion are useful, but a long card title can conceal the entire target move and a Hunger socket. |

## How I reviewed

I worked in a temporary copy. I inspected the opening sequence, stills at multiple sizes, stores, refuges, endings, promotional art, contact sheets of the runtime art and motion strips, including all five heroes, enemy attacks, Feed, Memory, travel, transformations and reduced motion. I made new captures of the selection and long-title cases. The source checkout stayed clean.

I played two rank-zero regions manually through the numbered text player. I then replayed all 300 accepted commands and compared the serialized saves byte for byte. Both matched. Neither voyage used the scripted tutorial.

| Hero and seed | Region | Fights / turns | Feeds / Memories / bites | Boss | HP in → out, before region heal |
|---|---|---|---|---|---|
| Sela, r8glass | Hanging Market | 5 / 23 | 8 / 8 / 2 | Weather Seller, 6 turns | 52 → 44 of 66 |
| Maren, r8line | Salt Roads | 6 / 21 | 14 / 13 / 5 | City That Swims, 6 turns | 71 → 73 of 76 |

Sela took both elites. Against Winch I used a Shell Memory, Packed Lunch and Pinlight to reach three Facets for Commission+. That paid for a long sequence despite the Guard he gained on my fourth play. Against the Seller I deliberately left an 18 alone. My Shell Memory weakened it and the Facets covered the rest. On the following turn, its locked 19 cost me 3 HP.

Maren used the Dentist and Bottled Breath to convert the third tooth into a one-HP cost, 8 Guard and a draw. On turn two against the City I used Odd Oar to take the Star, left the Fang in place, blocked it, and played Extraction+ and Undertaker’s Discount+ for 33. The Shell theft on turn five completed all three windows. Each boss spent three turns in its second form. I would keep these phase lengths.

All nine test groups passed, 62,473 assertions. The supplied layouts passed 22,183 each at 100% and 150% default shape and 150% at 1280×800 and 2560×1080. Meta passed 780, saves breakwater 232. Both End Turn runs and both controller runs passed. Controller runs logged two and one frames without focus on rewards. Several headless checks warned of resources retained at exit. I found no evidence of persistent growth from those messages.

## Changes to reach 9 and reproducible defects

### UI and usability

1. **High. Protect an unsaved ending when starting another voyage.** In game/app/app.gd:249–267, new_run ignores a failed save_profile retry, clears unsaved_end and writes the next run. At game/ui/screens/end.gd:171–190, Sail again can even receive default focus while the save warning is up. Test in a disposable slot. Replay tests/fixtures/voyages/gardener_win.json to the penultimate command and save both files. Create a directory at profile.json.tmp to block just that write. Win through App.act. The win count is one in memory. Leaving the game immediately and reopening restores record-0, and Save again after clearing the fault records one win correctly. With the fault still present, return to the island and start a new voyage, then clear the fault and reopen. I got zero wins and the replacement voyage. A loss followed by Sail again also lost the death record. Make new_run return failure until the pending profile is verified or independently journaled, keep the warning reachable, and make callers stay on the current screen on failure. Prefer Save again for focus.
2. **High. Protect an old voyage across the next write.** In the same code at lines 259–267 the result of _set_aside is ignored. Write a valid run with content 1, put a directory at run.v1.json.tmp and reload. The warning appears and the original survives. Start a new voyage. The old run is now only in run.json.bak. Travel once. Both run.json and its backup belong to the replacement and the archive is absent. Refuse replacement until the archive succeeds. Test a persistent failure specific to each destination, including the first subsequent travel. The existing check clears the fault before replacement.
3. **Medium. Keep plates visible during selection.** At 1280×720 use the supplied asks scenario with Yew against Pruner, Glass Locust and Soot Moth. Select middle Sounding and wait on Play / Feed. The entire Pruner plate and most of its body are behind the card at both print sizes. The plate returns after Feed opens. See ask_100_selected_gardener_1280x720.png and ask_150_selected_gardener_1280x720.png. In game/ui/screens/combat.gd:616–637, the plate constraint applies only when aiming or proposing. Apply clearance to the selected card and action bar as a unit. Offset the enlarged card sideways if shrinking would defeat large print.

### Accessibility

1. **High. Bound the whole Feed panel including its heading.** At 1280×720, 150%, after ten fights, give Orrin Undertaker’s Discount. Offer it to the first Fang of the City or Pruner trio. Fang 9 or Fang 4 disappears, along with the first Hunger socket. The trio loses part of Tidy Rows too. See long8city_1280x720.png and long8trio_1280x720.png. In game/ui/screens/combat.gd:851–856 and 889–903, the body respects ww, the title gets no wrap width, and final scale considers height alone. Wrap the title within ww, constrain the final rectangle against both axes, and move optional copy to inspection before reducing type.
2. **Test real long titles and selection.** In game/dev/check.gd:166–224, proposals only run on row zero, using the last pattern, the same row for all foes and the first legal card found in a reversed hand. No matching donor means no assertion. It also builds lurker pairs but omits lurker trios. I added those trios, staggered all three rows and used Undertaker’s Discount, Both Sides of the Pier and What the Rope Remembers. All 42,469 assertions passed at 100%. At 150%, 354 of 1,807 proposals crossed at least one move rectangle. The 2,231 failed intersections comprised 397 moves, 134 rule names and 1,700 socket-strip rectangles. These are deliberate stress cases, not a player incidence estimate. Check first and second forms, long and short names, count covered moves and assert plate visibility before proposing too.
3. **Low. Restore focus during the reward transition.** Run tools/check.sh "pad one" and "pad two". The old invalid-grab errors are absent. The reward gaps remain below the 30-frame allowance in game/dev/check.gd:93–105. When game/ui/screens/reward.gd removes the selected card for the flight, move focus to a surviving control or deliberately gate input during the animation and restore it after rebuilding. No sustained lockout reproduced.

### Onboarding and clarity

1. **Wrong source of HP loss.** Give Orrin Long Table, then offer Riptide to the City’s first Fang at 72 HP with zero teeth. The total is right at 71, but the red line reads “You pay 1 HP now. Your own card.” The same card without Long Table costs nothing. Toothless Smile similarly attributes its two HP to the card. See r8price_1280x720.png. Pass the relic name from game/core/combat.gd:905–944 into the losehp operation at line 578. Preserve separate bite and bargain lines. The text player at tools/play.gd:108–112 omits the immediate charge on a non-bite and combines both on a bite. With Long Table and two teeth it attributes six HP to the bite instead of five plus one. Use pre.lost and pre.left.
2. **Wrong count on Ninth Wave.** In tools/content/relics.txt:42 change “The ninth card you play” to “On your ninth play each fight, Memories included, deal 9 to all enemies.” On r8glass against Grandfather Winch I played Loose Pane, Salt Wall, Bevel, Sounding, then a Shell Memory, Packed Lunch, Pinlight, Commission+ and Offcut. The extra 9 triggered on Offcut, my eighth hand card. game/core/combat.gd:327–358 counts the hand cards separately for Pruner. The distinction matters in this game.
3. **Ambush reward comparison is ambiguous.** game/ui/screens/chart.gd:163 promises half again as much gold. game/core/run.gd:451–459 excludes the trio bonus when multiplying. Without modifiers a normal pair gives 17–23, an ordinary trio 29–35, and either ambush 25–34. Show the actual ambush range using gold_range and retain the better-card note. A three-enemy ambush pays less than an ordinary trio at every matching roll.
4. **Reviewer tool and test descriptions.** tools/play.gd:71–77 and 99–104 still show “cling 1” after the Widow returns a card, and “lit 2” after the City pays all three windows. A Broadside in tile zero is filtered out because the index is falsey. Name these states and test key presence. The Signpost Painter reveal and relic limit lookup are repaired. docs/QA.md overstates the layout generator’s coverage and describes same-process slot reloads as killing and reopening the game. Distinguish these checks from process restarts.

### Balance and pacing

One smart-bot batch, rank zero, seeds 8100–8279 for each hero. 900 voyages, 12,725 fights. The same seed can expose multiple heroes to the same route. These are tuning signals only. HP lost is net of in-fight healing.

| Hero | Cleared first region | Beat third boss | Beat First Hunger |
|---|---:|---:|---:|
| Orrin | 94.4% | 57.8% | 48.3% |
| Sela | 100.0% | 68.3% | 56.1% |
| Yew | 98.3% | 55.6% | 46.1% |
| Vesper | 97.8% | 65.0% | 55.6% |
| Maren | 87.2% | 74.4% | 60.0% |

Medians were 3 turns ordinary, 5 elite, 7 boss and 9 final. Ordinary Orchard trios averaged 10.18 HP with 9 deaths in 158, against 9.07 and 17 in 591 for elites. Including ambushes lowers the trio average to 9.07 and 11 deaths in 319. Marsh ordinary trios cost 12.52 HP with one death in 52. The broad adjustment worked.

1. **Tune the two remaining Orchard outliers locally.** In tools/content/formations.txt:21 and 26, try rope in place of slight for Pruner + Shard Stag and in place of nerve for Shard Stag + Soot Moth + Fruit Thief. The pair cost 14.32 HP, eight deaths in 40, the trio 15.79, six in 42. Survivors still paid 13.9 and 15.0. Replay 8232/8233 and 8102/8187 before and after and check fresh routes. These samples represent only 14 and 12 distinct seeds respectively.
2. **Check route pressure before another global change.** In tools/sim.gd retain entry HP, starting Hunger, stop and ambush flag. Compare Noon’s Page + Comet + Usher (10 deaths in 53, 11.40 HP) and Lens + Usher (5 in 22, 11.64 HP) at matched entry HP. Four of the latter five losses were Orrin, across only seven sampled seeds for the encounter. If those spikes persist, test a kinder opening bond on lines 41 and 49. Maren lost 17 runs to the Salt bosses alone but led late. Compare her early draws and later bite refunds before touching her overall HP. I would leave the Crab lesson and boss phase lengths alone.

## Round-seven disposition

| Finding from either report | Result |
|---|---|
| Completed run lost on failed profile save | **Partly fixed.** Close and retry pass, replacement during a persistent failure loses credit. |
| Failed migration deletes original | **Partly fixed.** Load preserves it, subsequent replacement and travel can destroy it. |
| Large-print Feed hides moves, rule names and order | **Partly fixed.** Supplied short names pass, long names still hide whole moves. |
| Raised donor hides target name and HP | **Partly fixed.** Settled proposal passes, Play / Feed selection fails at both sizes. |
| Proposal coverage in moves | **Partly fixed.** New assertions are useful but skip states above. |
| Missing Yew Briar and hero silhouette | **Partly fixed.** Field total is present, the hero is still almost entirely behind large questions. |
| Region cloth and relic spill | **Fixed.** Three sockets, one row and accessible overflow at both sizes. |
| Controller restoration and cleanup warnings | **Partly fixed.** Invalid grabs gone, brief focus gaps and exit warnings remain. |
| Harvest Supper, both upgrades | **Fixed.** Both printed per Briar removed and returned six Guard for three Briar. |
| Parallax at Noon | **Fixed.** Regression compares 7/5 and 9/7 to the printed second hit. |
| Bill and temporary Fang counts, returned donor | **Fixed** for the reported cases. The warning uses the same persistent-card predicate. |
| End Turn affordability and Usher rope | **Fixed.** No collective affordability count and the restriction precedes donor advice. |
| Briar overflow | **Fixed.** State carries overflow and the screen announces it, with a separate response when none fits. |
| Pruner + Locust + Moth | **Fixed.** 7.13 HP, two deaths in 45. |
| Grave Hen + Fruit Thief + Moth and reverse companions | **Fixed in this sample.** 12.64 HP and 2/39, then 11.76 and 0/45. |
| Mantis + Usher + Page and Gull + Broker | **Improved.** 13.38 HP and 1/16, then 11.44 and 1/27. |
| Lens + Comet and Lens + Usher | **Fixed for Comet** at 8.22 HP and 2/27, **partly for Usher** as above. |
| Ordinary trio marking and payout | **Fixed.** Fight ×3 and twelve extra gold before modifiers. Ambush wording needs revision. |
| Glass Locust lacks Shell | **Fixed.** Solo row two has Shell 7, and the trio capture shows Shell 5. |
| Hero spread, gentle singles and second elite | **Partly fixed.** 665/900 openers cost zero net HP. Splinter Ray averaged 1.44. Second opening-region elites cost 6.53 with 0/377 deaths. Yew trails Maren late. |
| Second forms and regional shops | **No change needed.** Both played changes lasted three turns. Six shopkeepers and shelves are distinct. |
| Win-rate and save-count documentation | **Fixed.** The brief matches the 144-per-hero QA table and 1,019 save assertions ran. |
| Codex and store relic count | **Fixed.** 60 common, 19 bargains and five companions, with a visible Companions shelf. |
| Raw text flags, used relics, Signpost reveal | **Partly fixed.** Phase, window suits, named usage and reveal improved, residual flags above. |
| Duplicate Surge and Fang icons | **Not fixed.** Byte-identical files. I found no confirmed player-facing misuse. |
| Tracked Python bytecode | **Fixed.** No tracked .pyc. |
| Crushing blow | **Fixed.** 1.6 to 1.2 size multiplier and readable contact in the Crab and Maren strips. |
| Vesper peak, boss levels, thin passages | **Peak fixed.** Boss gains hold. The quiet eighth bar remains measurable, with no broad dropout. |

## Sound and exclusion

I decoded all 71 music files and 86 effects. Four-times oversampling put hit_vesper at −1.23 dBTP and the highest effect at −1.21 dBTP. The strongest decoded music stem was −1.41 dBFS. Music plus ambience peaked at −1.48 dBFS on transformed Last Shadow, excluding effects. Boss entrances were 0.7–1.5 dB above the corresponding fight by the builder’s estimator. The transformed final theme’s quietest bar was 5.0 dB below its median, Marsh’s 6.3 dB. Marsh melody above 500 Hz was about 0.9 dB below the seven-region median.

**No definite prohibited image, player-facing word or sound source found.** The sole substring in the searched game and store copy was “belly” in Ballast’s internal illustration brief. No effect triggered the steady-tone detector. Listen particularly to salt_melody at 592 Hz for 2.72 seconds, market_melody at 560 Hz for 2.48 and under_byway at 528 Hz for 1.60. Sustained notes do not establish timbre. Human listening including the owner’s exclusion, human play and accessibility sessions, and Windows, Linux and Deck hardware remain release gates. I made no deduction for their absence.

## Three biggest first-impression costs

1. A long name can make the move disappear precisely when the game asks whether to steal it.
2. Selecting the centre card erases the Pruner and its health while choosing between Play and Feed.
3. The opening film promises a desperate rescue, yet both my opening fights cost zero HP and the first two fights together cost just one HP across both voyages. Keep the teaching space and give the first post-lesson choices a stronger reason to inspect a foe’s habit.

## Evidence in the temporary review directory

- City at 150%, trio at 150%, selection at 100%, selection at 150%, Long Table charge
- Winning save probe, migration and loss probe, extended layout probe, card and Feed measurements
- Sela commands, Sela replay, Maren commands, Maren replay
- Simulation summary, voyages, formation breakdown in order of group, encounters, mean net HP lost, deaths, death percentage, median turns, median turns transformed and exact zero net loss count. Regional normal rows include ambushes.
- Decoded audio, bar and high-band analysis
