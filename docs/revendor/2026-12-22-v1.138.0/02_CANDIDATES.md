# 02 Candidates

Sources: LibKa0s `CHANGELOG.md` v1.138.0 block at the tag (each section's *What a consumer owes* and *To
adopt*), and the `Since` markers in `docs/api/<Major>/` for the majors whose minor moved. Contract changes in
01_DELTA.md 3g are blockers and are not listed here.

## A. Delivered on the copy (no host change)

- The icon crop at 0.08 through `ICON_CROP`: `S.IconBorder`'s default zoom rises from 0.07 to 0.08 and
  `S.SquareIcon`'s `opts.crop` reads it (SkinPaintControls 22). The showroom's IconBorder and SquareIcon
  samples (`modules/ShowroomOverlays.lua:213-219`, `modules/ShowroomControls.lua:205-214`) take it as drawn.
- Header and title-bar titles bounded against their controls, one line, ellipsis (SkinPaintTitle 1,
  SkinPaintExtras 20, LibKa0s#140, owner R15): the showroom's title bar and the confirm popup's header.
- The fold's mode word in the title's font (SkinEUI 6, WidgetsHeader 8, LibKa0s#143).
- Kept tab bodies survive every view switch, first visit above the fold (Options 43 and its files, #160):
  the settings pages already pass through `O.ViewSwitch` (adopted at v1.137.0).
- `RunDiagnostics` steps a frame at a time on a `stepReports` console (DebugLog 27, Diagnostics 19, #154).
- The Forever data files leave the load (LibKa0s#153): about 0.4 MB of Lua no longer parsed by this addon.

## B. Host change required

| Candidate | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|
| `Core.CropIcon` / `Core.SetIcon`, `W.IconText`, `Core.IconFloor` (CoreIcon 1, owner R18) | CHANGELOG v1.138.0 IR-LK-ICON "To adopt"; `docs/api/Core/` 22.3.1 | showroom icon samples, the stale "0.07 zoom" comment at `modules/ShowroomControls.lua:212` | additive | adopt (IR-R-LibKa0sSkinTester) |
| `Skin:RelayTitle` after a title's text changes; `S.Font(fs, "title")` | CHANGELOG IR-LK-140, IR-LK-143 "To adopt" | showroom title-bar and header samples, if any title text changes after `S.Header` | additive | adopt (IR-R-LibKa0sSkinTester, check) |
| Kept bodies: `O.KeepProbe`, `opts.keepKey` (owner R17) | CHANGELOG IR-LK-160 "To adopt" | `settings/Panel.lua` | additive | adopt (IR-R-LibKa0sSkinTester, check) |
| `W.ReorderPool`, `IsDragging()` (owner R17) | CHANGELOG IR-LK-161 | none: no `ReorderList` site or `.dragging` read here | n/a | adopt check only (IR-R) |
| `W.VirtualBand` (owner R17) | CHANGELOG IR-LK-162 | none: no hand-rolled band | n/a | adopt check only (IR-R) |
| TooltipBlock roles, `Rule`, `Band` (owner R16) | CHANGELOG IR-LK-142 | none: the addon builds no TooltipBlock | n/a | deferred, out of scope |
| WaypointArrow provider adapter (owner R14) | CHANGELOG IR-LK-141 | none | n/a | deferred, out of scope |
| `Export.Job` / stepped export window (#159) | CHANGELOG IR-LK-159 | none: no export | n/a | deferred, out of scope |
| ForeverDB `WithdrawLoad`, `ItemSourceCounts`, `IndexReady`; Recipes `StartIndexing` | CHANGELOG IR-LK-155..158 | none: `LibKa0s forever: no.` | n/a | deferred, out of scope |

## C. Whole-module adoption

No major is new. Unconsumed majors are unchanged from the v1.137.0 bundle's record; none is in this run's scope.
