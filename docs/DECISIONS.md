# Decisions

Where the build departs from the brief, or settles something the brief left open. The brief is `assets/source/kit/The-Sun-Has-Teeth.md`; the owner later asked for it to be treated as a starting point, with more heroes, enemies, places and motion.

| Decision | Why |
|---|---|
| A fifth hero, **Maren, the Tooth-Puller**. She gains Ivory equal to the number of lit teeth. | The other four treat Hunger as a cost. She is the one who wants it, so the third Feed is a different question for her. |
| Three alternate regions: the Hanging Market, the Paper Marsh, the Night Underneath. Each voyage draws one of two for every leg. | The owner asked for more places. Eight route shapes instead of one, each region with its own enemies, bosses, music, chart and four battle scenes. |
| Playing the same card again in one turn costs 1 more Spark each time. | Draw and Spark engines looped. This leaves one replay available and closes the loop without banning the cards. |
| Half of all Briar fades after it harvests, 12 at most on one enemy; host Guard blocks it; Yew's passive applies 1; Yew has 60 HP. | Yew won almost every simulated voyage under the printed numbers. |
| Paired enemies have 70% HP and 65% Fang (rounded up), trios 52% and 44%, and an ordinary stop with three of them pays 12 more gold and says ×3 on the chart. Neither appears before the third stop, trios only from the second region (and in ambushes). | Two full enemies in the opening stops ended most simulated voyages there. |
| **Feeding a card that costs 0 keeps only half the stolen number** (a small meal). | Feeding a free card was always right. Now there is a price for the cheap way out. |
| Every ordinary enemy has one habit, and every stolen move also carries its owner's keepsake. | Who you steal from matters as much as what you steal. |
| A stolen Star draws and gives 1 Spark, scaled by its size. | It used to be the one steal nobody wanted. |
| The chart branches and rejoins in five shapes, with hoards (a rich choice, no fight) and ambushes (hidden enemies, better pay). | Two parallel lanes gave one real decision a region. |
| Company: a dog, a snail, a gull, a shadow or a ferry may walk along for three fights. | Stories needed outcomes that change the next hour, not only a number. |
| Debts: three cards that hurt from the hand and do nothing. They can be fed. | A cost that this particular game can turn into an opportunity. |
| Six lurkers are met only in ambushes. | An ambush should show you somebody new. |
| Maren starts each fight with 3 Ivory and her bites cost 2 less. | She was the weakest hero in every simulation. |
| Weather and room sound are separate from the score, on the Ambience slider. | The slider has to do what it says. |
| Mirror Pact's Guard goes to the player. | The printed rule read as a drawback with no upside. |
| The first voyage always uses the original three regions and the taught fight. | The tutorial can then be exact, and the new places arrive as a surprise on the second. |
| Maren opens after any finished voyage. | A reward for finishing, and her rule needs an understanding of Hunger. |
| Feeding asks for confirmation by default (can be switched off). A lethal Feed always asks. | A fed card is gone for the fight. |
| Contracts are played beside the voyage and never touch its save. | Trying a puzzle must not risk a run. |
| Notices about unlocks wait until a fight is over. | They covered the board at its busiest moment. |
| A voyage saved under older rules is not continued. The file is kept as `run.vN.json`. | Rules must never change under a voyage in progress. |
| The demo keeps separate saves and is offered to the full game once, with confirmation. It only adds. | The player decides, and nothing already earned can be lost. |
| Headings in Grenze, text in Alegreya Sans, both OFL. | Carved forms that match the cut-paper art, and a body face that stays legible at small sizes. |
| All sound is synthesised by `tools/build_audio.py`. | Full provenance, one consistent palette, and certainty about the rule below. |
| One harmony, one tune, few effects. Every part of a region follows the same chords, two bars each; a mood never opens two tunes; the next piece waits for the last to end; at most five effects sound together and small ones give way to blows. | The first person to play it heard conflict and clutter. `tests/sound.gd` holds the playback half of this. |
| **No bells** in picture, name, writing or sound. No pitched metal at all. | The owner's rule. Wood, skin drums, breath, bowed bass and cloth instead. |
| Each pilgrim has a second starting deck, a **satchel**, opened by their first finished voyage. It swaps two cards. | A reason to sail the same hero again that is different, not stronger. Not in the demo. |
| A fresh logbook offers **Begin voyage**, straight into the first fight. | The island means nothing before the first theft. |
| The opening shows a move being stolen and thrown back in nine seconds. | It is the whole game, and it needs no reading. |
| The next-row preview plays the enemy phase out on a copy. | Guessing at each boss's rule was wrong for three of them; a test now holds it to every enemy. |
| Contracts come in several shapes: one turn, two, three, two enemies, a boss about to change, and one where feeding is a mistake. | Twelve two-turn puzzles taught one habit. |
| A Memory left to fade in front of the Longshore Judge gives it 2 Power. | Ignoring a Memory used to be free against the one enemy that polices them. |
| Authored pairs and trios have a **bond**: one stands in front, they lean on each other, one avenges the other, covers for it, or is dragged by it. | Two enemies side by side were only two enemies. Now the order you beat them in matters. |
| Six cards pay when a turn ends **without a feed**. | Feeding was the right answer too often. Restraint needed a reward of its own. |
| A blow that would carry a boss past its change stops at the change. | Second forms, the best part of the fight, were being skipped. |
| Each pilgrim starts with four cards nobody else has. | The first turn should already feel like that person. |
| Each boss changes form in its own way, to its own theme. | One shared flash made fourteen monsters feel like one. |
| Rewards are chosen first and taken second. | A stray click used to change a deck. |
| The island is painted twice, forgotten and remembered, and each home comes back from its own doorstep. | Progress should be visible from across the room. |
| Eleven ordinary enemies change what they want from you after the third turn or when you steal the same way twice (lit fuses, dropped shields, melting guard, copied suits). | Habits that only add a number are read once. These change the order in which you do things. |
| Every authored group has a bond, and two new ones punish leaving someone alone or finishing someone off. | Groups without one were two separate fights. |
| Each region has two fight tunes and a hunt tune for strong enemies. Bosses' figures play in two octaves. | One melody for twelve fights wore thin, and low figures vanished on laptops. |
| Half-second effects (jaws, moon, waves, thorns, ink, cracked floor) are painted pieces moved by code. | Flat shapes drawn by code looked like a different game next to the paintings. |
| A blow leaves a painted mark that belongs to whoever struck: claws, a point, a crack, teeth, rope, stars, a crescent. | The figures were painted and the hits were flat shapes; the most repeated half second of the game looked the cheapest. |
| Boss tunes run the full 32 bars, with a second half that answers instead of repeating and four bars where the floor drops away. | A seven-turn fight heard the same half minute five times. |
| Eleven cards that lost games in the card lab were strengthened; none that won them were weakened. | A weak card is a wasted choice. A strong one is a story, as long as others are too. |
