# Final summary: Ka0s Skin Tester, review of 2026-12-08

This summary is written as if every change in `02_PROPOSED_CHANGES.md` has landed and every check in `03_SMOKE_TESTS.md` has passed. It is the "what shipped" record for that cycle, not a statement that the work is done today.

## Headline

This cycle made the Skin Tester's performance evidence honest and its skin changes cheaper. It also hardened two places where one failure used to cost more than it should.

- **Perf evidence.** The `repaint` bucket now times all of the showroom's own redraw work, not one listener of nine, and a new suite proves both buckets are reached.
- **Cheaper skin changes.** Font widths are measured once per set of registered faces instead of on every skin change, and a hidden showroom no longer redraws at all.
- **Collision check.** The `/st` check now sees a collision with another AceConsole addon in either load order, and it no longer walks the whole global table.
- **Section isolation.** A showroom section that fails to build costs only itself.
- **Smaller fixes.** The launcher's *Enabled* tick agrees with the panel during a perf capture, the window keeps its dropped position across scale changes, and a stale stored skin is repaired when a card is clicked.
- **Re-vendor.** The addon is now on the sweep's LibKa0s tag.

## Counts

**Critical fixed: 0, High fixed: 0, Medium fixed: 5, Low fixed: 9.**

Deferred:

- **F-008** (opacity 0 is invisible but mouse-live) is deferred if the owner prefers the upstream floor on the composed Master opacity row. The host-side hide changes what "0%" means, so it waits for a ruling.
- **F-009** (private Options members) is fixed only once LibKa0s ships a public member and this addon re-vendors. It is counted as fixed above only if milestone M5 completes in the cycle.

## Changes by theme

### T1: perf evidence that says what it claims

- **What changed:** every showroom section registers its redraw with the showroom, and one bracketed listener runs them all, so the `repaint` row in a `/st perf` capture covers the addon's whole skin-change work. A new suite pins that `build` and `repaint` are each noted with capture on and neither with capture off. The offline runner pins its repaint ceiling per client profile.
- **Why it mattered:** the old bucket wrapped only the selector and footer refresh, so the first capture would have understated the addon's cost. No test would have noticed a bracket going missing. The offline runner failed under the Forever profile.
- **Findings / changes:** F-001, F-005, F-006 / C-01, C-07, C-08.
- **Files:** `modules/Showroom.lua`, `modules/ShowroomControls.lua`, `modules/ShowroomFonts.lua`, `modules/ShowroomHud.lua`, `modules/ShowroomOverlays.lua`, `modules/ShowroomOwner.lua`, `modules/ShowroomTextures.lua`, `modules/ShowroomValues.lua`, `modules/ShowroomWidgets.lua`, `tests/test_perf_buckets.lua`, `tests/run.lua`, `tests/perf.lua`, `docs/performance.md`.

### T2: skin changes the showroom cannot show cost nothing

- **What changed:** the Faces and widths section caches its measurements and re-measures only when LibSharedMedia registers a font, or when `/st widths` asks. Redraws are skipped while the window is hidden and run once when it next opens.
- **Why it mattered:** every skin change re-measured 9 skins × 3 roles in-client, and redrew a hidden window, even for a disabled addon.
- **Findings / changes:** F-002 / C-01, C-02.
- **Files:** `modules/ShowroomFonts.lua`, `modules/Showroom.lua`.

### T3: `/st` collisions, seen in every order

- **What changed:** the addon checks before registering whether AceConsole's `ACECONSOLE_ST` is already taken, and whether a later AceConsole addon replaced its handler. It finds non-Ace owners by walking `SlashCmdList`, and never unregisters another addon's command.
- **Why it mattered:** the old check skipped the one key two AceConsole addons share, so the most common collision went unreported in both directions.
- **Findings / changes:** F-003, F-014 / C-03.
- **Files:** `settings/Slash.lua`, `core/LibKa0sSkinTester.lua`, `tests/test_slash.lua`, `docs/slash-dispatch.md`, `README.md`.

### T4: a broken sample costs only itself

- **What changed:** each section builds under its own `pcall`, with a one-line caption and one debug line on failure. The window is published only once it is fully built.
- **Why it mattered:** one raising sample used to leave a half-built window cached for the whole session.
- **Findings / changes:** F-004 / C-04.
- **Files:** `modules/Showroom.lua`, `locales/enUS.lua`, `tests/test_showroom.lua`.

### T5: small UX and correctness repairs

- **What changed:** the launcher's *Enabled* follows the `disabled` hold. The showroom's saved position is scale-free and opts out of the client's layout cache. A click on a card repairs a stored skin key that no skin carries. F-008 lands per the owner's ruling.
- **Why it mattered:** each was a small disagreement between what the player sees and what is stored or true.
- **Findings / changes:** F-007, F-008, F-012, F-015 / C-05, C-06.
- **Files:** `core/LauncherSetup.lua`, `modules/Showroom.lua`, `core/Util.lua`, `modules/Selector.lua`, `tests/test_launcher.lua`, `tests/test_showroom.lua`, `tests/test_selector.lua`.

### T6 and T7: naming, comments, re-vendor

- **What changed:** brand and folder literals now read `NS.BRAND_NAME` / `addonName`. Five stale comments are corrected. LibKa0s is re-vendored to the sweep's tag.
- **Findings / changes:** F-010, F-011, F-013 / C-09, C-10.
- **Files:** `settings/SchemaSetup.lua`, `settings/OptionsSetup.lua`, `modules/Diagnostics.lua`, `settings/Schema.lua`, `locales/enUS.lua`, `libs/LibKa0s/**`, `tests/_kit/**`, `CLAUDE.md`.

## API and behavior changes

- `/st` collision: in the earlier-AceConsole case the addon no longer registers `/st` at all, and it reports the collision once. Help and landing rows show `/skintester` only if the Slash library's display hook exists (see T3 in `02`).
- Showroom: sections redraw on open after a hidden skin change, not at the moment of the change. A failing section shows a caption.
- Launcher menu: *Enabled* stays ticked during a perf capture.
- New locale key: the section-failure caption.
- No slash verb, setting path, stored key or default changed.

## SavedVariables and migration

There is no schema bump. `db.global.windows.<name>` keeps its shape (`point`, `relPoint`, `x`, `y`), and the stored offsets are now scale-free. An existing record is read as-is once, which is exact for a player at scale 1. A player who had both dragged the window and changed scale may see it shift once.

## Deprecated-API migrations

None. The review found no deprecated or removed API in the addon's own code.

## Performance impact

To be filled from records only:

- **Offline (`tests/perf.lua`):** skinRepaint before is 1624.0 API / 274949.3 B per change (Retail, 2026-12-08), and after is the re-pinned figure in `tests/perf.lua`. A scratch measurement of C-02 alone showed 264805.0 B (−10.1 KB) with an unchanged API count. Compare within one run on one machine only.
- **In-client:** the first committed capture under `docs/perf-analysis/<stamp>/` (smoke "Performance spot-check"), with its `build` and `repaint` bucket figures. No capture existed before this cycle, so there is no before figure.

## Test and complexity movement

- **Pass count:** 968 → 977 (+3 C-07, +2 C-03, +1 C-04, +1 C-05, +2 C-06), the same on both kit profiles. `docs/test-cases.md` and the README badge moved in each case's commit.
- **Complexity:** before, 0 warnings and max CCN 14 (fresh, 2026-12-08). C-03's `CheckSlashCollision` and C-04's `buildSections` gain branches. The next release's regeneration should confirm both stay under CCN 15. `docs/automated-tests/RESULTS.md` (stale since `9c3debb`) is regenerated at release, not here.

## Known follow-ups

- **F-008:** waiting on the owner's ruling, host hide or upstream floor.
- **F-009 and T3's display hook:** waiting on a LibKa0s release, then a re-vendor.
- **F-012(a):** whether the client's layout cache applies to a lazily created named frame was not verified in-client. The `SetUserPlaced(false)` opt-out costs nothing either way.
- **The `probe` verb (standard v2.127.0):** out of review scope. Whether this addon owes one is an audit question.

## Verification evidence

- `docs/reviews/2026-12-08/03_SMOKE_TESTS.md` with its sign-off table filled in.
- The commit range on `feat/2026-12-08-collection-sweep` from the T0.1 re-vendor to T4.1, and the M5 re-vendor when it lands.

## Suggested PR description

```
Skin Tester: honest perf buckets, cheaper skin changes, /st collision fix (review 2026-12-08)

- repaint bucket now wraps every section redraw; buckets pinned reached (F-001, F-005)
- font widths cached per registered-face set; hidden showroom no longer redraws (F-002)
- /st collision detected against AceConsole in both load orders; SlashCmdList walk, not _G (F-003, F-014)
- a failing showroom section costs only itself; window published after its build (F-004)
- offline repaint ceiling pinned per client profile (F-006)
- launcher Enabled follows the disabled hold (F-007); scale-free window position (F-012);
  stale stored skin repaired on pick (F-015); brand/folder constants, stale comments (F-010, F-011)
- re-vendor LibKa0s to the sweep tag (F-013)

Tests: 968 -> 977 on both kit profiles; luacheck 0/0.
Deferred: F-008 (owner ruling), F-009 (needs a LibKa0s public member + re-vendor).
```
