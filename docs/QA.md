# QA report

Everything here was measured on one machine: Apple silicon, macOS, Godot 4.8 stable. **Bots are not people.** Win rates below describe a lookahead bot; they say nothing about how hard the game feels.

## Automated checks
| Group | Checks | What it proves |
|---|---|---|
| golden | 39 | The brief's first fight, number by number |
| rules | 352 | Every verb, boss rule, keepsake, bond and resume point |
| cards | 45,304 | Every card, plain and upgraded, in many states: no crash, no broken total |
| text | 2,144 | Card and rule text agrees with what the code does; fits a 35% longer language |
| promises | 1,112 | The next-row preview is right for every enemy; every contract is solvable; every hint works; an ambush never pays less than three in the open |
| run | 2,508 | Rewards, shops, stories, relics, ranks |
| save | about 850, by how long its voyages last | Resume from any point, damaged files, older and newer versions |
| charts | 10,000 | Every chart can be crossed and offers what it should |
| voyages | 23 | Eleven recorded voyages replay command for command |

`tools/check.sh` plays whole voyages through the real screens for all five pilgrims, tours every page with a virtual pad, presses End turn on every frame through ordinary turns and a boss change, lays out every group of enemies in three window shapes (text at 150% in two of them) looking for moves that cover each other or a Feed question that covers them, measures the top of the chart, breaks the disk at the last step of a voyage, and loads the slot again from its file after each save. That loading happens inside one running game; the game is not killed and started again. The layouts use one test hand, so they do not prove every hand fits.

## Random play
5,000 voyages (1,000 per pilgrim) of random legal commands: no crash, no stuck state. None won.

## Habits compared on the same seeds
200 voyages per pilgrim for the simple habits (seeds 0 to 199), 144 for the lookahead bot on seeds 5000 to 5143, which were not used for tuning. Measured after the last change to the rules (version 6). Voyages won:

| Habit | Orrin | Sela | Yew | Vesper | Maren |
|---|---|---|---|---|---|
| Random | 0% | 0% | 0% | 0% | 0% |
| Never feed | 0% | 0% | 0% | 0% | 0% |
| Hit first | 0% | 0% | 1% | 0% | 4% |
| Guard first | 1% | 0% | 5% | 0% | 4% |
| Always feed | 0% | 0% | 9% | 0% | 8% |
| Looks ahead: beats the third boss (almost all go on) | 68% | 68% | 65% | 70% | 79% |
| Looks ahead: also beats the First Hunger | 53% | 50% | 56% | 59% | 56% |

The lookahead bot was corrected in round five. It used to feed away its last attacks and then stand behind its Guard for twenty turns until it lost, which made the game look harder than it was, above all for Maren. With that mended it won about 70% of voyages, so 40-odd enemies were made stronger, Yew was given more and Maren less. All five clear the first region 90% to 100% of the time. Both round-nine reviewers found a wider gap between pilgrims on their own seeds (14 and 20 points at the third boss) than this page then claimed (11), so Orrin and Yew were given a little and Vesper lost a little; the gap here is 14 at the third boss and 9 at the First Hunger.

The very first fight still costs the bot about 1 HP on average, and nothing at all in 58% to 77% of voyages. The reviewers asked for 2 to 3. Opening enemies hit harder now, but the bot blocks nearly perfectly; a person will lose more, how much is for a playtest to say.

Feeding is necessary, feeding every time is not enough, and choosing when to feed is most of the game. With 144 voyages each figure is good to about eight points either way.

## Length of fights (lookahead bot)
| | Median turns | Design band |
|---|---|---|
| Ordinary | 3 | 2 to 5 |
| Strong | 5 | 4 to 7 |
| Boss | 6 to 7 | 6 to 10 |
| The First Hunger | 9 | 6 to 10 |

## Cards
Two measures. *Offers:* 24,312 offers in 720 lookahead voyages; 27 cards passed 200. Sixteen shared commons were taken under 10% of the time, none of the 200s over 75%. Three that were offered 125 to 172 times were taken more often than that: Gull Market, The Long Way Round, Last Ferry. *Lab:* two copies added to a starting deck, first region played with no other cards.
The two disagree, and the lab is the one to believe: Driftwood Club, Odd Oar and Skipping Stone are almost never taken by the bot and are among the strongest cards in the lab, because the bot prefers a pilgrim's own suit of tricks. Cards weak in the lab were strengthened: Empty Berth, Ballast, Full Stomach, The Breakwater Stands, Loose Pane, Kneel, Poultice, Long Exposure, Gauze, Payment Plan, Dentures, Dead Calm, Sea Gate, Belay, Sister Ship, Harbor Chain, Patch the Hull. Take rates by real players are unknown.

## Speed
Median 4.4 to 5.9 ms a frame at 1600x900 across the busiest screens, 99th percentile up to 12.2 ms; memory level over ten voyages in one sitting. **Not measured on Windows, Linux or a Steam Deck. No rating is claimed.**

## Sound
Every loop measured for level, peaks and balance, and every file is read back after encoding: the build fails if one stands above -0.5 dBFS. A second pass lists any effect that holds one tone above 500 Hz for a third of a second, for a person to listen to. It cannot tell a reed from metal, so it proves nothing by itself. **Nobody has listened to it.**

## Accessibility and languages
Text to 150%, reduced motion, softer flashes, high contrast, a second suit palette, every key and button remappable, no timers, all feedback both seen and heard, suits told apart by shape as well as colour. Checked by capture at 1280x720, 1280x800, 1600x900 and 2560x1080. Two model reviewers read them. No disabled player has tried it. All text is in one table; only English exists.

## Human test log
Empty. The protocol is in [PLAYTEST.md](PLAYTEST.md).
