# Test and sim re-look, 2026-12-31 (second): 02 Coverage and standards check

`P` is a sample in the showroom, `K` a headless case, `M` a smoke row (not a pass: SHOW-87 is unrun). Both clients are
alike on every row. Only F26 was touched; every other row of `docs/test-sim/2026-12-31/02_COVERAGE.md` stands.

| # | Row | Showroom | Suites | Smoke |
|---|---|---|---|---|
| F26 | The save box, four states | P | K:test_showroom_savebox, in every skin | M:SHOW-87 |

**Totals, per client.** 27 rows: 24 drawn, 0 by a suite alone, 0 not covered, 3 n/a (F20, F25, F27). The same as this
morning.

**Event-driven features with no scenario step:** none, because there are none.

**Weighed and not counted as a gap.** The library's add box (`opts.add`) wears the same looks as the samples on show: it
is orange while it holds text, green once added, then empty. Only its button's word can differ, which no skin sets.

## Standards check (v2.154.0)

| Rule | Result |
|---|---|
| `preview-mode`, *Preview / test mode* | No test mode, a ratified row in `docs/ARCHITECTURE.md`, *Documented deviations* |
| `preview-mode`, the marker on test data | n/a: no mode is ever on |
| `preview-mode`, no invented game id | holds |
| `preview-mode`, *The in-game simulator* | n/a, none is owed |
| `preview-mode`, *Sample characters* | holds: nobody is drawn |
| `preview-mode`, *Kept current at every release* | Coverage, currency and fidelity hold |
| `standalone-windows`, *Typed text is saved on Enter or Save, and the box shows whether it is* | The samples show the rule's four states, built with `W.SaveBox`. They store nothing, so the rule asks no more of them |
| `options-ui-§36`, no save box on a settings page | holds: no settings page builds one |
