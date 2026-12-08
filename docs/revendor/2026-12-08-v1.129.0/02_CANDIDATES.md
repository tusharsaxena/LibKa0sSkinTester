# 02 Candidates

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (69 commits), the `CHANGELOG.md` blocks
v1.125.0 to v1.129.0 at the tag (cited below as `CHANGELOG.md:<line>` at v1.129.0), and the API documents of the
majors whose minor moved. Only majors this addon looks up (01_DELTA.md 3e) yield class B; the rest are class C.

## Class A: reached the addon on the copy alone (delivered, not offered)

- Feed 5 / FeedRow 8 / FeedModel 8: the toast sample (`Feed.PreviewRow`) draws through the newer row: no glow corner
  lit twice (LKA-24), a zero glow sleeps (LKA-23), secret-safe number readers (LKA-25). `CHANGELOG.md:170-195`.
- Widgets 32, WidgetsDragHandle 19, WidgetsCopyWindow 8, Core 21, Skin 19, SkinAce 10: lint and documentation
  hygiene (LKA-7 to LKA-13) with no member change; the showroom samples carry them unchanged.
- LKST-21: the addon now runs the same Feed (5) and ForeverDB (6) minors as the rest of the roster.

## Class B: host change required

| # | Surface | Evidence | Would touch | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `O.CreateMediaPicker(kind, { lazy, ace })` (OptionsMedia 5) | `CHANGELOG.md:101-105` | `modules/ShowroomControls.lua` `acquirePicker` | Replaces two internal `__` calls with one public one | **Adopt (mandated, LKST-17)** |
| B2 | `Core.PixelStop` / `Footer` `pixelStopAt` (CorePixel 3, Widgets 32) | `CHANGELOG.md:72-77` | `modules/Showroom.lua:165` | Additive; moves where the watch stops | Decline: no foreign ancestor, retires nothing |
| B3 | `place.width` (WidgetsDragPlace 3) | `CHANGELOG.md:79-84` | none (no place spec) | n/a | Decline: not a place host |
| B4 | `TextRow` `gapBelow` / `Section` `gapAbove` (OptionsWidgets 47) | `CHANGELOG.md:86-92` | none | n/a | Decline: issue-LK-127 lists this addon as clean |
| B5 | function tooltips (OptionsWidgets 47) | `CHANGELOG.md:94-99` | `settings/Schema.lua` | Additive | Decline: every tooltip is static |
| B6 | `O.SkinNoticeArm` (OptionsSkinPickerQueue 2) | `CHANGELOG.md:107-111` | none | n/a | Decline: no `NOTICE_RETRY` block |
| B7 | Slash `isPerfHeld` (Slash 24) | `CHANGELOG.md:121-125` | `settings/Slash.lua` | Adds a dispatcher refusal | Decline: `NS.StandDownRefusal` stays for the launcher and binding; behavior change |
| B8 | DebugLog `unchangedSuffix` (DebugLogGates 2) | `CHANGELOG.md:140-144` | `core/DebugLogSetup.lua` | Additive | Decline: no counted caller |
| B9 | `Skin.Escape` (Skin 19) | `CHANGELOG.md:152-156` | none | n/a | Decline: no host escape helper |
| B10 | Feed `d.strata` and the v1.125.0 / v1.128.0 style options | `CHANGELOG.md:240`, `:296`, `:319-327` | `modules/ShowroomWidgets.lua` | New samples | Decline: new capability, retires nothing |
| B11 | WidgetsHeader rest tint (WidgetsHeader 4) | `CHANGELOG.md:292` | `modules/ShowroomWidgets.lua` | New sample | Decline: new capability, retires nothing |
| B12 | kit 72 `M.__hooks` / `M.__fireHooks` | `CHANGELOG.md:65-70` | tests only | Additive | Decline: retires no test helper |

## Class C: whole-module adoption

| # | Major | Evidence | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new) | `CHANGELOG.md:197-205` | Decline: no table view to export |
| C2 | `LibKa0s-IconBrowser-1.0` (fileIdOnly, picker seam) | `CHANGELOG.md:113-119` | Decline: not looked up; no chooser |
| C3 | `LibKa0s-Sim-1.0` (onShown, close) | `CHANGELOG.md:127-138` | Decline: not looked up; no simulation |
| C4 | `LibKa0s-Recipes-1.0`, `LibKa0s-ForeverDB-1.0` | `CHANGELOG.md:158-168` | Decline: not looked up; no such data |

No settled refusal in this addon's `docs/` names any of these majors
(`grep -rn 'LibKa0s' docs --include='*.md' | grep -iE 'declin|not adopt|exempt'` outside the frozen stores).
