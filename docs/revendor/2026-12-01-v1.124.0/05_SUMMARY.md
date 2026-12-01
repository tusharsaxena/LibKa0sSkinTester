# 05 Summary

- Tag moved v1.113.0 -> v1.124.0 (`d77d4858`, pushed), base taken from the CLAUDE.md provenance line. Kit revision
  60 -> 68. 36 files moved a minor or are new (01_DELTA.md, 3c): 21 new files (TooltipBlock, ForeverDB, Verdict
  and 11 secondaries, Feed and 5 secondaries, WidgetsDragPlace, OptionsIconChooser); none removed.
- Span bundle: `docs/revendor/2026-12-01-v1.109.0-v1.113.0/` (four tags: v1.109.0, v1.111.0, v1.112.0, v1.113.0).
  Base correction: none (Step 0 ok).
- Delivered for free (class A): every change in the range is additive (LibKa0s CHANGELOG v1.123.0, *Re-vendor notes
  (REL-01)*); the library's own drawing fixes (Tooltip 2, Widgets 31, WidgetsHeader 3, OptionsTabs 18, Media 14,
  IconBrowser 3, Sim 6, CorePixel 2) reach the showroom on the copy.
- Contract blockers, all fixed in this commit: the kit 68 suite entry `test_toc_paths` in `tests/run.lua`; the 21
  new files in `tests/loader.lua`'s library list, in `LibKa0s.xml` order; the five Options 39 instance members
  (`IconChooser`, `IconChooserLease`, `IconChooserStandDown`, `IconChooserStandUp`, `IconChooserIsStoodDown`)
  added to `tests/test_surface_parity.lua`'s Options exclusion list (no icon chooser call site here, so no stub).
- LibKa0s icons: line kept as written. Prune: kept 14 icon files, removed 5828 undeclared ones; sounds none, removed
  362 sound files. README credits unchanged (Open Iconic still ships). No provenance split, no dead stub mirror.
- Candidates and adoptions are milestone M2 of the run (decided upfront by the owner: ST-FEED, a Feed preview row,
  and ST-HB, a badged HeaderButtons strip). M2 adds `02_CANDIDATES.md`, `03_DECISIONS.md` and
  `04_EXECUTION_PLAN.md` to this bundle.
- Gate: `ka0s-bounded lua tests/run.lua` 948 passed, 0 failed, 1 skipped (retail) and the same with
  `KA0S_KIT_CLIENT=forever`; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 85 files; largest authored file
  1069 lines (cap 1500).

## M2

- Four candidates (`02_CANDIDATES.md`), all adopted (`03_DECISIONS.md`): tooltipplaceor and kitbindmock by the lead
  as clear wins (RV124A-ST), feedpreview and headerbadge by the owner (ST-FEED, ST-HB). No declines, no issues.
- **RV124A-ST.** The Overlays sample tooltip is placed by one `LibKa0s-Tooltip-1.0` `PlaceOr(tip, btn, "body",
  R.Frame(), { comparisons = false })` call; the host's PlaceBeside-else-PlaceAttached-else-attach-above chain and
  its `TIP_GAP` are retired, with the attach-above kept only for no `PlaceOr`. The Keybindings cases pass their
  instance's mock to `Kit.keybindThroughTab` (kit revision 68), and `T.useBindingMock`, which wrote the kit's
  private `__exposedMock`, is gone. Four new cases (PlaceOr is the entry point; Replace re-runs the chain; the no-
  PlaceOr fallback; no suite writes the private field). Gate: 952 passed, 0 failed, 1 skipped under Retail and
  Forever; luacheck 0/0. Smoke: SHOW-65.
- `tests/perf.lua`: skinRepaint stands at 1473 API calls and 253837 bytes per iteration against its pinned 1459 and
  252260. The same figures on `master` (before RV124-ST) and with and without RV124A-ST, so the overrun predates
  this run and is not this item's; the ceiling was left as pinned for the lead to rule on.
