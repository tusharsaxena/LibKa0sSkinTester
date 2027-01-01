# Test and sim re-look, 2026-12-30: 01 Inventory

`/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.1.0), the `sim` step of
`/dev-copilot:wow-pre-release`. Repo `LibKa0sSkinTester`, branch `feat/2026-12-30-pre-release`, HEAD `8b91c7a`.

- **Standard:** v2.153.1 (2026-12-30), from the sibling `../WowAddonStandards` checkout, clean, HEAD `2a41941` =
  `git ls-remote origin master`. Read: `preview-mode` whole, and what changed since v2.142.0 (the last re-look) in
  `skinning` (`skinning-§12`, figure boxes, is new) and `launcher` (nothing). The other neighbors were not read again:
  the standards audit of the same day (`docs/audits/2026-12-30/`) grades the addon against them.
- **LibKa0s:** v1.150.0. This addon does not use `LibKa0s-Sim-1.0`, so its host contract binds nothing here.
- **Clients:** `retail+forever`; TOC `## Interface: 120107, 16001`.
- **Earlier answers:** the bundles of 2026-12-14 and 2026-12-26. The 2.2.0 release answered **Current**
  (`docs/automated-tests/20261226-114613/ANALYSIS.md`), with two optional samples not taken.
- **Changed since the last re-look (`c29f13c`):** in the addon, one settings row (Tool window scale), its tooltip and its
  default. No file under `modules/` changed. In the library, the pieces that paint: the tooltip block's opening and closing
  (TooltipBlockRoles 3 and 4), the title marker in the copy and export windows (WidgetsMarker 1) and the heatmap
  (ChartsHeatmap 1).

## 1.1 What the addon draws

One window, the skin showroom. Every element in it is a sample by design, and it draws no live game data. Its
"placeholder data" is the sample set.

| # | Feature or state | Where |
|---|---|---|
| F1 | The window: title bar and marks, footer, scroll bar | `modules/Showroom.lua` |
| F2 | The nine skin cards | `modules/Selector.lua` |
| F3 to F14 | The twelve sections, 113 captioned samples: Window chrome 3, Controls 19, Lists 3, Text 11, Panels 11, Overlays 11, Addon surfaces 5, Library widgets 13, Values 10 (its token swatches carry no caption and are not counted), Textures 5, Faces and widths 10, HUD faces 12 | `modules/Showroom*.lua` |
| F15 | Every skin the picker offers, on every row above | the cards, the Skin tab, the picker |
| F16 | Font, texture, outline and Scope choices; EllesmereUI as the source | the Skin tab |
| F17 | Folded and expanded; closed at opacity 0; Master scale; fade in and out | `modules/Showroom.lua` |
| F18 | A section still waiting to be built ("Loading..."), and one that failed to build | `modules/Showroom.lua:399`, `:529` |
| F19 | The skin picker over the showroom; the settings panel; the launcher tooltip | `settings/Panel.lua`, `core/LauncherSetup.lua` |
| F20 | Tool window scale: the library's own windows, new since the last re-look | `settings/Panel.lua:104` |
| F21 | A folded window's mode word (TEST, SIM) | no sample |
| F22 | A tooltip block: separator, title, role lines, gaps, key hint | no sample |
| F23 | The skin's text colors outside the nine text roles | no sample |
| F24 | A figure box | the Card sample, in the retired look (`SKT-15`) |
| F25 | Combat and a stood-down addon | `modules/Showroom.lua` |

The states of a list (empty, full, overflow), extreme values, classes, realms and timers do not apply: nothing here is a
list of data. The section scroll overflows at every size, and the search box is shown empty and filled.

**Event-driven features:** none. The addon registers no game event (the `slash-commands-§7` deviation row).

**F23, how it was found.** A headless run opened the showroom, wore all nine skins and recorded every token read. 66 of the
261 schema tokens were not read. Most belong to a hover, a menu or a window the run did not open, or to a library window
the addon does not sample (the console's `log.*`, the reorder list). Seven are plain text colors that no sample can
show: `text.value`, `text.bodyAlt`, `text.highlight`, `text.subtle`, `text.faint`, `text.strong` and `text.command`.
`tests/test_showroom_coverage.lua` checks every paint primitive, not every token, so it does not see this.

## 1.2 Test and sim data

| Group | Found |
|---|---|
| A. Test mode | None. `tests/test_settings.lua:658` pins that. |
| B. Unlock preview | None. The window has no lock (a ratified deviation row). |
| C. Simulator | None, and no *Sim mode* box. |
| D. Showcases | The showroom itself. The skin picker previews on it (`settings/Panel.lua`). |
| E. Sample people | None drawn. `tests/test_sample_names.lua:81` guards it. |
| F. Suites | `tests/test_showroom*.lua` (12 files), `tests/test_selector.lua`, `tests/test_skin_picker_preview.lua`, `tests/skin_surfaces.lua` with the kit's skin-switch test, `tests/test_disabled.lua` |
| G. Smoke rows | SHOW-1 to SHOW-86, PICKER, PANEL-25 to PANEL-27, FOREVER-14 and FOREVER-15 |
| H. Docs | `docs/settings-panel.md` (why there is no test mode), `docs/module-map.md`, the README; `docs/ARCHITECTURE.md` already names `docs/test-sim/` |

Nothing uses `math.random`: the samples are fixed text.

## 1.4 The client split

One code path on both clients. No sample names an item, spell or other game id, so nothing can be out of date.

## 1.5 Secret values and combat

The showroom reads no game value, so no secret value can reach it. It has no secure child; folding in combat is pinned by
`tests/test_showroom_fold.lua:179`.

## 1.7 Baseline

| Run | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 90 files |
| `lua tests/run.lua` | 1062 passed, 0 failed, 1 skipped |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 1062 passed, 0 failed, 1 skipped |
