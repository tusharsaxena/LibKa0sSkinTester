# 02 - Findings (2026-12-30)

Against Ka0s WoW Addon Standard v2.153.1. Nothing was changed. `D-n` is the decision in `03_PROPOSAL.md`.

## Coverage now

The totals are the same on both clients.

| | Covered | Slash only | Not covered | Cannot apply |
|---|---|---|---|---|
| Elements (17) | 10 | 0 | 7 | 0 |
| Knobs (6) | 1 | 0 | 4 | 1 |

This is the addon's first coverage bundle, so an uncovered element is a coverage item and not a violation
(`options-ui-§25`). No issue or comment asks for a setting, so there is no P1.

## Missing (SC)

| ID | Priority | What is missing | Evidence | Rule | Decision |
|---|---|---|---|---|---|
| SC-1 | P2 | The showroom is always 960 by 640. A player can scale it but cannot make it wider or taller, and the reason is not written down. The rule does not count a window's own size as geometry. | `modules/Showroom.lua:41` | `options-ui-§25`, §27 | D-1 |
| SC-2 | P3 | Ten more things (six elements and four knobs) stay fixed with no recorded reason. They are the eight rows after the window size in the register draft in `03_PROPOSAL.md`. `docs/settings-panel.md` has no `## Fixed by design` section. | `docs/settings-panel.md` | `options-ui-§27` | D-2 |

## Misplaced (SL)

None. The General page's tabs are in the fixed order (*Master controls*, *Window*, *Skin*, *Keybindings*), each tab holds one
subject, no control is drawn twice, and no dependent row is away from its parent.

## Badly worded (SR)

### General > Master controls (D-3)

| ID | Text | What is wrong | Rule | Fix by |
|---|---|---|---|---|
| SR-1 | The chat line when the showroom will not open (`modules/Showroom.lua:739`) | says "raise Opacity on the General page". The row is called *Master opacity*, and the tab is not named | `options-ui-§21` (location strings) | wording |
| SR-2 | The chat line of a bare `/st reset` (`settings/Slash.lua:197`) | says "the Defaults button on the settings page". The addon has three pages, and only General has that button | `options-ui-§21` | wording |

The drawn rows have no finding of the addon's own. Every one is composed by the library, has its default sentence and, for
a dependent slider, its graying.

## Upstream items

Both were already raised by other addons' reviews of today, so they are not asked again here.

- The *Skin* tab's rows have no default sentence, because the tab draws its widgets by hand
  (`libs/LibKa0s/OptionsAppearance.lua`, `options-ui-§32`). Ka0s KickCD, `docs/settings/2026-12-30/`, U-1.
- *Minimap button* is stored account-wide and its tooltip does not open with "Account-wide: shared by every profile."
  (`libs/LibKa0s/OptionsComposeMaster.lua:149`, `options-ui-§21`). Ka0s Panel Master, `docs/settings/2026-12-30/`, D-13.

## Side findings

- The library's *Ignore settings panel* tooltip says "Its windows still wear the skin." In this addon the showroom's samples
  captioned "(Scope: panel)" go stock too. The samples say so in their captions, and `skinning-§3` does not let a host change
  the tab's words, so nothing is proposed.
- The seven `skin.*` schema rows carry labels and tooltips the panel never shows. Harmless.
- Smoke row PANEL-2 lists the tabs without *Window*. It was signed off before that tab existed, and PANEL-23 covers the tab.

The audit of today has two findings that touch these files and are not repeated: SKT-12 (`settings/Panel.lua`) and SKT-20
(fixed English labels).

## Taste notes

- *Master scale* reads "Scales the whole addon's display. Scales the skin showroom." The second sentence says the first again,
  more exactly. The first is the library's.

## For another part

Nothing. All three parts ran.

## Carried forward

Nothing. This is the first bundle.
