# The Sun Has Teeth — Independent review, round 1

**Overall assessment: 8.1/10.**

There is a genuinely excellent game here. The central theft mechanic works, the visual identity is immediately recognizable, and the writing gives the world a remarkable amount of personality. I would keep playing.

The largest distance from the best shipped deckbuilders is in the quality of information presented during combat, the strategic variety of ordinary encounters, and the physical expressiveness of the animation. Additional cards alone will do relatively little to close that distance.

## 1. Scorecard

| Category | Score | Justification |
|---|---:|---|
| Gameplay depth | **8.4** | Feeding, permanent combat thinning, suit matching and delayed Memories create excellent tactical decisions, although enemy patterns and route structure leave wider strategy somewhat predictable. |
| Balance and pacing | **7.7** | Early fights have satisfying solutions, but the strength of theft, relatively inexpensive elite fights and concentration of losses at bosses need further tuning. |
| Onboarding and clarity | **7.5** | The first crab lesson explains the core interaction well along its intended route, but makes incorrect assumptions when players experiment and leaves several important calculations implicit. |
| UI and usability | **7.8** | The combat hierarchy is strong and most screens are attractive, but essential previews, boss counters, targeting feedback and several navigation details fall short of premium standards. |
| Art quality | **9.1** | The title, environments, illustrated cards, creatures and personal endings contain striking, commercially compelling artwork with unusually strong silhouettes. |
| Art style consistency | **8.6** | The maritime printmaking vocabulary holds together across a large asset library, with noticeable differences in rendering density, character scale and interface finish. |
| Animation and feel | **7.4** | The Feed sequence, paper effects, impacts and transitions have good timing, but whole-character movement and pose changes remain conspicuously mechanical during repeated play. |
| Backgrounds and variety | **8.6** | Six distinct regional identities and an impressive collection of paintings sustain discovery, while repeated noncombat settings and limited environmental transformation reduce that impression over time. |
| Content variety | **8.3** | Five heroes, 216 regular cards, 61 enemies, 72 relics and 44 events provide substantial breadth, although many encounters and contracts share the same underlying structure. |
| Writing | **9.1** | The best scenes, character voices and endings combine wit, grief and ordinary human detail with exceptional economy. |
| Audio | **7.5** | The synthesized score has coherent instrumentation and adaptive layers, but the effects are heavily concentrated in the bass, arrangements repeat relatively quickly and one volume control is ineffective. |
| Accessibility | **7.6** | The game includes meaningful assists, alternate colors, controller support and motion controls, but important text resists scaling and several critical cues are difficult to access without hovering. |

### Review coverage

I examined the supplied screen captures, including the smaller resolutions, ultrawide and enlarged-text examples, the combat and transition film strips, and the additional trailer captures that became available during review. I also inspected the runtime artwork collection, content registries, combat and voyage rules, UI implementation and audio synthesis.

I played two complete Salt Roads regions manually through `tools/play.sh`, using the same `seed1` seed at rank zero with different heroes and routes.

| Result | Orrin | Yew |
|---|---:|---:|
| Fights won | 4 | 6 |
| Elites defeated | 2 | 1 |
| Total combat turns | 16 | 22 |
| Cards fed | 9 | 11 |
| Memories played | 9 | 9 |
| Hunger bites | 3 | 3 |
| Enemy damage taken | 6 | 14 |
| Boss | The City That Swims | The City That Swims |
| Boss turns | 5 | 5 |
| HP after boss | 58/79 | 51/64 |
| Boss bargain chosen | Crooked Crown | Toothless Smile |

Both runs entered the Orchard. I also tested the next fight's interaction with Toothless Smile.

The gameplay observations come from executing the actual rules engine. I evaluated presentation through the captures and source code. I did not personally operate a physical controller, complete a later region, conduct human timing tests or listen to the game through speakers. The audio score is based on waveform and spectral measurements of all 74 runtime audio files, their synthesis and their mixing implementation.

I made no repository edits. Temporary review material was kept under `/tmp`.

### Owner's exclusion rule

**No definite prohibited imagery, wording or instrumentation found.** I inspected the gameplay text and runtime artwork, including actors, events, cards and relics. The synthesis uses drums, filtered noise, reeds, bowed tones, plucks and voices.

The pitched `star`, `ready`, `relic` and `unlock` effects deserve a final listening check. Their construction uses reeds, but the restriction includes perceptual soundalikes, which spectral analysis alone cannot conclusively exclude.

---

## 2. Changes needed to reach 9/10

Recommendations within each category are ordered by value.

### Gameplay depth — 8.4 → 9

**1. Give ordinary enemies mechanics that change what the player wants to steal.**

Where: [enemies.json](../../game/content/enemies.json), [combat.gd](../../game/core/combat.gd).

All 36 normal enemies have an empty `rule` field. Their differences principally come from HP and permutations of three tile types.

The best moment in my opening fight was stealing the Salt Giant's Shell 9. It denied nine Guard and supplied exactly the protection I needed to combine with Salt Wall against its next Fang 14. That is the game's central promise working beautifully.

Create more situations with that quality of choice. For example:

- Let Net Widow strengthen its next Fang when its partner retains Guard.
- Let Splinter Ray expose a weaker second tile when its first is stolen.
- Let Soot Moth consume an expired Memory for Power.
- Let an Orchard enemy ripen an unclaimed Shell into a more valuable future steal.

Introduce one readable rule on approximately half the ordinary roster, with appropriate regional progression. Keep several uncomplicated teaching enemies.

**2. Increase the opportunity cost of feeding a disposable card.**

Where: `sounding`, `salt_wall`, `milk_tooth`, `rope_burn`, `chew_the_rope`, `take_root`.

During my Orrin voyage I frequently removed an ordinary Sounding, improved the effective density of my upgraded cards and obtained a free attack. The three advantages reinforce each other.

Introduce enemies and relics that reward preserving a particular suit, maintaining a larger recyclable deck, or committing to a turn without theft. Give players attractive reasons to retain their weakest card for another shuffle.

**3. Make route planning consequential across multiple stops.**

Where: [run.gd:121](../../game/core/run.gd).

Every fork currently reaches both choices at the next stop. The resulting decision is usually local. Introduce occasional two-stop branches, a visible merchant detour before an elite, or competing story and upgrade routes with known downstream consequences. Preserve guaranteed refuge and merchant access.

### Balance and pacing — 7.7 → 9

**1. Investigate elite reward efficiency before increasing difficulty globally.**

Where: `keel_eater`, `longshore_judge`, `crooked_crown`, [existing simulation results](../../tests/out/sim).

Orrin defeated both Salt Roads elites in four turns each, losing five HP to each encounter entirely through Hunger. Neither enemy dealt direct HP damage.

I aggregated the existing 80 careful-bot runs.

| Encounter | Fights | Median turns | Median HP lost | Defeats |
|---|---:|---:|---:|---:|
| Normal | 484 | 3 | 5 | 3 |
| Elite | 312 | 5 | 6 | 7 |
| Regional boss | 207 | 7 | 13 | 21 |
| Secret boss | 49 | 9 | 24 | 12 |

The first-region difference between normal and elite median HP cost is only one. Elite rewards include substantially more gold and a relic. The careful policy entered 159 first-region elite fights across 80 attempts, almost every possible opportunity.

Give the elites more distinctive tactical punishments. Keel Eater should occasionally pose a meaningful choice between denying Shell and denying immediate damage. Longshore Judge needs an additional incentive to consider Memory timing beyond playing it last, as I did to bypass its Guard reaction.

These are tuning signals from a specific policy, not human win rates.

**2. Test early boss phase duration.**

Where: `the_city_that_swims`, `the_dry_fleet`.

Both my City fights ended on the first turn of the second phase. The intended transformation barely had time to influence a decision.

Test a phase-specific consequence that matters immediately, such as the City's lighthouse temporarily changing which intention is illuminated for theft. Compare how often players experience two meaningful second-phase turns before adjusting total HP.

**3. Validate hero balance through matched seeds and actual build choices.**

The available careful results contain only 16 runs per hero. Yew reached the regular victory threshold in 12 of 16, compared with Maren's 7 of 16. Expand the matched sample and record damage by source, successful steals per suit, deck size, upgrade priorities, relic take rates and damage prevented by hero passives.

Separate ordinary victories, secret victories and secret losses when evaluating difficulty.

**4. Measure real decision time and animation overhead.**

The turn counts are encouraging. A successful voyage's elapsed time remains unverified by this review. Record time spent in decisions, animation, drafting and navigation independently, particularly on the longer late-game encounters.

### Onboarding and clarity — 7.5 → 9

**1. Make the tutorial respond to the actual move.**

Where: [combat.gd:1210](../../game/ui/screens/combat.gd), `tut_a`, `tut_b`.

The first lesson works when the player follows its recommendation. Feeding Riptide or Salt Wall exposes incorrect coaching.

Generate the next hint from the actual donor, canceled tile, remaining hand, Spark and pending Memory. If the player steals Shell, explain why the crab's attack remains active and how the stolen Guard will help next turn.

**2. Teach Hunger numerically at the first decision.**

Where: `fight_c`, `tut_a`, `tut_b`.

The initial confirmation says “Tooth 1 of 3.” It should explain that the third costs five HP through Guard and that the meter persists between fights. Show the current effective cost after discounts.

Use the first three steals as a short sequence of progressively more specific coaching.

**3. Make the stolen move unmistakable.**

Where: `fight_d`, `fight_f`, `strip_feed`, `strip_memory_strike`, `trailer_a` through `trailer_g`.

The pending Memory is small and far from the enemy and the sun. The trailer example steals a Fang 19 that becomes Fang 14. A viewer can easily miss the cap and conclude the game changed its own numbers.

Carry the stolen tile visibly from the sun to the pending pocket, display the conversion when capped, then unfold that same marked tile next turn. Add a brief first-use label such as “Stolen from The City That Swims · Free this turn.”

**4. Simplify the first minute.**

Where: [intro.gd](../../game/ui/screens/intro.gd), [title.gd](../../game/ui/screens/title.gd), `hub_new`, `heroes_new`.

The opening presents a floating sun and three lines of text. The title's primary action is “The island,” followed by a hub full of options, followed by hero selection, followed by the chart.

For a fresh logbook, offer a prominent “Begin voyage” action that leads directly to a concise Orrin introduction and the crab. Let the full island hub open after the first encounter or on request.

### UI and usability — 7.8 → 9

**1. Introduce a persistent boss-mechanic display.**

Where: `hero_gardener`, `boss_a`, `boss_d`, `final_a`, [combat.gd:145](../../game/ui/screens/combat.gd).

The rules paragraph explains the mechanic but rarely shows its current state.

- The City needs three individually illuminated suit windows.
- The Bride needs remaining fruit and projected transition Guard.
- The Debt Collector needs coin count and next collection damage.
- The Unsent Letter needs a fold counter.
- The Glasshouse Wolf needs its current end-turn reflection.
- The First Hunger needs a visible tooth sequence.

Yew earned the City's three-suit bonus in my run. Tracking it required remembering what had happened. The third steal and resulting eight Guard should feel like a conspicuous achievement.

**2. Consolidate the Feed preview.**

Where: `fight_c`, [combat.gd:530](../../game/ui/screens/combat.gd).

Show the immediate HP change, forecast enemy damage, HP remaining, effective Hunger change and the gained Memory together. Draw those values directly from the existing preview reducer. Keep the enemy move visible without requiring the player to check three screen corners.

**3. Make enemy inspection authoritative.**

Where: [piles.gd:110](../../game/ui/piles.gd), `enemy_card`, `chart_b`.

Study should show both members of a formation, their adjusted HP, staggered opening rows, effective Fang values and current modifiers. Preview the next turn with a simulated reveal where deterministic. Clearly separate conditional effects.

**4. Improve encounter and deck browsing.**

Where: `codex_cards`, `codex_relics`, `deck`, `reward`.

Add search, rarity and cost filters, sort by acquisition or suit, and a persistent comparison view. Distinguish clickable draft cards from their separate Inspect actions more clearly. Provide an explicit take action or reversible selection before committing.

**5. Keep map decisions visible.**

Where: `chart_new`, `chart_a`, `chart_b`.

The temporary second copy of the region title obscures the map. Fade it into the permanent banner. Add optional persistent stop labels or a compact legend and avoid accidental travel from clicking an already-selected stop.

### Art style consistency — 8.6 → 9

**1. Harmonize the most conspicuous rendering differences.**

Where: `hero_gardener`, `hero_astronomer`, `hero_puller`, `final_a`, `enemy_card`.

The City, Ninefold Lion and First Hunger have dense modeled detail that merges into similarly detailed backgrounds. The heroes and several smaller enemies use broader, clearer color masses.

Reduce interior detail selectively, reinforce the foreground silhouette with a narrow carved highlight, and control values behind heads and weapons. Preserve the impressive illustration work.

**2. Give the interface the material character of the world.**

Where: `slots`, `settings`, `custom`, `contracts`, `feats`, `hub_home`.

These screens rely heavily on identical dark rectangles, gold borders and button rows. The most successful interfaces are the illustrated merchant, parchment story and engraved map.

Give logbooks visible bindings and page edges, contracts a stamped paper treatment, and mastery a set of illustrated objects. Maintain quiet surfaces under rules text.

**3. Improve differentiation at actual card size.**

Where: `sounding`, `short_cast`, `splinter`, `shard`, `pencil_point`, `open_water`, `king_tide`, `riptide`, `backwash`.

Several attacks use almost identical diagonal projectiles against red fields, and the wave cards share similar outlines. Audit these at 64–80 pixels, emphasizing a distinct silhouette and directional shape for each. Give upgraded illustrations a small additional visual change beyond the existing corner treatment.

### Animation and feel — 7.4 → 9

**1. Invest in articulated character motion.**

Where: [actor.gd:177](../../game/ui/actor.gd), [actor.gdshader](../../game/shaders/actor.gdshader), `strip_memory_strike`, `strip_enemy_turn`.

The film strips show convincing anticipation, impact graphics and attractive action poses. The body then travels as a single painted unit while deformation supplies much of the secondary motion.

Prioritize these bespoke actions:

- Orrin plants his rear foot, casts the harpoon, tightens the rope and recovers it.
- Yew's shears open, close on impact and spring apart.
- Sela's shards move independently and visibly intercept attacks.
- Vesper's orrery locks into the active phase.
- Maren's forceps visibly extract a tooth during Feed.

Use independent weapon, forearm, cloth and torso layers with planted feet. The current shader is useful for secondary motion.

**2. Make boss phase changes mechanically expressive.**

Where: `strip_boss_changes`, `boss_c`, `boss_d`, [actor.gd:286](../../game/ui/actor.gd).

The shared shudder, flash, picture replacement and “changes” banner are conspicuous. Give each boss a short transition tied to its rule. The City dives and extinguishes its lighthouse, the Bride sheds remaining fruit into armor, and the Regent's crown breaks and reverses its tax indicators.

Maintain the short and instant playback settings.

**3. Distinguish Memories from ordinary attacks.**

Where: [combat.gd:706](../../game/ui/screens/combat.gd), `strip_memory_strike`.

Give returned attacks a recognizable fragment of the donor's visual identity. A stolen crab strike could include a translucent claw cutout, while a stolen whale attack could carry a lighthouse sweep. This is the most valuable place to spend additional effects work.

**4. Improve spatial continuity and contact.**

Where: `death_b0`–`death_b3`, `strip_guard`, `strip_kill_and_reward`.

Aim at the selected enemy's actual contact point. Ensure the last hit lands before the enemy disintegrates, keep particles from covering critical numerals, and vary the hit response according to blocked, light, heavy and lethal damage.

### Backgrounds and variety — 8.6 → 9

**1. Create regional variants of recurring noncombat locations.**

Where: `shop`, `refuge`, `bargain`, `reward`, [runtime scenes](../../assets/runtime/scenes).

The universal hermit and the rib-cage refuge are beautiful paintings. Encountering identical places across six regions reduces the sensation of travel.

Rework the existing compositions with regional foreground props, lighting, windows and exterior views. An Orchard refuge might have suspended glass fruit, while a Marsh merchant might sell from a half-submerged archive.

**2. Divide the strongest paintings into real depth layers.**

Where: [stage_view.gd](../../game/ui/stage_view.gd), [stage.gdshader](../../game/shaders/stage.gdshader).

Currently much of the environment movement comes from distorting one texture. Separate the sky, water, architecture, distant silhouettes and foreground. Add localized events such as independent kites, lighthouse beams and drifting letters.

**3. Make mastery physically rebuild the island.**

Where: `hub_new`, `hub`, `hub_home`, [hub.gd](../../game/ui/screens/hub.gd).

The buildings are already present in the empty-logbook image. Mastery is principally represented through lights, figures and labels. Add actual silhouettes, repaired roofs, a growing garden, a working telescope and the objects named by each mastery step.

**4. Replace mirrored ultrawide edges.**

Where: `shop_2560x1080`, `fight_a_2560x1080`, [stage.gdshader](../../game/shaders/stage.gdshader).

The duplicate merchant at the right edge is particularly visible. Supply extended painted margins or a carefully composed decorative frame for wide aspect ratios.

### Content variety — 8.3 → 9

**1. Diversify encounter structures before expanding the card count.**

Where: [enemies.json](../../game/content/enemies.json), [db.gd](../../game/core/db.gd).

The six regions reuse a six-normal, seven-pair, two-elite, two-boss structure with the same pair index combinations. Give each region one or two formation-specific interactions, including enemies that protect, weaken or alter each other's announced moves.

**2. Diversify contracts.**

Where: [contracts.json](../../game/content/contracts.json).

Every one of the twelve contracts starts on turn three, gives two turns and uses one enemy.

Add single-turn puzzles, three-turn setup puzzles, paired opponents, boss transitions, deliberate Memory expiration, controlled third-Feed survival and a puzzle in which the correct answer is declining to steal.

**3. Increase the difference between opening decks.**

Where: [db.gd:16](../../game/core/db.gd).

All five starter decks share eight of ten cards. Their passives do substantial work, but the first draws can still look very similar.

Preserve the accessible tutorial deck. Consider unlockable alternate starting packages for experienced players that exchange two shared cards for two mechanically distinct hero cards.

**4. Complete more recurring stories.**

Where: [events.json](../../game/content/events.json), [run.gd:583](../../game/core/run.gd).

Seven event definitions have explicit prerequisite flags. The current follow-up selection is probabilistic even when a relevant thread exists.

Prioritize an earned follow-up in an eligible later slot, add additional authored continuations, and provide a brief island or ending consequence for threads that never receive a second encounter.

### Audio — 7.5 → 9

**1. Correct the mix and independent volume controls.**

Where: [sound.gd](../../game/app/sound.gd), [build_audio.py](../../tools/build_audio.py).

The five synchronized regional stems have matching decoded durations. Individual files also have good peak headroom. Their combined nominal boss mixes reach absolute sample peaks of approximately 1.10–1.36 before user volume attenuation. This creates an overload risk at maximum settings.

Give the mixer explicit headroom, check the maximum master-volume case with simultaneous effects, and route ambience independently.

**2. Give essential cues a recognizable midrange component.**

Measured waveform results:

| Effect | Dominant frequency | Energy below 120 Hz |
|---|---:|---:|
| Enemy turn | 34 Hz | 99% |
| Bite | 28 Hz | 93% |
| Tooth | 51 Hz | 88% |
| Power | 37 Hz | 88% |
| Heavy impact | 38 Hz | 81% |

These cues risk losing definition on small laptop and handheld speakers. Add distinctive dry wood, rope strain, breath, paper tearing and short broadband impact layers. Preserve the low-frequency weight.

**3. Expand musical development.**

Regional loops range from approximately 32 to 58 seconds. The same compositional cell and many rhythmic structures recur across regions.

Write alternate 16-bar passages, region-specific counter-melodies and recognizable boss variations. Let the third-tooth threat modulate the arrangement before feeding, with a brief reduction in the accompaniment at impact.

**4. Distinguish hero and enemy actions acoustically.**

Where: [combat.gd:685](../../game/ui/screens/combat.gd).

Give signature moves a distinct material sound. Orrin's rope, Yew's shears, Sela's blade movement, Maren's forceps and Vesper's moving mechanism should be identifiable in isolation. Use dry, unpitched materials throughout.

### Accessibility — 7.6 → 9

**1. Make 150% text meaningful on every rule-bearing surface.**

Where: [card_view.gd:113](../../game/ui/card_view.gd), `big_shop`, `big_heroes`, `fight_a_1600x902`.

Card descriptions cap their scale at 118%, and descriptions longer than 92 characters receive no increase. Card titles and numerous manually drawn HUD labels use fixed sizes.

Provide reflowing enlarged card views, scalable inspection panels and a large-text combat arrangement. Validate long cards, eight-card hands, boss rules and 1280×800 output together.

**2. Make critical information accessible through keyboard and controller focus.**

Where: [combat.gd:1330](../../game/ui/screens/combat.gd).

Zone cycling omits the pile buttons, Hunger sockets and hero resource panel. Add a dedicated status zone and a consistent focusable inspection route for each combat resource. Allow the player to pin a reference while considering a move.

**3. Respect reduced flashes across every transition.**

Where: [actor.gd:229](../../game/ui/actor.gd), [actor.gd:286](../../game/ui/actor.gd).

The safer-flash multiplier applies to ordinary hit flashes, while boss transformation directly drives the shader to full white. Centralize the accessibility adjustment in the shader parameter setter and test every major transition.

**4. Keep notifications outside important reading areas.**

Where: `big_heroes`, `big_story`, `big_shop`.

The achievement notification obscures Orrin's heading in the enlarged hero-selection capture. Reserve a notification area, queue nonessential messages through screen transitions and provide a history for missed notifications.

---

## 3. Bugs and correctness findings

These are distinct from the discretionary quality improvements above. Findings marked **code inspection** were established from the implementation and supplied captures without a separate interactive GUI reproduction.

### High priority

| Issue | Reproduction or source | Required correction |
|---|---|---|
| **Tutorial describes the wrong card and move** | Start the first voyage. Feed Salt Wall into Shell 4 before playing anything. [combat.gd:1219](../../game/ui/screens/combat.gd) still says Sounding and the hit are gone. Feeding Brace also produces advice to play the missing Brace. | Derive coaching from the actual Feed event and available cards. |
| **Briar can falsely promise a kill** | Code inspection. Put an enemy at 4 HP, 5 Guard and 4 Briar. [combat.gd:1525](../../game/ui/screens/combat.gd) predicts death. [Combat resolution:845–855](../../game/core/combat.gd) applies Briar against Guard first. | Use an end-turn simulation for the death indicator, including Guard, Hothouse and other reactions. |
| **Feed confirmation omits real HP costs** | Take Toothless Smile and Feed at zero Hunger. I verified the two-HP deduction against Soot Moth. [combat.gd:549–552](../../game/ui/screens/combat.gd) describes only the tooth increment. The same calculation misrepresents an engraved First Hunger Feed. | Show `pre.hp`, `pre.hunger` and the actual post-Feed HP forecast, with separate sources for bite and relic cost. |
| **Unsafe quick Feed can select the wrong enemy tile** | Code inspection. Disable confirmation, select a Fang with multiple eligible attacks present, then use the Feed button or shortcut. [combat.gd:500–537](../../game/ui/screens/combat.gd) commits the first legal option immediately. | Require explicit tile selection whenever more than one move is available. Keep quick confirmation for unambiguous actions. |
| **Inverted Court gives contradictory instructions** | Inspect or click an unlocked Fang on an even turn against `upside_down_king`. [combat.gd:285](../../game/ui/screens/combat.gd) and [line 520](../../game/ui/screens/combat.gd) recommend Fang. [suit_matches](../../game/core/combat.gd) requires Shell. | Generate eligible-suit text through the same rule used for validation. |
| **Formation inspection gives inaccurate details** | Study the Net Widow and Splinter Ray pair. My fight had 23 HP and 24 HP, with reduced Fangs. [chart.gd:137](../../game/ui/screens/chart.gd) opens only the first enemy. [piles.gd:138–144](../../game/ui/piles.gd) displays the base definition. | Supply the complete encounter setup to Study and show current battle values when inspecting a live enemy. |
| **Struggle can become inaccessible** | Code inspection. Exhaust recyclable cards while retaining a temporary card or junk. [Core legality](../../game/core/combat.gd) allows Struggle, but [combat.gd:591](../../game/ui/screens/combat.gd) requires an empty hand. | Expose a visible Struggle action whenever the reducer permits it, including with temporary cards still in hand. |

### Medium priority

| Issue | Reproduction or source | Required correction |
|---|---|---|
| **Ambience volume has no effect** | [sound.gd:21–45, 65–88](../../game/app/sound.gd). The Ambience bus exists, but synchronized ambience is played through Music and its gain ignores the ambience setting. | Apply independent stem gain or route ambience through its own synchronized player. |
| **Next-turn forecasts omit deterministic modifiers** | [piles.gd:116](../../game/ui/piles.gd) calls `tiles_for`, while [combat.gd:937–960](../../game/core/combat.gd) separately adds rank, weather, coin and mane effects. | Share reveal calculation with previews and identify conditional changes. |
| **Ninefold Lion can retain a bonus beyond the promised reveal** | Cross a mane threshold during its first attack row. Its next row is Shell and Star. [combat.gd:944–947](../../game/core/combat.gd) clears the bonus only when a Fang exists. | Expire it on the next reveal or change the rule to explicitly say “next Fang.” |
| **Chart rewards ignore current run modifiers** | Choose Crooked Crown and examine the next normal fight. [chart.gd:124](../../game/ui/screens/chart.gd) still promises 17–23 gold. [run.gd:381–413](../../game/core/run.gd) applies reduced gold and extra relics. | Calculate displayed gold ranges and relic counts from the current run and rank. |
| **Letter Home can advertise gold that will never be awarded** | Take one draft card while Letter Home is available, then inspect Skip. [reward.gd:60](../../game/ui/screens/reward.gd) offers gold. [run.gd:213–217](../../game/core/run.gd) pays only when nothing has been taken. | Change the second action to “Finish draft” and remove the promised payment. |
| **Reward animation leaves a detached node** | Code inspection. [reward.gd:87](../../game/ui/screens/reward.gd) removes the original card container from the row and frees only the animated replacement. | Free the detached container explicitly and verify orphan-node counts over repeated drafts. |
| **Burn cards visibly travel to discard** | [combat.gd:704](../../game/ui/screens/combat.gd) sends played cards toward discard. The later burn handler generally cannot retrieve the already-removed card view. | Send Burn cards directly to the spent pile with the burn effect. |
| **Attack reach ignores the selected target** | Play an attack against the right enemy of a pair. [combat.gd:1015–1021](../../game/ui/screens/combat.gd) derives travel from the first living foe following resolution. | Pass the action's target ID and capture its position before resolving deaths. |
| **Reduced flashes do not fully affect transformations** | Enable Softer flashes and trigger a boss phase transition. [actor.gd:292](../../game/ui/actor.gd) directly drives flash to 1.0. | Apply the reduced-flash setting to every shader flash path. |
| **First Hunger loss advice can recommend impossible moves** | [run.gd:755–766](../../game/core/run.gd) can recommend stealing a locked worst blow, gives a fixed escalation turn despite rank modifiers, and makes an unsupported claim that two Shells would have saved the player. | Preserve the relevant tile, lock, available hand and effective escalation threshold in the combat history. |
| **Rare-offer protection can reset on an unseen card** | [run.gd:466–475](../../game/core/run.gd). The rare flag is computed before the guaranteed-cheap-card replacement. | Compute the rare flag from the final visible offer. |
| **Shop generation consumes the draft RNG stream** | [run.gd:452](../../game/core/run.gd) selects from `draft` even when called by `_open_shop()` at line 493. | Parameterize the selection stream so shop generation remains independent of future card reward rolls. |

### Review-tool defects

These affect manual text testing and should be separated from the graphical game's behavior.

- [play.gd:48](../../tools/play.gd) checks `gone`, `off` and `fed` when displaying canceled tiles. The reducer marks them with `x`. A stolen attack therefore continues to appear active in the printed intentions even when the forecast correctly excludes it.
- [play.gd:94–99](../../tools/play.gd) omits the special stop-eight story healing option. The graphical story screen does implement it.
- The text player should display current passive counters, relic progress, effective enemy forecasts and an explicit indication of card upgrades in Feed choices. These would make future manual balance reviews more reliable.

---

## 4. The three things that most hurt a first impression

### 1. The opening delays the game's best idea

The title illustration is superb. The first minute surrounds it with a restrained introductory animation, an ambiguously named primary button, a hub, a setup screen and a chart.

Show the theft immediately. The newly captured 4-HP whale encounter is an excellent starting point for an opening demonstration. Make the stolen hit, the remaining locked attack and the returned Memory visually comprehensible without narration.

### 2. The most important mechanic is visually smaller than the surrounding spectacle

The enormous sun and dramatic enemy illustrations sell the fantasy. The actual stolen move ends up in a small pocket near the lower-left edge.

The Feed-to-Memory journey should be the game's most recognizable visual action. It needs a stronger connection between source, transformation, arrival and return.

### 3. Characters still move like illustrated pieces

The artwork establishes an expectation of unusually high production values. The moment-to-moment animation does not consistently meet that expectation. Whole-body lunges, interchangeable impact sequences and shared boss transformations become apparent quickly.

A detailed animation pass on Orrin, the Tithe Crab and The City That Swims would improve a player's initial perception more than another large batch of cards or enemies.

---

## Final judgment

The game's strongest competitive advantages are its theft mechanic, maritime horror imagery, illustrated cards and surprisingly affecting domestic stories. Protect those.

My recommended production order is:

1. **Correct combat information and confirmation defects.**
2. **Make the stolen move visually unforgettable.**
3. **Deepen ordinary encounters and elite risk decisions.**
4. **Complete the accessibility and audio implementation.**
5. **Add bespoke character animation and regional transformations.**
6. **Validate the revised experience with first-time players and matched-seed balance testing.**

The project already has enough content to support a serious commercial game. The next major improvement should come from making its existing decisions more trustworthy, more varied and more satisfying to watch.

**I would recommend another production and review round before treating this as a 9/10 release candidate.**
