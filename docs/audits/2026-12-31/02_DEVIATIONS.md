# 02 — Deviations: Ka0s Skin Tester

Audited against v2.154.0. Graded by impact; each row still names the strength of the rule it fails.

## Tally

- **Headline (roots only): 2.** High 0, Medium 0, Low 2, Info 0.
- **Total with dependents: 2.** There are no dependents.
- **MUST failures (roots only): 2**, both Low.
- Ratified register rows are listed below and are in neither number.

## Open

| ID | Rule | Strength | Grade | Deviation | Fix direction |
|---|---|---|---|---|---|
| SKT-21 | `toc-file-§5` | MUST | Low | 14 load-bearing lines of the TOC carry no comment saying so. `core\EnvSetup.lua` has to load before `core\PerfSetup.lua`, which reads the version from it at file load; the other way round the performance report loses its version and no test goes red. `modules\Showroom.lua` has to load before the twelve section files, which call it at file load, and the order of those twelve is the order the showroom shows them in. The one comment over `# Modules` calls the group conventional, `docs/module-map.md` calls `core/EnvSetup.lua` conventional, and the hub says every load-bearing position has its reason in the TOC. | Three comments in the TOC and one cell in `docs/module-map.md`. |
| SKT-22 | `slash-commands-§7` (*What MUST stand down*; conformance step 4), `testing-§12` | MUST | Low | The disabled-state suite says the showroom arms no timer and none survives, and it cannot see the one that does. The *just saved* sample starts the library save box's two-second `C_Timer.After`, which has no handle to cancel, and this repo's mock keeps those in a queue the suite does not read. Fired after `/st disable` it writes, prints and shows nothing, so a player sees no difference. A comment in `core/LibKa0sSkinTester.lua` says the addon runs no timer. | Here: the suite reads both queues, names the one library timer and proves it harmless; correct the comment. Making the timer cancelable is LibKa0s's. |

SKT-21 is one row for 14 positions, because one habit causes them and three comments cure them. It was there before this
run: the audit of 2026-12-30 did not check the TOC's comments. SKT-22 is new: the save box samples arrived on 2026-12-31.

## For LibKa0s, not counted

- **The save box's green cannot be stood down.** `W.SaveBox` ends its *just saved* state with a bare `C_Timer.After`
  (`libs/LibKa0s/WidgetsSaveBox.lua:158`). `slash-commands-§7` asks a feature timer to be cancelable, and no host can cancel this one. Every addon with a
  save box has it. No issue was filed: this step writes nothing to GitHub.

## Ratified (`docs/ARCHITECTURE.md`, Documented deviations)

| Rule | Decided | Row |
|---|---|---|
| `options-ui-§1`, route (b) for `enabled` without the library | 2026-10-26 | `docs/ARCHITECTURE.md:228` |
| `slash-commands-§7`, an empty `R_on` | 2026-10-26 | `docs/ARCHITECTURE.md:229` |
| `skinning-§3`, `skinning-§9`, *Ignore settings panel* off by default | 2026-11-17 | `docs/ARCHITECTURE.md:230` |
| `standalone-windows`, no lock mark | 2026-11-19 | `docs/ARCHITECTURE.md:231` |
| `localization-§1`, English only | 2026-12-31 | `docs/ARCHITECTURE.md:232` |
| `preview-mode`, no test mode | 2026-12-31 | `docs/ARCHITECTURE.md:233` |

No trigger has fired, and v2.154.0 changes none of the cited rules. The bundles the two new rows cite are on disk. The issue
store holds no `state:will-not-do` issue, so no decline is missing its row. Issue #1 is open and matches the tree: Taint
Notes is 60 lines, at the threshold and not past it.

## Read and not filed

- **The save box samples store nothing**, so `standalone-windows`' save box part and anti-pattern #151 have no instance. Their
  headless cases (`tests/test_showroom_savebox.lua`) and smoke row (SHOW-87, Result blank) exist.
- **Private art and one-off marks.** `media/` holds the addon's four logo files only, and no control outside the
  settings panel draws a word, glyph or atlas where the catalog has a mark.
- **The settings page's two `C_Timer.After(0)` calls** complete the page's own layout, which `slash-commands-§7` lets survive.
- **No in-game performance capture.** A release concern (`releasing-§2.B11`), not an audit row.
