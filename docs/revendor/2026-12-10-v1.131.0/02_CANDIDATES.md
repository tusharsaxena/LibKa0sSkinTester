# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.129.0..v1.131.0` (38 commits), the `CHANGELOG.md` blocks v1.130.0,
v1.130.1 and v1.131.0 at the tag (`CHANGELOG.md:13-157`), and the moved majors' API documents named in
`01_DELTA.md` §3g. Line numbers are the tag's `CHANGELOG.md`.

## A. Delivered on the re-vendor alone (recorded, not offered)

| # | What | Evidence | Reaches this addon as |
|---|---|---|---|
| A1 | Skin picker close settles an empty store on `Skin:DefaultSkin()` (OptionsSkinPicker 13, Queue 3) | `CHANGELOG.md:31-36` | No visible change: `PICKER_SPEC.get` (`NS.SkinChoice`) always answers the profile's stored `skin.skin`, so the settle never fires |
| A2 | `(no bucket fired)` under an empty bucket table (Perf 18) | `CHANGELOG.md:19-23` | `/st perf` reports on a capture with no bucket read one line more; no suite pins that count |
| A3 | Stray-row report (OptionsFlow 4) | `CHANGELOG.md:117-121` | Checked: every page and tab opens with 0 reports (`01_DELTA.md` §3g, after the copy) |
| A4 | Composed Test mode row `default = false` (OptionsComposeMaster 2) | `CHANGELOG.md:80-84` | Nothing: `MasterControls` gets no `testModePath` (`settings/Panel.lua:45`) |
| A5 | Skin tooltip wording (OptionsCompose 22) | `CHANGELOG.md:92-96` | Nothing: no composed `FontGroup` or `BarGroup` |
| A6 | Kit revisions 73 and 74 (secret installers reach the env, prose gate skips three stores, runner reads wide perf rows) | `CHANGELOG.md:50-54`, `:136-146` | The whole-folder copy; no `KIT_VERSION` pin to move |
| A7 | Sim document correction, Sim/SimPanel/SimPanelRender minors | `CHANGELOG.md:68-78` | Nothing: Sim is not looked up |

## B. Host change required (candidates)

| # | Candidate | Evidence | Would touch | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `needs` on composed groups (OptionsCompose 22) | `CHANGELOG.md:86-90` | none | additive | Decline: the addon composes no `ColorPair`/`PositionBlock`/`FontGroup`/`BorderGroup`/`BarGroup`, and `MasterControls` takes no `needs` |
| B2 | `O.RefuseInCombat` (Options 41) | `CHANGELOG.md:105-109` | `settings/Schema.lua:542-560` (the reset-all popup) | additive | Decline in the first pass (not named as adopter); adopted in review as an options-ui-§2 MUST, see `03_DECISIONS.md` |
| B3 | `O.PageHeader{ layout }` (OptionsHeader 2) | `CHANGELOG.md:98-103` | none | additive | Decline: no page band; `H.PageHeader` is only the library-absent stub (`settings/OptionsSetup.lua:76`) |
| B4 | `O.Section(ctx, label, { parent })` (OptionsWidgets 48) | `CHANGELOG.md:111-115` | none | additive | Decline: no bespoke editor draws its own section heading |
| B5 | `Kit.expose` carries the secret simulator (kit 73) | `CHANGELOG.md:136-140` | `tests/run.lua:123-125` | replaces two runner lines | Decline: a MAY ("runners that thread ... may drop the line"); the lines stay correct and expose leaves a consumer-supplied key alone |

## C. Whole-module adoption

| # | Module | Evidence | Recommendation |
|---|---|---|---|
| C1 | TooltipBlock (`perfParent`) | `CHANGELOG.md:25-29` | Decline: not consumed; the showroom's tooltip sample is LibKa0s-Tooltip's, and the three named hosts are Item Search, Loot History and Trade Craft |
| C2 | Callout (`tag`) | `CHANGELOG.md:123-128` | Decline: not consumed |
| C3 | WaypointArrow (`sampleStrip`) | `CHANGELOG.md:130-134` | Decline: not consumed |
| C4 | Sim (`panel.close = "session"`) | `CHANGELOG.md:74-78` | Decline: not consumed; settled at v1.129.0 (`docs/revendor/2026-12-08-v1.129.0/03_DECISIONS.md`, C3) |
