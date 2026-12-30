Delta: LibKa0s v1.150.0 -> v1.151.1

Step `libka0s` of the pre-release chain, 2026-12-31. The range holds two releases, v1.151.0 and v1.151.1. Both tags are
local in `../LibKa0s`; `v1.151.1^{commit}` is `9c695040eeac9f87a2e699f183d5bbecc56bcfad`.

## Base

`CLAUDE.md`'s provenance line named v1.150.0, and so did it at the last commit that touched either payload (`8a0a38b`,
`git log -1 -- libs/LibKa0s tests/_kit`). The newest earlier bundle is `2026-12-30-v1.150.0`. Every tag this addon
vendored since its first bundle has a record (3h's listing is empty), so no span bundle is owed.

## Payload before the copy

`diff -rq` of the v1.150.0 extract against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the callout
sound packs and the ten Forever files are missing here. Nothing had forked.

## Per-file minors

`diff -rq` of the two extracts, and each file's constant:

| File | v1.150.0 | v1.151.1 |
|---|---|---|
| `Options.lua` | 43 | 45 |
| `OptionsWidgets.lua` | 49 | 51 |
| `OptionsSaveBox.lua` | none | 2 (new) |
| `WidgetsSaveBox.lua` | none | 2 (new) |

`LibKa0s.xml` loads the two new files, after `OptionsWindowTab.lua` and `WidgetsToolScale.lua`.

## Test kit

Revision 84, unchanged: the two `testkit/` extracts are identical. Both payloads were copied whole all the same.

## Consumption

Both majors that moved are looked up here: Options in `settings/OptionsSetup.lua` and `modules/ShowroomControls.lua`,
Widgets in the showroom, `core/LibKa0sSkinTester.lua` and others.

## Contract changes under the majors this addon looks up

Read from the v1.150.0 and v1.151.1 documents of both majors (`docs/api/Options/`, `docs/api/Widgets/`) and the
`Options.lua` and `OptionsWidgets.lua` diffs.

- **A `dialogControl = "EditBox"` row is a save box** (OptionsWidgets 50). This addon has no such row:
  `grep -rn dialogControl core modules settings` finds nothing.
- **`applyDefault` answers exactly `false` for a row it leaves alone** (Options 45). `settings/OptionsSetup.lua` hands
  over `NS.SchemaRuntime.ApplyDefault`, the library's own, which answers `false` for a row with no default or an exempt
  one. Nothing to change.

## Blockers: what this release owes, done in the re-vendor's commit

1. `O.DropSaveDrafts()` in the profile changed, copied and reset handler: `reloadProfile` in
   `core/LibKa0sSkinTester.lua`, before its refresh. Case in `tests/test_profiles.lua`, red without the call.
2. `tests/loader.lua` lists library files by name: `WidgetsSaveBox.lua` and `OptionsSaveBox.lua` added in XML order.
3. The Options stand-in in `settings/OptionsSetup.lua` gains `SaveBox`, `SaveBoxState` and `DropSaveDrafts`.
   `tests/test_surface_parity.lua` was red without them.
4. A suite pinning a moved minor: none here.
5. A smoke row for the addon's text rows: there is no text row. The showroom sample's row covers the box itself
   (`02_CANDIDATES.md`).

## Declarations

- **Icons:** the 14 names kept. The save box draws Media's `confirm`, already declared.
- **Forever:** `no.` kept. No addon file reads ForeverDB, Recipes or GatherNodes. `LibKa0sSkinTester.toc` loads
  `LibKa0s.xml` alone.
