# Analysis — 20261226-114613

- **Addon:** LibKa0sSkinTester 2.1.0 → 2.2.0 (release run, `--release 2.2.0`)
- **Verdict:** green
- **Commit:** 15ea26b (master)
- **Previous run:** 20261217-221938 (the 2.1.0 release run)

## Headline

All four suites pass and the release gate holds: 0 lint findings, 1057 cases passed with 0 failed, 28 of
28 frame budgets within, and no function above CCN 15 with every file sighted. Nothing regressed since
2.1.0. The one thing to act on is the watch list: both on-notice test files have now carried *Accepted*
across three release runs.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-221938 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 90 files | [`lint.txt`](lint.txt) | 89 → 90 files, still 0/0 |
| tests | pass | 1057 passed, 1 skipped, 0 failed, 1058 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1024 → 1057 passed (+33); the skip unchanged |
| perf | pass | 5 scenarios, budgets 28/28 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | frame-budget checks new since 2.1.0 (PL-R); 0 over |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC 14569 → 15451, functions 2012 → 2166; avg NLOC 6.8 → 6.6, avg CCN 2.0, max CCN 14 |

| Metric | Value |
|---|---|
| Total NLOC | 15451 |
| Functions | 2166 |
| Avg NLOC / function | 6.6 |
| Avg CCN | 2.0 |
| Max CCN | 14 |
| Avg tokens / function | 56.6 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 2 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case is the standing skip earlier runs record (`tests.txt`); Forever's headless suite, run
beside this bundle under `KA0S_KIT_CLIENT=forever`, read 1057 passed, 0 failed, 1 skipped. Perf's largest
window is `firstRunIdlePicker` at 11.8 ms against its 100 ms open budget; each check holds its widget, frame
and API counts, which is what protects the client, since the mocks understate ms.

## What moved

- Tests +33 since 2.1.0: the stepped showroom open, the culled repaint, the idle picker, the timing section
  (PL-R), the icon crop and IconText sample (IR-R), window titles (WT-ST) and the library re-vendors.
- Lint scope +1 file, still clean.
- Complexity grew in size (NLOC +882, functions +154) while avg NLOC fell 6.8 → 6.6; avg and max CCN did
  not move.

## Complexity watch list

Functions: None. Files: `tests/test_libka0s.lua` (1087) and `tests/test_showroom.lua` (1133) in the
1000–1500 band, none over the cap. Both have carried *Accepted* across three consecutive release runs
(2.0.0, 2.1.0, 2.2.0): each is owed a fix or a tracked deviation ID (anti-pattern #53).

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the release lead)
- **Files reviewed:** test-mode data: `modules/Showroom.lua`, `modules/ShowroomHud.lua`,
  `settings/Panel.lua`, `tests/test_sample_names.lua`, `tests/test_skin_picker_preview.lua`; simulator:
  none (the addon has no test mode and no simulator by design); suites: the two tests above
- **Commits since the previous release touching them:** 5 (12 commits touched `core/`, `modules/` or
  `settings/`)
- **Note:** the re-look of 2026-12-26 (docs/test-sim/2026-12-26/, c29f13c) found no P1 or P2 gap: every
  showroom change this release made has a specimen, a case and a smoke row. Its two optional P3 specimens
  (a folded window's mode word, a tooltip block's role lines) were not taken.

## Actions

1. `tests/test_libka0s.lua` and `tests/test_showroom.lua` owe a fix or a tracked deviation ID before the
   next release (anti-pattern #53); new here.
