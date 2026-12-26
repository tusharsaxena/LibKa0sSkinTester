# Test and sim re-look, 2026-12-26 — 01 Inventory

`/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0), Phase 1. Repo `LibKa0sSkinTester`, branch
`feat/2026-12-26-release`, HEAD `840a7ef`. Read-only on addon code. Files 01 to 03 freeze at approval.

- **Why now.** The owner, 2026-12-26: "regenerate test/sim mode data for all addons in the roster",
  ahead of a release of every addon.
- **Focus area:** what changed since `2.1.0-release` (`69a5286`, 2026-12-17), from `git log` over
  `core/ modules/ settings/ ui/`, plus what the library delivered by re-vendor (v1.136.0 to v1.142.0),
  because every section of the showroom is a specimen of the library's paint:

  | Change | Commits | Specimen effect | Covered by |
  |---|---|---|---|
  | Search boxes on the library's clear mark (LibKa0s#148) | `d82adde` | a second SearchBox sample holding text, its clear mark shown (`modules/ShowroomControls.lua:224`) | `tests/test_showroom.lua:1035`; SHOW-79 |
  | STEP+PARTIAL: the first view built at once, the rest stepped behind `W.LoadingState` | `5d6e455` | none on a specimen; the showroom's own chrome shows a loading state for a moment | SHOW-80; the stepped-build cases |
  | CULL: a skin change repaints only the sections in view | `25fb5b9` | every specimen still repaints, the lower ones as they scroll in | SHOW-81, SHOW-82 |
  | Timing section and long-frame watch | `62200d0` | none (diagnostics) | n/a |
  | Icon art cropped 0.08 through the library | `ee42e0b` | every icon specimen | SHOW-83, SHOW-84 |
  | Header titles bounded against their controls (LibKa0s#140, re-vendor v1.138.0) | `07b19c3` | the header-strip specimens | SHOW-85 |
  | Window titles read "Skin Tester" | `6dd463c` | the showroom title | the window titles run's rows |
  | Re-vendors v1.137.0, v1.138.0, v1.139.0 (and the newer tags through v1.142.0 in this run's provenance) | `3173972`, `07b19c3`, `34e659d` | the library's paint: see 1.1 below | — |

- **Standard:** v2.142.0 (2026-12-26), from the sibling `../WowAddonStandards` checkout, clean, HEAD
  `10ff37b` = `git ls-remote origin master`. Sections read: `preview-mode` (whole), and through the
  Sections list `options-ui`, `launcher`, `slash-commands`, `skinning`, `standalone-windows`,
  `frame-layering`, `testing`, `documentation`.
- **LibKa0s:** v1.142.0 (`CLAUDE.md:42`). This addon is **not a `LibKa0s-Sim-1.0` consumer**: no file
  outside `libs/` and `tests/` calls it, so the Sim document's host contract binds nothing here.
- **Clients:** `retail+forever` (`roster_clients.py`); TOC `## Interface: 120107, 16001`.
- **Documented deviations** (`docs/ARCHITECTURE.md`): no row about the preview, test mode or a
  simulator. The "no test mode, no simulator" stance is still prose in `docs/settings-panel.md` (the
  2026-12-14 bundle's TS-8, deferred).
- **Earlier answers:** the release answer `docs/automated-tests/20261217-221938/ANALYSIS.md` →
  `## Preview and simulation data`: **Refreshed**, citing the 2026-12-14 bundle. The 2026-12-16
  pre-release run recorded this addon as "no test mode/sim" and wrote no bundle. The 2026-12-14 bundle
  executed TS-1 to TS-6 and deferred TS-7 and TS-8.

## 1.1 What the addon draws (focus rows)

The addon is a developer showroom: every element in the window is a sample by design, and it draws no
live game data. Its "placeholder data" is the specimen set: one specimen per painted piece of the
library, under the skin worn. The focus rows are the library surfaces that moved since the 2026-12-14
re-look (vendored v1.133.0 then) and what this release changed in the showroom.

| # | Feature or state | Where | Library since 2026-12-14 |
|---|---|---|---|
| R1 | SearchBox empty with its hint; SearchBox with text and the clear mark | `modules/ShowroomControls.lua:217`, `:224` | WidgetsSearchBox 1 and 2 (v1.137.0, v1.139.1) |
| R2 | The first open: the view in sight built at once, the rest behind the library's loading state | `modules/Showroom.lua:359`, `:525` | Stepper, `W.LoadingState` (v1.137.0) |
| R3 | A skin change repaints the sections in view, the rest as they scroll in | `modules/Showroom.lua` (CULL) | Skin paint generation (v1.137.0) |
| R4 | Icon specimens cropped 0.08 (`W.IconText`, `S.IconBorder`, `S.SquareIcon`, the feed row's icon) | Overlays, Widgets sections | CoreIcon 1, SkinPaintControls 22, Widgets 35, FeedRow 9 (v1.138.0) |
| R5 | Header-strip specimens with their titles bounded against the marks | `modules/ShowroomWidgets.lua:309-332` | SkinPaintTitle 1, WidgetsHeader 8 (v1.138.0) |
| R6 | **The fold's mode word** (a folded window's marker), now drawn in the title's font role | no specimen: the Overlays `TestStrip` specimen shows the expanded strip only (`modules/ShowroomOverlays.lua:118`) | WidgetsHeader 8 (v1.138.0): `S.Font(fs, "title")`, `marker.font` |
| R7 | **A tooltip block with line roles and a heading band** (`gtip.subtle`, `gtip.footer`, `gtip.emphasis`, `sem.info`, `list.header.bg`) | no specimen: the Overlays tooltip is a hand-built frame with two lines (`modules/ShowroomOverlays.lua:29-41`); the tokens show as swatches in Values (`modules/ShowroomValues.lua:243`) and the list header in Lists (`modules/ShowroomLists.lua:20`) | TooltipBlockRoles 1, 2 (v1.138.0, v1.139.0) |
| R8 | The toast row (`Feed.PreviewRow`) | `modules/ShowroomWidgets.lua:347-361` | FeedRow 9 crop; Feed 6 opacity (v1.142.0, a container `layout.alpha`) |
| R9 | The pooled reorder list's kinds, headings and heights | no specimen | WidgetsReorder 9, WidgetsReorderPool 2 (v1.139.0) |
| R10 | The export window's chat rows and host rows | no specimen (the CopyWindow specimen is the plain copy window, `modules/ShowroomWidgets.lua:225`) | ExportWindow 3, 4 (v1.139.0) |
| R11 | The call-out's, toast's and waypoint arrow's opacity, the call-out's tag scale and fade | no call-out, toast or arrow specimen | Callout 9, Toast 6, WaypointArrow 6 (v1.142.0) |

States walked: **amount** (R1 empty and filled; R2 the first view against the rest), **values** (n/a,
no game values), **variety** (every skin the picker offers, on each row), **time** (R2 the stepped
build, R3 the lazy repaint), **mode** (no test mode, no simulator, folded and expanded showroom: the
2026-12-14 bundle), **client** (both; no client gate on any row), **combat** (the showroom has no
secure child; no row reads a secret).

**Event-driven features:** none. The addon registers no game event (the `slash-commands-§7`
deviation row); every state is the player's click, a verb, a profile event or a skin change.

## 1.2 Inventory of test and sim data

Discovery (the name pattern and the switch/builder `git grep`, outside `libs/`, `tests/_kit/` and
`docs/`) finds the same as on 2026-12-14: no test-mode data set and no simulator.

- **A. Test mode.** None. `tests/test_settings.lua:657` pins "no Test mode"; `tests/test_launcher.lua:449`
  pins no `isTestMode`. `docs/settings-panel.md` states why (the showroom is a window the player opens,
  not a positionable display).
- **B. Unlock preview.** None (no lock; the `standalone-windows` lock-mark deviation row).
- **C. Simulator.** None. No Sim mode box (PANEL-19).
- **D. One-shot previews and showcases.** The showroom itself, every section painted through
  `R.Paint`; the skin picker's preview mode `"window"` (`settings/Panel.lua`, `PICKER_SPEC.preview`).
  Specimens touched by the focus: R1, R4, R5, R8 (present); R6, R7, R9, R10, R11 (absent).
  The Overlays `TestStrip` specimen (`modules/ShowroomOverlays.lua:119`, "Test mode: the data below is
  not real") is a specimen of the library's strip, not a marker of a mode.
- **E. Sample people.** None drawn. `tests/test_sample_names.lua` guards that no `Sample*`/`Mock*` person
  literal lives outside `tests/` (`:81`) and that the open showroom never draws the real name.
- **F. Suites.** `tests/test_showroom.lua:1035` (the SearchBox pair); the stepped-build and cull cases
  (PL-R-ST); `tests/test_showroom_coverage.lua` (every schema token drawn somewhere, so a new token in
  the vendored schema turns it red: green at v1.142.0); `tests/test_showroom_fold.lua`,
  `tests/test_skin_picker_preview.lua` (2026-12-14). No case asserts a specimen per library widget.
- **G. Smoke rows.** SHOW-79 to SHOW-85 (this release's changes), SHOW-86 (the Source dropdown, not
  run). The 2026-12-14 rows PICKER-28, FOREVER-14, SHOW-72, SHOW-73 are in the sheet.
- **H. Docs.** README; `docs/module-map.md`; `docs/settings-panel.md` (the no-test-mode stance and the
  eye); `docs/ARCHITECTURE.md` (the Documentation map names `docs/test-sim/`).

## 1.4 The client split

`retail+forever`, one code path; every specimen is client-neutral and the suite runs under both kit
profiles. No game content is named, so **currency** holds on both clients.

## 1.5 Secret values and combat

The showroom reads no game value, so no secret reaches it; no combat state applies beyond the
2026-12-14 fold-in-combat case. No restriction model.

## 1.7 Baseline

Through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the scratchpad:

| Run | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 90 files |
| `lua tests/run.lua` (Retail) | 1057 passed, 0 failed, 1 skipped, 1058 total |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 1057 passed, 0 failed, 1 skipped, 1058 total |

Green.
