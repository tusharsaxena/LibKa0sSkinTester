# 03 Decisions

Pre-decided by the cross-repo run, not interviewed: the sweep's `01_SPEC.md` §6 (Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/`) mandates LKST-17, and its owner ruling sends the lead's other calls through
the rule "adopt a candidate when it retires host code or a deviation, carries no behavior regression and is
testable headlessly". Per that ruling (and LibKa0s LKA-1), declines are recorded in the run's register
(`plan-data/declines/LibKa0sSkinTester.md`, collated into the run's `DECLINES.md`), never as GitHub issues.

| # | Candidate | Decision | Why | Record |
|---|---|---|---|---|
| B1 | `O.CreateMediaPicker` | **adopt** | Mandated (LKST-17); retires two internal `__` calls | commit `3e5dd4e` |
| B2 | `Core.PixelStop` / `Footer` `pixelStopAt` | decline | Retires no host code; the showroom has no foreign ancestor | declines register row 1 |
| B3 | `place.width` | decline | Not a place host | row 2 |
| B4 | `gapBelow` / `gapAbove` | decline | No site (issue-LK-127: clean) | row 3 |
| B5 | function tooltips | decline | Static tooltips only | row 4 |
| B6 | `O.SkinNoticeArm` | decline | No `NOTICE_RETRY` | row 5 |
| B7 | Slash `isPerfHeld` | decline | Retires nothing; behavior change | row 6 |
| B8 | DebugLog `unchangedSuffix` | decline | No counted caller | row 7 |
| B9 | `Skin.Escape` | decline | No host escape helper | row 8 |
| C1 | Export | decline | No table view | row 9 |
| B10 | Feed strata and style options | decline | New capability only | row 10 |
| B11 | WidgetsHeader rest tint | decline | New capability only | row 11 |
| C2 | IconBrowser | decline | Not consumed | row 12 |
| C3 | Sim | decline | Not consumed | row 13 |
| C4 | Recipes, ForeverDB | decline | Not consumed | row 14 |
| B12 | kit 72 hook recorder | decline | Retires no test helper | row 15 |
