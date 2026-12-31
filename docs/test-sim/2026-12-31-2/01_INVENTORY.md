# Test and sim re-look, 2026-12-31 (second): 01 Inventory

`/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.2.0), the `sim` step of
`/dev-copilot:wow-pre-release`. Repo `LibKa0sSkinTester`, branch `feat/2026-12-30-pre-release`, HEAD `08a9b08`.

- **Why again:** `cf7347b` changed `core/` and `settings/` after the bundle of the same morning.
- **Standard:** v2.154.0 (2026-12-31), from the sibling `../WowAddonStandards` checkout, clean, HEAD `e0d5927` =
  `git ls-remote origin master`. `preview-mode` is unchanged since v2.153.1. The changed parts of
  `standalone-windows`, `options-ui` and `anti-patterns` were read; the other sections were not read again.
- **LibKa0s:** v1.152.0. This addon does not use `LibKa0s-Sim-1.0`.
- **Clients:** `retail+forever`; TOC `## Interface: 120107, 16001`.
- **Builds on** `docs/test-sim/2026-12-31/`. Its feature list and data groups stand except as below. Everything
  changed since its commit (`019c963`) was read in the diff.

## 1.1 What the addon draws: what changed

| # | Feature or state | Where |
|---|---|---|
| F3 to F14 | The twelve sections and their 120 samples: no change, `modules/` was not touched | `modules/Showroom*.lua` |
| F26 | The save box, four states: LibKa0s v1.152.0 lays the box's height in whole pixels and a quarter, so its bottom line holds at every UI scale. The states and the sample code are as they were | `modules/ShowroomControls.lua:59` |
| none | The profile handler and the Options stand-in no longer name the settings save box, which the library removed. This addon never drew one | `core/LibKa0sSkinTester.lua:27`, `settings/OptionsSetup.lua` |

**Event-driven features:** none still. The addon registers no game event.

## 1.2 Test and sim data

| Group | Found |
|---|---|
| A to C. Test mode, unlock preview, simulator | None, as before; the reason is a ratified row (`docs/ARCHITECTURE.md:233`) |
| D. Showcases | The showroom itself |
| E. Sample people | None drawn |
| F. Suites | `tests/test_profiles.lua` lost the case for the removed settings save box. No showroom case changed |
| G. Smoke rows | SHOW-87 now also asks for all four edges of the save box; its Result was blank and still is |
| H. Docs | `docs/profiles.md`, `docs/testing.md` and `docs/smoke-tests.md` name v1.152.0 |

Nothing uses `math.random`.

## 1.4 The client split

One code path on both clients. No sample names an item, spell or other game id.

## 1.5 Secret values and combat

The showroom reads no game value, so no secret value can reach it.

## 1.7 Baseline

| Run | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 97 files |
| `lua tests/run.lua`, serial and with 4 jobs | 1129 passed, 0 failed, 1 skipped |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua`, serial and with 4 jobs | 1129 passed, 0 failed, 1 skipped |
