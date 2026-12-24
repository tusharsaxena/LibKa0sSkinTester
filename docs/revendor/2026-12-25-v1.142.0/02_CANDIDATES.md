# Candidates: LibKa0s v1.141.0 -> v1.142.0

**Class A (delivered on the copy):** nothing a player sees. Every new setting defaults to the old
literal, and the one consumed surface (`Feed.PreviewRow`, FeedPreview.lua) did not move.

**Class B (new surfaces, the run's scope forbids adoption):**

- `Feed` `layout.alpha` (Feed 6): the feed's opacity. The showroom draws a lone `PreviewRow` in a
  cell, not a feed container, so it reaches the preview only if `PreviewRow` reads `layout.alpha`.
- `Toast` `d.alpha` / `d.channel` / `SetAlpha` (Toast 6): no Toast lookup in this addon.
- `Callout` `alpha` / `tagScale` / `fade` (Callout 9, CalloutSettings 8): no Callout lookup.
- `WaypointArrow` `alpha` (WaypointArrow 6, WaypointArrowSettings 4): no WaypointArrow lookup.

All four are **deferred to the addon's next settings coverage pass**
(`/dev-copilot:wow-settings-coverage`), which decides whether a showroom cell should demonstrate them.

**Class C:** none.
