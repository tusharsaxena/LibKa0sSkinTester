# 03 - Proposal (2026-12-30)

## The target panel

The panel stays as it is. No row is added, moved or renamed. Two chat lines change, and `docs/settings-panel.md` gains a
section.

- **Ka0s Skin Tester** (landing): unchanged, fixed by `options-ui-§5`.
- **General**
  - **Master controls** (§15): Enable Skin Tester; Master scale, Master opacity; Debug console, Minimap button; Reset
    position, Reset all settings
  - **Window** (§24): Fade windows and displays, Fade-in duration (s); Fade-out duration (s), Tool window scale
  - **Skin** (skinning-§3): Skin source; Look; Font and texture; Scope; Other Ka0s addons
  - **Keybindings** (§20): Toggle the skin showroom
- **Profiles**: unchanged, fixed by §3.

## Decisions

### D-1 The showroom's size

`SETTINGS:gap:modules/Showroom.lua:window-size`. Settles SC-1. **Recommended: fixed**, as the first row of the draft below.

- The nine skin cards need 930 px and the window gives them 948, so a window much narrower cuts the last card off.
- Each section lays its samples out once, for the width it was built at. A width setting would mean laying all twelve out
  again.
- *Master scale* already makes the window smaller or larger on screen, from half to double.

The other choice is **build**: a *Showroom height (px)* slider, 640 by default. The sections already scroll, so height is the
one side that can change without laying the samples out again. Master controls takes no rows of the addon's own, so the slider
would need a *Showroom* tab with that one row in it, which is below the two-line floor of `options-ui-§13`. That is why it is
not recommended.

### D-2 Write down what else stays fixed

`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`. Settles SC-2. **Recommended: fixed**, the other eight rows of the draft.
Documents only. Any row can be taken out and built as a setting instead. Once either D-1 or D-2 is ruled fixed,
`docs/settings-panel.md` gains its `## Fixed by design` section.

### D-3 Two chat lines that name a setting

`SETTINGS:words:General/Master controls`. Settles SR-1 and SR-2. **Recommended: fix.**

| Line | Now | Proposed |
|---|---|---|
| SR-1 | The skin showroom's opacity is 0: raise Opacity on the General page to open it. | The skin showroom's opacity is 0: raise Master opacity on General > Master controls to open it. |
| SR-2 | To reset everything: /st resetall, or the Defaults button on the settings page. | To reset everything: /st resetall, or the Defaults button on the General page. |

One case pins each line, and each gets a smoke row. No stored value is touched.

## Standards check

| Rule | Result |
|---|---|
| Landing page and Profiles page (`options-ui-§5`, §3) | hold |
| *Master controls* first with its canonical set (§15, #68) | holds: no lock, visibility or test mode, each for a recorded reason |
| *Window*, then *Skin*, then *Keybindings* last (§24, skinning-§3, §20, #98) | holds |
| Tab strip and headings (§13, §7, #69, #71) | hold |
| Load-on-demand options (§4, §5) | two pages and the landing page; not reached |
| Swatches and reorder lists (§17, §18, #75) | none in this addon |
| Defaults and reset (§12) | one act, one wording, the library's tooltip |
| Density (§34) | highest section 9 of 12, highest tab 5 sections of 6 |
| Defaults table against the rows (§35) | agree, on both clients |

Nothing here deviates from the standard.

## Trade-offs

- **A register row against a setting.** The addon is a developer tool with one window. Each row on the page would be one more
  thing to scan for a value nobody has asked to change.
- **Consistency.** The panel is the library's composed rows and nothing else, so it reads like every other Ka0s General page.

## Mockups

None: no tab gains or loses a row.

## Fixed by design, draft

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Showroom window size (D-1) | `modules/Showroom.lua:41` | 960 by 640 px | The skin cards fill the width, and every section lays its samples out once for it. A narrower window would cut them off. Master scale resizes the whole window | a skin is added and the cards no longer fit, or a sample needs more room than the window has | pending |
| Showroom layer | `core/Constants.lua` (`LAYERS`) | Medium | It has to sit under the settings panel, so a skin can be picked on the Skin tab with the showroom beside it | the showroom is seen covering, or covered by, a window it is used with | pending |
| Which sections and samples the showroom shows | `modules/Showroom*.lua` | all twelve sections | It exists to show everything a skin paints, and a hidden section would hide a skin defect | the list is too long to scroll through to a section | pending |
| Card size, sample sizes, gaps, sample text and the 35% hover highlight | `modules/Selector.lua:26`, `modules/Showroom*.lua` | as typed in each file | Geometry and sample data inside one window. Skins can only be compared when the sample stays the same | a sample's text is cut off in some skin | pending |
| Distance one mouse-wheel notch scrolls | `modules/Showroom.lua:48` | 60 px | The scrollbar already gives any speed, and the value has no meaning outside this list | a player finds the list slow or jumpy to scroll | pending |
| Which sections are built and repainted | `modules/Showroom.lua:366`, `modules/Showroom.lua:472` | those in view, with 16 px of slack | It keeps opening and skin changes inside the frame budget. Another value only brings a hitch back | a section is seen empty or in the old skin as it scrolls in | pending |
| The first-run skin picker, and that it opens the showroom | `settings/Panel.lua` | once per profile, after login | The standard asks for it once per profile. A switch for it could only be reached after it had shown | the picker shows more than once on a profile, or the standard makes it optional | pending |
| What `/st widths` measures | `modules/ShowroomFonts.lua` | three lines of text, against Ka0s Default | The numbers can be compared between skins and between days only while the text is the same | a font needs letters the three lines do not have | pending |
| Which chat lines the addon prints | `settings/Slash.lua`, `modules/Showroom.lua`, `core/SkinSetup.lua` | one line per act | Each answers something the player did or says why nothing happened | a line is added that prints without the player doing something | pending |
