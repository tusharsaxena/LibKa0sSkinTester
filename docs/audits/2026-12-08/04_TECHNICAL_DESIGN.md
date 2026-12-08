# 04 — Technical design: Ka0s Skin Tester

Remediation design, keyed to `02_DEVIATIONS.md`. This audit is read-only, and every change below belongs to a
follow-up engagement.

## SKT-01 — the launcher reads the `disabled` hold (Medium)

- **Change.** `core/LauncherSetup.lua:57` becomes
  `isEnabled = function() return not (NS.Lifecycle and NS.Lifecycle:IsHeld(NS.HOLD_DISABLED)) end`.
  This is the same expression the dispatcher uses (`settings/Slash.lua:135-136`). Preferably, publish it once as
  `NS.IsDisabled()` in `core/LifecycleSetup.lua` and call it from both places, so the two accessors cannot drift
  apart. The stub branch (no Lifecycle) answers `false`, the same as the stored default.
- **Why not the stored `enabled`.** That would also satisfy `launcher-§1`, but the hold is what the stand-down acts
  on, and the two agree everywhere except a degraded load. The hold keeps one source.
- **What the perf hold still does.** *Show window* still refuses through `NS.StandDownRefusal` (the perf line),
  because `R.Show` checks it. Graying that entry during a capture is a separate choice and is not required here.
- **Test.** Add a step-8 case to `tests/test_disabled.lua`: take the `perf` hold alone, open the menu through the
  kit's menu mock, and assert *Enabled* is checked. Carry the comment
  `-- red under: isEnabled reading IsDown() instead of IsHeld("disabled")`.

## SKT-02 — gate the one-way skin listeners (Low)

- Add one host helper in `modules/Showroom.lua`, such as `R.OnLooks(fn)`, which registers
  `function(...) if NS.IsStoodDown() then return end fn(...) end`. Route all six registrations through it
  (Showroom, Controls, Overlays, Owner, Fonts, Hud).
- Stand-up owes nothing more: `R.Show` rebuilds and repaints the showroom on open, which applies anything skipped.
  The `perf` hold also gates repaint work, and that is correct because the whole addon is suspended.
- **Test.** Extend step 6. While disabled, a skin change triggers no redraw call (spy on one of the redraw
  functions). After step 9's re-enable plus `Show`, the painted state matches the skin.

## SKT-03 — complete the conformance suite (Low)

- **Step 1.** Snapshot `T_on` (the kit's timer registry) and `F_on` (every shown frame the mock knows) with the
  showroom open, and assert `F_on` is non-empty.
- **Step 5.** Assert every frame in `F_on` is hidden after `switchOff`. Open the skin picker in the baseline so
  it is in `F_on`.
- **Step 7.** Iterate `NS.COMMANDS`. For each name in the live list, assert a normal answer (no refusal line). For
  `show`, `widths` and `skin`, assert exactly one refusal line and no write. Include `resetall`, `profile`,
  `enable`/`disable` and `debug diagnostics`. Keep the existing perf-line pin.

## SKT-04, SKT-06 — Documentation map rows (Low)

- `ARCHITECTURE.md:164`: change the trigger cell to "Clients includes Retail (client-quirks-§1)".
- `ARCHITECTURE.md:169`: say the section stands at 60 lines, at the threshold, with the spill tracked by #1. Or
  resolve #1 first: spill `## Taint Notes` into `docs/taint.md`, leave a one-line pointer, and flip the row to
  Present.
- Add a `forever-probes.md` Conditional row: *Not applicable*, "no unanswered Forever probe; forever-quirks.md's
  own section is empty".
- Triage issue #1 (set a `state:` label).

## SKT-05 — `Page | Covers` table (Low)

Add this above `## The tree` in `docs/settings-panel.md`. It is derived from the registered pages
(`settings/Panel.lua`):

| Page | Covers |
|---|---|
| Ka0s Skin Tester | Landing page: logo, notes, slash command list |
| General | Master controls, Skin, Keybindings |
| Profiles | AceDB profiles |

## SKT-07 — layers pointer (Low)

Add one line under `## Architecture` in `docs/ARCHITECTURE.md`: "Strata and levels: `NS.Constants.LAYERS` in
`core/Constants.lua` (frame-layering-§5)". Do not copy the table. This makes `core/Constants.lua:17`'s claim true.

## SKT-09 — Pillow install and verify (Low)

Under `DEPENDENCIES.md` § Release / assets, add a fenced block with `sudo apt install python3-pil` (Ubuntu
24.04; pip would hit PEP 668) and `python3 -c "import PIL; print(PIL.__version__)"`.

## SKT-11 — FAQ table (Low, SHOULD)

Rewrite `README.md:34-40` as a `| Question | Answer |` table. The content does not change.

## SKT-08, SKT-10 — Info

- SKT-08: no work before the first release. At the release, run `/dev-copilot:wow-automated-tests` and let
  `/dev-copilot:bump-version` evaluate the gate.
- SKT-10: qualify `issue #10` as the LibKa0s issue or plan id it is, the next time those files are touched.
