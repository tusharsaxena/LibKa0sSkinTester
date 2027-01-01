# LibKa0sSkinTester: release checklist, 2027-01-02

HEAD 34334582 on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show c22940da^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 34334582 after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:42 v1.152.0 = newest remote tag v1.152.0; byte identity is proved by the commit gate at this HEAD (B4) |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: all three places present; both quirks stamps v2.154.0 = the current standard |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (c22940da, the same tree as HEAD): Total: 0 warnings / 0 errors in 97 files; 1129 passed, 0 failed, 1 skipped, 1130 total (4 shards); 1129 passed, 0 failed, 1 skipped, 1130 total (4 shards). The battery docs/automated-tests/20270101-024357 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface numbers current | pass | carried from the ready record of 2027-01-02: LibKa0sSkinTester.toc:1 `120107, 16001` (Retail · Forever); Retail 120107 = the Live number the chain's main session passed (`retail=120107`), not confirmed by the owner in the attempt file; Forever 16001 = clients-§1; README badges match |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md and docs/forever-quirks.md present, both stamped v2.154.0 |
| releasing-§2.B7 | Loads clean on each client | pass | carried from the ready record of 2027-01-02: docs/smoke-tests.md:1075 (REL-LOAD-1, :1071): "Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)", after the 2.2.0-release tag of 2026-12-26 |
| releasing-§2.B8 | No smoke debt since the tag | pass | carried from the ready record of 2027-01-02: `smoke.blocking` is empty: all 16 checks new or changed since the tag are cleared, 12 of them on the owner's word of 2027-01-01 (9dfc6e8; list below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/LibKa0sSkinTester --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | carried from the ready record of 2027-01-02: version 2 at the tag and at HEAD (core/Database.lua:9). That file's only change removes an unused test seam, and no migration step was added |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | carried from the ready record of 2027-01-02: no hot path changed, judged from the diff (list below); no capture exists |
| releasing-§2.B12 | Version named everywhere | pass | `LibKa0sSkinTester.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/LibKa0sSkinTester.lua:11` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 7 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | n/a | Never published on CurseForge: `LibKa0sSkinTester.toc` has no `## X-Curse-Project-ID:` field and says so in a comment |
| releasing-§2.B15 | Test and sim re-look | pass | carried from the ready record of 2027-01-02: docs/automated-tests/20270101-024357/ANALYSIS.md, `## Preview and simulation data`: Current, from docs/test-sim/2026-12-31-3/, whose fix list says "Nothing to fix" (no P1 row) |
| releasing-§2.B16 | README passes wow-readme check | pass | carried from the ready record of 2027-01-02: No finding. README.md has not changed since the last record. 96 lines, Usage 787 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31 (v2.154.0) has no row at Medium or above; its two rows are Low, and both are closed (W6) |
| releasing-§2.B18 | The log can explain a bug, no unsafe debug line | pass | carried from the ready record of 2027-01-02: docs/debug-coverage/2026-12-31-2: "Nothing to fix", plan closed; `holds --step debug` prints `holds` |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 39 older checks not cleared: 36 blank, 3 failed (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: bugs: medium 0, low 0. Enhancements: 1, #1 ARCHITECTURE Taint Notes is at the 60-line spill threshold (severity:low) |
| releasing-§2.W3 | Screenshots older than the look | n/a | carried from the ready record of 2027-01-02: never published, so there is no gallery and no media/screenshots/; `ka0s-showcase staleness` reports present: false |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `pkgmeta.nothing_for_players` false: 54 player files changed since the tag |
| releasing-§2.W5 | Seed lists against the current build | n/a | carried from the ready record of 2027-01-02: no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | carried from the ready record of 2027-01-02: none open. SKT-21 closed by 6f62a06e50, read at LibKa0sSkinTester.toc:46, :72 and :76; SKT-22 closed by 880719b74b, read at tests/test_disabled.lua:142 and :191 |
| releasing-§2.W7 | Noisy debug output, small gaps | pass | carried from the ready record of 2027-01-02: no open row in this addon. Counts: 124 lines in a normal session, 0 in a steady state, 34 in the report. Three known library lines wait for LibKa0s (docs/debug-coverage/2026-12-31-2/03_FIX_LIST.md) |

## B13: the files changed since the ready record

- `LibKa0sSkinTester.toc`
- `README.md`
- `core/LibKa0sSkinTester.lua`
- `tests/test_envsetup.lua`
- `tests/test_launcher.lua`
- `tests/test_slash.lua`
- `tests/wow_mock.lua`
