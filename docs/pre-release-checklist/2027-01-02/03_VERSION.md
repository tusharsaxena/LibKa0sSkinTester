# LibKa0sSkinTester: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in c22940da. The owner confirmed it on 2027-01-02.
- Set by:
  - f0e0ed98e5 RV-ST: re-vendor LibKa0s v1.148.0 and add Tool window scale
  - 0db79617cf SIM:2026-12-26:TS-2: show the block Ka0s addons add to a game tooltip
  - 0ae43e3406 Show the save box on Controls, in its empty, unsaved, just saved and saved states
  - 35c68c7c9d SKT-15: show the ruled figure box, and make the Card sample a text card
  - 23adbd7099 SIM:2026-12-14:TS-7: show the TEST MODE and SIM words of a folded window
  - dd3b208576 SIM:2026-12-30:TS-3: list every text color in the Values section

The whole proposal is in the ready record: `git show c22940da^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added a Tool window scale setting to the General page's Window tab. It makes the debug console and the copy, performance and skin picker windows smaller or larger, and leaves the showroom's size alone.
- Added showroom samples for the save box, the figure box, folded windows in test and sim mode, the block Ka0s addons add to game tooltips, and the skin's text colors.
- Added the default value to the tooltips of the settings on the General page's Master controls and Window tabs.
- Fixed `/st skin`, `/st widths` and the first-run skin picker still running during a performance capture.
