<img src="assets/icon.svg" width="64" height="64" alt="">

# The Sun Has Teeth

*Steal the move that's about to kill you. Make it yours next turn.*

A single-player roguelike deckbuilder for Windows, Linux and macOS, made in Godot 4.8. Feed a card to the sun and one enemy move is cancelled; next turn that move is yours, free, once. Every third Feed, the sun bites.

Five heroes, seven regions, 67 enemies, 238 cards, 84 relics, 61 stories, 25 puzzle contracts, ten ranks, daily voyages, a separate demo. Mouse, keyboard or controller. Fully offline.

![Feeding a card to steal the whale's attack](store/screens/01_steal.jpg)

[![Build](https://github.com/ncecere/the-sun-has-teeth/actions/workflows/build.yml/badge.svg)](https://github.com/ncecere/the-sun-has-teeth/actions/workflows/build.yml)

## Play it
| System | Full game | Demo |
|---|---|---|
| Windows 10 or later, 64-bit | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeeth-windows.zip) | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeethDemo-windows.zip) |
| macOS 11 or later, Apple silicon or Intel | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeeth-macos.zip) | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeethDemo-macos.zip) |
| Linux, 64-bit | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeeth-linux.tar.gz) | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeethDemo-linux.tar.gz) |

Not signed yet: [how to start it the first time, and what we would like to hear](docs/PLAYTESTING.md). Tell us about a [session](https://github.com/ncecere/the-sun-has-teeth/issues/new?template=1-playtest.yml), the [balance](https://github.com/ncecere/the-sun-has-teeth/issues/new?template=2-balance.yml) or a [bug](https://github.com/ncecere/the-sun-has-teeth/issues/new?template=3-bug.yml).

**An early playtest build under a working title.** [STATUS.md](STATUS.md) says what works today, [KNOWN_ISSUES.md](docs/KNOWN_ISSUES.md) what does not.

## Run it from source
```
Godot --headless --path . --import     # first time only, run it twice
Godot --path .                         # play        (add  -- --demo  for the demo)
tools/test.sh                          # rules       tools/check.sh   # screens and saves
python3 tools/export.py                # all packages, into builds/
```
Godot 4.8 stable; [docs/BUILDING.md](docs/BUILDING.md) has every command and version.

## Where things are
| | |
|---|---|
| `game/core` | The rules. No scenes, clock or sound; every screen, bot, preview and test uses them |
| `game/ui`, `game/app` | Screens, saves, sound, settings |
| `game/content` | Compiled data, written from the text tables in `tools/content` |
| `assets/source`, `assets/runtime` | Paintings with their prompts, and what the game loads |
| `tests`, `tools` | Rule tests, recorded voyages, simulators, builders, capture scripts |
| `store` | Store images; copy and trailer plan are in `docs/store` |

Guides: [content](docs/CONTENT.md), [save migration](docs/SAVE_MIGRATION.md), [controls](docs/CONTROLS.md), [playtest protocol](docs/PLAYTEST.md), [design decisions](docs/DECISIONS.md), [QA report](docs/QA.md), [gate evidence](docs/GATES.md), [support and rollback](docs/SUPPORT.md), [credits](docs/CREDITS.md), [rights ledger](docs/PROVENANCE.csv).

**Not in this repository:** the raw image sheets the pictures were cut from (1.6 GB). Their prompts are in `assets/source/gen`; everything the game loads is here.

**Rights:** the code is public to read, and no licence to reuse it or the art is granted yet. Godot and the fonts keep their own licences ([credits](docs/CREDITS.md)).

Created in [T3 Code](https://t3.codes).
