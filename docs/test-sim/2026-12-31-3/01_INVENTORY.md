# Test and sim re-look, 2026-12-31 (third): 01 Inventory

`/dev-copilot:wow-test-sim-mode-data release orchestrated` (dev-copilot 3.2.0), the `sim` step of
`/dev-copilot:wow-pre-release`. Repo `LibKa0sSkinTester`, branch `feat/2026-12-30-pre-release`, HEAD `880719b`.

- **Why again:** `6f62a06` and `880719b` changed the TOC and `core/` after the bundle before this one.
- **Standard:** v2.154.0 (2026-12-31), as in that bundle: the sibling `../WowAddonStandards` checkout, clean, HEAD
  `e0d5927` = `git ls-remote origin master`. It has not moved since, so no section was read again.
- **LibKa0s:** v1.152.0, unchanged. This addon does not use `LibKa0s-Sim-1.0`.
- **Clients:** `retail+forever`; TOC `## Interface: 120107, 16001`.
- **Builds on** `docs/test-sim/2026-12-31-2/`. Its inventory stands whole. The diff since its commit was read in full.

## What changed since

| File | Change | Reaches what the addon draws? |
|---|---|---|
| `LibKa0sSkinTester.toc` | Load-order comments; no line moved | No |
| `core/LibKa0sSkinTester.lua:150` | The stand-down comment names the save box's library timer | No |
| `docs/module-map.md` | One load-order cell | No |
| `tests/test_disabled.lua` | Cases 1 and 4 count the client's timer queue too, and fire the save box's timer after the disable | No; group F, below |

**Group F, suites.** Case 4 now covers the just saved sample (F26) with the addon disabled: its timer fires, and it
writes, prints and shows nothing. Every other group, the client split and the secret-value answer are as they were.

## 1.7 Baseline

| Run | Result |
|---|---|
| `ka0s-bounded luacheck .` | 0 warnings, 0 errors in 97 files |
| `lua tests/run.lua`, serial and with 4 jobs | 1129 passed, 0 failed, 1 skipped |
| `KA0S_KIT_CLIENT=forever lua tests/run.lua`, serial and with 4 jobs | 1129 passed, 0 failed, 1 skipped |
