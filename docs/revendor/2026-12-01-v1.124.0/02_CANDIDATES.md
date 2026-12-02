# 02 Candidates

Every adoption candidate the run's discovery found for this addon (Ka0sAddonsCommonTasks
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json`, entry `LibKa0sSkinTester`: one scan, then one
skeptic that refuted, corrected and added to it). Both passes kept all four; neither refuted any. The evidence was
re-verified against the tree after RV124-ST vendored v1.124.0, and the line numbers below are the verified ones.

| Id | Surface | Recommendation | Effort | User-visible |
|---|---|---|---|---|
| tooltipplaceor | Tooltip minor 2 `PlaceOr` | adopt (both passes) | S | no |
| kitbindmock | Kit revision 68 `Kit.keybindThroughTab(row, slot, key, mods, mock)` | adopt (both passes) | S | no |
| feedpreview | FeedPreview minor 1 `Feed.PreviewRow` | owner | M | yes |
| headerbadge | WidgetsHeader minor 3 header mark badge, texCoord crop, shown flag | owner | S | yes |

## tooltipplaceor

- **Addon.** `modules/ShowroomOverlays.lua:49-63` (before RV124A-ST): a local `TIP_GAP = 2` and `placeTip()`, which
  called `Tip.PlaceBeside(tip, btn, R.Frame(), { comparisons = false })`, else `Tip.PlaceAttached(tip, btn)`, else
  `ClearAllPoints` + `SetPoint("BOTTOM", btn, "TOP", 0, Tip.TIP_GAP or TIP_GAP)`. Called from the "Hover me"
  `OnEnter`.
- **Library.** `libs/LibKa0s/Tooltip.lua:502-517` `lib.PlaceOr(tip, el, kind, group, opts)`: kind nil or `"body"`
  runs `lib.PlaceBeside(tip, el, group, opts) or lib.PlaceAttached(tip, el, opts)`, remembers the call for `Replace`,
  and falls back to `attachAbove` (`:487-494`, `BOTTOM` on `el`'s `TOP` + the file-local `TIP_GAP`, 2). The same
  chain, dispatched through the lib table. Doc: `LibKa0s/docs/api/Tooltip/version-2-docs.md`.
- **Tests.** `tests/test_showroom.lua` AD-92-ST cases spy `Tip.PlaceBeside` / `Tip.PlaceAttached` with `rawset`;
  the one-PlaceBeside-per-hover case and the single-point fallback case both hold under `PlaceOr`.
- **Change.** `placeTip` calls `Tip.PlaceOr(tip, btn, "body", R.Frame(), { comparisons = false })` when the library
  has it; the host attach-above stays only for no library. Drop the local `TIP_GAP`.
- **Risk.** Very low: `PlaceAttached` now also receives `{ comparisons = false }`, unused for a frame that is not
  GameTooltip. The placement does not change.

## kitbindmock

- **Addon.** `tests/run.lua:126-129` (before RV124A-ST): `useBindingMock = function(m) Kit.__exposedMock = m end`,
  a write to a private kit field. Call sites: `tests/test_keybinds.lua:16` (comment), `:84`
  (`T.useBindingMock(mock)` in `keybindRows()`), `:163`, `:188`, `:189` (`T.keybindThroughTab(rows[1], slot, key[,
  mods])`).
- **Library.** `tests/_kit/bindings_xml.lua:35` and `:264` `Kit.keybindThroughTab(row, slot, key, mods, mock)`;
  `tests/_kit/README.md:45` ("through mock when given (kit revision 68), else the mock Kit.expose recorded"); LibKa0s
  CHANGELOG LK-115.
- **Change.** Pass each case's mock as the fifth argument (mods nil where unused); delete `T.useBindingMock`, its
  runner entry and both comments.
- **Risk.** None at runtime; test-only.

## feedpreview

- **Library.** `libs/LibKa0s/FeedPreview.lua:8-20`, `:187` (`PREVIEW_METHODS:Paint(spec, frac)`), `:217`
  (`Release`), `:229` (`lib.PreviewRow(parent, d)`, errors when parent is not a frame). Doc:
  `LibKa0s/docs/api/Feed/version-3.5.4.1.2.1-docs.md`.
- **Addon.** No Feed or toast sample in `core/`, `modules/` or `settings/`; the showroom's job is every element
  under the skin (`modules/ShowroomWidgets.lua:1-25`, `modules/ShowroomHud.lua:1-15`). `tests/skin_surfaces.lua`
  declares every captioned cell automatically, so a new cell joins the kit skin-switch guard at once (its texture,
  color and font families must each move per skin, or carry HOLD/EXPECT entries).
- **Change.** A "Toast feed row" cell: `Feed.PreviewRow(cell, { owner = addonName, ... }):Paint(fixed spec, 0.6)`,
  repainted on `OnLooksChanged`, released when the showroom hides, behind a check for `Feed.PreviewRow`.
- **Recommendation.** Owner: new visible sample, nothing bespoke to retire.

## headerbadge

- **Library.** `libs/LibKa0s/WidgetsHeader.lua:50-58` (the badge, a filled square under the mark, repainted after a
  skin switch), `:78` (`SetBadge`, `GetBadge`, texCoord, shown), `:92-105` (badge size and art, `win.bg` ink).
  LibKa0s CHANGELOG LK-114.
- **Addon.** `modules/Showroom.lua:251-270` builds `W.HeaderButtons(bar, { owner, frame, close })` with no extras
  and no badge.
- **Change.** A sample HeaderButtons strip in Library widgets with a badged extra (perhaps a token-badged one and a
  hidden one); the showroom's own title bar is left alone.
- **Recommendation.** Owner: new skin-painted state that fits the showroom, no duplication to remove.

## Not applicable (skeptic's record)

Core.PixelSize (no pixel math or `__PixelSize` reads); the TooltipBlock major (no tooltip data type is hooked: the
sample is a plain BackdropTemplate frame kept off GameTooltip, `modules/ShowroomOverlays.lua:26-27`); Tooltip
FollowGrowth, HideFor and ShowLines (the sample is not GameTooltip, never refilled after Show, not owned);
`O.IconChooser` and `IB.Lease` (no stored icon, no RenderGrid page; only the surface-parity blocker, fixed in
RV124-ST); the DragHandle place spec, `dock = "anchor"` and WidgetsDragPlace (the only DragHandle is a showroom
sample in a cell, and the TestStrip is standalone; neither is a HUD anchor); `shownWhen { all = }` (no shownWhen);
the PageBanner fourth act (only the no-op stub at `settings/OptionsSetup.lua:71-75`); Feed `onClose`, exits and the
FeedModel nudge limit (not a Feed host); ForeverDB and Verdict (no Forever data lookups, no gear judgment); Sim Cover
(no LibKa0s-Sim); class-list seed tooling (library-only); the media dash icon (unused; the prune keeps only declared
icons); the addon's `__` reads (`O.__MediaWidgetType`, `O.__createLazyMedia`, the `lib.__pickerQueue` comment, the
`H.__*` stub entries: nothing in the span gives them a public replacement).
