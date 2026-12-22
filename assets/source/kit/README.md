# The Sun Has Teeth

**Give the whole extracted folder to the coding agent.** Paste the following instruction into its chat.

> Read The-Sun-Has-Teeth.md in full, including the appendices. Treat it as your production brief. Inspect art/, data/ and preview/. Build the full game in this repository. Begin with a working native first fight and its tests this session. Keep going through all six delivery gates. Preserve the supplied kit, create every missing asset and system, and report only results you actually verified. Follow the owner's no-bells constraint throughout. Do not publish or spend money.

## Try the combat idea first

After extracting the ZIP, double-click **preview/index.html** in a modern desktop browser. Keep the folder structure intact. No server, packages, login or internet needed. The study is designed for a landscape desktop window. The two battles start independently with the same 10-card deck and fixed first hand.

1. Select **Feed** on Sounding, then the **Fang · Hit 8** tile. Your card leaves for this fight. The attack disappears.
2. Play **Brace** to build two Surge. Play **Riptide** to deal 18. End the turn.
3. On the left, play the free stolen move against the crab's Guard. The shield absorbs 4, so 4 damage gets through.
4. Select **Try boss** for a longer fight. A Star tile gives the enemy lasting Power. Steal it for extra draw and Spark. A locked hit must be blocked or endured. Every third theft costs 5 HP.

The preview demonstrates the combat rule with Orrin. It has a fixed opener, simplified feedback, and no audio, route progression, save system, difficulty ladder or full boss modifiers. It is separate from the requested native game. Its battle logic has headless tests. Browser appearance and physical device controls still need verification.

## Kit contents

| File or folder | Use |
|---|---|
| The-Sun-Has-Teeth.md | Full agent prompt, including the source tables for text-only handoff |
| data/ | Hero decks, authored card rules and upgrades, relics, encounter patterns and art manifest. Descriptions are design specifications for the agent to convert into typed effects |
| art/ | 13 original PNGs. Cover, lineup, four transparent hero sprites, two transparent foes, three stages and two art sheets |
| design/ | Research links, design rationale and art usage |
| preview/ | Small offline browser combat study |
| tools/ | Run `python3 tools/validate.py` and `node tools/check-preview.cjs` from this folder. No third-party modules required |

These are production inputs. The full game's scope and duration are targets. Review art, title availability, licenses and Steam disclosures before sale.
