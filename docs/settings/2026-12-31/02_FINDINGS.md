# 02 - Findings (2026-12-31)

Against Ka0s WoW Addon Standard v2.153.1. Nothing new was found.

## Coverage now

The totals are the same on both clients.

| | Has a setting or a token | Fixed by design | Not covered | Cannot apply |
|---|---|---|---|---|
| Elements (17) | 10 | 7 | 0 | 0 |
| Knobs (7) | 1 | 5 | 0 | 1 |

The new samples are part of rows the register already has: *Which sections and samples the showroom shows* and *Card size,
sample sizes, gaps, sample text and the 35% hover highlight* (`docs/settings-panel.md`, `## Fixed by design`). No row's
*Re-open when* has happened.

## Missing (SC)

None. SC-1 and SC-2 of 2026-12-30 are settled by the register.

## Misplaced (SL)

None. No row moved and none was added.

## Badly worded (SR)

None. SR-1 and SR-2 of 2026-12-30 are corrected (`0a59569`). The new captions sit in the showroom, not in the settings.

## Upstream items

Both are carried forward and still true in LibKa0s v1.151.1. Other addons' reviews raised them, so they are not asked here.

- The *Skin* tab's rows have no default sentence (`libs/LibKa0s/OptionsAppearance.lua`, `options-ui-§32`). Ka0s KickCD,
  `docs/settings/2026-12-30/`, U-1.
- *Minimap button* is stored account-wide and its tooltip does not say so (`libs/LibKa0s/OptionsComposeMaster.lua`,
  `options-ui-§21`). Ka0s Panel Master, `docs/settings/2026-12-30/`, D-13.

## Side findings

The three of 2026-12-30 stand as they were: the library's *Ignore settings panel* tooltip, the unseen labels of the `skin.*`
rows, and smoke row PANEL-2. The audit's SKT-12 and SKT-20, named there, are both done.

## Taste notes

The one about the *Master scale* tooltip stands. Nothing new.

## For another part

Nothing. All three parts ran.

## Carried forward

No decision. Every one of 2026-12-30 was answered and built.
