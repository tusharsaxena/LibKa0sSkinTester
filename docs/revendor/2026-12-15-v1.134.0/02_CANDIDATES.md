# 02 Candidates

From `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0` and the tag's `CHANGELOG.md` v1.134.0 block.

## A. Delivered on the re-vendor alone (recorded, not offered)

| # | What | Reaches this addon as |
|---|---|---|
| A1 | The library's windows fade (LK-FADE): the debug console, the copy window, the perf panel; the skin picker fades in | `/st debug`, the showroom's CopyWindow sample, `/st perf`, `/st skin`, at the defaults until FF-2 registers the config |

## B. Host change required (candidates)

| # | What | Evidence | Blast radius |
|---|---|---|---|
| B1 | The Window tab (`O.FadeRows`) and `W.RegisterFade` | OptionsAppearance minor 9; options-ui-§24 | additive: three profile keys, one tab |
| B2 | The showroom routed through the fader | WidgetsFade minor 1; standalone-windows' *Fading in and out* | replaces the showroom's bare Show/Hide |
| B3 | The fold's marker (`spec.marker`) | WidgetsHeader minor 6 | none here: the showroom has no mode word |
