# Gate evidence

One row of proof per gate. "Open" means exactly that. Numbers are in [QA.md](QA.md); commands in [BUILDING.md](BUILDING.md). Pictures are made by `tools/shots.sh`, films are strips of consecutive frames in the same folder (`tests/out`, not committed); eight chosen captures are in `store/screens`.

| Gate | State | Proof | Failures and what is left |
|---|---|---|---|
| **A. First bite** | Passed | `tools/test.sh golden` replays the brief's sequence number by number. `rules` covers win, death and resuming mid-turn from a file. Captures at 1600x900, 1280x720, 1280x800 and 2560x1080 | None known |
| **B. Art benchmark** | Passed by the maker and two model reviewers | `fight_*`, `strip_feed`, `strip_memory_strike`, `store/screens` | **Open:** "a viewer understands the steal with audio muted" has only been judged by model reviewers from stills and strips. It needs people |
| **C. Demo** | Passed on macOS | Built from a clean clone by `tools/export.py`, started outside the editor by `tools/smoke.sh`. Two pilgrims, one region, own save folder, replayable, no network code | Windows and Linux packages start and play a voyage on GitHub's machines; no person has played them on real hardware |
| **D. Campaign** | Passed | `tests/fixtures/voyages`: for each of five pilgrims a winning and an honest losing seed, one at rank 10, replayed command for command by `tools/test.sh voyages`. The loss is the same careful player losing | None known |
| **E. Content and balance** | **Open** | Automated checks pass; tuning report and card offers in QA.md; text at 150%, reduced motion, softer flashes, second palette, remapping; every string through one table, checked against a 35% longer language | **No human test log exists.** No translation. No reader with a disability has tried it |
| **F. Release candidate** | **Open** | Packages, manifest with hashes, cold start, offline run, controller navigation on screen, save migration tests, license inventory, store pictures and copy, draft notes | Needs: a real pad in the hand, Windows and Linux machines, certificates, app numbers, title and picture rights, the owner's release review |

**Last full pass:** commit `8e3bb8b`, rules version 6: every group of `tools/test.sh`, 20 jobs of `tools/check.sh`, 25 contracts, 11 recorded voyages, 400 captures without an error, and six packages built from a fresh clone, the two macOS ones started outside the editor. Later commits change only documents, `tools/smoke.sh` and the generated `export_presets.cfg`.

**Next action for every open row** is in [STATUS.md](../STATUS.md).
