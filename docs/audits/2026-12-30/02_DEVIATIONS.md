# 02 — Deviations: Ka0s Skin Tester

Audited against v2.153.1. Graded by impact; each row still names the strength of the rule it fails.

## Tally

- **Headline (roots only): 8.** High 0, Medium 1, Low 7, Info 0.
- **Total with dependents: 9.** One dependent, SKT-13.
- **MUST failures (roots only): 7.** Medium 1 (SKT-12), Low 6 (SKT-14 to SKT-19). SKT-20 fails a SHOULD.
- Ratified register rows are listed below and are in neither number.

## Open

| ID | Rule | Strength | Grade | Deviation | Fix direction |
|---|---|---|---|---|---|
| SKT-12 | `slash-commands-§7` (*What MUST stand down*; *Which refusal, by hold*) | MUST | **Medium** | While only the `perf` hold is taken, `/st skin` opens the skin picker on a stood-down addon and prints "Not available during a performance capture." at the same time (the line comes from the picker's showroom preview). `/st widths` runs its measurement and writes its report. Only `show` refuses. The launcher's *Open skin selector* calls the same function as `/st skin`. The slash descriptor passes no `isPerfHeld`, and neither function reads `NS.StandDownRefusal`. A player reaches it by typing either verb during a capture; it also adds work to the arm meant to measure none. | One refusal at the top of `NS.RunSkinVerb` and `NS.Fonts.PrintWidths`, and `isPerfHeld` on the slash descriptor. |
| SKT-13 | `slash-commands-§7` | MUST | Low | *derived from SKT-12.* `NS.MaybeShowSkinPicker`, called by the login idle job and by every profile switch, copy or reset, reads `enabled` and not the latch, so a profile event during a capture can put the first-run picker up. | The same check, in the same change. |
| SKT-14 | `automated-tests-§4`; anti-pattern #53 | MUST NOT | Low | Two watch-list files, `tests/test_libka0s.lua` (1087 lines) and `tests/test_showroom.lua` (1133), have read *Accepted* for three release runs. Both dispositions say a fix or a tracked ID is owed before the next release. | Split both by topic, below 1000 lines. |
| SKT-15 | `skinning-§12`; anti-pattern #150 | MUST | Low | The Panels section's *Card* sample shows "1,024" over "items seen": one figure and its label, with the figure on top and passed as the Card's title, the gold look the rule retired. The showroom is where skin work is judged, so it teaches the old look. | Make it a text card, and add a figure-box sample with the ruled look. |
| SKT-16 | `standalone-windows` (*Title text*, its verification bullet) | MUST | Low | The showroom's title is "Skin Tester — Skin showroom". The brand is gone, as ruled, but a view name is joined with a middle dot (`<Name> · <View>`), and the suite pins the em dash. Cosmetic. | Use the middle dot, in the code, the test and the two smoke rows. |
| SKT-17 | `debug-logging-§14`, `debug-logging-§15` (*Documented*) | MUST | Low | `docs/debug.md` leaves the `timing` section and the `pending` count out of the report's list, does not name `/st widths` as a report verb, and says the library writes every `Cfg` line though `settings/OptionsSetup.lua` writes one. The `Skin` tag is missing. | Correct the page. |
| SKT-18 | `documentation-§3` (*Documentation map*) | MUST | Low | `docs/pre-release-checklist/` has held a tracked record since 2026-12-26, and the map's list of frozen directories does not name it. | Add the directory to that list. |
| SKT-19 | `documentation-§5` | MUST | Low | `docs/perf-analysis/README.md` says no capture exists because "the addon has not been played". The smoke sheet records checks the owner passed in game from 2026-10-30. | Say only that no capture has been taken. |
| SKT-20 | `localization-§1`, `localization-§3` | SHOULD | Low | The schema rows' labels and tooltips, the Master controls' notes and some chat lines are English literals, as `locales/enUS.lua` says, and no register row records an English-only decision. The rule closes in one of two states, routed or recorded; this is neither. The 2026-12-08 audit passed it as "enUS only", which missed the row the rule asks for. | Record the English-only row, or route the strings. |

## Recorded deviations (accepted, not counted)

| Rule | Decided | Row |
|---|---|---|
| `options-ui-§1`, route (b) for `enabled` without the library | 2026-10-26 | `docs/ARCHITECTURE.md:223` |
| `slash-commands-§7`, an empty `R_on` | 2026-10-26 | `docs/ARCHITECTURE.md:224` |
| `skinning-§3`, `skinning-§9`, *Ignore settings panel* off by default | 2026-11-17 | `docs/ARCHITECTURE.md:225` |
| `standalone-windows`, no lock mark | 2026-11-19 | `docs/ARCHITECTURE.md:226` |

No trigger has fired, and no cited rule has changed so that a row now records permitted behavior. The issue store holds no
`state:will-not-do` issue, so no decline is missing its row. Issue #1 (Taint Notes at 60 lines) is open and matches the
tree: the section is 60 lines, at the threshold and not past it.

## Read and not filed

- **`UI-SortArrow` and `ChatFrameExpandArrow` in two samples.** `ChatFrameExpandArrow` is what the library's own drawer
  draws, and both are specimens of what the skin paints. No other control draws a word or glyph where a mark exists.
- **Private art.** None: `media/` holds the addon's four logo files only.
- **No `## Fixed by design` section.** options-ui-§25 commences at the first coverage bundle, and there is none.
- **The idle job cannot be taken back.** `LibKa0s-Stepper-1.0` has no call that removes a `WhenIdle` job, so one queued at
  login still runs after `/st disable`; its body then shows, prints and writes nothing. A library gap for LibKa0s.
- **No in-game capture.** A release concern (`releasing-§2.B11`), not an audit row.
