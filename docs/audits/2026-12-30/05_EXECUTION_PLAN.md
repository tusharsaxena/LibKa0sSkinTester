# 05 — Execution plan: Ka0s Skin Tester

Figures match `02_DEVIATIONS.md`: 8 roots, 9 with the dependent, 7 MUST failures among the roots. Each row is its own
commit, its subject starting with the ID, on a green gate.

| Row | ID | Grade | Step | Done when |
|---|---|---|---|---|
| E1 | SKT-12, SKT-13 | Medium | Refuse `/st skin`, `/st widths`, *Open skin selector* and the first-run picker under the perf hold | The new step 7 cases pass and go red when either check is removed |
| E2 | SKT-14 | Low | Split `tests/test_showroom.lua` and `tests/test_libka0s.lua` | Both are under 1000 lines and the case total is unchanged |
| E3 | SKT-15 | Low | Make the Card sample a text card and add a figure-box sample | A test pins the label over the figure and both tokens |
| E4 | SKT-16 | Low | Title reads "Skin Tester · Skin showroom" | The title case and both smoke rows read the middle dot |
| E5 | SKT-17 | Low | Correct `docs/debug.md` | It lists all six report sections and `/st widths` |
| E6 | SKT-18 | Low | Name `docs/pre-release-checklist/` in the documentation map | The directory is named once |
| E7 | SKT-19 | Low | Correct the perf-analysis README's sentence | `grep 'not been played'` finds nothing outside frozen bundles |
| E8 | SKT-20 | Low | Record the English-only decision as a register row | The row carries the rule, the date and the trigger |

E1 comes first because it is the one row that blocks a release (`releasing-§2.B17`). E2 moves files the other rows edit, so
do it last if they land in one session. E3 and E4 change what a player sees and add or change smoke rows, whose Results stay
blank for the owner.
