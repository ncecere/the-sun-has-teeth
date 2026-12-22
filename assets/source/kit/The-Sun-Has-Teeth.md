# THE SUN HAS TEETH
## Master production prompt for an autonomous coding agent

You are the lead game designer, gameplay programmer, art director, illustrator, animator, UI engineer, composer, sound designer, writer, QA lead and build engineer on **The Sun Has Teeth**, an original single-player roguelike deckbuilder for Steam. Take responsibility for the whole game. Start building in the current repository now. Keep working through the production gates below. A plan, a card viewer, a mock battle, a game design document or a polished first room is insufficient. Deliver the complete playable campaign and reproducible release candidate, including original assets, source, tools, tests and a demo.

**Hard creative constraint from the owner. No bells.** Exclude them from imagery, costumes, buildings, names, writing, music, sound effects, menu feedback and promotional art. No chimes or soundalikes. Use the sea-dragon mask, barbed harpoon, cut-paper waves, torn cloth, low drums, wood and breath.

If the accompanying kit exists, read its README, inspect every art file, run the data checks, and study the two-fight preview. Treat this brief as authoritative. The appendix mirrors the starter data for agents receiving only this file. If working from text alone, reconstruct the data, create matching original art and proceed. Preserve existing unrelated work. Record assumptions in DECISIONS.md. Make routine creative and technical decisions yourself. Do not ask the owner to fill design blanks, generate missing assets, debug the game or assemble the release. Stop only for actual permissions or unavailable prerequisites, and continue independent work. Never purchase, publish, sign agreements, distribute a build publicly or use private platform credentials without separate approval.

## 1. Why someone will click, play and return

**Steal the move that's about to kill you. Make it yours next turn.**

The sun devours a different human memory at every sunset. Four people have forgotten the same small island. Its name is still written on the teeth of the thing in the sky. Cross the dried seabed, climb an orchard of glass and board an observatory at the edge of noon. Find out which one of you taught the sun to eat.

In the first five seconds show an impossible black mouth inside a vermilion sun. A small figure in a reptilian skull mask stands on the spine of a drowned harbor. Three cards tear free and spiral upward. A white tooth slowly turns over and reveals a handwritten coastline on its reverse. The title cuts into the darkness. Any input skips. Continue is focused if a valid run exists. A new player reaches a meaningful decision within 30 seconds of pressing Play.

The repeatable story is personal. "I fed my best attack to stop a killing blow. The next turn I used that blow to finish the creature. Then I reached the boss with two teeth lit." Make this legible in a six-second silent clip. The player should understand what happened, whose turn it is and why they might regret the bargain.

Design around three independent decisions. Which move do I deny now? Which card can I afford to lose for the fight? Will the Memory arrive on a useful turn? If the answer is always to steal the largest attack, revise the enemy scripts before expanding the card pool.

Target a premium offline PC game. Default to Godot 4 stable, typed GDScript, native 2D and Control nodes, Compatibility renderer, Windows x86-64 first, Linux and Steam Deck as test targets. Pin the exact tested editor, templates and dependencies in the repo. If a viable existing engine project is present, preserve it and implement equivalent behavior. No runtime network requirement, generated text service, account, ads, paid currency or live AI. Build so the game runs without Steam installed.

### Scope contract

| Dimension | First public demo | Full game acceptance target |
|---|---|---|
| Pilgrims | Orrin and Sela | Four, each with a unique rule, personal ending and three viable strategies |
| Regions | Salt Roads, one voyage of 9 stops | Three regions of 9 stops plus an optional final confrontation |
| Cards | 36 base designs from shared and first two hero pools | 180 base designs, 36 shared and 36 per hero. Every design has an upgrade. Separate generated tokens and Memories |
| Relics | 16 | 72 including 12 boss bargains |
| Opposition | 6 normal, 2 elite, 2 bosses | 18 normal, 6 elite, 6 regional bosses and 1 secret boss with bespoke rules, at least 45 distinct formations |
| Events | 8 playable scenes | 36 authored scenes, including 8 recurring stories with later consequences |
| Additional play | Seed replay, codex, assist settings | Ten cumulative difficulty ranks per hero, daily seed, custom runs, 12 puzzle contracts, 32 local achievements |
| Presentation | Polished final-quality Salt Roads, full inputs and sound | Character animations, unique card illustrations, animated stages, adaptive score, credits, complete settings and tested builds |

The 60 supplied designs are a starting library. Add 24 per pool, preserving identities. Count unique play decisions. A reskin, a numerical variant, a foil or an upgrade never increases the base count. Author the remaining content yourself in reviewed batches. Keep a live count from the registry visible in development builds.

## 2. The rules engine

### The three suits

Each regular card has ONE printed suit, independent of what the card does. Use shape, word and color together. Fang has a red notched triangle, Shell a turquoise fan, Star a gold four-point compass. A defensive Star is legal. Each enemy broadcasts one or two physical intent tiles before the player acts. Always show their exact order, type, value, eligible cards, stolen result, and any lock. Hover, tap or focus to inspect. Spending a card only uses the printed Spark cost. Feeding instead has its own cost.

| Code | As an enemy move | As a stolen Memory |
|---|---|---|
| F8 | Hit the player for 8 before Guard | Hit one chosen living enemy for 8, capped at 14 |
| S7 | Give its owner 7 Guard for the next player phase | Gain 7 Guard, capped at 12 |
| T2 | Give its owner +2 Power for future intent reveals this fight | Draw 1 and gain 1 Spark, independent of the numeral |
| F6! | Locked 6 damage, normal Guard works | Ineligible. Show a stitched edge, lock and reason |

Power is additive per Fang tile and stays on that enemy. Snapshot after modifiers when revealed. A buff this turn never secretly changes a number already displayed. Show the next pattern as an inspectable forecast marked conditional if phase changes or buffs could alter it. Any new move needs a written Memory conversion and enemy-only fallback before it can enter the catalog.

### Feed the sun

1. Once per player turn, choose a normal hand card and one unlocked matching enemy tile. Cost is zero Spark. Preview the card leaving, tile crossed out, residual incoming damage, exact Memory, timing and Hunger change. Allow cancel with no state or RNG change. A click on a card defaults to a choice of Play or Feed. A drag to the enemy body attacks and a drag to a matching intent proposes Feed. Keep target hit boxes physically separated.
2. On confirmation sequester that card instance for this battle. Do not resolve its text. It cannot be drawn or discarded again until combat ends. Cancel just the chosen tile. Other moves still occur. The donor can die afterward without erasing the promised move. Feeding is neither playing nor discarding. No feeding a Memory, junk or temporary creation.
3. Increase run-wide Hunger by 1. Show three ivory sockets that fill from left to right. On the third, immediately reset to 0 and lose **5 HP** through all Guard. This can kill. Show a distinct confirmation when lethal, even with quick actions on. Apply eligible discounts before the loss. Trigger on-feed passives only if alive. Hunger carries between fights and regions. A new run starts at zero.
4. Next turn the canceled move appears in a special ready slot, separate from the hand and energy. Play it free once at any time this turn. It has the stolen suit, counts as a play, can trigger suit combos and then vanishes. It cannot be fed, copied, retained, upgraded, shuffled or brought into another fight. Unused Memories expire at end of turn. Keep ready and pending slots distinct so the player can steal again before spending the old one.
5. Require at least four recyclable deck cards after a Feed. Count draw, discard and hand, excluding temporary, junk and already spent cards. Cards marked Burn go to a separate spent zone after being played until combat ends. Even if Burn later depletes the deck, allow End Turn and a universal Struggle action whenever no recyclable cards remain. Struggle deals 4 to one enemy once per turn, costs zero and cannot trigger other effects. Never strand a run.

### Combat timing and numbers

- Start a fight at current HP. Clear all combat states including Power, Guard, Surge, Facets, Briar, Orbit counters, zones and both Memory slots. Apply precombat relics, form a deck of unique instances and shuffle once. The tutorial alone has a scripted opening. Use the percentages and raw numbers here as hypotheses subject to tests.
- Reveal enemy intentions, clear player Guard, reset Spark to 3, apply scheduled changes, open pending Memory, run start triggers and draw five. Resolve initial Guard gifts after the first reset. Hand cap 8. Draw one at a time. At cap stop without consuming another card. When empty, shuffle only discard. Skip draws if both piles are empty. Each played card remains in a resolving zone through all its effects, so it cannot draw itself. Cap Spark at 9 and Guard at 99. Excess vanishes with a visible explanation.
- Validate card instance, targets, currency and timing before mutation. Pay, snapshot suit and phase, execute effects in order, apply reactions, move to discard or spent, resolve post-play triggers. Multi-hit spends Guard per hit. Flat bonuses that say first hit affect only one packet. In area attacks, resolve left to right, never hit corpses and never retarget a spent strike. "Hit" includes fully blocked hits. HP loss bypasses Guard. Unless explicitly specified, damage always goes through Guard. Remove dead actors and their actions immediately. Death ends play before a scheduled reward. A simultaneous lethal result is defeat.
- End Turn resolves player end effects, expires the ready Memory, discards hand, clears enemy Guard, triggers Briar on all living enemies, then resolves surviving enemies left to right with their tiles in order. Enemy Shell protects during the following player turn. After actions advance each pattern, enter any second phase at or below half maximum HP from its first row on the next reveal. Never rewrite a current intention. At turn 13 and each turn thereafter give living enemies +2 Power just before reveal to prevent indefinite stalls. Announce this from turn 10.
- On victory cancel all delayed combat effects, return sequestered and spent cards to the permanent deck by original ID, preserve current HP, Hunger, run relics, gold and upgrades. Record statistics and generate reward offers exactly once. A lost fight has no victory reward.

### First playable lesson and reference assertions

Use the Tithe Crab at 38 HP. Orrin starts with 72 HP, 3 Spark, 0 Hunger, 0 Surge. Deal Sounding, Salt Wall, Milk Tooth, Brace, Riptide. The crab shows Fang 8 then Shell 4. First invite a steal without forcing it. Teach the other option if the player blocks or races instead. The following exact sequence doubles as a regression test.

1. Feed Sounding into Fang 8. Leave Shell 4 active. Hunger 1, Spark 3. Play Brace for 6 Guard and 2 Surge total, one from its text and one from the passive. Play Riptide for 18 damage. Enemy has 20 HP. End turn with Milk Tooth and Salt Wall unplayed.
2. The crab now has 4 Guard and shows hits of 5 and 6. Play the stolen opening hit for 8. Guard falls to zero and HP to 16. The next five cards in tutorial order are Sounding, Salt Wall, Sounding, Rook Post and Salt Wall. Two attacks and a wall leave the crab at 4 HP and Orrin at 66 after the enemy phase. Resist the urge to optimize the teaching script by forcing the player down this route.
3. In a separate fixture start at Hunger 2 and HP 5 with 40 Guard. A confirmed Feed without a discount ends the run before any reward. Canceling confirmation leaves the serialized state identical. At HP 6 the same choice leaves 1 HP and a queued Memory.

## 3. Four protagonists, four different questions

Read the deck lists and passive wording in the appendix. These are adults with specific day jobs and complicated reasons to be here. Give each one unique animations, resource UI, encounter reactions, card vocabulary and a personal ending. Avoid assigning moral alignment by class.

### Orrin, the Breakwater • approachable • 72 HP

A harbor pilot in a carved sea-dragon skull, petrol scale armor and red scarf. His harpoon is still attached to the rope he cut when he saved his village instead of his sister. "I can get you across. Coming back costs extra."

The first time Guard reaches 5 each turn gain 1 Surge, even if the threshold was crossed in a single grant. Cap 4. Surge persists through turns. Make the UI a rising wave under the health bar. With Brace then Riptide the player learns that defense can fuel an 18-point hit. Build around high Guard into Keelhaul, banking Surge for King Tide, or repeated cheap casts with Short Cast. The tension is spending protection as a suit match instead of earning Surge from it. Weak against long setup turns without card draw. Add cards that solve this at a cost.

### Sela, the Glazier • tactical • 64 HP

She repaired a palace mirror and discovered the king's reflection had aged without him. Glass knives and a fan of floating shards. "I charge double for an honest likeness."

Once each turn, on the first pair of adjacent plays with different suits, gain a Facet. The preceding play resets each turn. A stolen move counts. At player end automatically spend up to 2 Facets for 3 Guard apiece, even against a non-attacking foe. Maximum 6. A facet earned after the last attack still counts. Animate the next two shards angling defensively and show the projected Guard. Build around weaving cheap suits into defense, saving an explosive turn for Cut to Pieces, or using enemy Shell Memories to trigger Borrowed Claw. A greedy finisher can leave you exposed. Give Sela at least two rewards that let her bank a Facet instead of spending it.

### Yew, the Grave Gardener • patient • 68 HP

He plants a flower wherever a person is forgotten. His coat has grown too heavy to remove. Antlered bone mask, orange flowers, pruning shears. "Some weeds are the last of their kind."

Feeding applies 2 Briar to the donor. At enemy phase, after enemy Guard clears, deal damage equal to Briar, then subtract one stack. Cap 16 per enemy. Hothouse makes two damage packets with one decay. Multiple Hothouses extend duration instead of multiplying it. Reap spends first, so forecast the damage lost at end turn as well as the burst gained now. Build around spreading Briar and waiting, accelerating harvest on one target, or deliberately choosing a weaker stolen action to mark the right enemy. Weak against enemies that threaten lethal damage before the first harvest.

### Vesper, the Astronomer • expert • 62 HP

She charted the night sky so precisely that the stars started following her pencil. A crescent mask, huge cutout cloak and mechanical orrery. "We used to have a word for tomorrow."

Start each fight in Dawn. Each play uses the phase shown at its start. Dawn grants 2 Guard before text. Noon adds 2 to the first direct hit from this play, lost if none. Every third Dark play this combat draws 1 after resolution. Then advance Dawn → Noon → Dark → Dawn. Hold skips the advance. Enter a named phase replaces the advance. An extra step means two steps total. Feeding leaves the wheel still. Memories rotate it. Show current and next two phases on the arc. Build for Noon burst, defensive Dawn loops or Dark cycling. Sequence test from Dawn with Ephemeris → Moon Hook → Sounding should grant 2 Guard, enter Dark, refund Moon Hook's Spark, then enter Dawn for another 2 Guard before the hit, ending in Noon.

### Card production

For each of the four class pools, add 8 accessible standalone commons, 6 two-strategy bridge cards, 4 risky build-defining rares, 3 answers to groups and 3 utility or recovery cards. Add 24 shared designs covering alternate suit access, Memory timing, draw quality, removal tradeoffs, low-deck safeguards and emergency defense. Preserve a strong role for the 12 existing shared cards. Keep the 10-card starters stable. No baseline hero should need a rare to survive the first region. Every hero needs at least two ways to beat each boss without feeding.

For each addition deliver stable ID, name, suit, class, rarity, cost, explicit target, ordered effect objects, duration, tags, numerical upgrade, localized description, unique visual brief, art, audio event and a test. Extract dynamic descriptions from typed effect data, never parse English to run a card. Keep most printed text under 22 words and tooltips keyboard-accessible. Upgrades should be exciting for at least one concrete threshold, such as 5 becoming 8 Guard against the opening hit. Never allow an unbounded zero-cost draw loop. Add an action budget in debug mode that reports the chain on breach and fails the test.

## 4. A voyage and the next twenty hours

Use a hand-engraved nautical chart. The route runs west to east across the coastline, branches around illustrated hazards and meets at destinations. Let the player pan the entire revealed region, examine the boss, pin a route and undo the pin. Travel commits only after confirmation. Never hide the first merchant, elite danger, rest or boss rule. Keep the completed itinerary visible as a trail of needle holes.

### Nine stops per region

| Stop | Left route | Right route | Design purpose |
|---|---|---|---|
| 1 | Single normal foe | Same destination | Demonstrate one new regional behavior |
| 2 | Normal formation | Story | Earn a draft or accept a known bargain |
| 3 | Merchant | Normal formation | Thin or grow |
| 4 | Elite | Normal formation | Risk HP for a relic |
| 5 | Refuge | Same destination | Heal, upgrade or cool Hunger |
| 6 | Story | Merchant | Spend narrative or economic resources |
| 7 | Normal formation | Elite | Last high-risk test |
| 8 | Refuge | Story with a free basic heal option | Prepare for the named threat |
| 9 | Regional boss | Same destination | Apply the lesson, reveal a memory |

Build a connected directed acyclic graph with both choices reachable from either predecessor at each fork. Vary shoreline, contents, route orientation and recurring characters by seed. After the first region, shuffle the order of stops 2 and 3 and optionally swap the two noncombat offers at 6. Preserve refuge access, at least one visible shop opportunity, no forced elites and no unreachable stops. Avoid consecutive identical encounters. Offers are stable across reloads. Excluding optional story fights, every route has 4–6 battles per region including its boss. A typical run has 15 fights. Budget 12 ordinary or elite fights at around 2.5 minutes, 3 bosses at 5 minutes and 12 noncombat stops plus drafting and navigation at roughly 12 minutes total. The resulting 57 minutes is a pacing hypothesis. Measure actual play, excluding idle time. Aim for 45–75 minutes for a successful practiced run and 15–25 for the demo. No timers on decisions.

### Economy and deck quality

- Start with 45 gold. Normal victory pays 17–23 gold, elite 32–40 plus choose one of two unseen relics, regional boss 45 and a choice of three boss bargains with a free decline. Roll once using regional reward RNG. No passive income. The equivalent of two normal fights should be enough for a common card.
- Normal and elite wins offer three distinct eligible designs. One hero slot, one shared slot, one flex slot with 70% hero weight. Exclude starters, locked entries and any design already owned twice from normal rewards. Always allow Skip for 5 gold. Show owned copies, suit distribution, upgrade preview, deck size and both piles from the reward screen. Declining should feel like editing a deck.
- Per slot start at 68% common, 27% uncommon, 5% rare. After an offer without a rare shift 2 points from common to rare per offer up to 15%. Reset on seeing a rare. An elite guarantees one uncommon or better. If a pool is exhausted, try adjacent rarities, then flex pool, then a visible gold replacement. No infinite rerolls. Each offer guarantees at least one card costing 0 or 1 if possible. Region II and III have 15% and 25% chances per card for a pre-upgrade. Bosses award a relic choice instead of a card draft.
- Shops stock 5 cards at 35/55/85, 2 non-boss relics at 100 each, one upgrade at 55 and one removal at 45 plus 20 per previous purchased removal this run. Minimum permanent deck size 7. Purchases preview exact gold after spending and require confirmation. No duplicated stock IDs. A player shopping twice with 90 gold should have real alternatives.
- A refuge offers one of heal 25% maximum HP rounded up, upgrade a card once or clear Hunger and draw one extra on the next opening hand. Basic story heal at stop 8 restores 10% maximum HP rounded up. After region I or II heal 25% of missing HP rounded up. The secret route restores 30% of maximum HP before its final fight. Never exceed maximum. A boss bargain cannot be directly bought.
- Design 44 additional regular relics and 12 boss bargains beyond the supplied 16. Each bargain alters a rule with a visible cost. Examples include Hollow Sun, which gives +1 Spark each turn but raises the third-feed loss to 8, and Sealed Hull, which adds 8 starting Guard but reduces opening draw by one. Red Ledger upgrades every future purchased card for an immediate permanent loss of 7 maximum HP this run. Disable the choice if lethal. Track relic trigger count and total benefit so players can see a build taking shape.

### Region identity and encounter grammar

The enemy appendix defines repeating turns. Each slash separates turns and spaces separate ordered tiles. The separate phase columns mark the transition. Implement the data exactly at baseline before balancing. Give each enemy posture anticipation and a movement silhouette. T and S should look as dangerous as a direct hit where appropriate. Every distinct elite and boss gets a signature rule in addition to its move pattern. Display special rules before entry and throughout combat. Never use blanket immunity to a core hero strategy.

For each region ship six solo rooms, seven curated two-foe combinations, two elite rooms and two boss rooms. Choose the seven pairs from local normal indices 1+2, 1+4, 2+3, 2+5, 3+6, 4+5, 5+6 in appendix order. For pairs multiply each foe's HP by 0.70 and Fang base by 0.65 rounded up, leaving other tiles intact. Stagger the right foe by one pattern row. Show the resulting numbers. Limit to two live enemies in the first version. Check each pair for excessive unavoidable burst. Avoid the same formation twice in a voyage.

**Salt Roads.** Whale ribs, exposed stone causeways and a harbor whose residents are fishing for their own names. Teach single versus multi-hit and defensive theft. Longshore Judge grants itself 3 Guard after a player plays a Memory, once per turn. Keel Eater turns any of its unspent Guard at the end of the player phase into up to 3 Power at one per 3 Guard, then clears it. Show the threshold.

- **The City That Swims.** A whale carrying the last working lighthouses. Its beams sweep a tile before impact. At half HP it dives under the roadway, resurfaces with the harbor dark, and enters the second pattern. Light one window for every different suit stolen in this fight. At three suits grant the hero 8 Guard once on the next reveal. A storm-free alternative is simply to block the locked small hit and attack aggressively. The supplied browser study rehearses the basic pattern only.
- **The Dry Fleet.** Ships suspended from kites. On every third reveal show a broadside. If the player ends that turn with at least 8 Guard, cancel the Fleet's first unlocked Fang automatically. No Memory from this cancellation. If already stolen it never redirects. Test playing defensively without feeding.

**Orchard of Glass.** Transparent fruit holds scenes from lives the player could have led. Teach setting up a future turn. Glassblower starts with a visible 10-point casing, treated as additional starting Guard which expires normally. Breaking it with direct damage draws 1 once. Granny Graft heals 4 after a turn when no one dealt her HP damage, capped at three triggers.

- **The Bride of Thorns.** Three ripe fruit hang from her veil. The first time each turn a player uses a Memory, one fruit drops and deals 6 damage to her. Remaining fruit turn into 4 Guard each on first phase transition, once. Bring fast scaling or alternate theft and burst.
- **The Glasshouse Wolf.** Its reflection reenacts the suit of your last play. Finish with Fang to give it 4 Guard, Shell to gain 1 next-turn Spark, Star to draw one extra next turn. Preview the outcome live. An empty turn has no reflection. Slow decks can arrange final plays while fast decks can outrun the surcharge.

**Palace of Noon.** An observatory running on the shadows of vanished cities. Teach planning around next-turn theft and rising Power. Ninefold Lion has three manes. Remove one at each of 75%, 50% and 25% health crossed. Each schedules +2 to its first Fang at next reveal only. Horizon Engine loses 3 Power whenever a Star is stolen, floor zero.

- **The Noon Regent.** Announces a tax suit one turn ahead in the order Fang, Shell, Star. The first matching ordinary play costs 1 extra that turn. Memories stay free. Show effective prices on all cards. Feeding the taxed suit still works. The first turn has no tax. Let the crown crack and the tax cycle reverse in phase two.
- **The Last Shadow.** A silhouette in the shape of the selected hero's missing person. On every even turn it offers a mirror pact. Playing no Memory that turn grants 6 Guard at player end. A ready Memory still expires. The silhouette becomes a child-sized patch of daylight when beaten.

**Inside the Sun.** The First Hunger keeps a row of teeth engraved with earlier choices. Before entering, show three distinct designs fed most often this voyage, breaking ties by first feed then instance ID. If fewer than three, fill with the most-played remaining designs. Every second reveal highlights one in order. Playing that design this turn cracks its tooth and deals 8 damage to the boss once. Feeding it instead reduces Hunger by 1 before the normal increment. The tooth cycles even if ignored. At half health split the solar disk to reveal a paper coastline. No mandatory ownership of a specific card. The printed action cycle is always enough to beat it.

### Long-term progression

Keep mastery in the player's decisions. Everything needed for a win exists from the first voyage. Offer fresh sidegrades, harder rules, story fragments and visible repairs to the lost island. No infinite stat grind. End every loss with one useful takeaway, like "The Fleet gained 18 Guard from the three Shell moves you left intact." Derive it from the log. Show the seed, lethal chain, final deck, relic contribution and a one-click fresh start.

- Start with Orrin. Unlock Sela after the first three completed fights across attempts, Yew after reaching the first boss or completing two attempts, Vesper after reaching the Orchard or completing four attempts. A completed attempt requires a victory or defeat after at least two battles. Abandoning never grants milestones. Provide a menu to unlock all heroes for practice without modifying the campaign record.
- Each hero has five mastery steps at 3, 8, 15, 24 and 36 credited encounter wins. At each step unlock two themed sidegrade cards for future drafts and an illustrated island detail. Reserve these ten per hero from the added designs. Preview them before starting. No essential interaction is locked. The starting pack and full shared pool stay accessible. Duplicate end-of-run saves never double-grant credit.
- Beat the region III boss for a complete ending and credits. Each different pilgrim saves one piece of the same island. After three distinct standard campaign wins, show an optional new route on subsequent voyages. Stealing one Memory of each suit over that voyage and defeating region III opens Inside the Sun. Track the three requirements on the chart from room one. Declining preserves that character's ending. A secret loss preserves the regular victory. Win inside to choose a final ending. Four personal epilogues and two final choices are fully authored.
- Aim for a first full victory in 3–6 hours for a new player, four character endings and the secret route in 12–25 hours, and 40+ hours for difficulty and puzzle enthusiasts. These are design targets, never guaranteed durations. A skilled player can finish faster. Adjust new-player instruction, draft quality, recovery and sequencing before adding HP. Never slow animations, lock content behind arbitrary time, or require daily play to hit a duration.
- After each hero's first clear unlock rank 1 for that hero. Each highest-rank clear unlocks the next. Let players freely select any unlocked lower rank. Cumulative changes are 1) normal HP +8%, 2) gold rewards −10%, 3) elites add 1 to their first Fang per turn, 4) refuge healing becomes 20%, 5) bosses gain 10% HP, 6) start each voyage with 1 Hunger, 7) first shop removal starts at 60, 8) third feeds cost one more HP, 9) elite and boss escalation begins turn 10, 10) phase two begins at 60% on every boss. Round positive HP up and gold down. No change to printed starter costs. Track results and tune independently.
- Daily uses a UTC date plus content revision with fixed hero, rank and draft pool, available offline with local best score. Show the seed and allow replay in practice. Custom runs toggle authored modifiers such as double first draw up to the hand cap or a one-suit merchant. Avoid competition claims without a verified service. Puzzle contracts supply a fixed hand and enemy state, unlimited retry, optional staged hints and a stored verified winning sequence. Include four per region.

## 5. Story scenes with consequences

Keep story text short. A first page has 35–80 words, two to four choices with exact immediate costs, and an optional inspectable detail. Never make a player click a mystery injury. Provide a safe exit when resources are insufficient. Give the characters wit, ordinary occupations and a missed relationship. The sun is neither malicious nor eloquent. It can speak only in words it has eaten.

Build all eight of these first. Create the other 28 to the same standard. All events have a leave option with no penalty. Trigger each at most once per run. Reserve later appearances in a compatible story slot, with an epilogue alternative if the player takes another route.

| Scene | Player-facing hook | Mechanical choice and return |
|---|---|---|
| Net of Names | A child sells the names caught in her father's net. She has priced yours by the letter. | Pay 20 to remove one legal starter, or teach her a name to gain 1 Hunger only if below 2. The lesson grants 40 gold at the next shop. |
| Low Water | A staircase that used to lead into the sea now leads to your old kitchen. Two plates are warm. | Eat to heal 12, or wrap a meal that heals 20 after the next elite victory. |
| The Wrong Funeral | The body in the boat sits up and asks whether you're going to say anything nice. | Lose 5 HP nonlethally to take a relic from two candidates, or give 15 gold to upgrade one Shell. |
| Pilot Wanted | A lighthouse walks out to meet you on narrow white legs. Its keeper is seasick. | Guide it and face a named normal foe for a guaranteed uncommon draft, or point the way and receive 12 gold. |
| Orchard Debt | The fruit remembers your childhood with suspicious accuracy. | Take 45 gold and start the next fight with one fewer opening card, or clear Hunger. |
| The Borrowed Face | A shopkeeper is practicing your smile in the glass. | Exchange a chosen nonstarter for one of three revealed same-rarity alternatives, or gain a 25 gold discount on the next shop card. |
| Sundial for Two | A second shadow stands alongside yours. It moves first. | Duplicate one eligible card for 60 gold respecting the two-copy reward rule, or inspect the next boss's pattern and gain 6 starting Guard next fight. |
| Postmarked Tomorrow | Your own handwriting asks you never to open this envelope. | Open for one free upgrade. Keep sealed to deliver it at the next region transition for a regular relic, or at voyage end for a codex letter if already in region III. |

Write an original ending for each survivor. Orrin hears his sister laughing at his terrible knots. Sela lets a reflection choose its own face. Yew finds an unmarked grave with no flower and realizes someone still remembers. Vesper erases one star and watches it stay put. The sun's last question is "Which of us gets to forget?" Let the player return the memories at the cost of their name, or keep one memory and leave the island off every chart. Roll credits, preserve the completed island and offer a new journey.

## 6. Make it look expensive in motion

A living maritime block print. Coal-dark shadows occupy about half the composition. Paper highlights are few enough to feel precious. Use large flat masses, directional hatching, torn silhouettes, carved highlights and selective registration offsets. No generic fantasy inventory chrome, glossy mobile gradients or wall of identical bordered panels. Put spectacle into the world. Put numbers on quiet, opaque surfaces. Use the key art as a lighting and composition reference. Rebuild title type as scalable original lettering, retaining the bite-shaped cuts.

| Role | Palette | Shape or texture |
|---|---|---|
| Ink | #07191C | Heavy occlusion and deck backs |
| Bone | #FFE4B1 | Paper and principal type |
| Sun | #F7AC39 | A jagged ring and stolen moves |
| Injury | #CF4026 | Torn downward strokes |
| Defense | #65D5CB | A scalloped crest |
| Deep sea | #123C46 | Distant cutouts and cold shadow |

### Visual layout and feel

- Compose at 1920×1080. At 1280×800 use the extra height for the hand. Keep HUD within safe margins at 16:9, 16:10 and 21:9. Extend scenery on ultrawide. Do not stretch actors. Anchor feet to each stage's actual floor, roughly 66–69% of frame height. Set hero center near 21% width, enemies near 65–84%. Keep the central sun, Memory and Hunger easy to scan. The bottom third belongs to cards. Use a 1920-wide reference card around 224×308 with a magnified 340×472 focus view. At 8 cards compress spacing, preserving readable titles, costs, suits and focus. Allow paging on small screens.
- Top left has HP, Guard and the hero resource. The three sockets wrap the sun. Give each intent a detachable tile above its owner with order numerals and a damage forecast. At bottom left put draw count, Spark and the Memory pocket. Right edge carries discard, spent, fed and End Turn. Show the residual hit after Guard with a hatched HP segment and numeric delta, including end effects. Preview a proposed theft before confirmation. Show every relevant tooltip on focus and pin any for comparison.
- Use a licensed, high-legibility humanist sans for body and numbers and a dramatic carved serif for headings. Verify glyphs, tabular digits and distribution rights. No essential rules baked into art. At 1280×800 target at least 16 screen pixels for normal body text, larger on focus, and an adjustable scale up to 150% with reflow or deliberate scrolling. Test a 35% longer pseudo-locale, right-to-left layout, non-Latin fallback and keyboard navigation without hover.
- Source each illustration at high resolution. Keep uncropped master files. The atlas contains nine test illustrations. Create individual final art for every card using a foreground token, one movement shape, one field of ink. At 64 px distinguish cards within the same suit. Upgrades add a cut-gold corner and changed silhouette detail. A relic icon must read at 32 px. Inspect atlas margins by hand before using regions. Clean any alpha halos. The provided PNGs are concept and prototype inputs. A final production pass must unify line weights, anatomy, masks, shadows and scale.
- Build layers for sky, atmospheric silhouettes, midground, actor shadows, actors, foreground debris, gameplay effects and separate HUD. Use parallax under 12 px on pointer movement and a still option. Rebuild figures in articulated parts with pivots at natural joints. Hand draw missing occluded regions and action poses. Give each hero idle, anticipation, light strike, signature action, block, feed, hurt, defeat and victory. Make the harpoon a physical object with weight, line tension and recovery. Sela's shards orbit on changing planes. Yew's shears close at the hit. Vesper's planetary rings lock to the current phase. No sliding cardboard portraits as final animation.
- Each normal foe needs silhouette, windup, attack, defense or support, hit and defeat. Bosses require an entrance, three readable tells, a transition and a defeat. Before the whale dives, tiny lighthouse beams cut through its spray. In the Orchard the fruit reflects a potential next hand in abstract ink. At Noon, rings align on the final card played. Decorative effects never impersonate real prompts.
- On select, raise a card in 90 ms with a soft paper rasp. On play, 110 ms anticipation, 70 ms travel, 45 ms hit hold, 140 ms return. For Feed, pull a single thread from the selected card to the matching tile, tear both along the same cut, draw the tile into the sun in 240 ms and leave its reverse face visible in pending. On turn start the stolen face unfolds into the ready slot. On the third Feed the teeth clamp once, HP visibly changes, the sky darkens for 120 ms. Communicate through text and shape even when motion is disabled. Keep effects cancelable. Add instant, normal and 2× speed. Never block a legal selection waiting on cosmetic particles.
- Compose original music. The theme uses a descending fourth answered by two short climbing steps. Score each region with isolated ambience, pulse, melodic and danger stems on synchronized loop boundaries. Salt Roads uses creaking hulls, frame drums, bowed bass and breathy reeds at 78 BPM. Orchard uses muted plucks, seed rattles and viola tremolo at 96. Noon uses deep drums, wordless voices and a low reed ostinato at 112. Give bosses distinct variations and the island a dry intimate acoustic theme. Duck music for the third Feed and cut to a short breath before impact. Never use metallic pitched notifications. Record, synthesize or commission only authorized material. Provide looping masters, stems, in-engine imports, peak checks and separate volume buses. Keep essential information visual.
- If asset tools are unavailable, draw original vector paths and layered procedural illustrations, author sound with synthesis and composition tools, and implement in-engine effects. Keep a quality review queue and replace weak assets. No borrowed commercial game art, ripped icons, recognizable franchise characters, imitation logos, scraped music, temporary developer squares or generated words inside gameplay illustrations in the release.

## 7. Architecture, controls and production discipline

Start with a working executable and tests in the same session. Work in small reversible increments. Prefer a repository structure like game/core, game/content, game/ui, game/platform, assets/source, assets/runtime, tools, tests, builds, docs and store. Keep authored data separate from compiled resources. Avoid unrelated rewrites. Keep a clean working tree policy that respects the owner's uncommitted files. Do not force-push, deploy or upload.

### Simulation contract

Use a deterministic rules module with no dependency on scene nodes, clock, input, frame rate or audio. The UI submits commands. A validator returns legal actions and reasons for rejected actions. A reducer computes a new state and an ordered event stream. Feed previews, lethal predictions, bot decisions, replay and real gameplay must share the same reducer. Rendering subscribes after commitment. Animation cancellation and double-clicks must never duplicate costs or effects.

- Definitions contain content IDs. Instances contain unique run IDs, upgrade level, origin and zone. Distinguish permanent ownership from combat presence. Give each intent an actor ID, turn and ordinal. All command payloads include an expected revision. Reject stale actions without consuming randomness. Use integer values, deterministic iteration and explicit rounding. Log all phase changes and source instances.
- Use independent seeded streams for routes, encounters, deck order, draft contents, shops and story. Cosmetic randomness never touches them. Persist their states, version and run revision. A replay records initial seed, difficulty, loadout, content version, profile unlock snapshot and validated commands. An old run must never silently switch rules on update.
- Implement typed operations such as Deal, GrantGuard, Draw, GainSpark, ApplyStatus, AdvanceOrbit, Schedule, ModifyHunger and ChooseTarget. Each declares permitted targets and duration. Hook order is actor rule, acquired relics in pickup order, statuses by application ID, then queued reactions in insertion order. Make trigger caps explicit and circular dependencies a content validation error. Record source and reason in a collapsible combat log. Pause and resume modal target choices as part of the state.
- Save a profile, settings, current run and bounded run history separately. Autosave after each committed command at a safe boundary and before showing any RNG offer. Write to a temporary sibling, flush, validate by loading, atomically replace, retain a last-good backup. Version and migrate. Reopen exactly the offer, hand and intent state seen before quitting. A pending animation never replays its damage. Corrupt save recovery offers a backup and preserves the broken original. Handle disk-full and read-only modes visibly. Separate demo and full save namespaces. Offer a one-time import of compatible demo milestones with explicit confirmation.
- Support mouse, fully remappable keyboard and controller from boot to credits. Number keys focus cards, arrows move, Enter confirms, F proposes Feed, Escape backs out, Space ends with optional warning, I inspects and Tab cycles zones. On controller D-pad moves, A confirms, B cancels, X proposes Feed, Y inspects, shoulders cycle zones and hold right trigger ends. Offer toggle instead of hold. Rebind and localize prompts. Handle disconnect and hot swap, remember focus on modal close and restore the previous focus after sorting. Never require dragging, precision timing or color discrimination.
- Add subtitles for narration if any, text labels for audio, screen shake off, reduced motion, reduced contrast flashes, scalable text, high-contrast mode, alternate palettes, keyword glossary, large cursor, speed controls, independent volume sliders, borderless/windowed/fullscreen, resolution and FPS limit. Include assist toggles for +15 starting HP, an extra first-turn draw and smaller Hunger penalty. Explain their effect. Allow story and progression. Mark assisted records separately for personal comparisons.

### Noncombat screens

Deliver title and settings, slot select with protected delete, hero selection with sample hand and difficulty, interactive tutorial, island hub, chart, reward draft, merchant, refuge, story, combat, all pile inspectors, pause, loss summary, victory, credits, codex, achievements, daily, custom and contracts. The hub is a diorama where each rescued memory changes one small detail. Selecting an object tells you exactly what unlocks next. Every screen has back behavior, empty states, controller focus and save behavior. No dead icons, fake buttons, repeated placeholder stories or unimplemented settings.

### Tests that decide whether to proceed

1. Run unit tests for all effect opcodes, every card at both levels, every relic, boss transition, HP boundaries, invalid target, exact-cost play, full hand, empty deck, Burn, multi-hit, simultaneous damage, donor death, expiry, Memory plus pending, Hunger death through Guard, discount, and four-card Feed floor. Test all four passive examples. Include golden replay fixtures for tutorial, perfect block, defeat, rank 10 and secret victory.
2. Validate all registry references, IDs, assets, string keys and event options. Every boss must be reachable. Generate 10,000 charts and assert connected paths and declared guarantees. Run random legal actions with turn limits on at least 1,000 seeds per hero. Check conservation of card instances across zones, replay equality, bounded resource values, and save/load equality at every phase. Save a minimum counterexample on failure. Report counts actually run.
3. Implement policies for random legal, greedy damage, guard first, never feed, always feed and one-turn lookahead including Memory. Compare on matching seeds with identical hero unlocks. Look for repeated alternate solutions, cards that are always skipped and cards that crowd out everything else. Investigate a card below 10% or above 75% take rate after 200 comparable offers. Segment by hero, encounter, difficulty, deck and region. A strong card chosen by already winning players can mislead. Change one lever per experiment and rerun saved seeds.
4. Early design bands for normal fights are 2–5 turns, elites 4–7, bosses 6–10. Watch median incoming damage, number of legal steals, third-feed deaths, proportion of unused Memories, turn time, healing versus upgrades, deck size, skip rate and quit point. If theft trivializes normals, split hits or lower Memory caps. If no one steals, check affordance first. If every loss happens at the same stop, inspect draft coverage and incoming damage. Do not call bot win rates human balance.
5. Playtest with at least five first-time players and five experienced deckbuilder players when available. Log locally by default. Ask for permission before collecting or transmitting identifiable data. Observe in silence for the first fight. Can players explain why a card disappeared, predict what returns, and correctly forecast the third Feed? Seek 4 of 5 first-timers succeeding unaided by fight three. Record unanswered questions. If human playtests have not occurred, leave that gate open and provide the protocol.
6. Simulate interruption during a purchase, victory, offer generation, save replacement and boss phase transition. Verify no duplicate gold, unlocks, drafts or HP loss. Test controller-only boot to credits, disconnect during targeting, offline launch, suspend/resume, multiple monitors, Windows scaling, 1280×720, 1280×800, 1920×1080, 2560×1440 and ultrawide. Aim for 60 fps at 1080p on measured target hardware. Report actual device, frame-time percentiles, load times and memory after ten runs. Never invent benchmark numbers or a Steam Deck rating.

## 8. Delivery gates

Proceed through each gate in order, fixing regressions before scaling up. Do not pause for ordinary approval between gates. Maintain STATUS.md with working commands, last passing test, current blocker and next executable action. At context limits save a concise RESUME.md and keep a playable build whenever possible. A partial build must be labeled truthfully.

| Gate | Working output | Exit check |
|---|---|---|
| A • First bite | Native battle with Orrin, crab, exact starter, tile targeting, Feed, Memory, loss, retry, minimal settings and supplied art | Run golden sequence, verify both win and death, reload mid-turn, inspect screenshots at two sizes |
| B • Art benchmark | Finished hero motion, full whale fight, first complete environment, final-quality HUD, music, sound and access controls | A viewer understands the steal with audio muted. No placeholder in recorded 20 seconds |
| C • Demo | Complete nine-stop region, first two heroes, shop, events, branching chart, unlocks, relics, two bosses, saves and controller | Export a separate, offline, replayable demo from a clean checkout and verify it outside the editor |
| D • Campaign | Four heroes, all 27 stops, encounter variety, story, personal endings and secret route | Each hero has a recorded winning seed and an honest losing seed. Test repeated voyages and restore |
| E • Content and balance | All scope counts, full art and music, puzzles, daily, custom, mastery and ranks | Automated checks, human test log, tuning report, accessibility and localization review |
| F • Release candidate | Production export, storefront materials, platform adapter, QA evidence and handoff | Clean install, cold start, offline run, controller, migration, license inventory and release review |

For every gate record commit or local revision, exact build instructions, real screenshots, measured results, failures and the next action. Produce README, reproducible import/test/export scripts, locked dependencies, source art and audio projects, generated assets, content authoring guide, save migration guide, QA report, controls, known issues, rights ledger and credits. Include a clean Windows build when matching export templates are available. Give a precise blocker for any missing external SDK, hardware, signing key or platform account. Preserve offline functionality.

## 9. Steam package and commercial quality

Use a narrow platform interface for achievements, stats, presence and Cloud-compatible saves. Local implementation is fully functional. Steam implementation initializes only with the appropriate authorized SDK, app configuration and client. Queue idempotent achievements offline and reconcile on reconnect. Keep secrets, SDK material with redistribution restrictions and development AppID files out of release packages. Test save conflict handling with two devices and expose timestamp, hero and progress before overwriting a valid run. Make no public claim of feature support until tested.

**Store copy draft**

*Feed a card to the sun. Steal what your enemy was about to do. Turn it against them before the sky takes its cut. Build a deck and guide four strangers across a drowned world to recover an island everyone forgot.*

**Trailer plan, 50 seconds.** Open on the whale and 19 incoming damage at 4 HP. At seconds 3–7 show the Fang card leaving, 19 crossed out and a 14-damage Memory pending. At 8–12 show the surviving smaller hit blocked, the Memory coming back, then the finishing blow. At 13–24 cut on matching motion across all four classes. At 25–32 show a deck removal, changed route and a consequential relic. At 33–42 pull back to show two lit teeth, a lethal third choice and the cursor backing away. End on the jagged sun, title and an appropriate release-state call to action. Capture real gameplay at final HUD scale. No invented UI, review scores or unimplemented features. Build a fixture that makes the opening sequence legal, including Hunger below 2.

- Create editable store art with safe areas for header 920×430, small 462×174, main 1232×706 and vertical 748×896. Recompose for each ratio. At 120×45 the title must remain readable. Create library variants from the current Valve templates. Recheck dimensions, rules and requirements immediately before export. Keep base capsules to title and art. No taglines, ratings or promotional badges.
- Prepare at least five genuine high-resolution gameplay captures showing the steal, a different hero in the Orchard, a boss, an interesting route and an unusual build. Keep concept-only materials out of gameplay screenshots. Supply a short description, long description with the three main decisions, feature checklist, press sheet, GIF capture plan, accessibility notes and suggested tags. Verify the build matches marketing.
- Maintain provenance by file, creator/tool, date, inputs, modifications, license, commercial permission, distribution limits, review state and whether it ships. Review AI-assisted assets, code, audio and promotional material against current terms. Prepare an accurate Steam content-survey inventory for the owner. Do not assume generation confers exclusivity, clearance or automatic approval. Resolve name availability and rights before commercial commitment. Include engine and dependency notices. Use only assets with reviewed distribution rights.
- Prepare local depot layout, separate demo/full build scripts with placeholders for private IDs, branch test checklist, rollback plan, crash log location, support guide and draft release notes. Keep uploads and publication with the owner. Do not sign, pay, accept terms or submit questionnaires on the owner's behalf.

**Begin now.** Inspect the repo and kit. Make a short implementation checklist, then write and run the native first fight. Keep going until each deliverable has evidence or an explicit remaining dependency. Hand back the game, how to run it, what actually passed, and what still requires human review.

## Appendix A • Starter library

Use these base and upgraded rules as the opening authoring pass. Implement structured mechanics and keep stable IDs from the JSON if present. To derive an ID from text lowercase the name and replace spaces with underscores. Cell numbers start at zero in row-major order in the card art sheet. They are prototype assignments only.

### Shared

| Card | Suit | Spark | Rarity | Rule | Upgraded | Cell |
| --- | --- | --- | --- | --- | --- | --- |
| Sounding | Fang | 1 | starter | Deal 6. | Deal 9. | 0 |
| Salt Wall | Shell | 1 | starter | Gain 5 Guard. | Gain 8 Guard. | 1 |
| Milk Tooth | Fang | 0 | starter | Deal 3. If you fed this turn, draw 1. | Deal 5. If you fed this turn, draw 1. | 2 |
| Rook Post | Star | 1 | starter | Draw 2. | Draw 3. | 7 |
| Loose Change | Star | 0 | common | Gain 1 Spark. Burn. | Gain 2 Spark. Burn. | 8 |
| Open Water | Fang | 2 | common | Deal 8 to all enemies. | Deal 11 to all enemies. | 0 |
| Safe Conduct | Shell | 1 | common | Gain 4 Guard. Draw 1. | Gain 7 Guard. Draw 1. | 1 |
| Soft Landing | Shell | 0 | uncommon | Gain 3 Guard. If a Memory is ready, gain that much again. | Gain 5 Guard. If a Memory is ready, gain that much again. | 1 |
| Dawn Raid | Fang | 1 | uncommon | Deal 5. If you played a Memory this turn, hit twice instead. | Deal 8. If you played a Memory this turn, hit twice instead. | 2 |
| Kindling | Star | 1 | uncommon | Gain 2 Spark next turn. Draw 1. | Gain 3 Spark next turn. Draw 1. | 8 |
| Gull Market | Star | 0 | rare | Draw 2. Burn. | Draw 3. Burn. | 7 |
| Last Ferry | Shell | 2 | rare | Gain 13 Guard. Reduce Hunger by 1. Burn. | Gain 18 Guard. Reduce Hunger by 1. Burn. | 1 |

### Orrin, the Breakwater

Opening deck • Sounding, Sounding, Sounding, Salt Wall, Salt Wall, Salt Wall, Milk Tooth, Rook Post, Brace, Riptide.

| Card | Suit | Spark | Rarity | Rule | Upgraded | Cell |
| --- | --- | --- | --- | --- | --- | --- |
| Brace | Shell | 1 | starter | Gain 6 Guard. Gain 1 Surge. | Gain 9 Guard. Gain 1 Surge. | 3 |
| Riptide | Fang | 2 | starter | Deal 12 plus 3 per Surge. Spend all Surge. | Deal 16 plus 3 per Surge. Spend all Surge. | 3 |
| Slip Knot | Star | 0 | common | Gain 1 Surge. Draw 1. Burn. | Gain 2 Surge. Draw 1. Burn. | 3 |
| Backwash | Fang | 1 | common | Deal 5. Gain 1 Surge. | Deal 8. Gain 1 Surge. | 0 |
| Salt Apron | Shell | 1 | common | Gain 5 Guard plus 1 per Surge. | Gain 7 Guard plus 1 per Surge. | 1 |
| Short Cast | Fang | 0 | common | Spend up to 1 Surge. Deal 3 plus 5 if spent. | Spend up to 1 Surge. Deal 5 plus 5 if spent. | 0 |
| Keelhaul | Fang | 2 | uncommon | Deal 10. If you have Guard, also deal your Guard up to 10. | Deal 14. If you have Guard, also deal your Guard up to 10. | 0 |
| Sea Gate | Shell | 2 | uncommon | Gain 10 Guard. Next turn gain 1 Surge. | Gain 14 Guard. Next turn gain 1 Surge. | 3 |
| Sounding Line | Star | 1 | uncommon | Spend all Surge. Draw 1 per Surge plus 1. | Spend all Surge. Draw 1 per Surge plus 2. | 7 |
| Crack the Mold | Fang | 1 | uncommon | Deal 4 to all enemies. Gain 1 Surge per enemy hit. | Deal 6 to all enemies. Gain 1 Surge per enemy hit. | 3 |
| Deep Anchor | Star | 1 | rare | For this combat raise the Surge cap by 2 and gain that much Surge. Burn. | For this combat raise the Surge cap by 3 and gain that much Surge. Burn. | 3 |
| King Tide | Fang | 3 | rare | Deal 14 to all enemies plus 4 per Surge. Spend all Surge. | Deal 19 to all enemies plus 4 per Surge. Spend all Surge. | 3 |

### Sela, the Glazier

Opening deck • Sounding, Sounding, Sounding, Salt Wall, Salt Wall, Salt Wall, Milk Tooth, Rook Post, Bevel, Silver Lining.

| Card | Suit | Spark | Rarity | Rule | Upgraded | Cell |
| --- | --- | --- | --- | --- | --- | --- |
| Bevel | Fang | 1 | starter | Deal 5. Gain 1 Facet. | Deal 8. Gain 1 Facet. | 4 |
| Silver Lining | Shell | 1 | starter | Gain 6 Guard. Gain 1 Facet. | Gain 9 Guard. Gain 1 Facet. | 4 |
| Pinlight | Fang | 0 | common | Deal 3. If this is your third play this turn, gain 1 Facet. | Deal 5. If this is your third play this turn, gain 1 Facet. | 4 |
| Side Door | Star | 1 | common | Draw 2. Discard 1 if able. Gain 1 Facet. | Draw 3. Discard 1 if able. Gain 1 Facet. | 7 |
| Other Hand | Shell | 0 | common | Gain 2 Guard plus 2 if your previous play this turn was Fang. | Gain 4 Guard plus 2 if your previous play this turn was Fang. | 1 |
| Hairline | Fang | 1 | common | Deal 3 twice. If both hits landed, gain 1 Facet. | Deal 4 twice. If both hits landed, gain 1 Facet. | 4 |
| Split Decision | Star | 0 | uncommon | Spend 1 Facet if able to gain 1 Spark. Draw 1. Burn. | Spend 1 Facet if able to gain 1 Spark. Draw 2. Burn. | 8 |
| Gilt Edge | Fang | 2 | uncommon | Deal 10 plus 3 per Facet. | Deal 13 plus 3 per Facet. | 4 |
| Borrowed Face | Shell | 1 | uncommon | Gain 5 Guard. If you fed this turn, gain 2 Facets. | Gain 8 Guard. If you fed this turn, gain 2 Facets. | 4 |
| Glass Rain | Fang | 1 | uncommon | Spend all Facets. Deal 3 to all enemies plus 2 per Facet spent. | Spend all Facets. Deal 5 to all enemies plus 2 per Facet spent. | 4 |
| Cut to Pieces | Fang | 2 | rare | Spend all Facets. Deal 4 once plus once per Facet spent. | Spend all Facets. Deal 5 once plus once per Facet spent. | 4 |
| Mercury | Star | 1 | rare | For the next 2 turns gain 1 Facet at turn start. Burn. | For the next 3 turns gain 1 Facet at turn start. Burn. | 4 |

### Yew, the Grave Gardener

Opening deck • Sounding, Sounding, Sounding, Salt Wall, Salt Wall, Salt Wall, Milk Tooth, Rook Post, Plant, Mulch.

| Card | Suit | Spark | Rarity | Rule | Upgraded | Cell |
| --- | --- | --- | --- | --- | --- | --- |
| Plant | Fang | 1 | starter | Deal 5. Apply 2 Briar. | Deal 7. Apply 2 Briar. | 5 |
| Mulch | Shell | 1 | starter | Gain 6 Guard. Apply 1 Briar to one enemy. | Gain 9 Guard. Apply 1 Briar to one enemy. | 5 |
| Graft | Star | 1 | common | Apply 3 Briar to one enemy. Draw 1. | Apply 5 Briar to one enemy. Draw 1. | 5 |
| Deadhead | Fang | 1 | common | Deal 6. If the target has Briar, draw 1. | Deal 9. If the target has Briar, draw 1. | 5 |
| Rake | Fang | 1 | common | Deal 4 to all enemies. Apply 1 Briar to each. | Deal 6 to all enemies. Apply 1 Briar to each. | 5 |
| Brush Fence | Shell | 1 | common | Gain 4 Guard plus 1 per enemy Briar stack across the field, up to 6 bonus. | Gain 6 Guard plus 1 per enemy Briar stack across the field, up to 6 bonus. | 1 |
| Cuttings | Star | 0 | uncommon | Apply 2 Briar to each enemy. Burn. | Apply 3 Briar to each enemy. Burn. | 5 |
| Reap | Fang | 1 | uncommon | Remove all Briar from one enemy. Deal 5 plus 3 per stack removed. | Remove all Briar from one enemy. Deal 8 plus 3 per stack removed. | 5 |
| Seed Vault | Shell | 2 | uncommon | Gain 11 Guard. Next turn apply 2 Briar to all enemies. | Gain 15 Guard. Next turn apply 2 Briar to all enemies. | 1 |
| Compost | Star | 1 | uncommon | Discard 1 if able. Apply 4 Briar to one enemy. Gain 1 Spark. | Discard 1 if able. Apply 6 Briar to one enemy. Gain 1 Spark. | 7 |
| Hothouse | Star | 2 | rare | For 2 enemy phases Briar triggers twice and decays only once. Burn. | For 3 enemy phases Briar triggers twice and decays only once. Burn. | 5 |
| Black Orchard | Fang | 2 | rare | Deal 9 to all enemies. Double remaining Briar on each survivor. | Deal 13 to all enemies. Double remaining Briar on each survivor. | 5 |

### Vesper, the Astronomer

Opening deck • Sounding, Sounding, Sounding, Salt Wall, Salt Wall, Salt Wall, Milk Tooth, Rook Post, Ephemeris, Moon Hook.

| Card | Suit | Spark | Rarity | Rule | Upgraded | Cell |
| --- | --- | --- | --- | --- | --- | --- |
| Ephemeris | Star | 1 | starter | Advance 1 extra Orbit step. Draw 2. | Advance 1 extra Orbit step. Draw 3. | 6 |
| Moon Hook | Fang | 1 | starter | Deal 6. If in Dark, gain 1 Spark. | Deal 9. If in Dark, gain 1 Spark. | 6 |
| Bend Light | Shell | 1 | common | Gain 5 Guard. Advance 1 extra Orbit step. | Gain 7 Guard. Advance 1 extra Orbit step. | 6 |
| Perihelion | Fang | 1 | common | Deal 5 plus 5 if in Noon. | Deal 8 plus 5 if in Noon. | 8 |
| Sky Chart | Star | 0 | common | Draw 1. Hold Orbit for this play. Burn. | Draw 2. Hold Orbit for this play. Burn. | 6 |
| Night Watch | Shell | 1 | common | Gain 6 Guard plus 3 if in Dark. | Gain 9 Guard plus 3 if in Dark. | 1 |
| Transit | Fang | 2 | uncommon | Deal 11. Enter Noon instead of advancing. | Deal 15. Enter Noon instead of advancing. | 6 |
| Occultation | Star | 1 | uncommon | Enter Dark instead of advancing. Gain 5 Guard. Draw 1. | Enter Dark instead of advancing. Gain 8 Guard. Draw 1. | 6 |
| Two Bodies | Fang | 1 | uncommon | Deal 4 twice. Hold Orbit for this play. | Deal 6 twice. Hold Orbit for this play. | 6 |
| Horizon | Shell | 0 | uncommon | Gain 3 Guard. If in Dawn, gain 1 Spark. Burn. | Gain 5 Guard. If in Dawn, gain 1 Spark. Burn. | 6 |
| Red Shift | Fang | 2 | rare | Deal 13 to one enemy. If in Noon, also deal 8 to each other enemy. | Deal 18 to one enemy. If in Noon, also deal 8 to each other enemy. | 8 |
| False Dawn | Star | 1 | rare | Gain 2 Spark. Enter Dawn instead of advancing. Burn. | Gain 3 Spark. Enter Dawn instead of advancing. Burn. | 6 |

## Appendix B • Encounter scripts

Read left to right. Slashes separate turns and spaces separate tiles. Each phase loops. F is Fang, S is Shell and T is Star. An exclamation mark locks just that tile.

### Salt Roads

| Enemy | Type | HP | Phase one | Phase two |
| --- | --- | --- | --- | --- |
| Tithe Crab | normal | 38 | F8 S4 / F5 F6 / S6 F9 | — |
| Net Widow | normal | 32 | T1 F6 / F9 / S5 F7 | — |
| Kelp Hound | normal | 36 | F5 F5 / S7 / F12 | — |
| Ink Bailiff | normal | 41 | S4 T2 / F11 / F6 S5 | — |
| Splinter Ray | normal | 33 | F8 / F5 T1 / F12 | — |
| Salt Giant | normal | 50 | S9 / F14 / F7 F6 | — |
| Longshore Judge | elite | 73 | F9 T1 / S9 F10 / F16 F5! / F6 S4 | — |
| Keel Eater | elite | 81 | S8 F7 / F12 F6 / T2 F10 / F19 | — |
| The City That Swims | boss | 126 | F9 S7 / T2 F12 / F16 F6! / S12 F9 | F12 T2 / S8 F12 / F19 F7! / F7 F10 |
| The Dry Fleet | boss | 118 | S10 F8 / F9 F9 / T2 F10 / F18 | F6! F16 / T3 S8 / F11 F10 |

### Orchard of Glass

| Enemy | Type | HP | Phase one | Phase two |
| --- | --- | --- | --- | --- |
| Glass Locust | normal | 44 | F9 T1 / F8 F7 / S6 F10 | — |
| Bark Witch | normal | 53 | T2 S9 / F16 / F10 F6 | — |
| Shard Stag | normal | 55 | F12 S5 / F18 / F7 F10 | — |
| Pruner | normal | 58 | F9 F6 / S10 T2 / F20 | — |
| Fruit Thief | normal | 49 | T3 F6 / F13 / S7 F11 | — |
| Soot Moth | normal | 47 | F8 S9 / F12 T1 / F9 F9 | — |
| Glassblower | elite | 98 | F14 S9 / F13 F9 / T3 F10 / F22 | — |
| Granny Graft | elite | 106 | T2 F13 / S10 F12 / F16 F8! / F19 | — |
| The Bride of Thorns | boss | 171 | T2 F12 / F13 S12 / F19 F7! / S12 F14 | F11 F13 / T3 F15 / F22 F9! / F12 S9 |
| The Glasshouse Wolf | boss | 160 | F14 S8 / F10 F13 / S15 T3 / F24 | F9! F18 / F15 T2 / S12 F15 |

### Palace of Noon

| Enemy | Type | HP | Phase one | Phase two |
| --- | --- | --- | --- | --- |
| Brass Mantis | normal | 64 | F11 F10 / S7 F14 / F21 | — |
| Starved Comet | normal | 57 | F14 T2 / F21 / F9 S12 | — |
| Gold Usher | normal | 68 | S13 T2 / F15 F8 / F22 | — |
| Dark Matron | normal | 65 | T2 F12 / F19 / F16 S8 | — |
| Page of Suns | normal | 60 | F15 S10 / F14 T3 / F12 F9 | — |
| Lens Bearer | normal | 73 | S14 F8 / F25 / T2 F17 | — |
| Ninefold Lion | elite | 133 | F13 F12 / S14 T3 / F19 F9! / F16 S8 | — |
| Horizon Engine | elite | 122 | S18 F10 / T2 F16 / F14 F14 / F25 | — |
| The Noon Regent | boss | 227 | S12 F15 / F12 F14 / F24 F7! / T2 F17 | F16 S10 / F15 F15 / F25 F9! / T3 F17 |
| The Last Shadow | boss | 215 | T3 F14 / S14 F16 / F15 F12 / F26 | F11! F19 / T3 F18 / F14 F15 |

### Inside the Sun

| Enemy | Type | HP | Phase one | Phase two |
| --- | --- | --- | --- | --- |
| The First Hunger | final | 258 | F15 S16 / F16 T3 / F18 F11! / F25 | T3 F20 / F16 F14 / F23 F10! / S16 F19 |

## Appendix C • First sixteen relics

| Cell | Name | Rule |
| --- | --- | --- |
| 0 | Whalebone Point | First Fang played per combat deals 4 more on its first hit. |
| 1 | Borrowed Claw | After playing a Shell Memory deal 5 to the leftmost living enemy. |
| 2 | Widow’s Penny | Gain 7 extra gold after a normal encounter. |
| 3 | Red Thread | Start combat with 4 Guard after the initial reset. |
| 4 | Untrue Knife | First time each combat you play your third card in a turn, draw 2. |
| 5 | Small Moon | First time each combat you would gain at least 8 Guard at once, gain 4 more. |
| 6 | Gilded Seed | At a refuge, upgrading a card also heals 3 HP. |
| 7 | Midsummer | Heal 3 HP after an elite victory. |
| 8 | Lopsided Sky | First Star played each combat gives 1 Spark after resolution. |
| 9 | Cold North | Draw one extra card on turn 2. |
| 10 | Shed Tooth | First third-feed penalty each region is reduced by 3 HP. |
| 11 | Letter Home | Once per region take one additional card from the same reward offer. |
| 12 | Pickpocket | After playing your first Fang Memory each combat, draw 1. |
| 13 | Green Flash | First time you skip a draft each region, remove a card for free if legal. |
| 14 | The Red Wreath | At combat start lose 2 HP, stopping at 1. Gain 1 extra Spark on turns 1 and 2. |
| 15 | Salt Heart | First hit to your HP each combat is reduced by 4 after Guard. |

## Appendix D • Further reading

Study decision structure, player feedback and balance methodology. Keep every creative implementation original. The URLs below support design research and store planning. All timing and balance figures in this brief require playtesting.

| Evidence | Design consequence | Test |
|---|---|---|
| [Slay the Spire on Steam](https://store.steampowered.com/app/646570/Slay_the_Spire/) presents four separate character pools, randomized routes, run-changing items, challenges and custom play. | Distinct identities create more useful replay value than a huge, undifferentiated common pool. Give every hero a decision no one else makes. | After a run, can players describe the new character without mentioning costume or HP? |
| [Ars Technica's developer feature](https://arstechnica.com/gaming/2019/05/video-slay-the-spire-is-a-friendly-game-of-death-but-it-was-hard-to-get-it-right/) discusses the enemy intent system. | Telegraphing gives players a problem they can reason about. Here a revealed move also becomes a potential resource. | Can a player point to which move will still land after a theft? |
| [Monster Train on Steam](https://store.steampowered.com/app/1102190/Monster_Train/) describes mixing two clans, route-specific upgrades and multiple battle floors. | Build interactions between two systems. Here the hero contributes one half and each enemy contributes the other through stolen moves. | Give two groups identical draws against different enemies. Do their preferred sequences diverge? |
| [Wildfrost on Steam](https://store.steampowered.com/app/1811990/Wildfrost/) describes visible action counters and a town that expands between runs. | Make timing and progress visible. Use a separate Memory pocket, a changed island and an inspectable next milestone. | After defeat, can a player see something they accomplished and state what they will try next? |
| [Mega Crit at GDC](https://www.gdcvault.com/play/1025731) covers play data alongside community feedback and game feel. [PC Gamer's designer interview](https://www.pcgamer.com/slay-the-spire-designer-discusses-new-characters-and-card-game-inspirations/) discusses constrained energy and learning. | Use reproducible seeds and observation together. Cap selection and survivorship bias by comparing equivalent situations. | Measure outcomes across matched draft offers. Watch players explain a loss before changing a number. |

## Why stealing needs a price

With a ten-card starter and five Fang cards, a random five-card opener misses Fang only once in 252 hands. With four Shell cards the miss rate is 6/252, about 2.4%. A single Star appears half the time. These are Orrin's counts. The tutorial is deliberately fixed. For the regular game the probability of seeing a suit is 1 − C(N−K,h)/C(N,h), where N is deck size, K matching cards and h hand size. The probability describes availability only. A player may need the same card to win now.

For that reason, a huge enemy hit cannot be the sole decision on every turn. Split attacks into parts, force a choice between defense and a future attack, vary enemy Guard, give each hero reasons to value the same card differently and expose next-turn consequences. Hunger follows the player out of the fight. Losing a card for a battle can actually make a deck stronger by thinning it. Compare an always-feed policy to deliberate conservation. Try a smaller Memory cap or a steeper third-feed cost if conserving never wins.

A 10-card deck redraws much of its core within two turns. At 20 cards, the first five see one quarter of the deck. Adding a weak card can reduce the chance of assembling a needed pair. Show deck size and suit counts before accepting a draft. Track whether removal is so cheap that a tiny deck dominates, and whether a full turn of play repeatedly leaves no eligible steals.

## Storefront checks

- [Valve's store asset templates and screenshot requirements](https://partner.steamgames.com/doc/store/assets/standard) and [capsule rules](https://partner.steamgames.com/doc/store/assets/rules) govern the final exports. Use the current templates and real gameplay captures.
- [Valve's content survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey) covers player-facing pre-generated AI content and live generation. Keep an asset-by-asset record and answer accurately for the shipping product. No live generation is planned.
- [Review process](https://partner.steamgames.com/doc/store/review_process) and [onboarding](https://partner.steamgames.com/doc/gettingstarted/onboarding) cover submission, review and rights. Plan review time and resolve licensing before launch. The current title is a working title, with no trademark clearance implied.

**Execution instruction**  Open the repository and implement Gate A now. Carry on through Gate F, preserving working builds and an evidence log.
