# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.131.1..v1.132.0` (10 commits) and the tag's `CHANGELOG.md` v1.132.0
block (lines 1-62). Line numbers are that file's.

## A. Delivered on the re-vendor alone (recorded, not offered)

| # | What | Evidence | Reaches this addon as |
|---|---|---|---|
| A1 | The perf record names its client; the report leads with `client:`; Forever `who:` reads the full name (Perf 19) | `CHANGELOG.md:22-26` | `/st perf` reports gain the line; smoke DIAG-7 |
| A2 | The Lock frame preview sentence (OptionsComposeMaster 3) | `CHANGELOG.md:34-38` | Nothing: no Lock frame row |
| A3 | EllesmereUI checkbox keys (SkinEUI 5) | `CHANGELOG.md:46-50` | Nothing: no sample passes `borderInset` or `hover` |
| A4 | Kit revision 75, the real-name check | `CHANGELOG.md:16` | The whole-folder copy; used by the two new guard cases |
| A5 | `Sim.SAMPLE_YOU` / `SampleYou` / `SampleYouAs` (Sim 9) | `CHANGELOG.md:15` | Nothing: Sim is not looked up and nothing names the player |

## B. Host change required (candidates)

| # | Candidate | Evidence | Would touch | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `muted` tab (OptionsTabs 19) | `CHANGELOG.md:9-11` | none | additive | Decline: no tab here stands for a switched-off section |
| B2 | A minimize mark specimen in the showroom (`spec.minimize`, `W.Fold`, WidgetsHeader 5) | `CHANGELOG.md:30-32` | `modules/ShowroomWidgets.lua`, the icon line (`minimise`, `expand`) | additive | Decline for this run: the changelog names Multi Meters as the first adopter and leaves the standard rule and the HUD rollout to follow-up issues; the showroom specimen belongs with that rollout |
| B3 | A frame-picker specimen (`W.FramePick`, WidgetsFramePick 1) | `CHANGELOG.md:42-44` | `modules/ShowroomOverlays.lua` | additive | Decline: a live pick is a mode, not a static skinned surface; Aura Master, AbsorbTracker and Panel Master are the named adopters |

## C. Whole-module adoption

| # | Module | Evidence | Recommendation |
|---|---|---|---|
| C1 | Sim (`SampleYou`) | `CHANGELOG.md:15-18` | Decline: not consumed; settled at v1.129.0 and v1.131.0 (no sim mode, no player drawn) |
