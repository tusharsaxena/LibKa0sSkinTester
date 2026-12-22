Delta: LibKa0s v1.138.0 -> v1.139.0

# 01 Delta

Written 2026-12-22 by item FU-RV-LibKa0sSkinTester of the Ka0sAddonsCommonTasks IR follow-ups run
(`docs/2026-12-22-IR_FOLLOWUPS/`). Non-interactive: no interview, no GitHub issue. Payload taken from the
local tag: `git -C ../LibKa0s archive v1.139.0 LibKa0s testkit tools | tar -x`.

## 3a. Claimed version and base

- `grep -n '[Bb]undles' CLAUDE.md` -> `CLAUDE.md:42: Bundles [LibKa0s](...) v1.138.0 (MIT).`
- Last payload commit: `git log -1 --format=%H -- libs/LibKa0s tests/_kit` -> `07b19c3`
  (IR-RV-LibKa0sSkinTester: re-vendor LibKa0s v1.138.0), whose CLAUDE.md names v1.138.0. They agree.
- Payload today equals the v1.138.0 archive (`diff -rq --strip-trailing-cr` clean apart from the undeclared
  icons, the sound packs and the seven Forever paths the earlier prune removed; kit identical).
- **Base: v1.138.0.** `git -C ../LibKa0s log --oneline v1.138.0..v1.139.0`: 9 commits (FU-LK-VB, FU-LK-POOL,
  FU-LK-KEEP, FU-LK-163, FU-LK-TIPFONT, FU-LK-REV, FU-LK-REL x3). `git diff --stat v1.138.0 v1.139.0 --
  LibKa0s testkit`: 9 files changed, 2153 insertions, 186 deletions (no testkit file).
- Step 0 for this addon: newest single-tag bundle `2026-12-22-v1.138.0` states base v1.137.0, and the
  provenance before `07b19c3` was v1.137.0: ok. No base correction.

## 3b. Actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR ...' libs/LibKa0s/*.lua`: every file at its v1.138.0 minor. Line
and bytes agree.

## 3c. Per-file minor delta (only the files that moved; every other file unchanged)

Files from the tag's `LibKa0s.xml` and `LibKa0sForever.xml`:

| File | Old | New |
|---|---|---|
| `TooltipBlock.lua` | local MAJOR, MINOR = "LibKa0s-TooltipBlock-1.0", 4 | local MAJOR, MINOR = "LibKa0s-TooltipBlock-1.0", 5 |
| `TooltipBlockRoles.lua` | local ROLES_MINOR = 1 | local ROLES_MINOR = 2 |
| `WidgetsReorder.lua` | local REORDER_MINOR = 8 | local REORDER_MINOR = 9 |
| `WidgetsReorderPool.lua` | local POOL_MINOR = 1 | local POOL_MINOR = 2 |
| `WidgetsVirtualBand.lua` | local BAND_MINOR = 1 | local BAND_MINOR = 2 |
| `ExportWindow.lua` | local WINDOW_MINOR = 3 | local WINDOW_MINOR = 4 |
| `ExportChat.lua` | (new) | local CHAT_MINOR = 1 |
| `OptionsTabbed.lua` | local TABBED_MINOR = 5 | local TABBED_MINOR = 6 |

No consumer file is behind: no cross-major skew. One file is new, `ExportChat.lua`, listed in `LibKa0s.xml`
after `ExportWindow.lua`.

## 3d. Diffs

Before the copy: content differs in the eight files above plus `LibKa0s.xml`, and `ExportChat.lua` is `Only
in` the tag. After the copy, before the prune: `diff -r --strip-trailing-cr` over both payloads empty;
`diff -rq` (bytes) empty. After the prune: only `Only in <tag>/media/icons` (213 undeclared icon lines),
`Only in <tag>/media/sounds` and `Only in <tag>` for the seven Forever paths.

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v /libs/ | grep -v
/tests/`: unchanged from the v1.138.0 bundle. Of the majors that moved, the addon looks up Widgets
(`core/LibKa0sSkinTester.lua:80`, `modules/Selector.lua:31`, `modules/Showroom*.lua`) and Options
(`settings/OptionsSetup.lua:17`, `modules/ShowroomControls.lua:99`). It never looks up Export or TooltipBlock.

## 3f. Kit revision

`grep -n 'Kit.VERSION' testkit/framework.lua tests/_kit/framework.lua`: 81 -> 81 (the kit did not move in
this range). Both payloads are still copied together in one commit (the pairing rule).

## 3g. Contract delta, and the blockers

Majors this addon consumes whose minor moved: Widgets (WidgetsReorder 9, WidgetsReorderPool 2,
WidgetsVirtualBand 2) and Options (OptionsTabbed 6). Source: LibKa0s `CHANGELOG.md` v1.139.0 block at the
tag, each section's *What a consumer owes*. Every surface is opt-in; a caller passing none of the new options
behaves as in v1.138.0. The addon has no `ReorderList`, `ReorderPool`, `VirtualBand`, kept-body or export
site (`grep -rn 'ReorderList\|ReorderPool\|VirtualBand\|KeepOwn\|KeepDefer\|ExportWindow\|TooltipBlock'`
outside `libs/` and `tests/_kit/`: none).

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: none.

### Blockers (fixed in the re-vendor commit)

1. **The hand-typed library loader** (`tests/loader.lua` `LIBKA0S`): adds `ExportChat.lua` after
   `ExportWindow.lua` (CHANGELOG v1.139.0 FU-LK-163 "What a consumer owes"). Caught by the harness case
   "the explicit LibKa0s list matches LibKa0s.xml, in XML order".
2. **The Options degradation stub** (`settings/OptionsSetup.lua`): `KeepOwn` (answers false, records
   nothing) and `KeepDefer` (answers a `part` that runs its fill, a no-op `done`, and false), the live
   shapes of `libs/LibKa0s/OptionsTabbed.lua` `O.KeepDefer`'s no-body path. Caught by
   `tests/test_surface_parity.lua` via `Kit.assertSurfaceParity` (OptionsTabbed minor 6 "What a consumer
   owes").

No suite here pins a TooltipBlock, Widgets, Export or Options `MODULES` minor, and no perf ceiling moved.

## 3h. Span bundle

`vendored.txt` minus `recorded.txt` (the audit's listing plus the CLAUDE.md roll walk): empty. No span
bundle.

## 3i. Declarations

- `LibKa0s icons:` kept unchanged at the next line under the provenance line: chevron-down, chevron-up,
  clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.
- No `LibKa0s sounds:` line: sounds none (unchanged).
- `LibKa0s forever: no.` kept. The TOC lists `libs\LibKa0s\LibKa0s.xml` only, never `LibKa0sForever.xml`.
- Hand icon lists have drifted before (KickCD, WhatGroup `tests/test_mediasetup.lua`); the owner's in-client
  smoke is the backstop for a name the host forgot to declare.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/`: 8 lines in
`tests/test_mediasetup.lua`, reading declared names or the shipped folder against the catalog, as at
v1.138.0; green after the prune. No change.
