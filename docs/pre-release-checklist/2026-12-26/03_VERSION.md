# Ka0s Skin Tester (LibKa0sSkinTester): version proposal, 2026-12-26

Base: 2.1.0 (TOC `## Version:` at 2.1.0-release). Proposed: **2.2.0 (minor)**; the owner confirms it.

## Commits that set the level

- ee42e0b IR-R-LibKa0sSkinTester: icon art cropped 0.08 through the library: minor. Besides the crop (a fix), the commit adds a new Overlays sample, "IconText (game icon art, 0.08 crop)" (W.IconText markup), smoke SHOW-84: something new a player of the showroom can see.

## Levels changed from the commit words

- 63643d7 README: Usage in feature sub-sections: the helper read it as minor; it is a README restructure with nothing new a player can use, so patch at most. The level is minor on ee42e0b instead. If the owner does not count the new sample as player-facing, everything else is patch and the version would be 2.1.1.

## The rest

Patch or none: re-vendors (LibKa0s v1.137.0 to v1.142.0), PL-R perf work (stepped first open, culled repaint,
picker at the idle moment, timing section), window titles (WT-ST), search boxes on the library's clear mark,
SD-FIN-10 doc and README fixes, the standard re-stamps (to v2.142.0), the test and sim re-look bundle (TS3,
docs only). No `proposal.flags`; no stored setting removed or renamed (settings/Schema.lua changed in
comments only), no slash verb removed, no `NS.API.v1` change.
