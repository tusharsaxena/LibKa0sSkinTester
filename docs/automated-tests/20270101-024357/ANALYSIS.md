# Analysis — 20270101-024357

- **Addon:** LibKa0sSkinTester 2.2.0 → 2.3.0 (release run, `--release 2.3.0`)
- **Verdict:** green
- **Commit:** e3b4cd16661bbcf25c8666e98048f65b2fae8eb5 (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-114613 (the 2.2.0 release run)

## Headline

All four suites pass under Retail, the headless suite passes under Forever too, and the release gate holds.
The addon grew by 72 test cases and one frame-budget check, and the two test files that owed a fix since
2.2.0 are split. A skin switch now does about 9% more work, all of it from new showroom samples. Nothing here
needs action.

## Release gate

**RELEASE GATE PASSED** for 2.3.0, judged from [`manifest.json`](manifest.json) (the Forever row from its own run).

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 97 files |
| Tests | PASS | 0 failed of 1130 |
| Perf | PASS | 5 scenarios, budgets 29/29 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 14 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |
| Forever tests | PASS | 1129 passed, 0 failed, 1 skipped, 1130 total |

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-114613 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 97 files | [`lint.txt`](lint.txt) | 90 → 97 files, still 0/0 |
| tests | pass | 1129 passed, 1 skipped, 0 failed, 1130 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 1057 → 1129 passed (+72); the one skip remains |
| perf | pass | 5 scenarios, budgets 29/29 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 28 → 29 checks, 0 over; `saveBoxGreenAgain` is new |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +1187, functions +221; averages level or lower |

| Metric | Value |
|---|---|
| Total NLOC | 16638 |
| Functions | 2387 |
| Avg NLOC / function | 6.5 |
| Avg CCN | 2.0 |
| Max CCN | 14 |
| Avg tokens / function | 55.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 0 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The skipped case is `diagnostics contract: an addon that opts out lands the report and leaves logging off`. It
does not apply: this addon keeps the default, and the case above it in [`tests.txt`](tests.txt) covers that.

The Forever run was made beside this bundle, on the same commit, with `KA0S_KIT_CLIENT=forever lua tests/run.lua`.
It writes no artifact.

## What moved

- **Tests, 1058 → 1130 cases.** New suites cover the debug trace (`test_debug_showroom.lua`,
  `test_debug_skin.lua`), the new samples (`test_showroom_samples.lua`) and the save box
  (`test_showroom_savebox.lua`). `test_skin_switch.lua` went from 251 to 265 cases.
- **Lint** covers seven more files and is still clean.
- **Perf: more work per skin switch.** `skinRepaint` went from 1184 to 1303 API calls and from 235038 to 256049
  bytes; `selectorPickInView` from 827 to 926 calls and from 169725 to 186149 bytes. `showroomFirstOpen` went from
  250 to 411 calls and from 114 to 134 frames. The notes in `tests/perf.lua` trace this to the save boxes, the
  figure box, the folded title bars, the tooltip block and the text colors. Their ceilings were raised with those
  samples, so 29/29 is against the new ceilings, not those of 2.2.0.
- **Perf: time.** The largest window is `firstRunIdlePicker` at 8.489 ms against 100 ms, and the stepped build is
  2.336 ms against 10 ms. Most times are lower than in the previous run while the counts are higher, so read that as
  a quieter machine and not as a faster addon. The mocks understate a frame's cost; the frame, widget, byte and API
  counts are what each check holds.
- **Complexity:** the addon is larger, not denser. Avg NLOC fell from 6.6 to 6.5 and avg tokens from 56.6 to 55.8;
  avg CCN (2.0) and max CCN (14) did not move.

## Complexity watch list

**Functions**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files**

| Band | File | LOC | Disposition |
|---|---|---|---|

None. `tests/test_libka0s.lua` (1087) and `tests/test_showroom.lua` (1133) were here for three release runs, and the
2.2.0 analysis said a fix was owed. Both were split by topic in `3c49f27` and have left the band.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. From `docs/test-sim/2026-12-31-3/`, made for this release
  and still held for this tree
- **Files reviewed:** the showroom, which is the addon's one display (`modules/Showroom*.lua`), with
  `core/LibKa0sSkinTester.lua`, `core/LifecycleSetup.lua`, `settings/OptionsSetup.lua` and `LibKa0sSkinTester.toc`;
  simulator: none; suites: `tests/test_showroom*.lua`, `tests/test_disabled.lua`, `tests/test_profiles.lua`. That bundle
  builds on the inventories of `2026-12-30`, `2026-12-31` and `2026-12-31-2`, so the list covers all four
- **Commits since 2.2.0-release touching them:** 18
- **Note:** the last look found nothing to fix, and no row is left for later. Earlier looks of this same release added
  three samples: `23adbd7` (folded title bars), `0db7961` (tooltip block) and `dd3b208` (text colors). The addon has no
  test mode, which is a ratified row in `docs/ARCHITECTURE.md`, *Documented deviations*.

## Actions

None.
