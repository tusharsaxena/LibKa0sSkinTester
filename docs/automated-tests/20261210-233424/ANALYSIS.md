# Analysis — 20261210-233424

- **Addon:** LibKa0sSkinTester 0.1.0 → 2.0.0 (release run)
- **Verdict:** green
- **Commit:** 502c6b0 (feat/2026-12-10-release-2.0.0), clean
- **Previous run:** 20261104-044542 (green, at 9c3debb, 126 commits behind this one)

## Headline

All four suites pass, no function is above CCN 15, and the complexity run is sighted (0 blind, 0
crashed files), so the 2.0.0 release gate holds. The headless suite is also green under the Forever
kit profile (995 passed, 0 failed, 1 skipped), run separately with no bundle. Since the previous run
the suite grew from 887 to 996 cases and `skinRepaint` rose to 1629 calls and 266213.0 bytes, which
sits at the ceiling `tests/perf.lua` already pins. One file newly entered the 1000–1500 band and is
ruled below.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261104-044542 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 86 files | [`lint.txt`](lint.txt) | 83 → 86 files, still 0/0 |
| tests | pass | 995 passed, 1 skipped, 0 failed, 996 total (Forever profile: 995 passed, 1 skipped, 0 failed, 996 total) | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 887 → 996 cases; the same one skip |
| perf (gates neither run nor commit; gates the tag) | pass | 4 scenarios; `skinRepaint` 1629.0 calls, 266213.0 bytes per iteration | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | `skinRepaint` 1415.0 → 1629.0 calls, 249621.7 → 266213.0 bytes |
| complexity (gates neither run nor commit; gates the tag) | pass | see below | [`complexity.txt`](complexity.txt) | grew with the addon; averages flat |

| Metric | Value |
|---|---|
| Total NLOC | 14003 |
| Functions | 1937 |
| Avg NLOC / function | 6.7 |
| Avg CCN | 2.0 |
| Max CCN | 14 |
| Avg tokens / function | 57.7 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 2 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every value is from [`manifest.json`](manifest.json)'s `suites.complexity` and the footer of
[`complexity.txt`](complexity.txt). The run is sighted (0 blind files) and measured (0 crashed files).

**tests: 1 skip, unchanged.** [`tests.txt`](tests.txt) line 730: the diagnostics-contract opt-out
case skips because this addon keeps the default (`Kit.diagnostics.enablesLogging` is not false). The
case above it covers the default. The skip is counted as neither passed nor failed.

The perf figures in [`perf.txt`](perf.txt) and the version in its header read v0.1.0 because the
release run measures the tree before the bump edits it; the manifest's `release` field is 2.0.0.

## What moved

- **lint:** still 0/0, now over 86 files (83 before).
- **tests:** 887 → 996 cases, 0 failed both times, with the same single skip. The growth is the
  showroom samples, the review fixes (LKST-1..24) and the guard suites added across the re-vendors.
- **perf:** `skinRepaint` 1415.0 → 1629.0 calls and 249621.7 → 266213.0 bytes per iteration. It is
  at the ceiling `tests/perf.lua` pins (1629 calls and 266230 bytes under Retail, re-pinned 2026-12-08
  with the commits that moved it). `showroomToggle` stayed at 1.0 call and 64.0 bytes; `applyScale`
  and `applyAlpha` stayed at 2.0 calls and 0.0 bytes. The ms/iter figures are for orientation within a
  run only.
- **complexity:** NLOC 12430 → 14003 and functions 1741 → 1937, so the addon grew. Avg NLOC 6.6 → 6.7,
  avg CCN 2.0 unchanged, max CCN 14 unchanged, avg tokens 55.3 → 57.7. The band table gained
  `tests/test_showroom.lua` (1017 LOC).

## Complexity watch list

**Functions `lizard` warned on**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1079 | Accepted: the LibKa0s adoption characterization suite, carried from the scaffold. Split by library major if it nears the cap. |
| 1000–1500 (on notice) | `tests/test_showroom.lua` | 1017 | Newly crossed. Accepted: case count, not tangle; one case per showroom section. Split by section if it nears the cap. |

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:** test-mode data: `tests/test_sample_names.lua`, `tests/test_skin_picker_preview.lua`,
  `modules/ShowroomHud.lua`, `settings/Panel.lua`; simulator: none found (no file named for a sim and no
  `LibKa0s-Sim-1.0` consumer); suites: `tests/test_skin_picker_preview.lua`
- **Commits since the previous release touching them:** 22 (since 50bf43b, the scaffold that set
  0.1.0; this repo has no tag). For comparison, 91 commits touched `core/`, `modules/` or `settings/`
  over the same span.
- **Note:** The owner named the 2026-12-09 test-sim pass. This repo carries no `docs/test-sim/2026-12-09/`
  bundle and no commit dated 2026-12-09, so no fix commit from that pass landed here. The most recent
  commits touching the listed files are 8444f15 (RV-SKT review fixes, 2026-12-10), 477a8e0 (LKST-16)
  and 3d4e565 (LKST-2 + LKST-7), both 2026-12-08.

## Actions

None.
