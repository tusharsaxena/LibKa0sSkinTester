# Skin Tester (Retail and Forever)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![Interface](https://img.shields.io/badge/Forever-1.60.1-brown)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-1129%2F1129_passing-green)](docs/automated-tests/RESULTS.md)

Skin Tester is a fitting room for the Ka0s skins. Pick a skin and one window shows you what that skin does to buttons, tabs, lists, scrollbars, tooltips and everything else it can paint, so you don't have to open five other addons to see how a scrollbar came out.

It's a tool for people working on the skins, which is why it isn't on CurseForge. Otherwise it installs and updates like any other Ka0s addon.

Supports Retail and WoW Forever.

## Usage

### Getting started

`/st show` opens or closes the showroom, and `/st` on its own opens the settings; `/skintester` works the same way. A left-click on the minimap button opens the settings, and its right-click menu has Show window and Open skin selector. You can bind a key to the showroom in the game's Keybindings menu (its Ka0s Skin Tester header) or on the General page's Keybindings tab. If another addon already answers to `/st`, the tester tells you once when you log in and leaves `/st` to that addon.

### The skin picker

The first time a profile runs, a small "Choose a skin" window opens high on the screen, and `/st skin` opens the same skin picker whenever you want it. Picking a skin there, or changing the Font, Texture, Font outline and Ignore boxes under the list, previews it on the showroom, which the picker opens if it was closed (the eye closes and reopens it). Press **Apply** to keep your choice, or the gear to keep it and go to the Skin tab; the close button and Escape put back what you had, showroom included. With another Ka0s addon loaded, "Apply to all Ka0s addons" gives every one of them the same skin, font, texture, font outline and Ignore boxes. When several Ka0s addons start on new profiles at once, their pickers come one at a time, and that button answers all of them. Once closed, the picker stays away on that profile until you make a new one or reset it.

### The showroom

Across the top of the showroom is a row of nine cards, one per Ka0s skin, each with four color swatches. Click one and the window repaints in it. The choice, also on the General page's Skin tab, is saved with your profile. The Source menu under the cards takes the look from EllesmereUI instead, when it is installed. Below the cards the window scrolls through everything a skin can paint: window chrome, controls, lists, text, panels and overlays, the extras an addon can ask a skin for, the widgets every Ka0s addon shares, the skin's colors, the bar textures, and every skin's body, title and HUD fonts with how wide its text measures against Ka0s Default (`/st widths` writes the same numbers to the debug window). A small label under each sample names the part it shows; the full list is in [docs/scope.md](docs/scope.md).

### Fade and minimize

The showroom fades in when it opens and out when it closes, and so do the tester's debug, copy and perf windows. The General page's Window tab sets how: untick "Fade windows and displays" to have them appear and vanish at once, or set the fade-in and fade-out durations (0.2 seconds each by default, 0 for no fade). Pressing the showroom's toggle again while it fades out brings it back. Tool window scale, on the same tab, makes the debug, copy, perf and skin picker windows smaller or larger (0.5 to 2); the showroom has its own Master scale.

The minimize mark on the showroom's title bar, beside the gear, folds the window to its title bar, and the same mark expands it again. The window keeps its place and size, and it opens folded or expanded as you left it on that profile.

### The Skin tab

The Skin tab's Font and Texture menus put a font or a bar texture of your choice over the skin's own, from every font and bar texture your addons have registered, so a media pack adds to them. A Reset button under each, or choosing another skin, goes back to the skin's own. Font outline says where the skin outlines text: on HUD text only (the default), on all of it, or nowhere. Ignore fonts gives the tester's text back the game's font (the showroom's per-skin face lines, which exist to show each skin's fonts, keep theirs), leaves the skin's colors on it, and wins over both a chosen font and the outline. Unlike the other Ka0s addons, the tester starts with Ignore settings panel unticked, so its own settings pages and the showroom's settings-panel samples wear the skin from the first run; tick it to see them in the game's look.

### Master controls

The General page's Master controls tab turns the addon on and off, sets the showroom's scale and opacity (at 0 the showroom closes and will not open), resets its position, and shows or hides the minimap button and the debug console. From chat, `/st disable` turns the addon off and `/st enable` turns it back on. `/st profile` lists your profiles, and `/st profile Name` switches to one without opening the panel.

Everything else is on the addon's page in Settings → AddOns, which `/st` (or `/st config`) opens, and `/st help` (or `/skintester help`) lists every command.

## How the showroom works

The tester wears a Ka0s skin exactly the way every other Ka0s addon with skins does, and the showroom paints each sample the same way those addons paint theirs. So a skin looks the same here as it does there, and if a part looks wrong in the showroom, the fault is in the skin.

Every part a skin can paint has a sample in the window. When the skins learn to paint something new, the tester's own checks fail until it has a sample for it.

## FAQ

| Question | Answer |
|---|---|
| Can I compare two skins side by side? | No. You see one skin at a time; switching is instant. |
| Does it change my other addons? | Only if you press "Copy to every Ka0s addon" on the Skin tab or "Apply to all Ka0s addons" in the skin picker. Both copy the skin, the font, the texture, the font outline and the Ignore boxes. Picking a skin here changes this addon alone. |
| Why is EllesmereUI on the Skin tab? | With EllesmereUI installed, an addon can let it do the painting. Coming back from EllesmereUI needs a `/reload`, because EllesmereUI's painting cannot be undone in place. |

## Troubleshooting

| Symptom | Fix |
|---|---|
| `/st` opens something else | Another addon has `/st`, and the tester said so at login. Use `/skintester`. |
| The showroom does not open | The addon may be disabled: `/st enable`. Or Master opacity is at 0: raise it on the General page. |
| A skin looks wrong | That is what the tool is for. Note the skin and the label under the sample, and report it. |
| Something else looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/st debug on` and reproduce the bug.
- Type `/st diagnostics`.
- If the debug window isn't open, open it with `/st debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs, feature requests and outstanding work are all tracked at [https://github.com/tusharsaxena/LibKa0sSkinTester/issues](https://github.com/tusharsaxena/LibKa0sSkinTester/issues). Please file new reports there. The issue tracker is the one place the project's backlog is kept.

## Version History

| Version | Date | Highlights |
|---|---|---|
| 2.3.0 | 2027-01-02 | - Added a Tool window scale setting to the General page's Window tab. It makes the debug console and the copy, performance and skin picker windows smaller or larger, and leaves the showroom's size alone.<br>- Added showroom samples for the save box, the figure box, folded windows in test and sim mode, the block Ka0s addons add to game tooltips, and the skin's text colors.<br>- Added the default value to the tooltips of the settings on the General page's Master controls and Window tabs.<br>- Fixed `/st skin`, `/st widths` and the first-run skin picker still running during a performance capture. |
| 2.2.0 | 2026-12-26 | - Added two showroom samples: game icon art drawn as inline text on the Overlays section, and a search box holding text with its clear mark on Controls<br>- The showroom's game icons trim 8% off each edge of their art, hiding the built-in border<br>- The showroom opens faster: the first section draws at once and the rest follow, and a skin change repaints only the sections on screen<br>- The first-run skin picker waits for a quiet moment after you log in instead of opening during the load<br>- Window titles read Skin Tester without the Ka0s brand, and `/st diagnostics` lists how long the showroom took to open |
| 2.1.0 | 2026-12-17 | - Added a minimize button to the showroom that folds it down to its title bar, and a minimize mark to the Library widgets header-mark sample.<br>- Added the General page's Window tab, which sets how long the showroom and the library's own windows take to fade in and out, or turns fading off.<br>- Added a minimize button to the debug console that folds it down to its title bar. |
| 2.0.0 | 2026-12-13 | - Ported to WoW Forever, built from the same codebase as Retail.<br>- Added font and texture overrides to the skin picker, and Scope options that leave the settings panel and fonts unskinned.<br>- Added showroom samples for every dropdown kind, the HUD faces, context menus, the area chart, header buttons, toast rows and hover states, plus a Source dropdown to view the EllesmereUI skin.<br>- Made the skin picker's eye open the showroom itself and removed the Sample controls settings page.<br>- Fixed the showroom opening at opacity 0, its saved position after a drag, and a clash with another addon's /st command. |
| 0.1.0 | 2026-10-26 | - The first version: the showroom window, the skin picker on the Appearance tab, the minimap button and the key binding. |

## Credits

The icons come from [Open Iconic](https://github.com/iconic/open-iconic) by Waybury, under the MIT
license: the debug console's copy, clear and close marks, the minimize and expand marks on the console and
the showroom, the skin picker's eye and gear, and the
small marks drawn beside skinned controls. Only the icons the addon draws are shipped, with their
license text beside them.
