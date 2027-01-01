# Ka0s Skin Tester: checklist, 2026-12-31

Standard v2.153.1. HEAD b777334 on feat/2026-12-30-pre-release. Moment: check.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0. On feat/2026-12-30-pre-release, which is allowed before the bump |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:42 v1.150.0 = newest remote tag v1.150.0; byte identity proved by the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | all three places present; both quirks stamps v2.153.1 = the current standard |
| releasing-§2.B4 | Four-suite battery | block | Commit gate at HEAD, green: `lua tests/run.lua` 1062 passed / 0 failed / 1 skipped, on Retail and Forever, plain and with `--jobs auto`; luacheck 0 warnings / 0 errors in 90 files. Battery, missing: `holds --step tests --version 2.3.0` prints "there is no release battery for 2.3.0". It is held back until the five blocking questions are settled (list below); the tests step's trial was green |
| releasing-§2.B5 | Interface numbers current | pass | LibKa0sSkinTester.toc `120107, 16001` (Retail · Forever); Retail 120107 = the Live number the chain's main session passed (`retail=120107`), not confirmed by the owner in the attempt file; Forever 16001 = clients-§1; README badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped v2.153.1 |
| releasing-§2.B7 | Loads clean on each client | block | docs/smoke-tests.md:1028 REL-LOAD-1: Retail and Forever both passed 2026-12-25, one day before the 2.2.0-release tag (2026-12-26). Both need a run on this build |
| releasing-§2.B8 | No smoke debt since the tag | block | 1 of 4 checks new or changed since the tag is not cleared: PANEL-27, blank, docs/smoke-tests.md:256 |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list` with `bug` and `severity:critical`, then `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | schema unchanged: version 2 at the tag and at HEAD (core/Database.lua:9) |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | no hot path changed (list below); no capture exists, and none is needed for this diff |
| releasing-§2.B12 | Version named everywhere | owed | waits for the bump; TOC and README both read 2.2.0 |
| releasing-§2.B13 | No doc drift outside the README | block | three findings of the docs step, unanswered, each read again at HEAD (list below), plus the open doc rows of the audit. That step ran at 77713aa; since then only README.md and the attempt file changed, so its analysis was not repeated in full |
| releasing-§2.B14 | CurseForge page matches the repo | n/a | never published: LibKa0sSkinTester.toc:13 `# X-Curse-Project-ID: never published on CurseForge` |
| releasing-§2.B15 | Test and sim re-look | block | no release bundle for 2.3.0 yet, so no write-up carries the answer. The re-look itself is done (docs/test-sim/2026-12-30/03_FIX_LIST.md:3): no P1 and no P2 row |
| releasing-§2.B16 | README passes wow-readme check | block | one finding, unanswered: Tool window scale is never mentioned (README.md:32, `README:Tool window scale`). The rest passes: Usage 758 words, no numbered list, no placeholder, links resolve, slash parity holds, tests badge 1062/1062 = docs/test-cases.md:1303 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | block | docs/audits/2026-12-30 (v2.153.1): SKT-12, MUST, Medium, open at settings/Panel.lua:265. No commit claims it, and there is no waiver |
| releasing-§2.B18 | The log can explain a bug, no unsafe debug line | block | docs/debug-coverage/2026-12-30: `holds --step debug` prints `holds`; DC-1 to DC-4 open, read again at modules/Showroom.lua:746, :736, :407 and in the ledger (core/SkinSetup.lua:262) |
| releasing-§2.W1 | Older smoke debt | warn | 39 older checks not cleared: 36 blank, 3 failed (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs: medium 0, low 0. Enhancements: 1, #1 ARCHITECTURE Taint Notes is at the 60-line spill threshold (severity:low) |
| releasing-§2.W3 | Screenshots older than the look | n/a | never published, so there is no gallery and no media/screenshots/; `ka0s-showcase staleness` reports present: false |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false: 35 player files changed since the tag |
| releasing-§2.W5 | Seed lists against the current build | n/a | no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 7: SKT-13 (first-run picker during a capture, follows SKT-12), SKT-14 (two long test files), SKT-15 (Card sample), SKT-16 (title separator), SKT-17 (docs/debug.md), SKT-18 (documentation map), SKT-19 (perf-analysis README) |
| releasing-§2.W7 | Noisy debug output, small gaps | warn | 8 open rows: 7 missing traces and 1 noise row (list below). Counts: 102 lines in a normal session, 0 in a steady state, 33 in the report |

## B4: the questions the battery waits for

- `SKT-12` (settings/Panel.lua:265)
- `DEBUG:unsafe:modules/Showroom.lua:R.Show` (modules/Showroom.lua:746)
- `DEBUG:missing:modules/Showroom.lua:R.Show` (modules/Showroom.lua:736)
- `DEBUG:missing:core/SkinSetup.lua:ApplySkinChoice` (core/SkinSetup.lua:262)
- `DEBUG:missing:modules/Showroom.lua:buildSection` (modules/Showroom.lua:399)

## B11: changed files, judged from the diff

- `defaults/Profile.lua`, `settings/Panel.lua`, `settings/Schema.lua`: one new setting and its row. No handler.
- The diff since the tag adds no `OnUpdate`, no event handler and no combat handler. The only new scripts are
  `OnEnter`/`OnLeave` in the vendored chart code, which this addon does not use.
- `libs/LibKa0s/TooltipBlockRoles.lua` gains Header, Gap and Hint, which write tooltip lines. This addon makes no
  tooltip block and calls none of the three: it uses only the Tooltip library's placement
  (modules/ShowroomOverlays.lua:57).
- `libs/LibKa0s/OptionsSkinPicker.lua` has an `OnUpdate` that did not change; the change is where the window is placed.
- `DebugLog.lua`, `DebugLogWindow.lua` and `PerfPanel.lua` are debug and perf windows; no handler was added.

## B13: findings

- modules/Showroom.lua:764: only `R.Hide` cancels the build, so Escape does not stop it. Smoke check SHOW-82
  (docs/smoke-tests.md:395) says it does and carries a reported pass.
  `DOCS:docs/smoke-tests.md:Escape stops the showroom build`
- core/Database.lua:25: `NS.RetireFonts` is published and never read. `DEAD:core/Database.lua:NS.RetireFonts`
- core/SkinSetup.lua:61: `NS.SKIN_SOURCE_PATH` and `NS.SKIN_PATH` are published and never read.
  `DEAD:core/SkinSetup.lua:NS.SKIN_SOURCE_PATH,NS.SKIN_PATH`
- Asked by the audit, not counted twice: SKT-17 (docs/debug.md:40), SKT-18 (docs/ARCHITECTURE.md:169), SKT-19
  (docs/perf-analysis/README.md:55).

## B16: Usage counter

| Part | Words |
|---|---|
| Getting started | 87 |
| The skin picker | 162 |
| The showroom | 144 |
| Fade and minimize | 115 |
| The Skin tab | 152 |
| Master controls | 72 |
| Configuration line (README.md:44) | 26 |
| Total | 758 |

## W1: older smoke checks, all in docs/smoke-tests.md

- Failed: PANEL-5 (:87), PANEL-14 (:144), SHOW-32 (:594). PANEL-5's opening line says it was retired on 2026-11-10; a
  `Result: retired` line would clear it.
- Blank, slash and panel: SLASH-6 (:62), PANEL-6 (:93), PANEL-16 (:159), PANEL-18 (:181), PANEL-19 (:187), PANEL-20
  (:193), PANEL-22 (:218).
- Blank, combat: COMBAT-3 (:288).
- Blank, showroom: SHOW-39 to SHOW-56 (:342 to :359), SHOW-61 to SHOW-66 (:364 to :369), SHOW-68 (:371), SHOW-69 (:376),
  SHOW-13 (:433), SHOW-19 (:483).

## W7: open debug rows that do not block

- `DEBUG:missing:modules/Showroom.lua:OnLooksChanged` (modules/Showroom.lua:845)
- `DEBUG:missing:settings/Panel.lua:MaybeShowSkinPicker` (settings/Panel.lua:222)
- `DEBUG:missing:modules/Showroom.lua:R.Hide` (modules/Showroom.lua:764)
- `DEBUG:missing:settings/Slash.lua:CheckSlashCollision` (settings/Slash.lua:246)
- `DEBUG:missing:settings/Schema.lua:SchemaRuntime:skin.font` (settings/Schema.lua:321)
- `DEBUG:noise:modules/Selector.lua:Pick` (modules/Selector.lua:147)
- `DEBUG:missing:modules/ShowroomOwner.lua:stockWindow` (modules/ShowroomOwner.lua:112)
- `DEBUG:missing:modules/Showroom.lua:onDragStop` (modules/Showroom.lua:176)

## Smoke checks new or changed since the tag

- PANEL-2 (:79, opening line changed): cleared
- PANEL-25 (:244), PANEL-26 (:251): cleared 2026-12-29
- PANEL-27 (:256): blank
