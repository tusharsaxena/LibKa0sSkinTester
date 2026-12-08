# 05 — Execution plan: Ka0s Skin Tester

Ordered by impact, then by dependency. Each step lands as its own commit on the working branch and keeps
`lua tests/run.lua` and `luacheck .` green (the commit gate). Figures match `02_DEVIATIONS.md`: 11 roots, 11
total, 8 MUST failures.

| # | ID | Grade | Step | Done when |
|---|---|---|---|---|
| 1 | SKT-01 | Medium | Publish `NS.IsDisabled()` (the `disabled` hold), and use it in `core/LauncherSetup.lua:57` and in `settings/Slash.lua`'s `isEnabled`. Add a step-8 perf-hold menu case to `tests/test_disabled.lua`. | The new case is green and goes red when line 57 reverts. |
| 2 | SKT-02 | Low | Add `R.OnLooks` and route the six `OnLooksChanged` registrations through it. Extend step 6 with a redraw spy. | Step 6 asserts no redraw while disabled, and passes. |
| 3 | SKT-03 | Low | Step 1 takes `T_on`/`F_on`, step 5 surveys `F_on`, step 7 iterates `NS.COMMANDS`. | The suite asserts all ten steps as written. Regenerate `docs/test-cases.md` and the README badge in the same commit. |
| 4 | SKT-04, SKT-06 | Low | Fix the two trigger cells, add the `forever-probes.md` row, and triage issue #1 (spill or label). | `test_doc_structure` stays green, and the map reads true against the tree. |
| 5 | SKT-05 | Low | Add the `Page \| Covers` table to `docs/settings-panel.md`. | The table lists all three pages. |
| 6 | SKT-07 | Low | Add the one-line LAYERS pointer to `docs/ARCHITECTURE.md`. | `grep -n 'LAYERS' docs/ARCHITECTURE.md` gives one hit. |
| 7 | SKT-09 | Low | Add Pillow's install and verify commands to `DEPENDENCIES.md`. | Both commands are present and runnable. |
| 8 | SKT-11 | Low | Convert the README FAQ to a table. | `## FAQ` holds a two-column table. |
| 9 | SKT-10 | Info | Qualify the `issue #10` comments when the files are next touched. | Opportunistic. |
| 10 | SKT-08 | Info | At the first release, produce the release bundle. | `manifest.json` has `release` set and the gate is evaluated. |

Steps 1–3 touch code and tests. Steps 4–8 are docs only and can land in one commit.

## Adoption declines, collated for owner review (no issue filed)

At the owner's direction, adoption declines are **not** filed as issues. They are collected here for the owner to
review. These are the ratified register rows plus the one new commencement item from this run. None carries a
severity, and none is counted above.

| What is declined or deferred | Rule | Where it is recorded | Decided | Re-check trigger |
|---|---|---|---|---|
| Route (b), not route (a), for `enabled` on a library-absent load | `options-ui-§1` | `docs/ARCHITECTURE.md:193` | 2026-10-26 | Per the row |
| Empty `R_on` (the addon registers no events) | `slash-commands-§7` | `docs/ARCHITECTURE.md:194` | 2026-10-26 | A first registration |
| *Ignore settings panel* defaults off | `skinning-§3`, `skinning-§9` | `docs/ARCHITECTURE.md:195` | 2026-11-17 | Per the row |
| No lock mark on the showroom | `standalone-windows` | `docs/ARCHITECTURE.md:196` | 2026-11-19 | Per the row |
| `docs/forever-probes.md` (v2.127.0) | `documentation-§3` | Not yet recorded (SKT-06) | — | Expected *Not applicable*; the owner confirms |

Re-vendoring from LibKa0s v1.124.1 to the current v1.128.0 is a scheduling choice, not a decline. It is listed so
the owner sees it.
