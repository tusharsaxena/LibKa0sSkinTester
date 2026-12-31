# Test and sim re-look, 2026-12-31: 02 Coverage and standards check

`P` is a sample in the showroom, `K` a headless case, `M` a smoke row (not a pass: the new rows are unrun). Both clients
are alike on every row. The rows of `docs/test-sim/2026-12-30/02_COVERAGE.md` that nothing touched stand and are not
repeated: F1, F2, F15 to F17, F19 and F20.

| # | Row | Showroom | Suites | Smoke |
|---|---|---|---|---|
| F3 to F14 | The twelve sections | P | K:test_showroom_coverage | M:SHOW-8 |
| F18 | Waiting and failed sections | P for waiting; the failed one only when a build fails | K:test_showroom_stepped, test_debug_showroom | M:SHOW-80 for waiting |
| F21 | A folded window's mode word | P | K:test_showroom_samples, in every skin | M:SHOW-89 |
| F22 | The block in a tooltip | P | K:test_showroom_samples; it fails if the library adds a line role the sample lacks | M:SHOW-90 |
| F23 | Text colors | P | K:test_showroom_values; it fails if a `text.*` color is left out | M:SHOW-91 |
| F24 | A figure box | P | K:test_showroom_samples, in every skin | M:SHOW-88 |
| F25 | Combat, turned off, a capture | n/a | K:test_showroom_fold, test_disabled | M:SHOW-70, STATE-1 to STATE-3 |
| F26 | The save box, four states | P | K:test_showroom_savebox, in every skin | M:SHOW-87 |
| F27 | Escape stops the build | n/a | K:test_showroom_stepped | M:SHOW-92 |

**Totals, per client.** 27 rows: 24 drawn, 0 by a suite alone, 0 not covered, 3 n/a (F20, F25, F27). The last re-look had
25 rows, with 19 drawn, 4 not covered and 2 n/a.

**Event-driven features with no scenario step:** none, because there are none.

**Weighed and not counted as a gap.** The settings panel's own save box (`OptionsSaveBox`) wears the same face as the
window one that is on show, and this addon has no text setting that would draw it.

## Standards check (v2.153.1)

| Rule | Result |
|---|---|
| `preview-mode`, *Preview / test mode* | No test mode, now a ratified row in `docs/ARCHITECTURE.md`, *Documented deviations* (this run) |
| `preview-mode`, the marker on test data | n/a: no mode is ever on. The folded bars' words are samples of the marker |
| `preview-mode`, no invented game id | holds |
| `preview-mode`, *The in-game simulator* | n/a, none is owed |
| `preview-mode`, *Sample characters* | holds: nobody is drawn |
| `preview-mode`, *Kept current at every release* | Coverage, currency and fidelity hold. The answer for the release is **Refreshed** |
| `skinning-§12`, figure boxes | holds, since `SKT-15` |
