# Round 1 review: The Sun Has Teeth

**How I tested**
- **Played:** one full region each with Orrin (Salt Roads, seed1, two elites, The City That Swims) and Sela (Hanging Market, seed7, two elites, The Debt Collector).
- **Looked at:** the 1600x900 captures and the film strips. I re-shot fights and heroes at 1280x800 and 2560x1080 in a scratch copy.
- **Simulated:** 24 bot voyages per hero in each of three play styles. Treat these as tuning signals only.
- **Audio:** I measured the audio files but could not listen to them, so the audio score is provisional.
- **Not tested:** a real controller, a real handheld, or regions 2 and 3 by hand beyond one opening.
- **Repository:** I changed nothing in it. A newer commit (24b8eb8) landed while I was reviewing. I re-checked the main code findings against it, but most screenshots are older.
- **Bells:** none found in words, art or file names. One sound comes close (see Audio).

## 1. Scores

| Category | Score | Why |
|---|---|---|
| Gameplay depth | 7.2 | Feed is an original hook and boss rules are good, but feeding every turn is almost always right and no normal enemy has a rule. |
| Balance and pacing | 7.0 | Fights are brisk at 3–6 turns, but region 1 elites and bosses fell easily and Maren trails Yew badly. |
| Onboarding and clarity | 8.1 | The tutorial is short and the damage forecast is excellent, but three bosses hide the number their rule depends on. |
| UI and usability | 7.6 | Handsome and readable, but tiles cover boss heads, and titles and panels cover things you need. |
| Art quality | 7.9 | The paintings are 9+ work, but a shader bug darkens and clips every character in every fight. |
| Art style consistency | 8.6 | One strong woodcut look throughout, weakened by murky fighters on bright stages. |
| Animation and feel | 7.2 | Feed, Bite and the jaw transition are strong; playing a stolen move looks like any other attack. |
| Backgrounds and variety | 8.3 | 25 beautiful stages that share one composition, with visible mirroring on ultrawide. |
| Content variety | 8.1 | Plenty of cards, relics and events, but one fixed map shape and only number differences between normal enemies. |
| Writing | 9.1 | Dry, humane and funny, with real callbacks; the endings land. |
| Audio | 6.0 (provisional) | The melody is buried, key effects sit below what small speakers play, and there is one sample per effect. |
| Accessibility | 8.0 | A very good settings list, but large text misses important parts of the fight screen. |

## 2. What would bring each category to 9

### Gameplay depth
1. **Make feeding a decision.**
   - *Where:* `game/core/combat.gd`.
   - *Wrong:* Feeding cancels a hit and gives you that hit free next turn, for about 1.7 HP per feed on average. Bots that never fed won 0 of 120 voyages. In my play, the usual line was to feed a 0-cost card (Milk Tooth, Rope Burn, Chew the Rope) to the largest Fang.
   - *Do:* Make cheap fodder worse. For example, a fed 0-cost card gives a Memory at half value, or cap the Memory by the fed card's cost. Add three or four commons per hero that reward a turn without feeding; `salted_twine` is the only relic I found that does.
2. **Give all 36 normal enemies a one-line trait.**
   - *Where:* `enemies.json`; every normal enemy's `rule` is empty.
   - *Wrong:* They differ only in numbers. Elites prove the format works: Keel Eater's Swallowed Armor and the Auctioneer's Going Once both changed my turns.
   - *Do:* For example:
     - Net Widow: the card you feed her returns to your discard pile.
     - Kelp Hound: his second Fang grows if the first one lands.
     - Barrel Saint: unspent Guard protects his partner.
     - Splinter Ray: stealing his Fang leaves a Shard in your deck.
3. **Make a stolen move belong to its owner.**
   - *Wrong:* A Memory is only "Fang 9", "Shell 8" or a flat Star.
   - *Do:* Add a small rider per enemy: a double hit stays double, a thorned Shell gives Briar. This is the largest gain available for the hook.
4. **Make Star steals worth taking.** Star 1 and Star 2 both give draw 1 and 1 Spark. Scale the reward with the tile number.
5. **Add a few three-enemy fights** in regions 2 and 3. Fights currently stop at two foes.

### Balance and pacing
1. **Raise Maren, lower Yew.** The same bot won 5 of 24 with Maren and 16 of 24 with Yew; Orrin won 11, Sela 10 and Vesper 12. Start Maren with 1–2 Ivory per fight, or give her first bite each fight a 2 HP discount.
2. **Harden region 1 elites and bosses.**
   - *Evidence:* Orrin beat Keel Eater (81 HP) in 4 turns for 5 HP. He beat The City That Swims (126 HP) at the start of turn 4, also for 5 HP. He finished the region at 55/72 without ever healing.
   - *Do:* Give bosses a second-phase turn that punishes a repeated feed. The locked tile already does this well, so use it earlier.
3. **Stop the single big hit being a free turn.** Winch's Fang 18, Keel Eater's Fang 21 and the Judge's Fang 17 are each erased by one 0-cost feed. Split them, or lock part of the damage.
4. **Fix weak elite relic pairs.** After Grandfather Winch I was offered Cold Kettle or Old Receipt, neither of which affects combat. Guarantee at least one combat relic per elite.
5. **Shorten the victory pause.** The "Still standing" banner holds an idle screen for 1.5 seconds or more after every win. Cut it to about 0.6 seconds and let any input skip it.

### Onboarding and clarity
1. **Show the boss counters.**
   - *Where:* `combat.gd:45-46` tracks fruit and coins, and `:1021` the lit windows. No screen displays them.
   - *Do:* Reuse `weather_l` in `game/ui/screens/combat.gd` (about line 1112), which already serves the Weather Seller, Noon Regent and First Hunger. Show "Coins 3: next Fang +6", "Fruit 2 of 3", "Windows: Fang, Shell".
2. **Simplify hero select for the first voyage** (`heroes_*`). Hide rank, seed and custom help until one voyage is finished. Show the portrait, one sentence and two cards.
3. **Teach the bite before it happens.** At two lit teeth, the first time, say "The next Feed costs 5 HP" beside the sun.
4. **Explain why feeding a weak card is good.** The tutorial says "Select Sounding, then choose Feed" but never says a fed card is gone only for that fight.

### UI and usability
1. **Move intent tiles off boss heads.** They cover the Bride of Thorns (`boss_a`, `boss_d`), the First Hunger (`final_a`), Mother of Tides (`strip_boss_entrance`) and the City's lighthouse (`hero_gardener`). Set a head anchor per enemy and put tiles to the left of tall ones.
2. **Stop text landing on text.** "The veil closes" prints over the rule panel and tiles (`boss_d`). Send rule call-outs to a fixed lane beside the enemy.
3. **Remove the region title from over the map** (`chart_new`, `strip_jaws_transition`). The red banner already says it, and the title hides the nodes for seconds.
4. **Lift the hand.** Cards run off the bottom edge while the band behind them sits empty. Raise the cards about 40 px and enlarge the rules text about 15%.
5. **Rebuild Vesper's orbit row** (`hero_astronomer`). "Dawn Noon Dark Dark 0/3" collides with its own icons. Use three icons with the current one enlarged, and a separate 0/3 pip row.
6. **Enlarge relics in fights.** They are tiny and faint under the HP panel.
7. **Disable "Sleep: Heal 0 HP"** at full health.

### Art quality
1. **Fix the actor shader.**
   - *Where:* `game/shaders/actor.gdshader:65`, `COLOR = vec4(col, a) * COLOR;`.
   - *Wrong:* In `fragment()`, `COLOR` already contains the texture. The art is multiplied by a second, misaligned copy of itself, which crushes colours and cuts off horns, antennae and weapon tips.
   - *Do:* Add `varying vec4 tint;`, set `tint = COLOR;` in `vertex()`, and end with `COLOR = vec4(col, a) * tint;`.
   - *Proof:* I ran this in a scratch copy. Orrin's pale dragon mask, full horns and harpoon head came back, as did the crab's eyes, antennae and coins. Compare `/tmp/rv/ab.png` (shipped above, fixed below) and `/tmp/rv/fixed.png`. With this alone I would score the category about 9.2.
2. **Re-check rim light, flash and ghost strengths afterwards.** They were tuned against the darkened result.

### Art style consistency
1. **Apply the shader fix.** Codex and hub art currently looks like a different, better game than the fights.
2. **Vary the card compositions.** A dark object on a red disc recurs often (Moon Hook, Milk Tooth, Riptide). Repaint 15–20 of the most frequently seen ones.
3. **Give achievements their own marks.** They reuse relic icons.

### Animation and feel
1. **Make the Memory strike the best moment in the game** (`strip_memory_strike`).
   - *Wrong:* It uses Orrin's usual lunge and a generic white slash.
   - *Do:* Show a burning silhouette of the robbed enemy performing its strike over the hero's shoulder, tinted by suit, with a longer hit-stop and its own sound.
2. **Give each boss an entrance.** `strip_boss_entrance` is about 1.5 seconds of title while the boss fades in. Examples: tide rises for Mother of Tides, windows light one by one for the City, coins pour for the Collector.
3. **Make phase changes specific.** All bosses share a flash, a ring and "X changes".
4. **Add an enemy hurt pose and a guard pose,** at least for elites and bosses. Enemies have only idle and strike.
5. **Give ranged enemies a projectile** instead of the shared dash.
6. **Make heroes arrive.** `strip_entrance` is a plain fade-in; two steps and a cloth settle would do it.

### Backgrounds and variety
1. **Replace the ultrawide mirroring** (`game/shaders/stage.gdshader:41`). At 2560x1080 the wreck becomes a symmetrical A-frame, the hub grows a second observatory, and the shop shows two hermits. Paint side extensions, or fade to a dark carved frame.
2. **Break the shared composition.** Every stage has framed sides, a centred eclipse and the same floor height. Give at least one stage per region an off-centre layout, a raised floor, or a foreground object.
3. **Paint a shop and refuge per region.** One of each now serves all six.
4. **Let the stage react.** Change light or weather at a boss's second phase and at three teeth.

### Content variety
1. **Vary the map** (`run.gd`, `make_map`).
   - *Wrong:* It is always the same nine stops. Both lanes reach both lanes of the next stop, so no choice affects a later one.
   - *Do:* Use three or four shapes per region, including a lane that commits you for two or three stops.
2. **Add two stop types,** such as a treasure guarded by a Hunger cost, and an ambush that hides its enemy but pays more.
3. **Widen event outcomes.** Most are upgrade, remove, relic, heal, gold or Hunger. Add temporary curses, a following companion, a changed boss, or an altered card.
4. **Vary who appears in event art.** The hooded red-scarf traveller appears in almost every painting, whichever hero you chose.

### Audio
1. **Bring the melody up** (`tools/build_audio.py`). Market's melody stem is −29.0 dB and Orchard's −27.9 dB, against ambience near −16 dB. Noon and Sun are about −25 dB. Aim for 3–6 dB below the ambience at most, and raise the calm mix above 0.55.
2. **Give key effects a mid-range layer.** `block`, `hurt`, `enemy_turn`, `turn`, `error`, `tooth`, `die` and `bite` have 93–100% of their energy below 150 Hz, so they nearly vanish on laptop or handheld speakers. Add wood, cloth or breath between 400 Hz and 3 kHz.
3. **Record three or four variants** of every frequent effect. There is one sample each, with ±5% pitch change.
4. **Add identity.** Give each hero an attack sound, each boss an entrance phrase, and the stolen move its own cue.
5. **Lengthen the music.** One loop of 32–58 seconds covers a whole region. Add a second section and a boss theme per region.
6. **Remove the closest thing to a bell.** The cave, marsh and rain ambience (`build_audio.py:110`) adds sine drips with fast decay and heavy reverb. Replace them with filtered-noise drips.
7. **Raise `island.ogg`** (−23.3 dB) nearer to `title.ogg` (−14.1 dB).

### Accessibility
1. **Make large text reach the whole fight.** At 150%, the HP panel, "End turn: −8 HP", pile labels and "Next turn" stay small.
2. **Fix 150% overflow.** Hero select runs off the bottom (`big_heroes`), a toast covers the story title (`big_story`), and the Feed panel covers the fed card (`fight_c_1600x902`).
3. **Move "Stretched test text" out of the player's Language setting** and into a developer flag.
4. **Offer text size, reduced motion and sound on first launch.**

## 3. Bugs

1. **Characters multiplied by their own texture:** `game/shaders/actor.gdshader:65`. Start any fight and compare with the same character in the codex.
2. **Boss state never shown:** fruit, coins and windows are tracked in `game/core/combat.gd` but absent from the UI. Fight the Debt Collector and feed twice; no coin count appears.
3. **Text player crashes on story drafts:** `tools/play.gd`, the `s.pick` branch of `list()`. Run `tools/play.sh new /tmp/a.json breakwater seed1`, reach "Lost Property" and choose "Claim something". The error is `Invalid access to property or key 'id'`. The save is then stuck in the tool, because drafts use list positions rather than card ids.
4. **Mirrored scenery on ultrawide:** `game/shaders/stage.gdshader:41`, at 2560x1080.
5. **"The veil closes" overlaps the rule panel and tiles:** take the Bride of Thorns below half HP with fruit left (`boss_d`).
6. **Ending choices are active before the text finishes typing** (`end_secret`), so a held confirm key can skip the ending.
7. **Spelling:** "Harbour Loaf" (`relics.json:17`) against "harbor" elsewhere.
8. **Achievement "Fasting" looks close to impossible:** it asks for a voyage without feeding, and the bots managed 0 of 120. Check it with a strong player or change it.

The Surge text wrap in older 1280 and 2560 captures is already fixed.

## 4. What most hurts a first impression

1. **Every character looks dark, muddy and clipped in the first fight,** straight after a superb title screen. The fix is a few lines in one shader.
2. **The hook's payoff feels ordinary.** You steal a monster's attack, then play it back with your normal lunge, a generic slash and no trace of the monster.
3. **The first fights play themselves.** Feeding every turn is plainly right, the enemies have no rules, and little on screen suggests how good the elites and bosses will be.
