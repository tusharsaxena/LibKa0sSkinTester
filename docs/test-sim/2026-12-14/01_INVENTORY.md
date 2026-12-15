# Test and sim re-look, 2026-12-14 — 01 Inventory

`/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.30.0), Phase 1. Repo `LibKa0sSkinTester`, branch
`feat/2026-12-14-test-sim`, HEAD `0cad545` (the merge of the 2026-12-13 issue batch). Read-only on addon
code.

- **Focus area:** the features the 2026-12-13 issue batch added (merged 2026-12-14): **the showroom
  window folds to its title bar (the minimize mark)**, MIN-ST (`99a8a61`, `0dc4aad`, `82d044d`). The
  inventory and the standards check still cover the whole addon.
- **Standard:** Ka0s WoW Addon Standard **v2.132.0** (2026-12-14), read from the sibling
  `../WowAddonStandards` checkout, which was clean and whose HEAD `8980ee5` equals `git ls-remote origin
  master`. Sections read: `preview-mode`, `standalone-windows` (*The minimize mark*, *Which marks a
  window owes*), `options-ui`, `slash-commands`, `skinning`, `testing`.
- **LibKa0s:** v1.133.0 (CLAUDE.md provenance line). `libs/LibKa0s/Sim*.lua` are vendored with the
  whole payload, but this addon is **not a `LibKa0s-Sim-1.0` consumer**: no file outside `libs/` and
  `tests/` calls it. The Sim document's host contract (H1 to H10) therefore binds nothing here.
- **Clients:** `retail+forever` (`roster_clients.py`).
- **Documented deviations** (`docs/ARCHITECTURE.md`): four rows (`options-ui-§1`, `slash-commands-§7`,
  `skinning-§3`/`§9`, `standalone-windows` lock mark). None touches the test mode or the fold. The
  addon's "no test mode, no simulator" stance is stated in `docs/settings-panel.md` (lines 15-22 and
  96) but is not a row in that register (see `02_COVERAGE.md`, the standards check, and TS-8).
- **Earlier answers:** the newest release answer is `docs/automated-tests/20261210-233424/ANALYSIS.md`,
  `## Preview and simulation data`: **Refreshed**, no simulator found, no deferral. There is no earlier
  `docs/test-sim/` bundle, so there are no carry-overs.

## 1.1 What the addon draws (focus rows)

The addon is a developer showroom: every element in the showroom window is a sample by design, and it
draws no live game data. The focus feature's player-visible features and states:

| # | Feature or state | Where |
|---|---|---|
| F1 | The showroom title strip carries the stock minimize mark, inward of settings (minimize, settings, close), the minimize face (a dash, tip "Minimize window") while expanded | `modules/Showroom.lua:386` (`buildMarks`) |
| F2 | Folded: the body (swatch selector, sections, scrollbar) and the footer hide, the frame takes the title bar's height, the bar does not move | `modules/Showroom.lua:126` (`layFold`), `:157` (`buildFold`) |
| F3 | The expand face (a plus, tip "Expand window"), turned in `onFold` on a state change only | `modules/Showroom.lua:144` (`onFold`) |
| F4 | The folded state is the profile's `minimized` (skip-render row): kept across a hide, a `/reload` and per profile; a profile without the key opens expanded | `settings/Schema.lua:187`, `defaults/Profile.lua` |
| F5 | `/st set minimized <bool>` and Reset all settings reach the fold through the schema seam | `settings/Schema.lua:191` (`onChange`) |
| F6 | A skin change while folded repaints the bar and the mark and leaves the window folded | `modules/Showroom.lua:612` (the looks listener), `:596` (`redrawShowroom`) |
| F7 | Master scale or opacity while folded keeps it folded, the bar on the same spot | `modules/Showroom.lua:490` (`ApplyWindowSettings`) |
| F8 | Fold and expand in combat, no refusal (no secure children) | `modules/Showroom.lua` THE FOLD header |
| F9 | A drag while folded saves the top-left | `modules/Showroom.lua:171` (`onDragStop`) |
| F10 | Reset position while folded: centered, still folded, the bar where the expanded window's top sits | `modules/Showroom.lua:510` (`ResetPosition`) |
| F11 | The skin picker's preview (`spec.preview`, mode `"window"`) opening the showroom when the profile stores it folded | `settings/Panel.lua:169` (`PICKER_SPEC.preview.enter`) |
| F12 | A Widgets without `Fold`: no mark, no fold, the window built as before | `modules/Showroom.lua:159` |
| F13 | The Library widgets header-mark specimen (ST-HB) gains the minimize mark, whose click flips its face and folds nothing | `modules/ShowroomWidgets.lua:328` |
| F14 | Each of the above under every skin the picker offers, on Retail and on WoW Forever | the skin registry; `docs/smoke-tests.md` FOREVER section |

State categories walked per surface: **amount** (n/a: the fold draws no items), **values** (n/a: no game
values), **variety** (every skin: F14), **time** (n/a), **mode** (folded and expanded, test mode n/a, a
simulation n/a, stood down: F4's hide case, every skin: F14), **client** (both: F14), **combat** (F8).

**Event-driven features:** none. The fold is driven by the player's click, a slash verb, a profile event
or a settings write; this addon registers no game event (`slash-commands-§7` deviation row).

## 1.2 Inventory of test and sim data

Discovery (`git ls-files` name pattern and the switch/builder `git grep`, outside `libs/`, `tests/_kit/`
and `docs/`) finds no test-mode data set and no simulator. What it finds:

- **A. Test mode.** None. `tests/test_settings.lua:652` pins "no Test mode" (`state.testMode` has no
  schema row); `docs/settings-panel.md:19` states why (the showroom is a window the player opens, not a
  positionable display). No `test` verb, no Master-controls row, no launcher entry
  (`tests/test_launcher.lua:449` pins no `isTestMode`).
- **B. Unlock preview.** None. No lock (the `standalone-windows` lock-mark deviation row).
- **C. Simulator.** None. No `LibKa0s-Sim-1.0` consumer, no setup file, no descriptor, no scenario
  table; the Master controls draw no Sim mode box (`docs/settings-panel.md:20`, PANEL-19).
- **D. One-shot previews and showcases.** The showroom itself is the showcase: every section is a
  sample painted through `R.Paint`. Focus-relevant pieces:
  - The showroom's own fold (F1 to F12): the live window is its own specimen.
  - The header-mark specimen in Library widgets, `modules/ShowroomWidgets.lua:328`: `spec.minimize`
    with `get = false` and a click that flips `btn:SetMinimized`, so both faces show (F13).
  - The skin picker's preview mode `"window"`, `settings/Panel.lua:169`: `enter` is
    `NS.Showroom.Show()`, which lays the stored fold (`modules/Showroom.lua:553`).
  - Older, not in focus: the Overlays `TestStrip` specimen (`modules/ShowroomOverlays.lua:114`, "Test
    mode: the data below is not real"), the HUD text sample (`modules/ShowroomHud.lua:26`), the font
    lines (`modules/ShowroomFonts.lua:49`).
- **E. Sample people.** None drawn. `tests/test_sample_names.lua` guards that no `Sample*`/`Mock*`
  person literal lives outside `tests/` and that the opened showroom never draws the real name. The
  fold draws no name.
- **F. Suites.**
  - `tests/test_showroom_fold.lua`, 14 cases: three characterization cases (fixed 960 x 640, no grip,
    a place written by a drag only) and eleven MIN-ST cases (the mark and its order, click folds and
    expands, the state per profile and across a hide, a keyless profile, `/st set minimized` and Reset
    all, no place written, the top-left pin, a drag while folded, scale keeps it folded, combat with a
    falsifiable refusal check (ST-M6REV, `82d044d`), a Widgets without `Fold`). Each would go red if the
    fold stopped reaching the frame (they read the frame's height, the body's and footer's shown state
    and the mark's face).
  - `tests/test_showroom_widgets.lua:616-680`: the specimen strip's order and offsets with the minimize
    mark in the corner, and "the header strip's minimize specimen flips between its two faces, under
    every skin" (line 666).
  - `tests/test_skin_picker_preview.lua`, 7 cases: the window-mode spec and its seam. **None runs with
    the profile folded.**
  - No case drives a skin change on a folded, shown showroom, and none drives Reset position while
    folded.
  - `tests/perf.lua` `skinRepaint` re-pinned for the two new marks; no fold-toggle scenario.
- **G. Smoke rows.** `docs/smoke-tests.md`: SHOW-70 (the showroom folds, Retail), SHOW-71 (the
  specimen's two faces, Retail), SHOW-67 (amended in place for the specimen's fifth mark), all with
  blank `Result:` lines. The WoW Forever section (FOREVER-1..13) has **no fold check**. No PICKER row
  runs the picker over a folded showroom.
- **H. Docs.** README line 22 (the fold); `docs/module-map.md:26` and `:101`; `docs/schema.md` and
  `docs/profiles.md` (the `minimized` row); `docs/settings-panel.md:96` (the eye and the showroom, no
  word about a folded showroom); `docs/slash-dispatch.md` does not name the `minimized` path.

## 1.4 The client split

`retail+forever`. The fold has no client gate: `W.Fold` and `spec.minimize` are client-neutral, and the
showroom draws on both. The headless cases run under both kit profiles (the gate). In game only Retail
has a fold row (SHOW-70, SHOW-71); Forever has none, so the fold under the WoW Forever skin on a live
Forever client is unchecked (TS-2). No game content is named, so currency holds on both clients.

## 1.5 Secret values and combat

The fold reads no game value, so no secret value reaches it. Combat: the showroom folds and expands in
combat; `tests/test_showroom_fold.lua:179` drives it with a UIErrorsFrame installed, so the "no refusal"
assertion can fail (falsified in `82d044d` with `secure = true`). SHOW-70 checks it in game. No
restriction model applies.

## 1.7 Baseline

Gate on HEAD `0cad545`, through `~/.claude/dev-copilot/bin/ka0s-bounded`:

| Run | Result |
|---|---|
| `luacheck .` | 0 warnings / 0 errors in 88 files |
| `lua tests/run.lua` (Retail) | 1012 passed, 0 failed, 1 skipped, 1013 total |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua` | 1012 passed, 0 failed, 1 skipped, 1013 total |

The one skip is the kit's diagnostics opt-out contract case, which does not apply (this addon keeps the
default). The baseline is green.
