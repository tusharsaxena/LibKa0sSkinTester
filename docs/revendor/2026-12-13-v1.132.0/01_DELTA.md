Delta: LibKa0s v1.131.1 -> v1.132.0

# 01 Delta

Written 2026-12-13 by item RV-ST of the Ka0sAddonsCommonTasks 2026-12-13 issue batch
(`docs/2026-12-13-ISSUE_BATCH/`, milestone M2), before the copy. Tag `v1.132.0` is local, not yet pushed, and
points at commit `0c70eaf4` (`git -C ../LibKa0s rev-parse v1.132.0^{commit}`). The payload is
`git -C ../LibKa0s archive v1.132.0 LibKa0s testkit tools`, never the working tree.

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `docs/revendor/2026-12-10-v1.131.0/` states base v1.129.0; the provenance line before
the commit that vendored v1.131.0 (`bc9c6d2`) named v1.129.0. **ok**, no base correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 41:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.131.1 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # 5b117e5 RV-1311: re-vendor LibKa0s v1.131.1
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'   # ... v1.131.1
diff -rq --strip-trailing-cr <archive v1.131.1>/testkit tests/_kit     # no output: kit matches
diff -rq --strip-trailing-cr <archive v1.131.1>/LibKa0s libs/LibKa0s   # only the undeclared icons and
                                                                         # media/sounds/callout (no sounds line)
```

Both walks agree: **base v1.131.1**. `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` is 10 commits;
`git -C ../LibKa0s diff --stat v1.131.1 v1.132.0 -- LibKa0s testkit` is 11 files changed, 1047 insertions(+),
29 deletions(-). No file under `LibKa0s/media` moved.

## 3b. Actual version

The vendored minors match the v1.131.1 archive file for file (the `diff -rq` above prints no `differ` line).

## 3c. Per-file minor delta (only the files that moved; every other XML file is unchanged)

The loop over `git -C ../LibKa0s show v1.132.0:LibKa0s/LibKa0s.xml`:

| File | old | new |
|---|---|---|
| SkinEUI.lua | EUI_MINOR 4 | EUI_MINOR 5 |
| WidgetsHeader.lua | HEADER_MINOR 4 | HEADER_MINOR 5 |
| WidgetsFramePick.lua | (new) | FRAMEPICK_MINOR 1 |
| OptionsTabs.lua | TABS_MINOR 18 | TABS_MINOR 19 |
| OptionsComposeMaster.lua | MASTER_MINOR 2 | MASTER_MINOR 3 |
| Perf.lua | MINOR 18 | MINOR 19 |
| Sim.lua | MINOR 8 | MINOR 9 |

One file is new (`WidgetsFramePick.lua`, loaded after `WidgetsDragPlace.lua`); none was removed. No cross-major
skew, no `NEEDS_*` floor rises.

## 3d. Both diffs (before the copy)

```sh
diff -rq --strip-trailing-cr <archive v1.132.0>/LibKa0s libs/LibKa0s   # LibKa0s.xml and the seven files above,
                                                                         # the undeclared icons, media/sounds/callout
diff -rq --strip-trailing-cr <archive v1.132.0>/testkit tests/_kit     # README.md, framework.lua;
                                                                         # Only in archive: real_name.lua
```

No `Only in libs/LibKa0s` line: nothing removed upstream survives here.

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit
--exclude-dir=tests`: Core (2 sites), DebugLog, Env, Feed, Launcher, Lifecycle, Media, Options (2), Perf, Schema,
Skin (9), Slash, Tooltip, Widgets (5). Unchanged from the v1.131.0 bundle.

Moved and consumed: **Options** (OptionsTabs, OptionsComposeMaster), **Widgets** (WidgetsHeader,
WidgetsFramePick), **Skin** (SkinEUI) and **Perf**. Moved and not looked up: Sim.

## 3f. Kit revision

`grep -n 'Kit.VERSION'`: 75 in the archive, 74 in `tests/_kit/framework.lua`. Revision 75 adds `real_name.lua`
(`Kit.guardRealName`, `Kit.assertNoRealName`, `Kit.REAL_NAME`, published by `Kit.expose`). Both payloads are
copied whole, so the pairing rule holds by construction. No suite pins `KIT_VERSION`
(`tests/test_harness.lua:24` asserts only `>= 1`); `docs/testing.md:30` names the revision and rolls to 75.

## 3g. Contract delta

Majors read: Options, Widgets, Skin, Perf, against the tag's `CHANGELOG.md` v1.132.0 block (lines 1-62).

- **OptionsTabs 19** (`muted`): opt-in tab field. No tab here passes it. No change.
- **OptionsComposeMaster 3**: only the `lockIsPreview` *Lock frame* tooltip sentence moved. `settings/Panel.lua`'s
  `MasterControls` call has no Lock frame row, and no suite or smoke row quotes the sentence
  (`grep -rn 'placeholder content\|lockIsPreview' --exclude-dir=libs --exclude-dir=_kit .` outside the frozen
  bundles: nothing). No change.
- **WidgetsHeader 5** (`spec.minimize`, `W.Fold`): opt-in. The showroom's header marks and the badged
  HeaderButtons specimen pass no `minimize`, so their mark set and order are unchanged (the showroom suites
  pass at the new minor).
- **WidgetsFramePick 1**: a new file. `tests/loader.lua` loads library files by name, so it now lists
  `WidgetsFramePick.lua` after `WidgetsDragPlace.lua` (the *every addon* obligation). The addon stubs no
  Widgets table by name (`tests/test_surface_parity.lua` reads the live library), so no member list moves.
- **SkinEUI 5**: `borderInset` and `hover` reach EllesmereUI's checkbox under the `eui` source. The showroom's
  checkbox samples pass neither; nothing moves without EllesmereUI.
- **Perf 19**: the record's `context` gains `client`, and the report's context block leads with a `client:` line
  (on Forever, `who:` reads `CharacterKey()`/`RealmKey()`). No suite here counts the report's context lines or
  matches a `who:` line (`grep -rn 'client:\|who:' tests --include='*.lua'`: no such pin). It is the one change a
  player sees here, so smoke row DIAG-7 checks it on both clients.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no host site.
No suite pins a moved minor (`grep -rnE 'MODULES\.' tests --include='*.lua'` outside `_kit` finds only
`tests/test_showroom_widgets.lua:670-673`, which saves and restores `W.MODULES.WidgetsHeader` around a
WidgetsHeader 2 case and pins no current value).

**Blockers: none.**

## 3h. Tags vendored and never recorded

The listing prints **v1.131.1**, vendored by `5b117e5` (`RV-1311`, the 2026-12-12 hotfix sweep) with no bundle.
Recorded in the span bundle `docs/revendor/2026-12-13-v1.131.1-v1.131.1/`.

## 3i. The icon declaration

`CLAUDE.md:42`, the next non-blank line after the provenance line, kept as written: `LibKa0s icons: chevron-down,
chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` No adoption here draws a
new catalog name (the `minimise`/`expand` faces belong to the minimize mark, which is not adopted). No
`LibKa0s sounds:` line, which means none, as before.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` finds the same
`tests/test_mediasetup.lua` reads that passed at v1.131.1 (declared names and the catalog list). No blocker.

## After the copy

- Content diff of the whole copy, before the prune: empty for both payloads.
- `lua <scratch>/tools/prune-icons.lua .`: icons kept as declared (14 files in `media/icons`); sounds none
  (no `LibKa0s sounds:` line), removed 362 sound files the whole-folder copy brought. Nothing new is tracked
  under `media/`.
- After the prune the only differences from the archive are the undeclared icons and `media/sounds/callout`.

## LibKa0s#138 (the sample "you") in this addon

```sh
grep -rnE 'UnitName|UnitFullName|GetRealmName|GetNormalizedRealmName|CharacterKey|RealmKey|UnitClass|GetSpecialization' \
  --include='*.lua' . --exclude-dir=libs --exclude-dir=_kit
# no output
```

Nothing in this addon reads the player's name, realm, class or spec, in test, sim or anywhere else. Its only
test-mode surfaces are the showroom's "Test mode" and "SIM" strip specimens (`modules/ShowroomPanels.lua:51-55`)
and the library's `W.TestStrip` specimen (`modules/ShowroomOverlays.lua:117-118`), which carry fixed words and no
roster; the addon has no sim mode. So there is no `SampleYouAs` swap to make. The rule is held instead by two new
cases in `tests/test_sample_names.lua`: the opened showroom under `T.assertNoRealName` (no leak), and a
falsifier that plants the player's name under `T.guardRealName` and expects the leak.

## LibKa0s#135 rows for this addon

Issue #135's body (`docs/2026-12-13-ISSUE_BATCH/inputs/issues/LibKa0s.json` in Ka0sAddonsCommonTasks) names no
LibKa0sSkinTester row, in either *To address* or *Reviewed, not needed*. Its one collection-wide library row
(PanelMaster S-2, the Lock frame sentence) is OptionsComposeMaster 3, which needs nothing here (3g). Nothing to fix.
