# Analysis — 20261217-221938

- **Addon:** LibKa0sSkinTester 2.0.0 → 2.1.0 (release run, `--release 2.1.0`; the manifest's `addonVersion` is 2.0.0 because the run gates the bump before any file changes)
- **Verdict:** green
- **Commit:** 1dc3ff9 (feat/2026-12-17-release-2.1.0), clean
- **Previous run:** 20261210-233424 (the 2.0.0 release run, at 502c6b0)

## Headline

All four suites pass, no function is above CCN 15, and the complexity run is sighted (0 blind, 0
crashed files), so the 2.1.0 release gate holds. The headless suite is also green under the Forever
kit profile (1024 passed, 0 failed, 1 skipped), run separately with no bundle. Since 2.0.0 the suite
grew from 996 to 1025 cases (the showroom's fold and fade), and `skinRepaint` rose by 2 calls and
464.6 bytes, the two new minimize marks, inside the ceiling MIN-ST re-pinned. Nothing to act on.

The first gate run on 2026-12-17 (`20261217-214722`, the same commit) was refused as part of the
collection-wide release, which stopped because 15 of the 21 addons failed the gate. That run passed
every gate here, so this repo has no REL-FIX commits. Its record is in Ka0sAddonsCommonTasks
`docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/LibKa0sSkinTester/`. This run is the re-run,
and it is the release bundle.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-233424 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 89 files | [`lint.txt`](lint.txt) | 86 → 89 files, still 0/0 |
| tests | pass | 1024 passed, 1 skipped, 0 failed, 1025 total (Forever profile: 1024 passed, 1 skipped, 0 failed, 1025 total) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 996 → 1025 cases; the same one skip |
| perf (gates neither run nor commit; gates the tag) | pass | 4 scenarios; `skinRepaint` 1631.0 calls, 266677.6 bytes per iteration | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | `skinRepaint` 1629.0 → 1631.0 calls, 266213.0 → 266677.6 bytes; `showroomToggle` 1.0 → 2.0 calls |
| complexity (gates neither run nor commit; gates the tag) | pass | see below | [`complexity.txt`](complexity.txt) | grew with the addon; averages flat |

| Metric | Value |
|---|---|
| Total NLOC | 14569 |
| Functions | 2012 |
| Avg NLOC / function | 6.8 |
| Avg CCN | 2.0 |
| Max CCN | 14 |
| Avg tokens / function | 58.0 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 2 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every value is from [`manifest.json`](manifest.json)'s `suites.complexity` and the footer of
[`complexity.txt`](complexity.txt). The run is sighted (0 blind files) and measured (0 crashed files).

**tests: 1 skip, unchanged.** [`tests.txt`](tests.txt): the diagnostics-contract opt-out case skips
because this addon keeps the default (`Kit.diagnostics.enablesLogging` is not false). The case above it
covers the default. The skip is counted as neither passed nor failed. The Forever run's console reported
the same skip.

The perf figures in [`perf.txt`](perf.txt) and the version in its header read v2.0.0 because the
release run measures the tree before the bump edits it; the manifest's `release` field is 2.1.0.

## What moved

- **lint:** still 0/0, now over 89 files (86 before): `tests/test_showroom_fold.lua`, `tests/test_showroom_fade.lua` and `tests/prose_waivers.lua`.
- **tests:** 996 → 1025 cases (+29), 0 failed both times, with the same single skip
  ([`test-cases.md`](test-cases.md)): `test_showroom_fold` 16 (new, MIN-ST and the TS-1 to TS-4 fold
  pins), `test_showroom_fade` 9 (new, FF-2), `test_sample_names` 2 → 4 (the real-name guard, RV-ST and
  ST-REV), `test_skin_picker_preview` 13 → 14 and `test_showroom_widgets` 32 → 33 (the header-mark
  sample's minimize mark).
- **perf:** `skinRepaint` 1629.0 → 1631.0 calls and 266213.0 → 266677.6 bytes per iteration: the two
  new stock minimize marks (the showroom's title strip and the Library widgets header-mark sample),
  repainted by the skin's Header. `tests/perf.lua` re-pinned the ceiling at MIN-ST (2026-12-14) to
  1631 calls and 266700 bytes under Retail, so the run sits 22.4 bytes under it. `showroomToggle` went
  1.0 → 2.0 calls at the same 64.0 bytes: the toggle now runs through the fader (FF-2). `applyScale`
  and `applyAlpha` stayed at 2.0 calls and 0.0 bytes. The ms/iter figures are for orientation within
  a run only.
- **complexity:** NLOC 14003 → 14569 and functions 1937 → 2012, so the addon grew. Avg NLOC 6.7 → 6.8,
  avg CCN 2.0 unchanged, max CCN 14 unchanged, avg tokens 57.7 → 58.0. The band holds the same two
  files, `tests/test_libka0s.lua` 1079 → 1081 and `tests/test_showroom.lua` 1017 → 1019.

## Complexity watch list

**Functions `lizard` warned on**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None. A release run cannot have one: the gate it passed is zero functions above CCN 15.

**Files by `layout-§1` band**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1081 | Accepted (carried forward): the LibKa0s adoption characterization suite. Second release run in the band (2.0.0, 2.1.0) |
| 1000–1500 (on notice) | `tests/test_showroom.lua` | 1019 | Accepted (carried forward): case count, not tangle. Second release run in the band (2.0.0, 2.1.0) |

The full dispositions are in [`../RESULTS.md`](../RESULTS.md). Nothing newly crossed at this run; the
carried "Newly crossed" wording on `tests/test_showroom.lua` dated from the 2.0.0 run and the cell now
says so. No **Accepted** entry has reached three consecutive release runs: the band was empty before the
2.0.0 release run, so both entries are at two.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:** test-mode data: `tests/test_sample_names.lua`, `tests/test_skin_picker_preview.lua`,
  `modules/ShowroomHud.lua`, `settings/Panel.lua`; simulator: none found (no file named for a sim and no
  `LibKa0s-Sim-1.0` consumer); suites: `tests/test_skin_picker_preview.lua`
- **Commits since `2.0.0-release` touching them:** 4 (`516a7fd`, `50f2f53`, `4f00112`, `f2950c0`), against
  3 that touched `core/`, `modules/` or `settings/`
- **Note:** This repo has no TS2 commit. The 2026-12-16 pre-release run recorded LibKa0sSkinTester as
  "no test mode/sim" and made no TS2 fix here (Ka0sAddonsCommonTasks
  `docs/2026-12-16-PRE_RELEASE_TEST_SIM_AND_DOCS/99_REPORT.md`). The release's own refresh is the
  2026-12-14 test-sim pass (`docs/test-sim/2026-12-14/`): `016081f` (TS-0, the re-look), `4f00112` (TS-1,
  the picker's preview over a folded showroom), `1bad3a0` (TS-2), `5987b66` (TS-3), `69761e4` (TS-4),
  `422a375` (TS-5) and `a2dfbb2` (TS-6), all about the showroom's fold, the one display change before
  the fade.

## Actions

None.
