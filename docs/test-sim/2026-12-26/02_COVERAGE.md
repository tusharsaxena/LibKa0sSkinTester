# Test and sim re-look, 2026-12-26 — 02 Coverage and standards check

The addon has no test mode, no unlock preview and no simulator, so the only "draws it" column is `P`
(the showroom's specimen, a one-shot showcase the player opens). `K` and `M` as the command defines
them. Both clients alike on every row.

## Matrix (11 focus rows)

| # | Row | Showroom specimen | Suites | Smoke |
|---|---|---|---|---|
| R1 | SearchBox empty and with its clear mark | P (Controls) | K:test_showroom:1035 | M:SHOW-79 |
| R2 | The stepped first open | P (the live window) | K (PL-R-ST cases) | M:SHOW-80, SHOW-82 |
| R3 | The culled skin repaint | P (the live window) | K (PL-R-ST cases) | M:SHOW-81 |
| R4 | Icon art cropped 0.08 | P (Overlays, Widgets) | K | M:SHOW-83, SHOW-84 |
| R5 | Bounded header titles | P (header-strip specimens) | K | M:SHOW-85 |
| R6 | The fold's mode word in the title's font, per skin | **—** | — | — |
| R7 | A tooltip block's line roles and heading band, per skin | swatches only (Values, Lists) | K:test_showroom_coverage (the tokens) | — |
| R8 | The toast row (`Feed.PreviewRow`) | P | K | earlier SHOW rows |
| R9 | The pooled reorder list's headings and kinds | **—** | — | — |
| R10 | The export window's chat and host rows | **—** | — | — |
| R11 | Call-out, toast and arrow opacity; call-out tag scale | n/a (opacity is a host's setting, not a skin token; the showroom judges skins) | — | — |

**Totals:** 11 rows; 6 drawn by a specimen (R1-R5, R8); 1 by token swatches only (R7); 3 not drawn
(R6, R9, R10); 1 n/a (R11).

R1 to R5 are this release's own changes, and each has a specimen, a case and a smoke row: the
release's changes are covered. R6, R7, R9 and R10 are library surfaces that arrived by re-vendor with
no specimen. Of them, only R6 and R7 change how a skin's tokens look on screen in a way a swatch does
not show (a font role on a title-sized word; role lines stacked under a heading band); R9 and R10 are
layouts made of controls the showroom already shows (rows, headings, dropdowns, buttons).

**R8 and Feed 6's opacity.** LibKa0s v1.142.0's changelog names the showroom as a Feed consumer and
hands "the feed's opacity in a host's test mode" to this command. The showroom draws one row through
`Feed.PreviewRow`, outside any feed container; `layout.alpha` is a container property a host's
opacity slider sets. The showroom has no feed container and no opacity setting, so nothing is owed.

## Event-driven features with no scenario step

None: the addon registers no game event, and it has no simulator by design.

## Standards check (v2.142.0)

| Rule | Status |
|---|---|
| preview-mode, *Preview / test mode*: a positionable display MUST ship a preview and a test mode | answered in prose: the showroom is a window the player opens, every element a sample (`docs/settings-panel.md`), not a display placed against live content. Not ratified as a Documented deviations row (2026-12-14 TS-8, deferred; carried) |
| preview-mode, *A test mode MUST say so on the display* | n/a (no test mode). The Overlays `TestStrip` is a specimen of the strip itself |
| preview-mode, *MUST NOT hand an invented game-content id to the client* | compliant: no specimen names a game id (icon specimens use texture paths) |
| preview-mode, *The in-game simulator* | n/a (none, and none is owed: MAY) |
| preview-mode, *Sample characters* rules 1 to 6 | compliant: no person drawn; `tests/test_sample_names.lua:81` |
| preview-mode, *Kept current at every release* | **Coverage:** this release's specimen changes (R1 to R5) are drawn; two library looks arrived with no specimen (R6, R7: TS-1, TS-2, P3). **Currency:** nothing names game content: satisfied. **Fidelity:** every specimen drives the current library (the gate is green at v1.142.0, `test_showroom_coverage` included) |
| skinning-§10 (the picker's preview) | compliant, unchanged (2026-12-14 TS-1 pins the folded case) |
| testing (cases that can fail) | each proposed case names its `-- red under:` |
| documentation (the re-look recorded; `docs/test-sim/` in the Documentation map) | compliant |
