# Test and sim re-look, 2026-12-31: 01 Inventory

`/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.1.1), the `sim` step of
`/dev-copilot:wow-pre-release`. Repo `LibKa0sSkinTester`, branch `feat/2026-12-30-pre-release`, HEAD `40e5848`.

- **Standard:** v2.153.1 (2026-12-30), from the sibling `../WowAddonStandards` checkout, clean, HEAD `2a41941` =
  `git ls-remote origin master`. It is the version the last re-look read, so only `preview-mode` was read again.
- **LibKa0s:** v1.151.1. This addon does not use `LibKa0s-Sim-1.0`.
- **Clients:** `retail+forever`; TOC `## Interface: 120107, 16001`.
- **Builds on** `docs/test-sim/2026-12-30/`, written the day before. Its feature list and data groups stand except as
  below. Everything changed since its commit (`f522e41`) was read in the diff.

## 1.1 What the addon draws: what changed

| # | Feature or state | Where |
|---|---|---|
| F3 to F14 | The twelve sections now hold 120 captioned samples, seven more: Controls 23 (four save boxes), Panels 12 (the figure box), Overlays 13 (the folded title bars, the block tooltip). The rest is unchanged | `modules/Showroom*.lua` |
| F18 | A section that failed to build now points at `/st diagnostics` | `modules/Showroom.lua` |
| F21 | A folded window's TEST MODE and SIM words: now a sample | `modules/ShowroomOverlays.lua` |
| F22 | The block Ka0s addons add to a tooltip: now a sample, one line per role, with its key hint | `modules/ShowroomOverlays.lua` |
| F23 | Every text color: now a swatch in Values | `modules/ShowroomValues.lua` |
| F24 | A figure box: now a sample; the Card sample is a text card | `modules/ShowroomPanels.lua` |
| F25 | The refusals: turned off, and now during a performance capture | `core/LifecycleSetup.lua` |
| F26 | The save box, new in LibKa0s v1.151.0: empty, unsaved, just saved, saved | `modules/ShowroomControls.lua` |
| F27 | Escape stops an unfinished build, and the next open resumes it | `modules/Showroom.lua` |

**Event-driven features:** none still. The addon registers no game event.

## 1.2 Test and sim data

| Group | Found |
|---|---|
| A to C. Test mode, unlock preview, simulator | None, as before |
| D. Showcases | The showroom itself |
| E. Sample people | None drawn |
| F. Suites | New since the last re-look: `tests/test_showroom_samples.lua`, `tests/test_showroom_savebox.lua`, `tests/test_showroom_chrome.lua`, two cases in `tests/test_showroom_values.lua` |
| G. Smoke rows | New: SHOW-87 to SHOW-92 and STATE-3, all with a blank Result |
| H. Docs | `docs/settings-panel.md`, `docs/module-map.md`, the README |

Nothing uses `math.random`. The "just saved" box saves its own fixed text again every two seconds while it is on screen,
because the library ends that state by itself.

## 1.4 The client split

One code path on both clients. No sample names an item, spell or other game id. The block tooltip is written line by line
and never asks the client for one.

## 1.5 Secret values and combat

The showroom reads no game value, so no secret value can reach it.

## 1.7 Baseline

| Run | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 97 files |
| `lua tests/run.lua` | 1130 passed, 0 failed, 1 skipped |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 1130 passed, 0 failed, 1 skipped |
