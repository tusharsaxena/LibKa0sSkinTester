# 01 — Current state: Ka0s Skin Tester

| | |
|---|---|
| Audited | `LibKa0sSkinTester` at `8a0a38b347f4b49e663de3c4c45bafca08cbfc60`, branch `feat/2026-12-30-pre-release`, clean tree |
| Date | 2026-12-30 |
| Standard | **v2.153.1 (2026-12-30)** |
| Source of the rules | Network fetch of `AUDIT.md`, `STANDARDS.md` and every section file from raw GitHub `master`. The sibling `WowAddonStandards` checkout is clean at `2a41941c8c3a2b9353ee26bb52b428234448a5c8`, equal to `origin/master`; `diff -rq` of the section files and of `AUDIT.md` against the fetch is empty |
| Kind | Addon (roster row `Ka0s Skin Tester`, Clients `Retail · Forever`); `dev-copilot-profile` answers `kind=addon` |
| Prior audit | `docs/audits/2026-12-08/` (v2.127.0, prefix `SKT-`, SKT-01 to SKT-11) |

## Snapshot

- **layout, toc-file.** One unsuffixed TOC, `## Interface: 120107, 16001`, two SavedVariables globals, libraries listed
  one by one with the single `libs\LibKa0s\LibKa0s.xml` line. 90 authored `.lua` files, 22,536 lines; the largest is
  `tests/test_showroom.lua` at 1133, so none is over the 1500-line cap and two are in the on-notice band.
- **clients.** One codebase. No client test (`WOW_PROJECT`, `GetBuildInfo`) in the source, so no `core/Compat.lua` is owed.
- **library-stack.** LibKa0s v1.150.0. `libs/LibKa0s` and `tests/_kit` match that tag. 14 icons are declared and 14 are on
  disk; `LibKa0s forever: no.` is declared and the ten opt-in Forever data files are absent, as that line says.
- **Shared subsystems.** The console, options toolkit, dispatcher, lifecycle latch, launcher, performance harness and test
  kit are LibKa0s modules. The addon owns descriptors and library-absent stubs in `core/*Setup.lua`,
  `settings/OptionsSetup.lua` and `settings/Slash.lua`. None is hand-rolled. `tests/test_surface_parity.lua` holds each stub
  to its live instance.
- **architecture, savedvariables.** AceDB, one write seam (`NS.SchemaRuntime.Set`), window geometry in
  `db.global.windows` (`core/Util.lua`). No bus and no recorded history, so the 90-day retention rule has nothing to bind.
- **slash-commands.** 17 commands. The disabled state is measured below.
- **standalone-windows, frame-layering, skinning.** One window, the showroom, `MEDIUM` and toplevel, strata from
  `NS.Constants.LAYERS`, fade through `W.Fader`, fold through the stock mark. Game icon art goes through `NS.SetIcon`.
- **options-ui.** Landing, General (Master controls, Window, Skin, Keybindings) and Profiles. No settings bundle exists, so
  options-ui-§25, §27 and §31 to §33 have not commenced for the rows it already had: a coverage item, not a finding.
- **performance.** The harness is wired. `docs/perf-analysis/` holds no in-game capture yet.
- **documentation.** All six Tier 1 docs, the four-table map, both quirks files with their own client's block at v2.153.1.
- **packaging, line-endings.** `.gitattributes` is the canonical 85-line body; no tracked file disagrees with its pin.

## The disabled state, counted

- **Teardown.** One latch, two holds (`disabled`, `perf`), one teardown, `NS.StandDown` in `core/LibKa0sSkinTester.lua`.
  No second teardown exists.
- **Registrations.** The addon registers no game event, message or bucket. What survives is AceDB's three profile callbacks
  (setup) and one `OnLooksChanged` listener with no unregister, which gates its own body (`modules/Showroom.lua`).
- **Timers.** The stepped build is canceled on hide and on stand-down. The two `C_Timer.After(0)` calls are the settings
  page's next-frame fit, which slash-commands-§7 lists as surviving.
- **Writes.** No path from a game event to a SavedVariables write.
- **Slash and launcher.** Every reserved verb, the bare `/st`, `profile` and the schema CLI answer while disabled. `show`,
  `widths` and `skin` give one refusal line. The menu's *Enabled* stays live.
- **Suite.** `tests/test_disabled.lua` covers the ten steps, and steps 3, 6 and 10 carry `-- red under:`.
- **Under the `perf` hold alone it is not clean**: see SKT-12.

## Prior deviations

| ID | State at this HEAD |
|---|---|
| SKT-01 to SKT-07, SKT-09 to SKT-11 | Closed. Re-read at their lines: `core/LauncherSetup.lua:57` reads the `disabled` hold, one gated skin listener, the `T_on`/`F_on` baseline and the every-verb loop, the map rows, the page table, the layers pointer, Pillow's commands, the FAQ table |
| SKT-08 | Closed: release bundles exist for 2.0.0, 2.1.0 and 2.2.0; the newest is `20261226-114613`, green |

## Checks not applicable or not run

- Retention default: not applicable, no history is recorded.
- Bus, sim mode and export-marker rules: not applicable, the addon has none of them.
- In-client behavior: not run. It is the owner's to smoke.
