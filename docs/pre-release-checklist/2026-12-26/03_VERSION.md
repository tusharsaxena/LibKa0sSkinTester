# Ka0s Skin Tester (LibKa0sSkinTester): version proposal, 2026-12-26

Base: 2.1.0 (TOC `## Version:` at 2.1.0-release). Proposed and named: **2.2.0**.

**The owner's ruling.** On 2026-12-26, after the first round of bumps was pushed, the owner ruled every
addon onto 2.2.0: "for all of the addons, make them a minor version increase - so they should all be on
2.2.0 now" (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md, *Later rulings*). For Skin Tester
releasing-§3's reading is minor, 2.2.0, on one commit (below); the ruling settles the borderline case the
morning record named (2.1.1 if the new sample were not counted as player-facing). The bump (9cf2aab) wrote
2.2.0, and B12 reads it.

## releasing-§3's reading: minor

- ee42e0b IR-R-LibKa0sSkinTester: icon art cropped 0.08 through the library: minor. Besides the crop (a fix), the commit adds a new Overlays sample, "IconText (game icon art, 0.08 crop)" (W.IconText markup), smoke SHOW-84: something new a player of the showroom can see.

## Levels changed from the commit words

- 63643d7 README: Usage in feature sub-sections: the helper read it as minor (its only `set_by` entry); it is a README restructure with nothing new a player can use, so patch at most. The level is minor on ee42e0b instead.

## The rest

Patch or none: re-vendors (LibKa0s v1.137.0 to v1.142.0), PL-R perf work, window titles (WT-ST), search
boxes on the library's clear mark, SD-FIN-10 doc and README fixes, the standard re-stamps (to v2.142.0), the
test and sim re-look bundle (TS3, docs only), the bump (9cf2aab). No `proposal.flags`; no stored setting
removed or renamed, no slash verb removed, no `NS.API.v1` change.
