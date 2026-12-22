# 02 Candidates

Sources: LibKa0s `CHANGELOG.md` v1.139.0 block at the tag (each section's *What a consumer owes*), and the
`Since` markers in `docs/api/<Major>/` for the majors whose minor moved. Contract changes in 01_DELTA.md 3g
are blockers and are not listed here.

## A. Delivered on the copy (no host change)

- The VirtualBand never redraws inside its own pass (WidgetsVirtualBand 2, FU-LK-VB). The addon draws no
  band itself; any library list built on it takes the fix.
- A tooltip's role fonts survive another addon's `OnShow` re-font (TooltipBlock 5, TooltipBlockRoles 2,
  FU-LK-TIPFONT). Internal; this addon builds no TooltipBlock.
- WidgetsReorder 9 and WidgetsReorderPool 2, OptionsTabbed 6, ExportWindow 4: every extension is opt-in, so
  this addon's pages behave exactly as under v1.138.0.

## B. Host change required

| Candidate | Evidence | Touches | Blast radius | Recommendation |
|---|---|---|---|---|
| Pool extensions: `kinds`, `height`, `measured`, `firstRows`, `step`, `W.RowBox` (FU-LK-POOL) | CHANGELOG v1.139.0 FU-LK-POOL; `docs/api/Widgets/version-35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2-docs.md` | none: no reorder list here | n/a | deferred, out of scope |
| `O.KeepOwn`, `O.KeepDefer` (FU-LK-KEEP) | CHANGELOG FU-LK-KEEP; `docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md` | none: no kept body with its own objects or a later fill | n/a | deferred, out of scope |
| Export window chat rows, `memory`, `Export.ChatSend` (FU-LK-163) | CHANGELOG FU-LK-163; `docs/api/Export/version-2.4.1-docs.md` | none: no export | n/a | deferred, out of scope |

`03_SPEC.md` section 2 names no item for LibKa0sSkinTester beyond this re-vendor.

## C. Whole-module adoption

No major is new. Unconsumed majors are unchanged from the v1.138.0 bundle's record; none is in this run's
scope.
