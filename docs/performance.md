# Performance

## The harness is wired

`core/PerfSetup.lua` builds `NS.Perf` from LibKa0s-Perf-1.0. The `perf` verb is registered by the
addon (`settings/Slash.lua`), the capture ring is `LibKa0sSkinTesterPerfDB`, and the harness takes its
`perf` hold on the addon's one latch, so a suspended addon is exactly a stood-down one. It is not a
disabled one: the launcher's Enabled tick and status line, the panel's Master controls row and the
dispatcher's `isEnabled` gate read only the `disabled` hold (`NS.IsDisabled`, `core/LifecycleSetup.lua`), so a
capture still reads *Enabled* everywhere. The feature verbs refuse with the capture line, through the
dispatcher's second gate, `isPerfHeld` (`settings/Slash.lua`).

## Buckets

| Key | Within | What it times | Where |
|---|---|---|---|
| `build` | — | The showroom's first build: the window and the sections in the first view; the rest are built a step a frame afterwards, outside the bracket | `modules/Showroom.lua` `build()` |
| `repaint` | — | One skin change as the showroom sees it, from the library's `OnLooksChanged`: the selector, the footer and the redraw (`R.OnRedraw`) of each section in view; one scrolled out of view runs its redraw later, outside the bracket | `modules/Showroom.lua` |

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
| `skinRepaint` | `NS.ApplySkinChoice` alternating two skins with the window open, the `repaint` path | Pinned at 256860 bytes and 1303 API calls under the Retail kit profile, and at 256860 bytes and 1330 API calls under `KA0S_KIT_CLIENT=forever`, measured 2026-12-31 at 1303 calls and 256049.1 bytes (Retail) and 1329.5 calls and 256833.1 bytes (Forever): the four samples accepted that day (the figure box, the folded title bars, the addon-block tooltip and the text colors) add 35 calls and about 11 KB per switch. Before that pinned at 245740 bytes and 1268 API calls under the Retail kit profile, and at 245740 bytes and 1295 API calls under `KA0S_KIT_CLIENT=forever`, measured 2026-12-31 (the save box samples, LibKa0s v1.151.1) at 1268 calls and 244929.1 bytes (Retail) and 1294.5 calls and 245713.1 bytes (Forever): the Controls section's four save boxes add 84 calls and about 9.8 KB per switch, and the re-vendor alone moved nothing. Before that pinned at 235840 bytes and 1184 API calls under the Retail kit profile, and at 235840 bytes and 1211 API calls under `KA0S_KIT_CLIENT=forever`, measured 2026-12-22 (IR-RV-LibKa0sSkinTester) at 1184 calls and 235038.0 bytes (Retail) and 1210.5 calls and 235822.0 bytes (Forever): the LibKa0s v1.138.0 re-vendor added +960 bytes (Retail) and +992 (Forever) per switch, all of it SkinPaintExtras minor 20 (bisected in a scratch copy), calls unmoved. Before that pinned at 234850 bytes and 1184 API calls under the Retail kit profile, and at 234850 bytes and 1211 API calls under `KA0S_KIT_CLIENT=forever`, measured 2026-12-20 (PL-R-LibKa0sSkinTester F3) at 1184 calls and 234078.0 bytes (Retail) and 1210.5 calls and 234830.0 bytes (Forever): each section's redraw is keyed by its section and only marked owed while that section is out of view (THE CULL, below), -409 calls and -22626 bytes. This mock's `IsVisible` reads a frame's own flag, so the library's walk is unmoved here; `selectorPickInView` reads it the client's way. Before that pinned at 256730 bytes and 1593 API calls under the Retail kit profile, and at 256730 bytes and 1619 API calls under `KA0S_KIT_CLIENT=forever`, measured 2026-12-20 (PL-R-LibKa0sSkinTester) at 1593 calls and 256709.6 bytes (Retail) and 1618.5 calls and 256709.3 bytes (Forever): the LibKa0s v1.137.0 re-vendor cut -46 calls and -11079 bytes per switch (Skin minor 20 repaints only shown frames, marking hidden ones pending until they show; the Feed preview row re-snapshots once per paint), and the filled SearchBox sample on Controls added +8 calls and +1112 bytes. Before that pinned at 266700 bytes and 1631 API calls under the Retail kit profile, and at 266700 bytes and 1657 API calls under `KA0S_KIT_CLIENT=forever`, measured 2026-12-14 (MIN-ST) at 1631 calls and 266676.4 bytes (Retail) and 1656.5 calls and 266676.4 bytes (Forever): +2 calls and +464 bytes per switch on both profiles, the two new stock minimize marks (the showroom's title strip and the Library widgets header-mark sample) repainted by the skin's Header like every other mark. The LibKa0s v1.133.0 re-vendor before them left the figures unmoved. Before that pinned at 266230 bytes and 1629 API calls under the Retail kit profile, and at 266230 bytes and 1655 API calls under `KA0S_KIT_CLIENT=forever`, measured 2026-12-08 (RV-LibKa0sSkinTester + LKST-21) at LibKa0s v1.129.0: 1629 calls and 266213.0 bytes (Retail), 1654.5 calls and 266212.7 bytes (Forever), +5 calls and +1408 bytes on both profiles, all of it the Library widgets toast row repainted through the newer Feed files (a scratch copy with the v1.124.1 Feed files put back measures the LKST-4 figures exactly). Before that pinned at 264830 bytes and 1624 API calls under the Retail kit profile, and at 264830 bytes and 1650 API calls under `KA0S_KIT_CLIENT=forever` (measured 1649.5 calls and 264805.6 bytes, 2026-12-08, LKST-9: the same bytes, and 25.5 more calls per switch from the vendored library's repaint under the Forever client globals; `tests/perf.lua` keys the ceiling by profile). The Retail figures were measured 2026-12-08 (LKST-4) at LibKa0s v1.124.1: the Faces and widths section reads its width rows from a cache stamped with the LibSharedMedia font set instead of re-measuring every skin and role on each change (-10144 bytes, no calls). Before that pinned at 274970 bytes and 1624 API calls, measured 2026-12-01 (ST-HB) at LibKa0s v1.124.0, after the Library widgets header-mark sample (+5 calls, +1384 bytes: its bar's TitleBar paint and its marks' replay). Before that pinned at 273590 bytes and 1619 API calls, measured 2026-12-01 (ST-FEED) at LibKa0s v1.124.0: the v1.124.0 re-vendor (+14 calls, +1592 bytes) and the Library widgets toast row, repainted whole through `Feed.PreviewRow` on every change (+146 calls, +19728 bytes). Before that pinned at 252260 bytes and 1459 API calls, measured 2026-11-21 (FU-ST-PERF) at LibKa0s v1.109.0, after the V89A-ST cascade sample, the AD-89/AD-86 footer and title marks, the v1.107.0 re-vendor and SD-SK-ST's skin text colors (+27 Set calls, no bytes) raised it from R6-AT's 249640 and 1415 (each step listed in `tests/perf.lua`); re-pin with the reason beside it in `tests/perf.lua` after a re-vendor or a new sample |
| `selectorPickInView` | `NS.Selector.Pick` alternating two skins (the card click, the SV write included), with `IsVisible` answered the client's way (a hidden ancestor hides) | Pinned at 186960 bytes and 926 API calls (Retail) and 963 (Forever), measured 2026-12-31 at 926 / 186148.8 and 963 / 186932.8, the same four samples. Before that pinned at 180290 bytes and 911 API calls (Retail) and 948 (Forever), measured 2026-12-31 at 911 / 179484.8 and 948 / 180268.8, the same four save boxes. Before that pinned at 170530 bytes and 827 API calls (Retail) and 864 (Forever), measured 2026-12-22 (IR-RV-LibKa0sSkinTester, the LibKa0s v1.138.0 re-vendor) at 827 / 169724.8 and 864 / 170508.8, +960 and +992 bytes from SkinPaintExtras minor 20. Before that pinned at 169540 bytes, measured 2026-12-20 (PL-R-LibKa0sSkinTester F3) at 827 / 168764.8 and 864 / 169516.8. Before THE CULL it measured 1593 / 256704.2 and 1618.5 / 256704.2, every section repainted |
| `applyScale`, `applyAlpha` | `NS.Showroom.ApplyWindowSettings` after a slider write | 24 bytes and at most 2 API calls (`SetScale`, `SetAlpha`). The fold is laid only for a window that is or was folded, so an expanded showroom costs nothing more (MIN-ST) |

The one-off build is not measured in this table (it runs once per session, before the first scenario); the frame-budget checks below measure it on fresh instances.

### Frame budgets (performance-§13)

The same runner then makes 29 checks through the kit's `tests/_kit/perf_budget.lua`, one `budget:` line
each, and exits 1 on any breach. Wall clock (the largest iteration) is held to the owner's budgets times
the kit's machine factor (2): a first open 50 ms, a transition, repaint or other frame 16 ms. The
deterministic figures are held strictly to the runner's `BUDGET_CEIL` table: bytes allocated (the
collector stopped), client API calls (`PB.countCalls` over the mock's globals), frames created, AceGUI
widgets acquired and, for a report, the lines written. The ceilings are the figures measured on
2026-12-20 on both kit profiles, the larger of the two, plus about 2%; a row re-measured since says when and
why beside the table.

| Group | Checks |
|---|---|
| The showroom | `showroomReopen`, `reopenPendingRedraw` (a skin change while hidden, then the open that runs the redraw), `foldDown`, `foldUp`, `masterScale`, `masterAlpha`, `scrollWheel`, `sampleTabClick` (the Chrome section's tabs), `saveBoxGreenAgain` (the "just saved" save box sample saving again, every two seconds while it is on screen) |
| The showroom's first open (F1), on a fresh instance each iteration | `showroomFirstOpen` (the first view's sections), `showroomSectionsStepped` (the rest, one section a step, a `step` check against the 5 ms step budget) |
| The first-run login (F2), on a fresh profile | `firstRunPickerEnable` (OnEnable: no picker, no showroom), `firstRunIdlePicker` (the idle job that shows both) |
| The skin change (F3), `IsVisible` answered the client's way | `selectorPick` (a card click through `NS.Selector.Pick`), `scrollRevealAfterPick` (the culled sections painting as they scroll in) |
| Library windows the addon configures | `debugConsoleFirstOpen`, `debugConsoleReopen`, `skinPickerReopen` (`/st skin`) |
| Settings pages (library-composed) | `landingPageFirstOpen`, `generalPageFirstOpen`, `generalPageReshow`, `generalTabMastercontrols`, `generalTabWindow`, `generalTabSkin`, `generalTabKeybindings` |
| Report verbs | `reportWidths` (`/st widths`), `reportDiagnostics`, `reportList`, `reportProfileList` |

The addon has no test or sim mode, so it has no mode-start check. The three rows the perf audit
(Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md`, SkinTester ranks 1-3) marks over
budget in the client are checked with their fixes. Both columns are the 2026-12-20 measurements; the
samples added since have raised the counts, and `BUDGET_CEIL` and the scenario table above carry today's:

| Row | Before (offline, Retail) | After (offline, Retail; Forever alike within a few frames) |
|---|---|---|
| First open (F1) | 345 frames, 1101 client calls, 11.0 MB, 15.9-22.4 ms, every section at once | `showroomFirstOpen` 114 frames, 250 calls, 3.6 MB, 6-7 ms; then `showroomSectionsStepped` 10 steps, largest 2.5-4.9 ms |
| First-run login (F2) | OnEnable 92 frames, 226 calls, 3.3 MB, 6.7 ms (picker and showroom in the login frame) | `firstRunPickerEnable` 9 frames, 22 calls, 0.17 MB, 0.5 ms; `firstRunIdlePicker` 134 frames, 9-12 ms, in a timer's frame |
| Skin change (F3) | `selectorPickInView` 1593 widget calls, 256.7 KB; `selectorPick` 881 client calls, 261.7 KB | 827 widget calls, 168.8 KB; 307 client calls, 176.4 KB, 4.9-7.8 ms |

#### First view first (F1)

The open builds the chrome, the selector and the sections whose top lies in the first view (the fixed
window's arithmetic: 640 less the title bar, footer, gutters and selector, about 474 px): today Window
chrome and Controls. Every other section gets its holder and title with the library's `W.LoadingState`
("Loading...") at a 40 px placeholder, and `LibKa0s-Stepper-1.0` builds them in order, one a frame
(combat `run`, the lifecycle latch, canceled at the stand-down and on every close, Escape included, and resumed by the next open), re-laying
the stack as each lands. Where no stepper can arm (no `C_Timer.NewTimer`, as this repo's mock) the rest
builds at once. One section is one step; the largest measures 2.5-4.9 ms
offline against the 5 ms step budget. The offline check passes under the raw budget, but the audit's
offline-to-client ratio for this build is about 2.4x, so the heaviest steps (Library widgets, Values)
may run past 5 ms in the client. Neither check below catches a step of 5-10 ms: the offline
`showroomSectionsStepped` limit carries the runner's factor of 2 (10 ms), and the stepper's own TIMING
line names only a step over twice the budget. The check is an in-game perf capture
(`/dev-copilot:wow-perf-analysis`) of `/st show` after `/reload`; if a step reads over 5 ms there, the
next move is to split that section's build into two steps. Open, for the owner: this is not a ratified
deviation (docs/ARCHITECTURE.md, Documented deviations), only a measurement owed.

#### The first-run picker at the idle moment (F2)

`NS.QueueSkinPicker` (OnEnable) queues the first-run picker on the Stepper's idle queue: about five
seconds after `PLAYER_ENTERING_WORLD`, out of combat, once a session. A seen profile or a disabled addon
queues nothing. Nothing else runs in the PLAYER_LOGIN, PLAYER_ENTERING_WORLD or PLAYER_REGEN_ENABLED
frames: the addon registers no game event and runs no SavedVariables timer.

#### THE CULL (F3)

A scroll frame clips but does not hide, so the showroom hides each section holder wholly outside the
view (16 px slack) and shows it as it scrolls in. The library (Skin minor 20) then repaints only the
sections on screen and paints the rest once, on their show; each section's `R.OnRedraw(fn, key)` is
owed while its section is out of view and runs once as it scrolls in. `R.SetCull(false)` turns it off
(the headless suites that read a lower section after a switch use it).

#### Not done: the debounce of rapid flips

The audit's F3 also proposed debouncing rapid Source or skin flips so only the last repaints. It is
not built. Each card click and each dropdown choice is its own frame, and `NS.Selector.Pick` answers
"changed" synchronously to its callers; a timer between the click and the repaint would delay every
click to save work only on a second click inside the delay. With the cull a change costs what the view
shows (the table above). Re-check if an in-game capture shows a skin change over 16 ms.

#### Large data

None (performance-§14): no LoadOnDemand dependency, no `LoadAddOn`, no ForeverDB or Questie use, no
embedded data file, and the one SavedVariables walk is a one-time schema migration. `/st diagnostics`
lists the timed opens (the timing section); there is no load line to show. The kit's
`test_foreverdb_loads` suite runs in `tests/run.lua`.

## In-game captures

The standing store is [`perf-analysis/`](./perf-analysis/README.md). None has been taken yet.
