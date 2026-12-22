# Design research and release references

Reviewed December 21, 2026. These sources describe games and publishing requirements. The Sun Has Teeth rules, production quantities, win targets, prices and playtime estimates are original design proposals. They need validation.

## What to borrow from the genre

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
