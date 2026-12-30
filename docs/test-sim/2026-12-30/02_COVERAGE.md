# Test and sim re-look, 2026-12-30: 02 Coverage and standards check

`P` is a sample in the showroom, `K` a headless case, `M` a smoke row, `—` not covered. The addon has no test mode, unlock
preview or simulator, so those columns are left out. Both clients are alike on every row.

| # | Row | Showroom | Suites | Smoke |
|---|---|---|---|---|
| F1 | Window chrome | P | K:test_showroom | M |
| F2 | Skin cards | P | K:test_selector | M:SHOW-8 |
| F3 to F14 | The twelve sections | P | K:test_showroom_coverage (every paint primitive), skin-switch test | M:SHOW-8 |
| F15 | Every skin | P | K (cases that loop over all nine) | M:SHOW-8 |
| F16 | Font, texture, outline, Scope, source | P | K:test_showroom_fonts, test_showroom_owner | M:SHOW-86 for the source |
| F17 | Folded, opacity, scale, fade | P | K:test_showroom_fold, test_showroom_fade | M:SHOW-72 to SHOW-78 |
| F18 | Waiting and failed sections | P for waiting; the failed one only when a build fails | K:test_showroom_stepped, test_showroom:52 | M:SHOW-80 for waiting |
| F19 | Picker, panel, launcher | P | K:test_skin_picker_preview, test_launcher | M:PICKER-28 |
| F20 | Tool window scale | n/a (it sizes library windows, not a sample) | K:test_showroom_fade:74, :96, :114 | M:PANEL-25, PANEL-27 |
| F21 | A folded window's mode word | — | — | — |
| F22 | A tooltip block | — (its colors show as swatches in Values) | — | — |
| F23 | Seven text colors | — | — | — |
| F24 | A figure box | — (the Card sample shows the retired look) | — | — |
| F25 | Combat, stood down | n/a | K:test_showroom_fold:179, test_disabled | M:SHOW-70 |

**Totals, per client.** 25 rows: 19 drawn, 0 by a suite alone, 4 not covered (F21 to F24), 2 n/a. Everything the addon itself
changed since the last re-look (F20) has a case and a smoke row. The four gaps are looks of the library that no sample shows.

**Event-driven features with no scenario step:** none, because there are none.

**Library looks weighed and not counted as gaps.** The title marker (WidgetsMarker) is the test strip the showroom already
shows. The heatmap mixes three of the chart series colors the Textures section shows. The reorder list and the export
window are made of controls that are on show; the last re-look gave the same answer.

## Standards check (v2.153.1)

| Rule | Result |
|---|---|
| `preview-mode`, *Preview / test mode*: a window the player places ships a preview | The showroom is its own preview: it holds nothing but samples. That answer is in `docs/settings-panel.md` and is not a ratified row (TS-4) |
| `preview-mode`, the marker on test data | n/a: no mode is ever on, and the window's title names it a showroom |
| `preview-mode`, no invented game id | holds |
| `preview-mode`, *The in-game simulator* | n/a, none is owed |
| `preview-mode`, *Sample characters* | holds: nobody is drawn |
| `preview-mode`, *Kept current at every release* | Coverage: the addon's own changes are covered. Currency: no game content is named. Fidelity: every sample still builds and repaints under v1.150.0 |
| `skinning-§12`, figure boxes | does not hold: the Card sample. The audit already asks it as `SKT-15` |
| `skinning-§10`, the picker's preview | holds, unchanged |
