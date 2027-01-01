# Test and sim re-look, 2026-12-31: 03 Fix list

No new gap. No P1, no P2, and nothing left for later. One answered row was open for this step, and this run built it.

| ID | Question id | Priority | Gap | Fix | Files | Smoke owed |
|---|---|---|---|---|---|---|
| TS-4 of 2026-12-30 | `SIM:2026-12-14:TS-8` | P3 | The reason there is no test mode was prose, not a ratified deviation | One row under *Documented deviations*, and a pointer to it | `docs/ARCHITECTURE.md`, `docs/settings-panel.md` | none |

## Closed since the last re-look

The `fixes` step built the other three rows the owner accepted: TS-1 (`SIM:2026-12-14:TS-7`) in `23adbd7`, TS-2
(`SIM:2026-12-26:TS-2`) in `0db7961`, TS-3 (`SIM:2026-12-30:TS-3`) in `dd3b208`. The figure box (`SKT-15`) is `35c68c7`,
and the save box samples are `0ae43e3`.

## Side findings (reported, left alone)

- The Escape finding of 2026-12-30 is fixed (`396bebb`).
- The two of 2026-12-14 stand: the picker over a folded showroom shows only its title bar, and no perf scenario folds it.

## Upstream items

None.
