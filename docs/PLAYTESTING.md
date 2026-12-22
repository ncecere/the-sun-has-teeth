# Install and playtest

Thank you for trying this. It is an early build: it has passed a great many automated checks and almost nobody has played it. What you notice is what we cannot measure.

## 1. Download
| System | Full game | Demo |
|---|---|---|
| Windows 10 or later, 64-bit | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeeth-windows.zip) | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeethDemo-windows.zip) |
| macOS 11 or later, Apple silicon or Intel | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeeth-macos.zip) | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeethDemo-macos.zip) |
| Linux, 64-bit | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeeth-linux.tar.gz) | [Download](https://github.com/ncecere/the-sun-has-teeth/releases/latest/download/TheSunHasTeethDemo-linux.tar.gz) |

Each download is 200 to 400 MB. No account, no installer, no internet needed once you have it. Every build, with checksums, is on the [releases page](https://github.com/ncecere/the-sun-has-teeth/releases).

## 2. Start it the first time
The builds are not signed yet, so each system asks whether you trust them. Only do this for a copy from the releases page above.

**Windows**
1. Right-click the zip, *Extract All*. Starting it from inside the zip does not work.
2. Open `TheSunHasTeeth.exe`. Keep the `.pck` file beside it.
3. If a blue box says *Windows protected your PC*: *More info*, then *Run anyway*.

**macOS**
1. Open the zip and drag *The Sun Has Teeth* into Applications.
2. Open it. macOS refuses and offers *Done* or *Move to Trash*. Choose *Done*.
3. Open System Settings, *Privacy & Security*, scroll down and press *Open Anyway*. On macOS 14 and older, Control-click the app and choose *Open* instead.

**Linux and Steam Deck**
1. Unpack: `tar -xzf TheSunHasTeeth-linux.tar.gz -C some-folder`
2. Run `./TheSunHasTeeth.x86_64`. If it is refused: `chmod +x TheSunHasTeeth.x86_64`
3. On a Deck, do this in desktop mode, then *Add a Non-Steam Game*. It has not been tried on a Deck yet; tell us.

**A black window, or nothing?** Start it from a terminal with `--rendering-driver opengl3_angle` on Windows, or `--windowed` anywhere.

## 3. Play
Pick **Orrin** first. The first fight teaches the one idea that matters: feed a card to the sun, and the enemy move you point at becomes yours next turn. After that, please play as you would at home. Losing is normal and useful.

It saves after every move, so stop whenever you like. Mouse, keyboard and controller all work, and Settings has large text, reduced motion and remapping.

**We most want to know**
- The first moment you were confused, and what you were looking at
- Whether you understood what a stolen move would do before you stole it
- Anything that felt unfair, pointless, or too good to pass up
- Whether the music and the effects get in each other's way
- What you wanted to do after losing

## 4. Tell us
| | |
|---|---|
| How a session went | [Playtest notes](https://github.com/ncecere/the-sun-has-teeth/issues/new?template=1-playtest.yml) |
| Too strong, too weak | [Balance](https://github.com/ncecere/the-sun-has-teeth/issues/new?template=2-balance.yml) |
| Something is broken | [Bug](https://github.com/ncecere/the-sun-has-teeth/issues/new?template=3-bug.yml) |

You need a free GitHub account, and issues are public. Please give the **seed** (pause screen or end screen) and the **version** (title screen, bottom right): with those we can replay the same voyage. The game itself sends nothing anywhere.

## Saves, logs and removing it
| System | Folder |
|---|---|
| Windows | `%APPDATA%\TheSunHasTeeth` |
| macOS | `~/Library/Application Support/TheSunHasTeeth` |
| Linux | `~/.local/share/TheSunHasTeeth` |

Logs are in `logs` inside it. To remove the game, delete the app and this folder. An update may end a voyage in progress; what it earned is kept.

Watching somebody else play? There is a [protocol for that](PLAYTEST.md).
