# Performance

## The harness is wired

`core/PerfSetup.lua` builds `NS.Perf` from LibKa0s-Perf-1.0. The `perf` verb is registered by the
addon (`settings/Slash.lua`), the capture ring is `LibKa0sSkinTesterPerfDB`, and the harness takes its
`perf` hold on the addon's one latch, so a suspended addon is exactly a stood-down one. It is not a
disabled one: the launcher's Enabled tick and status line, the panel's Master controls row and the
dispatcher's gate read only the `disabled` hold (`NS.IsDisabled`, `core/LifecycleSetup.lua`), so a
capture still reads *Enabled* everywhere and the feature verbs refuse with the capture line.

## Buckets

| Key | Within | What it times | Where |
|---|---|---|---|
| `build` | — | The showroom's first build: the window and every section | `modules/Showroom.lua` `build()` |
| `repaint` | — | One skin change as the showroom sees it, from the library's `OnLooksChanged`: the selector, the footer and every section's redraw (`R.OnRedraw`) | `modules/Showroom.lua` |

The library's own repaint (`Skin:Repaint`) runs before `OnLooksChanged` fires and is the library's
to measure.

`tests/test_perf_buckets.lua` pins that each bucket is reached by its bracket (performance-§3): it
starts a capture through `/st perf start` and `/st perf measure a`, then reads the library's bucket
table after the first open (`build`, once) and after each skin change with the window shown
(`repaint`, once per change, with a section redraw inside it), and with capture off reads neither.

## The bracket idiom

```lua
local t0 = Perf.on and debugprofilestop()
-- ... work ...
if t0 then Perf.Note("build", debugprofilestop() - t0) end
```

With capture off each bracket costs one upvalue read, one field read and one boolean test
(performance-§2).

## Offline scenarios (`lua tests/perf.lua`)

Outside the green gate (performance-§9), asserting only deterministic quantities: API calls on the
addon's own frames and bytes allocated per iteration, with the collector stopped across the byte
pass so a collection cannot hide allocation. Run through the automated-test runner; its output lands
in that run's bundle.

| Scenario | What it drives | Ceiling |
|---|---|---|
| `showroomToggle` | `NS.Showroom.Toggle` on the built window | The mock's own Show/Hide record plus 24 bytes: the addon allocates nothing |
| `skinRepaint` | `NS.ApplySkinChoice` alternating two skins with the window open, the `repaint` path | Pinned at 256730 bytes and 1593 API calls under the Retail kit profile, and at 256730 bytes and 1619 API calls under `KA0S_KIT_CLIENT=forever`, measured 2026-12-20 (PL-R-LibKa0sSkinTester) at 1593 calls and 256709.6 bytes (Retail) and 1618.5 calls and 256709.3 bytes (Forever): the LibKa0s v1.137.0 re-vendor cut -46 calls and -11079 bytes per switch (Skin minor 20 repaints only shown frames, marking hidden ones pending until they show; the Feed preview row re-snapshots once per paint), and the filled SearchBox sample on Controls added +8 calls and +1112 bytes. Before that pinned at 266700 bytes and 1631 API calls under the Retail kit profile, and at 266700 bytes and 1657 API calls under `KA0S_KIT_CLIENT=forever`, measured 2026-12-14 (MIN-ST) at 1631 calls and 266676.4 bytes (Retail) and 1656.5 calls and 266676.4 bytes (Forever): +2 calls and +464 bytes per switch on both profiles, the two new stock minimize marks (the showroom's title strip and the Library widgets header-mark sample) repainted by the skin's Header like every other mark. The LibKa0s v1.133.0 re-vendor before them left the figures unmoved. Before that pinned at 266230 bytes and 1629 API calls under the Retail kit profile, and at 266230 bytes and 1655 API calls under `KA0S_KIT_CLIENT=forever`, measured 2026-12-08 (RV-LibKa0sSkinTester + LKST-21) at LibKa0s v1.129.0: 1629 calls and 266213.0 bytes (Retail), 1654.5 calls and 266212.7 bytes (Forever), +5 calls and +1408 bytes on both profiles, all of it the Library widgets toast row repainted through the newer Feed files (a scratch copy with the v1.124.1 Feed files put back measures the LKST-4 figures exactly). Before that pinned at 264830 bytes and 1624 API calls under the Retail kit profile, and at 264830 bytes and 1650 API calls under `KA0S_KIT_CLIENT=forever` (measured 1649.5 calls and 264805.6 bytes, 2026-12-08, LKST-9: the same bytes, and 25.5 more calls per switch from the vendored library's repaint under the Forever client globals; `tests/perf.lua` keys the ceiling by profile). The Retail figures were measured 2026-12-08 (LKST-4) at LibKa0s v1.124.1: the Faces and widths section reads its width rows from a cache stamped with the LibSharedMedia font set instead of re-measuring every skin and role on each change (-10144 bytes, no calls). Before that pinned at 274970 bytes and 1624 API calls, measured 2026-12-01 (ST-HB) at LibKa0s v1.124.0, after the Library widgets header-mark sample (+5 calls, +1384 bytes: its bar's TitleBar paint and its marks' replay). Before that pinned at 273590 bytes and 1619 API calls, measured 2026-12-01 (ST-FEED) at LibKa0s v1.124.0: the v1.124.0 re-vendor (+14 calls, +1592 bytes) and the Library widgets toast row, repainted whole through `Feed.PreviewRow` on every change (+146 calls, +19728 bytes). Before that pinned at 252260 bytes and 1459 API calls, measured 2026-11-21 (FU-ST-PERF) at LibKa0s v1.109.0, after the V89A-ST cascade sample, the AD-89/AD-86 footer and title marks, the v1.107.0 re-vendor and SD-SK-ST's skin text colors (+27 Set calls, no bytes) raised it from R6-AT's 249640 and 1415 (each step listed in `tests/perf.lua`); re-pin with the reason beside it in `tests/perf.lua` after a re-vendor or a new sample |
| `applyScale`, `applyAlpha` | `NS.Showroom.ApplyWindowSettings` after a slider write | 24 bytes and at most 2 API calls (`SetScale`, `SetAlpha`). The fold is laid only for a window that is or was folded, so an expanded showroom costs nothing more (MIN-ST) |

The one-off build is not measured: it runs once per session, before the first scenario.

### Frame budgets (performance-§13)

The same runner then makes 22 checks through the kit's `tests/_kit/perf_budget.lua`, one `budget:` line
each, and exits 1 on any breach. Wall clock (the largest iteration) is held to the owner's budgets times
the kit's machine factor (2): a first open 50 ms, a transition, repaint or other frame 16 ms. The
deterministic figures are held strictly to the runner's `BUDGET_CEIL` table: bytes allocated (the
collector stopped), client API calls (`PB.countCalls` over the mock's globals), frames created, AceGUI
widgets acquired and, for a report, the lines written. The ceilings are the figures measured on
2026-12-20 on both kit profiles, the larger of the two, plus about 2%.

| Group | Checks |
|---|---|
| The showroom | `showroomReopen`, `reopenPendingRedraw` (a skin change while hidden, then the open that runs the redraw), `foldDown`, `foldUp`, `masterScale`, `masterAlpha`, `scrollWheel`, `sampleTabClick` (the Chrome section's tabs) |
| Library windows the addon configures | `debugConsoleFirstOpen`, `debugConsoleReopen`, `skinPickerReopen` (`/st skin`) |
| Settings pages (library-composed) | `landingPageFirstOpen`, `generalPageFirstOpen`, `generalPageReshow`, `generalTabMastercontrols`, `generalTabWindow`, `generalTabSkin`, `generalTabKeybindings` |
| Report verbs | `reportWidths` (`/st widths`), `reportDiagnostics`, `reportList`, `reportProfileList` |

The addon has no test or sim mode and nothing stepped, so it has no mode-start and no stepped check.
Three rows the perf audit (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`) marks over budget
in the client are not checked yet. They are added together with their fixes: the showroom's first open,
the first-run picker building the showroom inside `OnEnable`, and the skin change through
`Selector.Pick`. Until then `skinRepaint` keeps the skin change's pins.

## In-game captures

The standing store is [`perf-analysis/`](./perf-analysis/README.md). None has been taken yet.
