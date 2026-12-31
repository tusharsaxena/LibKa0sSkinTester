# 01 - Inventory (2026-12-31)

- **Addon:** Ka0s Skin Tester 2.2.0, `0a59569`
- **Vendored LibKa0s:** v1.151.1
- **Standard:** v2.153.1
- **Clients:** retail and forever. Every row, element and knob exists on both. One value differs: *Skin* starts on Ka0s
  Default on Retail and on WoW Forever on Forever (`core/SkinSetup.lua`, `NS.DEFAULT_SKIN`).
- **Follows:** `docs/settings/2026-12-30/`. This run starts from that inventory and reads again what the commits since it
  (`d124905`) could change: `core/`, `modules/`, `settings/`, `locales/` and the vendored Options files.
- **What players asked for:** the one open issue (#1) is about a document. The addon is not on CurseForge, so there are no
  comments.

What changed since then, read from the diff:

- **Rows:** none. `settings/Schema.lua`, `defaults/` and the library's composers and Skin tab are untouched. LibKa0s
  v1.151.1 turns a text row into a save box, and this addon has no text row.
- **Elements:** new samples inside three of the twelve sections and one more color list in a fourth: the save box in four
  states (Controls), a figure box (Panels), two folded title bars and an addon block in a tooltip (Overlays), and the text
  colors (Values).
- **Knobs:** one, and it belongs to a sample. The "just saved" save box saves itself again as its two seconds end, so its
  green can be looked at.
- **Refusals:** `/st show`, `/st widths` and the skin picker also refuse during a performance capture.
- **Escape** stops a showroom build that has not finished.

## Settings rows

`C` in *Composed by* marks a row whose words are the library's. Every row is on the profile unless it says otherwise.

| Page | Tab (`group`) | Section (`subgroup`) | Path | Type | Label | Label chars | Tooltip | Default (AceDB) | min / max / step | solo / skipRender / disabledIf / shownWhen | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| General | Master controls | (none) | `enabled` | bool | Enable Skin Tester | 18 | Turn the addon off without unloading it. Default: on. | on | n/a | none | C `MasterControls` | core/LibKa0sSkinTester.lua | whether the addon runs |
| General | Master controls | (none) | `scale` | number | Master scale | 12 | Scales the whole addon's display. Scales the skin showroom. Default: 1. | 1 | 0.5 / 2 / 0.05 | none | C, host note | modules/Showroom.lua | the showroom's scale |
| General | Master controls | (none) | `alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. Opacity of the skin showroom. At 0 the showroom closes and will not open. Default: 100%. | 1 | 0 / 1 / 0.05 | none | C, host note | modules/Showroom.lua | the showroom's opacity |
| General | Master controls | (none) | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. Default: off. | session only | n/a | none | C | core/DebugLogSetup.lua | the debug console |
| General | Master controls | (none) | `global.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. Default: on. | on (account-wide) | n/a | none | C | core/LauncherSetup.lua | the minimap button |
| General | Window | (none) | `general.fade` | bool | Fade windows and displays | 25 | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. Default: on. | on | n/a | none | C `FadeRows` | the library's fader | every window |
| General | Window | (none) | `general.fadeIn` | number | Fade-in duration (s) | 20 | How long a window or display takes to fade in, in seconds. 0 shows it at once. Default: 0.2 seconds. | 0.2 | 0 / 1 / 0.05 | grayed while the fade is off | C | the library's fader | every window |
| General | Window | (none) | `general.fadeOut` | number | Fade-out duration (s) | 21 | How long a window or display takes to fade out, in seconds. 0 hides it at once. Default: 0.2 seconds. | 0.2 | 0 / 1 / 0.05 | grayed while the fade is off | C | the library's fader | every window |
| General | Window | (none) | `general.toolScale` | number | Tool window scale | 17 | Scales this addon's debug console, copy, performance and skin picker windows. Separate from Master scale. Default: 1. | 1 | 0.5 / 2 / 0.05 | none | C | the library's tool windows | those four windows |
| none | (Skin tab's group) | n/a | `skin.pickerSeen` | bool | Skin picker seen | 16 | never drawn | off | n/a | skipRender | host state | settings/Panel.lua | whether the first-run picker shows |
| none | (Skin tab's group) | n/a | `minimized` | bool | Showroom minimized | 18 | never drawn | off | n/a | skipRender | host state | modules/Showroom.lua | the showroom folded to its title bar |

The *Skin* tab is drawn whole by the library (`O.AppearanceTab`) over seven skipRender rows. The labels and tooltips on
those schema rows never reach the panel; the ones below, the library's, do.

| Page | Tab | Section | Control | Path | Default | State |
|---|---|---|---|---|---|---|
| General | Skin | Skin source | Ka0s skins, EllesmereUI (two radio choices) | `skin.source` | Ka0s skins | EllesmereUI grayed, with the reasons listed, until it can skin the addon |
| General | Skin | Look | nine skins (radio choices) | `skin.skin` | the client's | none |
| General | Skin | Font and texture | Font, Texture (preview pickers) | `skin.font`, `skin.texture` | the skin's own | none |
| General | Skin | Font and texture | Reset font, Reset texture (buttons) | same | n/a | grayed while already the skin's own |
| General | Skin | Font and texture | Font outline | `skin.outline` | HUD text only | grayed while *Ignore fonts* is on |
| General | Skin | Scope | Ignore settings panel, Ignore fonts | `skin.ignorePanel`, `skin.ignoreFonts` | off, off | the first is a documented deviation (`docs/ARCHITECTURE.md`) |
| General | Skin | Other Ka0s addons | Copy to every Ka0s addon… | n/a | n/a | grayed with no other addon |

Library and host widgets beside the rows: *Reset position* and *Reset all settings* under Master controls; the
*Keybindings* tab with one binding, *Toggle the skin showroom*; the landing page; the *Profiles* page, drawn by
AceDBOptions (it does not register when one of its libraries is missing, which is allowed for that page). The General
page's header *Defaults* carries the library's *Reset all settings* tooltip. No control is drawn on two pages.

**Location texts outside the panel**

| Where | Text |
|---|---|
| `modules/Showroom.lua:746` | The skin showroom's opacity is 0: raise Master opacity on General > Master controls to open it. |
| `settings/Slash.lua:198` | To reset everything: /st resetall, or the Defaults button on the General page. |
| `modules/ShowroomFonts.lua:259` | The Skin tab's Font outline, this addon's (a caption, not a route) |

## Elements

| Element | Where | Today | Kind | Reached by |
|---|---|---|---|---|
| Showroom size | `modules/Showroom.lua:41` | 960 by 640 px | size | `F` |
| Showroom scale | `modules/Showroom.lua` (`R.ApplyWindowSettings`) | 1 | size | `R:scale` |
| Showroom opacity | `modules/Showroom.lua` (`R.ApplyWindowSettings`) | 100% | size | `R:alpha` |
| Showroom position | `core/Util.lua` | centered | position | the title bar's drag, *Reset position* |
| Showroom folded to its title bar | `modules/Showroom.lua` (THE FOLD) | expanded | what shows | `R:minimized`, set by the mark on the title bar |
| Showroom layer | `core/Constants.lua` (`LAYERS`) | Medium | position | `F` |
| Showroom chrome, scrollbar, footer, captions | `modules/Showroom.lua` | the skin | look | `T:` the facade's Shell, TitleBar, Text, ScrollBar |
| Fade in and out | the library | 0.2 s | behavior | `R:general.fade`, `fadeIn`, `fadeOut` |
| Skin cards and the Source dropdown | `modules/Selector.lua` | nine cards of 98 by 56 px | internal geometry | `F`; their look is `T:` |
| The twelve sections and their samples | `modules/Showroom*.lua` | all of them | what shows | `F` |
| Sample sizes, gaps and sample text, the new samples included | `modules/Showroom*.lua` | typed | internal geometry | `F` |
| Strength of the hover highlight in three samples | `modules/ShowroomWidgets.lua:85` | 35% | look of a sample | `F` |
| The addon's four own colors | `core/SkinSetup.lua` (`NS.SKIN_OWNER_TOKENS`) | typed defaults | look | `T:st.note`, `st.dangerFill`, `st.dangerText`, `st.cautionFill` |
| White bases and client hover art | `tests/run.lua` (`Kit.skinValues`) | typed | look | `K:` three rows |
| Debug console, copy, performance and picker windows | the library | the skin, scale 1 | window | `R:general.toolScale`, `T:` |
| Minimap button and its tooltip and menu | the library | shown | window | `R:global.minimap.shown`; the rest is the library's |
| Chat lines | several | each answers an act | what shows | `F` |

## Knobs

| Knob | Where | Today | Reached by |
|---|---|---|---|
| Distance one mouse-wheel notch scrolls | `modules/Showroom.lua:48` | 60 px | `F` |
| Which sections build and repaint | `modules/Showroom.lua` (`CULL_MARGIN`, `buildSections`) | the ones in view, 16 px of slack, a 40 px placeholder | `F` |
| When the first-run picker opens, and that it opens the showroom | `settings/Panel.lua` | once per profile, from the idle queue | `F`; `/st skin` opens it again |
| What `/st widths` measures | `modules/ShowroomFonts.lua` | three lines of text against Ka0s Default | `F` |
| Opacity 0 closes the showroom | `modules/Showroom.lua` | always | `R:alpha`, said in its tooltip |
| Escape closes the showroom | `modules/Showroom.lua` | always | n/a: the client's own window behavior, which the standard asks for |
| When the "just saved" sample saves itself again | `modules/ShowroomControls.lua` (`justSavedBox`) | as its green ends, while it is on screen | `F`, with the samples |

None is on a hot path. The addon registers no event and has no `OnUpdate` of its own.

## Density

| Tab | Sections | Rows in the fullest section |
|---|---|---|
| Master controls | 1 | 5, plus two buttons |
| Window | 1 | 4 |
| Skin (library) | 5 | 9 |
| Keybindings (library) | 1 | 1 binding |

Every count is under the ceilings of 12 rows and 6 sections. The longest row label is 25 characters of 40.

## The renderer's rules, as read

- **Tabs** come from `group`, in declaration order over the page's rows, so *Master controls* and *Window* are spliced to the
  front of the schema by `settings/Panel.lua`. Host tabs follow: *Skin* goes before *Keybindings*, which is last.
- **Headings** are drawn per run of one `subgroup`. No row here has one, so no heading is drawn by the flow engine.
- **Hooks:** one `afterGroup`, the Master controls tail that draws the two reset buttons.
- **`skipRender`** rows draw nothing. The Skin tab's group exists only through such rows and its host tab.

## Baseline

After the answers of 2026-12-31 were built (`0a59569`).

| Check | Result |
|---|---|
| `luacheck .` | 0 warnings, 0 errors in 95 files |
| `lua tests/run.lua`, Retail and Forever, serial and with 4 jobs | 1098 passed, 0 failed, 1 skipped, all four runs |
| `lua tests/perf.lua`, Retail and Forever | 29 budget checks, 0 over |
