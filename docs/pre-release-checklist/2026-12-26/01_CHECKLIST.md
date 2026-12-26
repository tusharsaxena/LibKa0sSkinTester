# Ka0s Skin Tester (LibKa0sSkinTester): pre-release checklist, 2026-12-26

Standard v2.142.0 (fetched; the sibling checkout is clean at 10ff37b = `git ls-remote origin master`).
HEAD 9cf2aab ("Release 2.2.0") on master, pushed. Last release 2.1.0-release (2026-12-17), 41 commits
since. Run as releasing-§4 step 7 with `interface=120107`. Since the morning's run at 15ea26b, one commit
landed: 9cf2aab, the bump (TOC, `Tester.VERSION`, the README's 2.2.0 row, the version strings four tests
assert, RESULTS.md, the release bundle and the morning record).

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | on master (default); `branch.dirty` empty (record left out); `git fetch` ok, 0 behind and 0 ahead of origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:42 v1.142.0 = newest remote tag v1.142.0; byte identity proved by the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (LibKa0sSkinTester.toc:12, the README standard badge, CLAUDE.md `## Standards compliance (read first)`); quirks stamps v2.142.0 = current (docs/midnight-quirks.md:3, docs/forever-quirks.md:3) |
| releasing-§2.B4 | Four-suite battery | pass | check: `ka0s-bounded lua tests/run.lua` 1057 passed / 0 failed / 1 skipped, `KA0S_KIT_CLIENT=forever` 1057 passed / 0 failed / 1 skipped, `ka0s-bounded luacheck .` 0 warnings / 0 errors in 90 files, at 9cf2aab. Bump: docs/automated-tests/20261226-114613/manifest.json (release 2.2.0, at 15ea26b, verdict green): lint 0/0, tests 1057 passed / 0 failed / 1 skipped, perf 28/28 budgets, complexity pass with 0 warnings (max CCN 14), `blindFiles` 0 |
| releasing-§2.B5 | Interface numbers current | pass | LibKa0sSkinTester.toc:1 `120107, 16001` (Retail · Forever shape); Retail 120107 = the owner's confirmed Live number (`interface=120107`); Forever 16001 = clients-§1; README badges 12.1.7 and 1.60.1 match |
| releasing-§2.B6 | Quirks catalogs current | pass | both files present and expected for retail+forever, both stamped v2.142.0 |
| releasing-§2.B7 | Loads clean on each client | pass | docs/smoke-tests.md:1003 REL-LOAD-1 `Retail: owner reported pass (2026-12-25); Forever: owner reported pass (2026-12-25)`, both on or after 2026-12-17 |
| releasing-§2.B8 | No smoke debt since the tag | pass | 14 checks new since the tag, `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/LibKa0sSkinTester --state open --label bug --label severity:critical` and the same with `severity:high`: both empty |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: SCHEMA_VERSION 2 at the tag and at HEAD (core/Database.lua:9) |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | no hot-path code changed: no OnUpdate, combat event or tooltip-fill handler in the addon's own diffs; vendored OnUpdate only in DebugLogTiming (debug-gated, libs/LibKa0s/DebugLogTiming.lua:209); TooltipBlock's OnShow hook unused (no block created); the bump changed only `Tester.VERSION` in code |
| releasing-§2.B12 | Version named everywhere | pass | LibKa0sSkinTester.toc:5 `## Version: 2.2.0`; core/LibKa0sSkinTester.lua:11 `Tester.VERSION = "2.2.0"`; README.md:85 top Version History row `2.2.0`, dated 2026-12-26; no README badge carries the version; no doc names 2.1.0 as the current version |
| releasing-§2.B13 | No doc drift outside the README | pass | morning re-scan (SD-FIN-10 c266d83 plus the release fixes) still holds; since 15ea26b only the bump's version strings and generated bundles changed; report-only re-scan found no count claim, citation or version mention stale |
| releasing-§2.B14 | CurseForge page matches the repo | n/a | not published: LibKa0sSkinTester.toc:13 `# X-Curse-Project-ID: never published on CurseForge (a developer showroom for the Ka0s skins)` |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20261226-114613/ANALYSIS.md, *Preview and simulation data*: Answer Current (the re-look of 2026-12-26, docs/test-sim/2026-12-26/, c29f13c: no P1 or P2 gap; no test mode and no simulator by design) |
| releasing-§2.B16 | README passes wow-readme check | pass | README.md 96 lines; the morning's full check passed (rules below) and the only README change since is the 2.2.0 Version History row (9cf2aab), which keeps the row shape (`<br>` separators only, no numbered list, no placeholder); counter re-run, rows below; tests badge 1057/1057 = docs/test-cases.md:1298 Total |
| releasing-§2.W1 | Older smoke debt | warn | 39 older checks not cleared: 36 blank, 3 failed (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bug medium 0, bug low 0; enhancement 1: #1 ARCHITECTURE Taint Notes is at the 60-line spill threshold (severity:low) |
| releasing-§2.W3 | Screenshots older than the look | n/a | no media/screenshots/ history (`screenshots.last_commit_date` null) and no CurseForge gallery: the addon is never published |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

## B16: README check (wow-readme check, Steps 0-2)

README.md 96 lines, CRLF. Usage outline (counter, re-run on HEAD):

| # | Sub-section | Words |
|---|---|---|
| — | (lead) | 0 |
| 1 | Getting started | 87 |
| 2 | The skin picker | 162 |
| 3 | The showroom | 144 |
| 4 | Fade and minimize | 115 |
| 5 | The Skin tab | 152 |
| 6 | Master controls | 72 |
| — | (configuration line, README.md:44) | 26 |
|   | **Total** (target about 1250, cap 1500) | 758 |

Rules: H1 (`# Skin Tester (Retail and Forever)`), badge row (no CurseForge badge, correct for an unpublished
addon; tests 1057/1057 = docs/test-cases.md:1298 Total), description and clients sentence, Usage (split,
budgets, no lead, first-run first, headings, no table, `/st skin` sentence, configuration line naming `/st`,
`/st config` and `/st help`), How it works, FAQ, Troubleshooting, Reporting a bug (fixed text, `/st`),
Issues, Version History shape (2.2.0 row on top, README.md:85), Credits (Open Iconic only, matching the
`LibKa0s icons:` line; no font text), no library inventory, no numbered lists, no placeholders, links, slash
parity (settings CLI, perf and version excepted by the owner's ruling of 2026-12-26): pass. Screenshots: not
applicable (never published).

## W1: older smoke debt (39)

- Slash: SLASH-6 (blank)
- Panel: PANEL-5, PANEL-14 (failed); PANEL-6, 16, 18, 19, 20, 22 (blank)
- Combat: COMBAT-3 (blank)
- Showroom: SHOW-39 to SHOW-56, SHOW-61 to SHOW-66, SHOW-68, SHOW-69, SHOW-13, SHOW-19 (blank); SHOW-32 (failed)

## Smoke checks new since the tag (14, all cleared)

PANEL-24, DIAG-10, DIAG-11, SHOW-1, SHOW-79..86, PICKER-29, REL-LOAD-1.
