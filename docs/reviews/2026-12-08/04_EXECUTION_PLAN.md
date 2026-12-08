# Execution plan: Ka0s Skin Tester, review of 2026-12-08

This covers the 15 findings in `01_FINDINGS.md` (5 Medium, 10 Low), delivered through changes C-01 to C-10 in `02_PROPOSED_CHANGES.md`.

**Git:** the work lands on the current branch `feat/2026-12-08-collection-sweep` only on the owner's go-ahead (versioning-git). Every commit must pass the gate before it lands:

- `lua tests/run.lua`
- `KA0S_KIT_CLIENT=forever lua tests/run.lua`
- `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0)

`docs/test-cases.md` and the README badge move in the same commit as any case they count.

## Milestones

### M0: re-vendor (F-013), first, because it moves the perf figures

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T0.1 | revendor | C-10 / F-013 | `libs/LibKa0s/**`, `tests/_kit/**`, `CLAUDE.md` provenance line, `docs/revendor/<date>-<tag>/`, `tests/perf.lua` re-pin + `docs/performance.md` if the figures move |

**Done when:** the provenance line names the sweep's tag. Cross-addon class 2 run from the siblings directory prints a single line. The gate is green on both profiles. `tests/perf.lua` is re-pinned with its reason if the figures moved.

**Checkpoint A (human):** confirm the re-vendor tag, and that classes 2 and 3 are clean before any local change is stacked on it.

### M1: perf evidence and repaint work (F-001, F-002, F-005, F-006)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T1.1 | lua-refactorer | C-01 / F-001, F-002b | `modules/Showroom.lua`, `modules/ShowroomControls.lua`, `modules/ShowroomFonts.lua`, `modules/ShowroomHud.lua`, `modules/ShowroomOverlays.lua`, `modules/ShowroomOwner.lua`, `modules/ShowroomTextures.lua`, `modules/ShowroomValues.lua`, `modules/ShowroomWidgets.lua` |
| T1.2 | lua-refactorer | C-02 / F-002a | `modules/ShowroomFonts.lua` |
| T1.3 | test-author | C-07 / F-005 | `tests/test_perf_buckets.lua` (new), `tests/run.lua` (suite list), `docs/test-cases.md`, `README.md` badge |
| T1.4 | test-author | C-08 / F-006 | `tests/perf.lua`, `docs/performance.md` |

**Done when:**
- Both buckets are pinned reached (3 new cases), and the suite is at 971 on both profiles.
- `tests/perf.lua` exits 0 on **both** profiles. Its bytes figure is re-measured after T1.1 and T1.2, and re-pinned with the reason beside it.
- `docs/performance.md`'s bucket table and Ceiling column describe the new scope.

**Checkpoint B (human):** read the new offline figures beside the old ones (same machine, same run day), and confirm that the `repaint` bucket now wraps all section redraws.

### M2: resilience and slash (F-003, F-004, F-014)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T2.1 | lua-fixer | C-04 / F-004 | `modules/Showroom.lua`, `locales/enUS.lua`, `tests/test_showroom.lua`, `docs/test-cases.md`, `README.md` badge |
| T2.2 | lua-fixer | C-03 / F-003, F-014 | `settings/Slash.lua`, `core/LibKa0sSkinTester.lua`, `tests/test_slash.lua`, `docs/slash-dispatch.md`, `README.md` (Usage line), `docs/test-cases.md`, `README.md` badge |
| T2.3 | upstream-liaison | T3 conditional upstream ask (`displaySlash`) | handoff note only; no local file |

**Done when:**
- A raising section leaves the rest built (1 case), and both Ace orders are detected (2 cases). The suite is at 974.
- `docs/slash-dispatch.md`'s "When another addon holds `/st`" describes the new detection.

**Checkpoint C (human):** in-client C-03 and C-04 from `03_SMOKE_TESTS.md`.

### M3: small repairs (F-007, F-008, F-012, F-015)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T3.1 | ux-cleanup | C-05 / F-007 | `core/LauncherSetup.lua`, `tests/test_launcher.lua`, `docs/test-cases.md`, `README.md` badge |
| T3.2 | ux-cleanup | C-06 / F-012, F-015 | `modules/Showroom.lua`, `core/Util.lua`, `modules/Selector.lua`, `tests/test_showroom.lua`, `tests/test_selector.lua`, `docs/test-cases.md`, `README.md` badge |
| T3.3 | ux-cleanup | C-06 / F-008 | **blocked on the owner's ruling** (host-side hide vs upstream floor); `modules/Showroom.lua` if host-side |

**Done when:** the suite is at 977, and the owner has ruled on F-008 and the ruling is implemented or recorded as deferred.

### M4: naming and comments (F-010, F-011)

| Task | Owner role | Implements | Files |
|---|---|---|---|
| T4.1 | docs-cleanup | C-09 | `settings/SchemaSetup.lua`, `settings/OptionsSetup.lua`, `modules/Diagnostics.lua`, `settings/Schema.lua`, `locales/enUS.lua` |

**Done when:** the gate is green and `grep -n '"Ka0s Skin Tester"\|"LibKa0sSkinTester"' settings modules` returns only the TOC-adjacent constants.

### M5 (cross-repo): upstream (F-009, and the conditional asks)

| Task | Owner role | Implements | Where |
|---|---|---|---|
| T5.1 | upstream-liaison | F-009: public media-picker member | LibKa0s repo, `LibKa0s/OptionsMedia.lua`, OptionsMedia minor +1 |
| T5.2 | upstream-liaison | T3's `displaySlash` (only if needed) | LibKa0s repo, `LibKa0s/Slash.lua`, Slash minor +1 |
| T5.3 | upstream-liaison | F-008 alternative (only if the owner picks it) | LibKa0s repo, `LibKa0s/OptionsComposeMaster.lua` |
| T5.4 | revendor | consume the release | this repo: a **re-vendor commit** to the tag that ships T5.1, then switch `modules/ShowroomControls.lua:96-102` to the public member in a following commit |

**Done when (exit criterion):** a re-vendor commit in this repo names the LibKa0s tag that ships the public member, and `modules/ShowroomControls.lua` no longer reads a `__` member. This milestone never edits `libs/` by hand.

## Critical path and concurrency map

- **M0 → everything:** the re-vendor moves `tests/perf.lua`'s figures and the payload, so it lands first.
- **`modules/Showroom.lua`** is touched by T1.1, T2.1, T3.2 and T3.3, so they **must serialize** in that order.
- **`modules/ShowroomFonts.lua`** is touched by T1.1 and T1.2, so they **serialize**: T1.1 first, then T1.2.
- **`tests/perf.lua`** is touched by T0.1 (re-pin) and T1.4, so they **serialize**.
- **`docs/test-cases.md` and `README.md`** are touched by every case-adding task (T1.3, T2.1, T2.2, T3.1, T3.2), so they **serialize** on the inventory. Regenerate it with `lua tests/run.lua --list > docs/test-cases.md` in each one.
- **`settings/Slash.lua` (T2.2)** and **`core/LauncherSetup.lua` (T3.1)** have disjoint files. They are **parallelizable** apart from the shared inventory, so merge the inventory last.
- **T4.1** touches `settings/OptionsSetup.lua`, `settings/SchemaSetup.lua`, `settings/Schema.lua`, `modules/Diagnostics.lua` and `locales/enUS.lua`. `locales/enUS.lua` is shared with T2.1, so serialize after T2.1. Everything else in T4.1 is **parallelizable** with M1-M3.
- **M5** is a separate repository and **parallelizable** with M1-M4. Its consumer step, T5.4, waits for the release.

## Checkpoints

- **A**, after M0: the re-vendor tag and the cross-addon classes.
- **B**, after M1: the new perf scope and figures.
- **C**, after M2: the in-client collision and section-isolation checks.
- **D**, before M3's T3.3: the owner's ruling on F-008.
- **E**, after M5's release: the re-vendor and the switch to the public member.

## Commits

One commit per task, each green on both profiles:

1. `T0.1: re-vendor LibKa0s <tag> (F-013)`
2. `T1.1: one skin-change listener, bracketed and gated on the shown window (F-001, F-002)`
3. `T1.2: cache the per-skin width measurement, invalidated on a new font (F-002)`
4. `T1.3: pin that the build and repaint buckets are reached (F-005)`
5. `T1.4: per-profile repaint ceiling in the offline runner (F-006)`
6. `T2.1: a section that raises costs only itself; publish the window after its build (F-004)`
7. `T2.2: /st collision check sees AceConsole in both orders and walks SlashCmdList, not _G (F-003, F-014)`
8. `T3.1: the launcher's Enabled tick follows the disabled hold (F-007)`
9. `T3.2: scale-free window position and user-placed opt-out; repair a stale stored skin on pick (F-012, F-015)`
10. `T3.3: <per the owner's F-008 ruling>`
11. `T4.1: brand and folder constants; correct stale comments (F-010, F-011)`
12. `T5.4a: re-vendor LibKa0s <tag> (public media picker)`, then `T5.4b: showroom uses the public media-picker member (F-009)`

Each message ends with the session's attribution lines when an agent commits.
