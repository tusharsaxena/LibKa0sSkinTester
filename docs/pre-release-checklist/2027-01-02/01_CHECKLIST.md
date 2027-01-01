# LibKa0sSkinTester: release checklist, 2027-01-02

Last release: 2.2.0-release (2026-12-26), 70 commits since, merges included. HEAD 567e93ce on feat/2026-12-30-pre-release. Moment: check. Standard v2.154.0.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:42 v1.152.0 = newest remote tag v1.152.0; byte identity is proved by the commit gate at this HEAD (B4) |
| releasing-§2.B3 | Standard reference current | pass | all three places present; both quirks stamps v2.154.0 = the current standard |
| releasing-§2.B4 | Four-suite battery | pass | The gate at HEAD 567e93ce, in a clone of that commit: Total: 0 warnings / 0 errors in 97 files; Retail 1129 passed, 0 failed, 1 skipped, 1130 total (4 shards); Forever 1129 passed, 0 failed, 1 skipped, 1130 total (4 shards). The battery, docs/automated-tests/20270101-024357 for 2.3.0, still covers the tree (`holds --step tests` prints `holds`): only documents changed since |
| releasing-§2.B5 | Interface numbers current | pass | LibKa0sSkinTester.toc:1 `120107, 16001` (Retail · Forever); Retail 120107 = the Live number the chain's main session passed (`retail=120107`), not confirmed by the owner in the attempt file; Forever 16001 = clients-§1; README badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:1075 (REL-LOAD-1, :1071): "Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)", after the 2.2.0-release tag of 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | `smoke.blocking` is empty: all 16 checks new or changed since the tag are cleared, 12 of them on the owner's word of 2027-01-01 (9dfc6e8; list below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list` with `bug` and `severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | version 2 at the tag and at HEAD (core/Database.lua:9). That file's only change removes an unused test seam, and no migration step was added |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | no hot path changed, judged from the diff (list below); no capture exists |
| releasing-§2.B12 | Version named everywhere | owed | waits for the bump; TOC and README both read 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | pass | The sync-docs analysis was run over the whole addon again on 2027-01-02. What it found wrong in the live docs is fixed in the commits named below the table. Stale code comments: ruled by the owner 2027-01-02: leave (LibKa0s#193) |
| releasing-§2.B14 | CurseForge page matches the repo | n/a | never published: LibKa0sSkinTester.toc:13 `# X-Curse-Project-ID: never published on CurseForge` |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20270101-024357/ANALYSIS.md, `## Preview and simulation data`: Current, from docs/test-sim/2026-12-31-3/, whose fix list says "Nothing to fix" (no P1 row) |
| releasing-§2.B16 | README passes wow-readme check | pass | No finding. README.md has not changed since the last record. 96 lines, Usage 787 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31 (v2.154.0) has no row at Medium or above; its two rows are Low, and both are closed (W6) |
| releasing-§2.B18 | The log can explain a bug, no unsafe debug line | pass | docs/debug-coverage/2026-12-31-2: "Nothing to fix", plan closed; `holds --step debug` prints `holds` |
| releasing-§2.W1 | Older smoke debt | warn | 39 older checks not cleared: 36 blank, 3 failed (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs: medium 0, low 0. Enhancements: 1, #1 ARCHITECTURE Taint Notes is at the 60-line spill threshold (severity:low) |
| releasing-§2.W3 | Screenshots older than the look | n/a | never published, so there is no gallery and no media/screenshots/; `ka0s-showcase staleness` reports present: false |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false: 54 player files changed since the tag |
| releasing-§2.W5 | Seed lists against the current build | n/a | no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | none open. SKT-21 closed by 6f62a06e50, read at LibKa0sSkinTester.toc:46, :72 and :76; SKT-22 closed by 880719b74b, read at tests/test_disabled.lua:142 and :191 |
| releasing-§2.W7 | Noisy debug output, small gaps | pass | no open row in this addon. Counts: 124 lines in a normal session, 0 in a steady state, 34 in the report. Three known library lines wait for LibKa0s (docs/debug-coverage/2026-12-31-2/03_FIX_LIST.md) |

## What changed since the last record (2027-01-01, at 17e8f534)

Only documents. Every row but B1, B4, B13 and B16 is carried, and the facts behind them were read again for this record.

- 567e93c Docs: last sync before 2.3.0 (what the build and repaint buckets time)

## The last docs sync

- 567e93c Docs: last sync before 2.3.0 (what the build and repaint buckets time)

Left by the owner until after 2.3.0, LibKa0s#193: `core/PerfSetup.lua:42`

# The lists of the last record, carried

Where these name a count, a line or a HEAD, they speak of 17e8f534.

## B8: smoke checks new or changed since the tag

All in docs/smoke-tests.md, and all cleared.

- Passed on the owner's word, 2027-01-01: SLASH-7 (:74), PANEL-27 (:260), STATE-3 (:285), DIAG-12 (:330), DIAG-13 (:332),
  DIAG-14 (:334), SHOW-87 (:638), SHOW-88 (:640), SHOW-89 (:642), SHOW-90 (:644), SHOW-91 (:646), SHOW-92 (:648).
- Cleared before: PANEL-2 (:83) and SHOW-1 (:345), whose opening lines changed and whose passes are of 2026-10-30, before the
  change; PANEL-25 (:248) and PANEL-26 (:255), passed 2026-12-29.

## B11: changed files, judged from the diff

- The diff since the tag adds no `OnUpdate`, no event registration and no combat handler, in the addon or in `libs/LibKa0s/`.
- `modules/ShowroomOverlays.lua` (`hoverBlockTip`) and `libs/LibKa0s/TooltipBlockRoles.lua` (`Header`, `Gap`, `Hint`) write
  tooltip lines. Judged not a hot path: they run only when the player hovers one sample button in the showroom, on a tooltip of
  this addon's own, with ten or so fixed lines. The addon hooks no game tooltip.
- `modules/ShowroomControls.lua`: the just saved sample saves again every two seconds while it is on screen. It is a timer and
  not a frame handler, and the offline budget `saveBoxGreenAgain` covers it.
- `DebugLog.lua`, `DebugLogWindow.lua` and `PerfPanel.lua` are debug and perf windows; no handler was added.
- The other changes are settings rows, showroom samples drawn once, log lines and text.

## B13: what was read

- docs/common-tasks.md:11, *Add a setting*, now says to write the label and tooltip in the row as plain English, with no `enUS`
  key. That matches settings/Schema.lua:104 onward, locales/enUS.lua:7 and docs/ARCHITECTURE.md:232.
- The diff from c355d24 to 17e8f53 changes nothing else outside the record but Result text in docs/smoke-tests.md. The analysis
  below is the earlier run's of the same day, at c355d24; no code has changed since.

Checked and clean at c355d24: the 17 commands against docs/slash-dispatch.md, the settings rows against docs/schema.md, the 29 budget
checks, the nine skins, twelve sections and kit revision 84, the documentation map, dead exports (the only unread names are
members of the library-absent stubs and test hooks), and the paths, symbols and versions named in comments.

## B16: Usage counter

| Part | Words |
|---|---|
| Getting started | 87 |
| The skin picker | 162 |
| The showroom | 144 |
| Fade and minimize | 144 |
| The Skin tab | 152 |
| Master controls | 72 |
| Configuration line (README.md:44) | 26 |
| Total | 787 |

## W1: older smoke checks, all in docs/smoke-tests.md

- Failed: PANEL-5 (:91), PANEL-14 (:148), SHOW-32 (:610). PANEL-5 and PANEL-14 say they were retired on 2026-11-10; a
  `Result: retired` line would clear each.
- Blank, slash and panel: SLASH-6 (:62), PANEL-6 (:97), PANEL-16 (:163), PANEL-18 (:185), PANEL-19 (:191), PANEL-20
  (:197), PANEL-22 (:222).
- Blank, combat: COMBAT-3 (:298).
- Blank, showroom: SHOW-39 to SHOW-56 (:358 to :375), SHOW-61 to SHOW-66 (:380 to :385), SHOW-68 (:387), SHOW-69 (:392),
  SHOW-13 (:449), SHOW-19 (:499).
