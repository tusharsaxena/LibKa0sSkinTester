Delta: LibKa0s v1.129.0 -> v1.131.0

# 01 Delta

Written 2026-12-10 by item RV-SKT of the Ka0sAddonsCommonTasks LibKa0s re-vendor and adoption pass
(`docs/2026-12-10-V1131_REVENDOR/`), before the copy. Tag `v1.131.0` points at commit `1eb4f011` and is pushed
(`git -C ../LibKa0s ls-remote --tags origin v1.131.0` prints `503b26c7 refs/tags/v1.131.0`, the annotated tag
object). The payload is `git -C ../LibKa0s archive v1.131.0 LibKa0s testkit tools`, never the working tree.

## 0. Pre-flight (Step 0, this addon)

Newest single-tag bundle `docs/revendor/2026-12-08-v1.129.0/` states base v1.124.1; the provenance line before the
commit that vendored v1.129.0 (`c7d3404`) named v1.124.1 (`git show c7d3404^:CLAUDE.md`). **ok**, no base
correction.

## 3a. Claimed version

```sh
grep -n '[Bb]undles' CLAUDE.md
# 41:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.129.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)      # c7d3404
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+'   # ... v1.129.0
diff -rq --strip-trailing-cr <archive v1.129.0>/testkit tests/_kit     # no output: kit matches
diff -rq --strip-trailing-cr <archive v1.129.0>/LibKa0s libs/LibKa0s   # only the undeclared icons and
                                                                         # media/sounds/callout (no sounds line)
```

Both walks agree: **base v1.129.0**. `git -C ../LibKa0s log --oneline v1.129.0..v1.131.0` is 38 commits across
v1.130.0, v1.130.1 and v1.131.0; this addon vendored none of the first two, and the range covers them.
`git -C ../LibKa0s diff --stat v1.129.0 v1.131.0 -- LibKa0s testkit` is 23 files changed, 654 insertions(+),
133 deletions(-); `-- LibKa0s/media testkit` is the 6 kit files alone, so no media file moved.

## 3b. Actual version

The vendored minors match the v1.129.0 archive file for file (the `diff -rq` above prints no `differ` line). Line
and bytes agree.

## 3c. Per-file minor delta (only the files that moved; every other XML file is unchanged)

The loop over `git -C ../LibKa0s show v1.131.0:LibKa0s/LibKa0s.xml` (113 files):

| File | old | new |
|---|---|---|
| TooltipBlock.lua | MINOR 2 | MINOR 3 |
| Callout.lua | MINOR 7 | MINOR 8 |
| WaypointArrow.lua | MINOR 3 | MINOR 4 |
| Options.lua | MINOR 40 | MINOR 41 |
| OptionsWidgets.lua | WIDGETS_MINOR 47 | WIDGETS_MINOR 48 |
| OptionsFlow.lua | FLOW_MINOR 3 | FLOW_MINOR 4 |
| OptionsHeader.lua | HEADER_MINOR 1 | HEADER_MINOR 2 |
| OptionsCompose.lua | COMPOSE_MINOR 21 | COMPOSE_MINOR 22 |
| OptionsComposeMaster.lua | MASTER_MINOR 1 | MASTER_MINOR 2 |
| OptionsSkinPicker.lua | PICKER_MINOR 12 | PICKER_MINOR 13 |
| OptionsSkinPickerQueue.lua | QUEUE_MINOR 2 | QUEUE_MINOR 3 |
| Perf.lua | MINOR 17 | MINOR 18 |
| Sim.lua | MINOR 7 | MINOR 8 |
| SimPanel.lua | SIM_PANEL_MINOR 12 | SIM_PANEL_MINOR 13 |
| SimPanelRender.lua | RENDER_MINOR 5 | RENDER_MINOR 6 |

No file is new in the range and none was removed. `Schema.lua` and `SimTimeline.lua` differ in comments only
(`git -C ../LibKa0s diff v1.129.0 v1.131.0 -- LibKa0s/Schema.lua LibKa0s/SimTimeline.lua`), so their minors stay.
No consumer file is ahead of the tag and none is behind it after the copy (no cross-major skew). No `NEEDS_*`
floor rises.

## 3d. Both diffs (before the copy)

```sh
diff -rq --strip-trailing-cr <archive v1.131.0>/LibKa0s libs/LibKa0s   # the 15 files above, Schema.lua and
                                                                         # SimTimeline.lua, the undeclared icons
diff -rq --strip-trailing-cr <archive v1.131.0>/testkit tests/_kit     # README.md, framework.lua,
                                                                         # prose_lists.lua, prose_selftests.lua,
                                                                         # run-automated-tests.sh, secrets.lua
```

No `Only in libs/LibKa0s` line: nothing removed upstream survives here.

## 3e. Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0"' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit
--exclude-dir=tests`: Core (2 sites), DebugLog, Env, Feed, Launcher, Lifecycle, Media, Options (2), Perf, Schema,
Skin (9), Slash, Tooltip, Widgets (5). Unchanged from the v1.129.0 bundle's table.

Moved and consumed: **Options** (Options, OptionsWidgets, OptionsFlow, OptionsHeader, OptionsCompose,
OptionsComposeMaster, OptionsSkinPicker, OptionsSkinPickerQueue) and **Perf**. Moved and not looked up:
TooltipBlock, Callout, WaypointArrow, Sim.

## 3f. Kit revision

`grep -n 'Kit.VERSION'`: 74 in the archive and 72 in `tests/_kit/framework.lua`. Revision 73 (v1.130.0: the
secret installers reach the mock env, `Kit.expose` carries the simulator, the prose gate skips three more stores)
and 74 (v1.130.1: the runner reads perf rows wider than five columns) arrive together. Both payloads are copied
whole, so the pairing rule holds by construction. No suite here pins `KIT_VERSION` (`tests/test_harness.lua:24`
asserts only `>= 1`).

## 3g. Contract delta

Majors read: Options and Perf. The CHANGELOG blocks v1.130.0 to v1.131.0 at the tag (`CHANGELOG.md:13-157`), and
the Options documents `docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md`
(the addon's) to `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`
(current), and `docs/api/Perf/version-17.1.1.14-docs.md` to `version-18.1.1.14-docs.md`.

- **OptionsSkinPicker 13 / Queue 3** (`CHANGELOG.md:31-36`): every player close now settles a store whose `get`
  answers no skin on `Skin:DefaultSkin()` through `spec.set`. A host-supplied member (`spec.set`) gains a call
  site, so it was read against this addon: `settings/Panel.lua`'s `PICKER_SPEC.get` is `NS.SkinChoice`, which
  reads `skin.skin`, and `defaults/` stores `skin.skin = NS.DEFAULT_SKIN or "ka0s"` on every profile. The store
  always holds a skin, so the settle never fires here: class A (no change), not a blocker. `O.HideSkinPicker()`
  (this addon's `NS.StandDownSkinPicker`) is left alone by the library, as before.
- **OptionsFlow 4** (`CHANGELOG.md:117-121`): a drawn row with no `subgroup` after a subsection in the same group
  raises a report through `geterrorhandler`. This is a *what a consumer owes* obligation: every settings page is
  opened headless after the copy (Step 4) and any row it names is fixed.
- **OptionsComposeMaster 2** (`CHANGELOG.md:80-84`): the composed Test mode row gains `default = false`. Only with
  `testModePath`; `settings/Panel.lua:45`'s `MasterControls` call passes none. No effect.
- **OptionsCompose 22** (`CHANGELOG.md:86-96`): `needs` is opt-in; the skin-tooltip wording moves for `FontGroup`
  and `BarGroup` only, neither of which this addon composes (`grep -rn 'FontGroup\|BarGroup' --exclude-dir=libs
  --exclude-dir=_kit .` finds only the library-absent stubs at `settings/OptionsSetup.lua:112` and `:114`, no
  composing call).
- **Options 41, OptionsWidgets 48, OptionsHeader 2**: additive (`O.RefuseInCombat`, `O.Section{ parent }`,
  `O.PageHeader{ layout }`); without the new argument nothing changes.
- **Perf 18** (`CHANGELOG.md:19-23`): `(no bucket fired)` under an empty bucket table. A host suite pinning an
  empty capture's report line count counts one more; checked by the Step 4 gate.

`grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no host site.

No suite pins a moved minor (`grep -rnE 'MODULES\.' tests --include='*.lua'` outside `_kit` finds only
`tests/test_showroom_widgets.lua:670-673`, which saves and restores `W.MODULES.WidgetsHeader`, a file that did not
move).

**Blockers: none.** Owed in Step 4's commit: `docs/testing.md:30` states the kit revision and its source tag as
current, and rolls to revision 74 from v1.131.0.

Added after the copy, from the Step 4 gate (a new member, not a changed contract, so the read above did not
list it): `tests/test_surface_parity.lua`'s Options case went red on both profiles, `RefuseInCombat is missing
(live: function)`, Options 41's new `O.RefuseInCombat`. This addon has no call site, so it joins the case's
`ignore` list with its reason, as `SkinNoticeArm` did at v1.129.0. Settled in the same commit.

The OptionsFlow 4 obligation, run after the copy in a scratch runner outside the repo (a copy of
`tests/run.lua`'s header with one scratch suite; nothing written into the repo): `enableSeen()`, an
`env.geterrorhandler` that records, the General page opened through `Show` + `fireCTimers`, each of its tabs
clicked (Master controls, Skin, Keybindings) and the landing page opened, under both `KA0S_KIT_CLIENT=retail` and
`forever`. **0 reports.** The capture was falsified in the same runner: a planted `subgroup` row followed by a row
without one in the Master controls group is reported (`row 'probe.b' in group 'Master controls' has no subgroup
but follows subsection 'Sub'`). The Profiles page is AceConfigDialog's (AceDBOptions), not drawn by OptionsFlow.
No settings row needs a fix.

`tests/perf.lua` exits 0 at the same pins (`skinRepaint` 1629 calls, 266213 bytes, under the 266230 pin): the
Perf 18 change touches only the report text, which no scenario prints.

## 3h. Tags vendored and never recorded

The listing (vendored tags since the store's first bundle, minus the tags the bundles record) prints nothing. No
span bundle.

## 3i. The icon declaration

`CLAUDE.md:42`, the next non-blank line after the provenance line, kept as written: `LibKa0s icons: chevron-down,
chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.` The tag's
`docs/releasing.md` section *Library-drawn icons are the host's to declare* is identical at both tags (`diff` of the
two sections is empty), and no file under `LibKa0s/media` moved in the range. No `LibKa0s sounds:` line, which
means none, as before.

## 3j. Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v /_kit/` finds the same
`tests/test_mediasetup.lua` reads that passed at v1.129.0 (declared names and the catalog list). The icon set did
not move. No blocker.
