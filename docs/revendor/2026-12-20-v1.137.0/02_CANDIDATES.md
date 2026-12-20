# 02 Candidates

Sources: the tag's `CHANGELOG.md` v1.136.0 and v1.137.0 blocks and the `docs/api/` documents of every moved
major (`git -C ../LibKa0s log --oneline v1.135.0..v1.137.0`). The cross-repo run pre-decides what this addon
adopts (`Ka0sAddonsCommonTasks/docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md` section 5, LibKa0sSkinTester,
and section 6 X-n / S-n), so no interview was held (`03_DECISIONS.md`).

## A. Reached the addon on the re-vendor alone (delivered)

- **Scoped repaint** (Skin minor 20, X-3): a skin change paints the shown frames only, a hidden one on its next
  show. The showroom's audit rank 3 (`Skin:Repaint` walking every recorded frame, ~1,630 calls a change) is the
  library half of this; it lands here with no host change.
- **Search box debounce and clear mark** (Widgets 34, WidgetsSearchBox 1, X-2): the showroom's `W.SearchBox`
  specimen now debounces and draws its "x" while it holds text.
- **Feed preview re-snapshot** (FeedPreview 4), **skin picker first open** (OptionsSkinPicker 15,
  OptionsSkinPickerQueue 4: rows on the list's first open), **refresh of hidden pages** (Options 42, stated),
  **font preload stepped from a show** (OptionsScroll 14, OptionsMedia 6), **icon browser search through the
  search box** (IconBrowser 6, IconBrowserSources 2).
- ForeverDB, Verdict and the creature lookups (v1.136.0 / v1.137.0) reach this addon's one specimen lookup
  unchanged; nothing it shows moves.

## B. Host change required (candidates)

| Candidate | Evidence | Files here | Blast radius | Recommendation |
|---|---|---|---|---|
| `Stepper` + `W.LoadingState` for the showroom's sections (audit rank 1, STEP + PARTIAL) | CHANGELOG v1.137.0, Stepper 1 / WidgetsLoading 1 block (LibKa0s#149) | `modules/Showroom.lua` | replaces own build loop | adopt: PL-R-LibKa0sSkinTester |
| `Stepper.WhenIdle` for the first-run skin picker out of `OnEnable` (rank 2, NOSTACK, S-2) | CHANGELOG v1.137.0, X-7 / X-8 blocks | `core/LibKa0sSkinTester.lua` | moves a call | adopt: PL-R-LibKa0sSkinTester |
| `fontPreload = "idle"`, `skinPickerWarm = "idle"` in the Options descriptor (X-7, X-8) | CHANGELOG v1.137.0, OptionsScroll 14 / OptionsSkinPicker 15 blocks | `settings/OptionsSetup.lua` | additive | adopt: PL-R-LibKa0sSkinTester |
| `D:OpenTimer` around opens and transitions, `D:WatchLongFrames(true)`, `{ "timing", D.TimingSection }` (LibKa0s#149) | CHANGELOG v1.137.0, DebugLogTiming 1 block | `core/DebugLogSetup.lua`, `modules/Showroom.lua` | additive | adopt: PL-R-LibKa0sSkinTester |
| `stepReports = true` and `D:CancelReport()` in standDown (X-9) | CHANGELOG v1.137.0, DebugLogDiagnostics 18 block | `core/DebugLogSetup.lua`, the stand-down | additive | adopt: PL-R-LibKa0sSkinTester |
| `perf_budget.lua` scenarios per window (first open, fold, reopen, selector pick) (audit item 5, MEASURE) | CHANGELOG v1.137.0, PL-LK-KIT block | `tests/perf.lua` | additive | adopt: PL-R-LibKa0sSkinTester |
| Search box sample shown with text, so the "x" is covered (audit item 4) | CHANGELOG v1.137.0, WidgetsSearchBox 1 block | `modules/ShowroomControls.lua` | additive | adopt: PL-R-LibKa0sSkinTester |
| `opts.keep` / `O.ViewSwitch` / `O.ForgetTabs` (X-1) | CHANGELOG v1.137.0, OptionsTabbed 4 block | settings page | additive | adopt: PL-R-LibKa0sSkinTester (where a tabbed page qualifies) |
| `W.VirtualList` (X-6) | CHANGELOG v1.137.0, WidgetsVirtualList 1 block | none found: the showroom has no per-data-row list | n/a | deferred, out of scope for this run |
| ForeverDB `ScheduleLoad` / `RequestLoad` (LibKa0s#150) | CHANGELOG v1.137.0, ForeverDBLoad 1 block | the one specimen lookup reads, never loads | n/a | deferred, out of scope for this run |

## C. Whole-module adoption

None new: Stepper is listed under B because the audit already names its use.
