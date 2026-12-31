# 02 - Findings (2026-12-31, second run)

Against Ka0s WoW Addon Standard v2.154.0. Nothing new was found.

## Coverage now

The totals are the same on both clients, and the same as in `docs/settings/2026-12-31/`.

| | Has a setting or a token | Fixed by design | Not covered | Cannot apply |
|---|---|---|---|---|
| Elements (17) | 10 | 7 | 0 | 0 |
| Knobs (7) | 1 | 5 | 0 | 1 |

No *Re-open when* in `docs/settings-panel.md`, `## Fixed by design`, has happened.

## Missing (SC)

None.

## Misplaced (SL)

None.

## Badly worded (SR)

None of the addon's own. The two location texts name their row, tab and page as the panel draws them.

## Upstream items

All three are about rows LibKa0s v1.152.0 draws. Other addons' reviews raised them, so they are not asked here.

- The *Skin* tab's rows have no default sentence (`libs/LibKa0s/OptionsAppearance.lua`, `options-ui-§32`). Ka0s KickCD,
  `docs/settings/2026-12-30/`, U-1.
- *Minimap button* is stored account-wide and its tooltip does not say so (`libs/LibKa0s/OptionsComposeMaster.lua`,
  `options-ui-§21`). Ka0s Panel Master, `docs/settings/2026-12-30/`, D-13.
- *Fade-in duration (s)* and *Fade-out duration (s)* gray while the fade is off, but their tooltips do not end with "Needs Fade
  windows and displays." (`libs/LibKa0s/OptionsWindowTab.lua`, `options-ui-§21`). The two runs before this one missed it. Ka0s
  WhatGroup, `docs/settings/2026-12-30/`, SR-4.

## Side findings

The three of `docs/settings/2026-12-30/` stand as they were. SKT-21 and SKT-22 of `docs/audits/2026-12-31/` touch the TOC's
comments and a test, not the panel.

## Taste notes

The one about the *Master scale* tooltip stands.

## For another part

Nothing. All three parts ran.

## Carried forward

No decision is open.
