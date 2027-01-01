# 05 — Execution plan: Ka0s Skin Tester

Figures match `02_DEVIATIONS.md`: 2 roots, no dependents, 2 MUST failures. Each row is its own commit, its subject starting
with the ID, on a green gate. The rows do not depend on each other, and neither blocks the release.

| Row | ID | Grade | Step | Done when |
|---|---|---|---|---|
| E1 | SKT-21 | Low | Comment the 14 load-bearing TOC lines with three comments, and correct the `core/EnvSetup.lua` row of `docs/module-map.md` | Each comment names what resolves or which list is ordered, and the gate is green |
| E2 | SKT-22 | Low | Make `tests/test_disabled.lua` read the `C_Timer.After` queue, pin the one library timer and prove it harmless; correct the comment in `core/LibKa0sSkinTester.lua` | Step 4 passes, and goes red when the sample's `IsVisible` test is removed |

Not a row here: LibKa0s can make the save box's two-second timer cancelable. That is reported to the main session.
