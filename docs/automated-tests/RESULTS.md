# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261226-114613`](20261226-114613/) | `15ea26b` | clean | 2.1.0 → 2.2.0 | 0/0 | 90 | 1057/1/1058 | pass (budgets 28/28) | 15451 | 2166 | 6.6 | 2.0 | 14 | 0 | **green** |
| [`20261217-221938`](20261217-221938/) | `1dc3ff9` | clean | 2.0.0 → 2.1.0 | 0/0 | 89 | 1024/1/1025 | pass | 14569 | 2012 | 6.8 | 2.0 | 14 | 0 | **green** |
| [`20261210-233424`](20261210-233424/) | `502c6b0` | clean | 0.1.0 → 2.0.0 | 0/0 | 86 | 995/1/996 | pass | 14003 | 1937 | 6.7 | 2.0 | 14 | 0 | **green** |
| [`20261104-044542`](20261104-044542/) | `9c3debb` | clean | 0.1.0 | 0/0 | 83 | 886/1/887 | pass | 12430 | 1741 | 6.6 | 2.0 | 14 | 0 | **green** |
| [`20261104-042203`](20261104-042203/) | `2b336b3` | clean | 0.1.0 | 0/0 | 83 | 886/1/887 | fail | 12430 | 1741 | 6.6 | 2.0 | 14 | 0 | **amber** |
| [`20261102-023745`](20261102-023745/) | `3e5a661` | clean | 0.1.0 | 0/0 | 81 | 860/1/861 | pass | 12034 | 1683 | 6.6 | 2.0 | 14 | 0 | **green** |
| [`20261102-004124`](20261102-004124/) | `21540ee` | clean | 0.1.0 | 0/0 | 81 | 859/1/860 | fail | 12038 | 1683 | 6.6 | 2.0 | 14 | 0 | **amber** |
| [`20261101-201525`](20261101-201525/) | `d143651` | clean | 0.1.0 | 0/0 | 81 | 858/1/859 | pass | 12002 | 1678 | 6.6 | 2.0 | 14 | 0 | **green** |
| [`20261101-143746`](20261101-143746/) | `77b89c9` | clean | 0.1.0 | 0/0 | 80 | 631/1/632 | pass | 11797 | 1650 | 6.6 | 2.0 | 14 | 0 | **green** |
| [`20261101-143611`](20261101-143611/) | `75113a3` | clean | 0.1.0 | 0/0 | 80 | 631/1/632 | fail | 11795 | 1650 | 6.6 | 2.0 | 14 | 0 | **amber** |
| [`20261101-025306`](20261101-025306/) | `7d93f9a` | clean | 0.1.0 | 0/0 | 80 | 616/1/617 | fail | 11412 | 1608 | 6.5 | 2.0 | 14 | 0 | **amber** |
| [`20261101-000749`](20261101-000749/) | `7c77443` | clean | 0.1.0 | 0/0 | 79 | 606/1/607 | pass | 11122 | 1566 | 6.5 | 2.0 | 14 | 0 | **green** |
| [`20261031-211703`](20261031-211703/) | `a55ccfa` | clean | 0.1.0 | 0/0 | 79 | 606/1/607 | pass | 11112 | 1565 | 6.5 | 2.0 | 14 | 0 | **green** |
| [`20261031-202019`](20261031-202019/) | `1fab9f1` | clean | 0.1.0 | 0/0 | 79 | 605/1/606 | fail | 11088 | 1563 | 6.5 | 2.0 | 14 | 0 | **amber** |
| [`20261026-163042`](20261026-163042/) | `50bf43b` | clean | 0.1.0 | 0/0 | 53 | 455/1/456 | pass | 7288 | 1082 | 6.2 | 1.9 | 13 | 0 | **green** |

## Test suite

**1058 cases** — 1057 passed, 0 failed, 1 skipped. The generated inventory
[`20261226-114613/test-cases.md`](20261226-114613/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Moved **1025 → 1058** since the previous run.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 90 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**5 scenarios** from `tests/perf.lua`; the measurements are in
[`20261226-114613/perf.json`](20261226-114613/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `bytes/iter` |
|---|---|---|---|---|
| `showroomToggle` | 2000 | 0.01337 | 2.0 | 64.0 |
| `skinRepaint` | 500 | 6.17244 | 1184.0 | 235038.0 |
| `selectorPickInView` | 500 | 4.47730 | 827.0 | 169724.8 |
| `applyScale` | 2000 | 0.00620 | 2.0 | 0.0 |
| `applyAlpha` | 2000 | 0.00510 | 2.0 | 0.0 |

**Frame budgets: 28 of 28 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `showroomReopen` | frame | ok | `ms=0.144/32 bytes=64/200 api=0/0 frames=0/0 widgets=0/0` |
| `reopenPendingRedraw` | transition | ok | `ms=3.311/32 bytes=16451/16800 api=6/7 frames=0/0 widgets=0/0` |
| `foldDown` | transition | ok | `ms=0.243/32 bytes=1524/1600 api=0/0 frames=0/0 widgets=0/0` |
| `foldUp` | transition | ok | `ms=0.314/32 bytes=2236/2300 api=0/0 frames=0/0 widgets=0/0` |
| `masterScale` | frame | ok | `ms=0.094/32 bytes=0/200 api=0/0 frames=0/0 widgets=0/0` |
| `masterAlpha` | frame | ok | `ms=0.055/32 bytes=0/200 api=0/0 frames=0/0 widgets=0/0` |
| `scrollWheel` | frame | ok | `ms=0.057/32 bytes=48/200 api=0/0 frames=0/0 widgets=0/0` |
| `sampleTabClick` | transition | ok | `ms=0.585/32 bytes=19803/20200 api=13/14 frames=1/2 widgets=0/0` |
| `showroomFirstOpen` | open | ok | `ms=6.937/100 bytes=3623687/3858600 api=250/255 frames=114/121 widgets=3/4` |
| `showroomSectionsStepped` | step | ok | `ms=4.629/10 bytes=7686199/7820400 api=906/935 steps=10/10 frames=242/247 widgets=2/3` |
| `firstRunPickerEnable` | frame | ok | `ms=0.783/32 bytes=173092/194400 api=22/23 frames=9/10 widgets=0/0` |
| `firstRunIdlePicker` | open | ok | `ms=11.754/100 bytes=4840138/5082500 api=327/334 frames=134/141 widgets=8/9` |
| `selectorPick` | transition | ok | `ms=5.992/32 bytes=177360/180700 api=307/318 frames=0/0 widgets=0/0` |
| `scrollRevealAfterPick` | frame | ok | `ms=2.257/32 bytes=69251/70700 api=96/98 frames=0/0 widgets=0/0` |
| `debugConsoleFirstOpen` | open | ok | `ms=0.892/100 bytes=402815/411200 api=56/58 frames=17/18 widgets=0/0` |
| `debugConsoleReopen` | frame | ok | `ms=0.079/32 bytes=788/900 api=0/0 frames=0/0 widgets=0/0` |
| `skinPickerReopen` | frame | ok | `ms=1.161/32 bytes=353970/359700 api=31/32 frames=0/0 widgets=5/6` |
| `landingPageFirstOpen` | open | ok | `ms=1.497/100 bytes=698812/712500 api=144/147 frames=0/0 widgets=24/25` |
| `generalPageFirstOpen` | open | ok | `ms=1.961/100 bytes=1112800/1133100 api=76/78 frames=8/9 widgets=17/18` |
| `generalPageReshow` | repaint | ok | `ms=0.146/32 bytes=1472/1600 api=9/10 frames=0/0 widgets=0/0` |
| `generalTabMastercontrols` | transition | ok | `ms=1.876/32 bytes=536148/545700 api=51/53 frames=0/0 widgets=15/16` |
| `generalTabWindow` | transition | ok | `ms=1.847/32 bytes=220816/224100 api=33/34 frames=0/0 widgets=7/8` |
| `generalTabSkin` | transition | ok | `ms=4.503/32 bytes=1649289/1682400 api=168/172 frames=1/2 widgets=48/49` |
| `generalTabKeybindings` | transition | ok | `ms=2.183/32 bytes=357109/369000 api=56/58 frames=1/2 widgets=8/9` |
| `reportWidths` | frame | ok | `ms=0.549/32 bytes=22786/23200 api=12/13 frames=0/0 lines=10/11 widgets=0/0` |
| `reportDiagnostics` | frame | ok | `ms=2.415/32 bytes=89529/93800 api=43/45 frames=1/1 lines=32/34 widgets=0/0` |
| `reportList` | frame | ok | `ms=0.336/32 bytes=13147/13500 api=20/21 frames=0/0 lines=20/21 widgets=0/0` |
| `reportProfileList` | frame | ok | `ms=0.369/32 bytes=6796/7000 api=5/6 frames=0/0 lines=4/5 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261226-114613`](20261226-114613/) — **this run's measurement, not its diff.** Max CCN **14** across 2166
functions, **0** of them warned on; 2 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1087 | Accepted: the LibKa0s adoption characterization suite, carried from the scaffold. Split by library major if it nears the cap. Carried forward at the 2.1.0 release run (`20261217-221938`): 1079 → 1081; second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.2.0 release run: third release run in the band (2.0.0, 2.1.0, 2.2.0), owed a fix or a tracked deviation ID before the next release (anti-pattern #53). |
| 1000–1500 (on notice) | `tests/test_showroom.lua` | 1133 | Accepted: case count, not tangle; one case per showroom section. Split by section if it nears the cap. Carried forward at the 2.1.0 release run (`20261217-221938`): 1017 → 1019; it crossed at the 2.0.0 release run, so no longer newly crossed; second release run in the band (2.0.0, 2.1.0). Carried forward at the 2.2.0 release run: third release run in the band (2.0.0, 2.1.0, 2.2.0), owed a fix or a tracked deviation ID before the next release (anti-pattern #53). |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

