# Test and sim re-look, 2026-12-31 (third): 02 Coverage and standards check

Nothing drawn changed, so the matrix of `docs/test-sim/2026-12-31/02_COVERAGE.md`, with the F26 row of
`docs/test-sim/2026-12-31-2/02_COVERAGE.md`, stands. One cell gains a case, on both clients alike:

| # | Row | Showroom | Suites | Smoke |
|---|---|---|---|---|
| F26 | The save box, four states | P | K:test_showroom_savebox, in every skin; K:test_disabled, case 4 | M:SHOW-87 (unrun) |

**Totals, per client.** 27 rows: 24 drawn, 0 by a suite alone, 0 not covered, 3 n/a (F20, F25, F27). Unchanged.

**Event-driven features with no scenario step:** none, because there are none.

## Standards check (v2.154.0)

Same standard and same drawing code, so every result in `docs/test-sim/2026-12-31-2/02_COVERAGE.md` stands: no finding.
The missing test mode is still the ratified row in `docs/ARCHITECTURE.md`, *Documented deviations*.
