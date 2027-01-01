# Smoke tests — Ka0s Skin Tester

The in-client checks the headless suite cannot make. Run them from a clean `/reload` with debug
logging off unless a check says to turn it on, and record each result on its `Result:` line (pass or
fail, the date, and a note when it fails). IDs are stable: a new check takes the next free number in
its theme, and a retired number is never reused.

## Index

| ID range | Theme | What it covers |
|---|---|---|
| INSTALL-1..3 | Install | Load, reload, first run |
| SLASH-1..7 | Slash commands | `/st`, `/skintester`, help, the disabled refusal, a foreign `/st`, `/st skin`, `/st widths`, a bare `/st reset` |
| PANEL-1..27 | Settings panel | Landing page, General's tabs, the Window tab, Skin, Keybindings, the Scope, Font and texture, the settings chrome's face and tooltips, the Font outline, the media pickers, a dropdown list closing on an outside press, no Sim mode box, the Scope kept through another addon's copy, the settings panel in the game's look by default, the tester skinning its own panel on a fresh profile, the first visit above the fold and the kept rows, Tool window scale (PANEL-25), a composed row's default (PANEL-26), the windows the scale's tooltip names (PANEL-27) |
| PROFILE-1..3 | Profiles | The Profiles page and the `profile` verb |
| STATE-1..3 | Enable and disable | The stand-down and its refusal, and the refusal during a performance capture |
| COMBAT-1..3 | Combat | The showroom, the panel and the reset confirmation in combat |
| DIAG-1..14 | Diagnostics | The debug console, its copy window and the report, the library windows' headers, the copy window as a companion, the perf report's client line, the console's fold, the library windows' fade, the bare names on the title bars, the showroom's open timed in the console, the middle dot in the showroom's title |
| DEGRADED-1 | Degraded install | The library-absent load |
| SHOW-1..92 | Showroom | The window, the swatch selector, the sections, position and scale, the textures, Ka0s Default's face and bar, the addon surfaces, the library widgets, the tooltip colors and art tints, the HUD faces, the faces and widths, FontFlags and HudFontSize, the icon samples, a stored pick of the deleted Friz, Ka0s Default's header, the icon outline colors, the window edge beside the HUD's, round 5's darker header, the header on its band, every window like Loot History's, the menu cascade, the hot state, the title marks, the sample tooltip's placement, the GetFont line's color and flags, the cascade's submenu arrows, the face and HUD lines' colors, the drag handle's right-click, the disabled primary button, High Contrast's HUD shadow, a selected menu row's color, the sample tooltip through PlaceOr, the toast feed row, the badged header marks, opacity 0 closing the window, the dropped place across a reload and a scale change, the showroom's fold to its title bar, the minimize mark sample's two faces, Reset position while folded, the fold through `/st set minimized` and Reset all settings, the showroom's fade in and out, its reversal, a 0 s duration and the fade turned off, the stepped first open, the culled repaint, the closed build, game icon art cropped through the library, icon markup in a line, whole header titles, the save box in its four states, the figure box, a folded window's TEST MODE and SIM words, the block Ka0s addons add to a tooltip, the text colors group, Escape stopping an unfinished build |
| PICKER-1..29 | First-run skin picker | When and where it shows, its title, preview, Apply, close, the gear, Apply to all, one window across addons, taking it down, combat, a preview meeting another write, the reload popup, the list closing on an outside press, the title on its band, the eye's window mode, the picker over a folded showroom, the first-run picker a few seconds after the loading screen |
| FOREVER-1..15 | WoW Forever | The checks re-run on a live WoW Forever client: the AddOns list, a clean load, the showroom and its sections, skins, the panel and its widgets, profiles across a full restart, the picker, the launcher and diagnostics, the default skin per client, the showroom's fold, the fade |
| LOC-1 | Non-English client | Locale-dependent behavior |
| REL-LOAD-1 | Release load check | The release build loading clean on each client (releasing-§2.B7) |

## Before you start

Symlink the repo into `World of Warcraft\_retail_\Interface\AddOns\LibKa0sSkinTester` and fully
restart the client: new font and texture files are only seen at client start.

**Clients (clients-§6).** The addon serves Retail and WoW Forever. Every check outside the WoW Forever
section runs on **Retail**, where its recorded result was taken. The **WoW Forever** section names the
checks to re-run on a live **Forever** client; nothing in this addon is absent on either client, so there
is no absence check.

## Install

- **INSTALL-1. Loads.** Log in. → No Lua error; Ka0s Skin Tester is listed in Settings -> AddOns and
  the minimap button shows the fanned-swatch logo. Result: pass (owner-marked 2026-10-30)
- **INSTALL-2. Reloads.** `/reload`. → No Lua error; the same skin as before the reload. Result: pass (owner-marked 2026-10-30)
- **INSTALL-3. First run.** On a character that never ran it, `/st show`. → The showroom opens
  centered, in Ka0s Default. Result: pass (owner-marked 2026-10-30)

## Slash commands

- **SLASH-1. Help.** `/st help`. → The command list, `show` and `perf` included; the header names
  `/skintester` as the alias. Result: pass (owner-marked 2026-10-30)
- **SLASH-2. Alias.** `/skintester show`. → Opens the showroom. Result: pass (owner-marked 2026-10-30)
- **SLASH-3. Disabled refusal.** `/st disable`, then `/st show`. → One tagged line naming
  `/st enable`; nothing opens. `/st enable` afterwards. Result: pass (owner-marked 2026-10-30)
- **SLASH-4. A foreign /st.** With another addon that registers `/st` enabled (any one will do), log
  in. → One tagged line saying this addon answers only to `/skintester`; `/st` reaches the other
  addon, and `/skintester show` opens the showroom. With no such addon, no line at all. Result: pass (owner-marked 2026-10-30)
- **SLASH-5. `/st skin` (ST-01; LibKa0s v1.82.0, D-16).** On a profile that has closed the skin
  picker, `/st help`. → A `skin` row right after `config`, "Choose a skin: open the skin picker".
  `/st skin`. → The skin picker a new profile shows opens ("Choose a skin", "Ka0s Skin Tester" above
  the list); a pick previews, Apply saves, the close control puts the skin back. Enter combat and
  `/st skin` twice. → No picker; a gray "cannot open the skin picker during combat" line each time.
  Out of combat, `/st disable`, then `/st skin`. → One tagged line naming `/st enable`; no picker.
  `/st enable` afterwards. Fail: "unknown command", a picker in combat or while disabled, or one gray
  line for two presses. Result: Owner reported pass, 2026-10-31
- **SLASH-6. `/st widths` (ST-01; LibKa0s v1.82.0, D-08; amended AD-79-ST, LibKa0s#79).** Fully restart
  the client, clear any Font override on General -> Skin, close the debug window, leave logging off
  (`/st debug off`), then `/st widths`. → Chat gets exactly one line, "widths: N lines written to the
  debug console. Use Copy to share it."; the debug window opens on its own and shows "/st widths", then
  a header, "Widths of a fixed corpus against Ka0s Default (1.000x is parity):", and nine lines, one per skin, each "<skin>: body <face> <size>
  <ratio>x, title ..., hud ...". Ka0s Default reads 1.000x on all three. Note every other ratio here
  (D-08's in-client check: the owner judges how near 1.000x is near enough); a ratio far from 1, say
  below 0.95 or above 1.05, is a finding for LibKa0s's sizes, not for this addon. Copy the window and
  paste the text somewhere: no `|c` color codes in it. Fail: "unmeasured" for a shipped face, a line
  missing, the widths lines in chat, more than one chat line, the window staying closed, or logging
  turned on by the report. Result: pending (amended AD-79-ST; the 2026-10-31 pass was for the chat
  form)
- **SLASH-7. A bare `/st reset` (SR-2 of `docs/settings/2026-12-30/`).** `/st reset`. → Two chat lines and nothing is
  reset: the first says it takes a setting path, the second ends "or the Defaults button on the General page." Open
  Settings -> AddOns -> Ka0s Skin Tester -> General → that button is at the top of the page. Fail: a line naming "the
  settings page", a setting reset, or a Lua error. Result: pass (the owner's word, 2027-01-01)

## Settings panel

- **PANEL-1. Landing page.** Open Settings -> AddOns -> Ka0s Skin Tester. → The logo, the notes line
  and the slash command list. Result: pass (owner-marked 2026-10-30)
- **PANEL-2. General's tabs.** Open General. → Tabs in this order: Master controls, Window,
  Skin, Keybindings (Window joined with FF-2; PANEL-23 checks it). Master controls shows Enable Skin Tester, Master scale, Master opacity, Debug console, Minimap
  button, Reset position, Reset all settings. Result: pass (owner-marked 2026-10-30)
- **PANEL-3. Skin.** On the Skin tab, pick each skin in turn with the showroom open. → The skins
  sit under a "Look" heading (not a second "Skin"); the showroom repaints at once each time; the pick
  survives a `/reload`. Result: pass (owner-marked 2026-10-30)
- **PANEL-4. Keybindings.** Bind a key on General -> Keybindings, then press it. → The showroom
  toggles; the same key shows under Options -> Keybindings -> Ka0s Skin Tester. Result: pass (owner-marked 2026-10-30)
- **PANEL-5. Sample controls.** **Retired by QFE-ST1 (2026-11-10): the Sample controls page was removed at the owner's request; nothing to run, and the number is not reused.** Was: On General -> Skin check Ignore settings panel is unticked (a new
  profile has it unticked in this addon, R4-ST1, so the page wears the skin), pick Obsidian, then open Settings ->
  AddOns -> Ka0s Skin Tester -> Sample controls. → One group heading over a checkbox, a slider, a dropdown, a color swatch and Use
  class color, Use the skin's color, then the five media pickers (PANEL-13) with three skin companions, all in Obsidian; no Skin tab and no copy button. Pick Glass on General and come
  back. → The page follows. (Amended by FS-ST-FIX, 2026-11-01: the four companions; the pass of
  2026-10-31 was against the old rows.) Result: Failed (owner, 2026-11-02): re-opened as R3-L1
- **PANEL-6. The Scope.** On a fresh profile open General -> Skin with the showroom open. →
  Neither Ignore settings panel nor Ignore fonts is ticked (SR2-STP, a documented deviation); the
  settings pages and the showroom both wear the skin. Tick Ignore settings panel. → The settings
  pages go to the client's look at once, no reload; untick it → they take the skin again. Pick Azeroth and tick Ignore fonts. → The showroom's Open Sans text and titles go
  back to the game's fonts at once and keep the skin's colors. `/reload`. → Both ticks are as you left them. (Amended by R4-ST1, 2026-11-03: the new default; the pass of 2026-11-02 was against the old one. Amended again by QFE-ST2, 2026-11-10: the panel half starts ticked again. Amended again by SR2-STP, 2026-11-17: the panel half starts unticked again; the pass of 2026-11-10 was against the old default.) Result:
- **PANEL-7. Font and texture rows.** Open General -> Skin. → A "Font and texture" section between
  the skins and the Scope, with a Font and a Texture dropdown. Each list starts with "Skin's default
  (<key>)" naming the current skin's own font or texture, then every font or statusbar texture
  LibSharedMedia knows, sorted, each shown in its face or with its bar, the leading row too. Pick another skin. → Both "Skin's default" entries name the new skin's
  keys. Result: Owner reported pass, 2026-10-31
- **PANEL-8. The override applies live.** With the showroom open, pick a font in Font, then a
  texture in Texture (any media pack's). → The showroom's text takes the font at once, its monospace
  text keeps its own face, and every bar in the Textures section takes the texture at once, its
  labels naming the key. Pick "Skin's default (<key>)" in both. → Both go back. `/reload` after a pick. → The
  pick is still applied. Result: pass (owner-marked 2026-10-30)
- **PANEL-9. Ignore fonts wins.** With a font chosen in Font, tick Ignore fonts. → Every string goes
  back to the game's font; the Font dropdown keeps your pick. Untick it. → Your font is back. Result: pass (owner-marked 2026-10-30)
- **PANEL-10. The copy carries them.** With Ka0s Loot History installed, choose a font and a texture
  here, press "Copy to every Ka0s addon..." and confirm. → Loot History's Skin tab shows the same
  skin, font, texture and Scope, and its window wears them. Result: pass (owner-marked 2026-10-30)
- **PANEL-11. The settings rows' tooltips (ST-01; LibKa0s v1.81.0, LK-06d).** On General -> Skin,
  with Ignore settings panel unticked (the default since SR2-STP), pick Glass. Hover a row's label on any of the tester's pages → its
  tooltip title is white, Glass's `gtip.value`. Tick Ignore settings panel and hover it again → the
  client's own tooltip title color. The tester's pages draw no nav rail and no drawer, so LK-06c's
  hover art and chevron are checked on the showroom's Library widgets samples (SHOW-22), which wear
  the skin whatever Ignore settings panel says. Fail: a title in another skin's color while the panel
  is skinned, or a skinned title while Ignore settings panel is ticked. Result: pass (owner-marked 2026-10-30)
- **PANEL-12. The Font outline (ST-01; LibKa0s v1.82.0, D-06).** Open General -> Skin. → A "Font
  outline" dropdown in the Font and texture section, on HUD text only (the default since v1.83.0). Open the showroom beside it on
  Faces and widths. → The mode line reads "Font outline: HUD text only. Window
  text draws "", HUD text "OUTLINE"", and window strings in the showroom (titles, labels, the
  face lines) have no dark outline; the HUD faces keep theirs. Pick All text. → Every window string
  takes the outline, live. Pick Off. → The HUD faces lose
  theirs too. `/reload`. → Off is still chosen and still applied. Tick Ignore fonts → the dropdown is
  grayed and the mode line ends "(Ignore fonts wins)". Pick HUD text only and untick Ignore fonts
  afterwards. Fail: an outline under Off, a mode that does not survive the reload, or a change that
  needs a reload. Result: Owner reported pass, 2026-10-31
- **PANEL-13. The media pickers (ST-F01; LibKa0s v1.83.0, LK-F03, D-08, D-09).** **Retired by QFE-ST1 (2026-11-10): the Sample controls page was removed at the owner's request; nothing to run, and the number is not reused.** Was: Fully restart the
  client (new font files), check Ignore settings panel is unticked on General -> Skin (the tester's default since R4-ST1), pick Obsidian and open
  Sample controls. Untick Use the skin's font, texture and border (PANEL-15). → Five pickers under the
  color swatch: A font picker on Ka0s Prototype, drawn in Prototype; A bar texture picker on Ka0s
  Default, beside its bar; A border picker and A background picker on Blizzard Tooltip, each beside
  its swatch; A sound picker on None. Open each. → The
  pull-out wears Obsidian, and every row shows what it offers: fonts each in their own face (the
  thirteen new Ka0s faces among them), bars, borders and backgrounds each with their art. Sounds
  need a media pack: with one loaded, a row's play button plays it, and without one the list holds
  None alone. Pick an entry in each. → The closed row shows it, it survives a `/reload`, and nothing
  else changes. Tick Ignore fonts. → The font rows keep their own faces. Fail: a list of plain
  names, a blank row, a stock (unskinned) pull-out with the panel skinned, or a list reading only
  the no-media entry. (Amended by FS-ST-FIX, 2026-11-01: the companions, and the bar default moved
  from Blizzard to Ka0s Default; the pass of 2026-10-31 was against the old rows.) Result: Passed (owner, 2026-11-02)
- **PANEL-14. A font row and a border row are the pickers (M3-MEDIA; LibKa0s v1.84.0, the owner's
  ruling of 2026-11-01).** **Retired by QFE-ST1 (2026-11-10): the Sample controls page was removed at the owner's request; nothing to run, and the number is not reused.** Was: With Ignore settings panel unticked on General -> Skin (the tester's default since R4-ST1), pick Obsidian and open
  Sample controls. → A font picker reads a font name in that face, and A border picker reads a border
  name beside its swatch, both lined up with the rows around them, with no extra tile to the
  left. Open each. → Both pull-outs wear Obsidian, with a preview on every row. Pick Glass on General
  and open them again. → Both follow. Fail: a stock pull-out on either row, a blank closed row, or a
  border row sitting further right than the rows around it. Result: Failed (owner, 2026-11-02): re-opened as R3-L1
- **PANEL-15. The sample rows follow the skin (FS-ST-FIX, cause A5).** **Retired by QFE-ST1 (2026-11-10): the Sample controls page was removed at the owner's request; nothing to run, and the number is not reused.** Was: With Ignore settings panel
  unticked (the tester's default since R4-ST1), pick Obsidian and open Sample controls on a new profile. → Use the skin's color, font, texture and
  border are ticked, and A font picker, A bar texture picker and A border picker are grayed, showing
  Obsidian's HUD font, bar texture and border style. A color swatch stays live. Pick Glass on General
  and come back. → The grayed font and bar rows show Glass's. Untick Use the skin's texture. → A bar
  texture picker comes alive on Ka0s Default. A background picker and A sound picker carry no
  companion, because no skin token names one. Fail: a grayed row showing a value that is not the
  skin's, or a live row with its companion ticked. Result: Passed (owner, 2026-11-02)
- **PANEL-16. The tester skins its own panel by default (R4-ST1, owner ruling of 2026-11-03).** **Retired by QFE-ST2 (2026-11-10): the owner's ruling R8 puts the default back to ticked; PANEL-21 checks the new one. Nothing to run, and the number is not reused.** Was: With
  no profile reset, `/reload` and open General -> Skin. → Ignore settings panel is unticked. Open the
  showroom on Controls under Ka0s Default, then Obsidian and Glass. → AceGUI Dropdown, Ka0sMedia_Font
  and Ka0sMedia_Statusbar (images 2 and 3 of round 4) and the Addon surfaces TreeGroup wear the skin.
  Tick Ignore settings panel → those four and the settings pages go to the client's look, live; untick
  it → they take the skin again. Open another Ka0s addon's Skin tab on a new profile → its Ignore
  settings panel is still ticked. Fail: any of the four stock with the box unticked, or another addon
  defaulting the box off. Result:
- **PANEL-17. A dropdown list on a Ka0s surface closes on a press outside it (R4-L1; LibKa0s R4-L1,
  OptionsCombat minor 4; round 4, image 1).** Settings -> AddOns -> Ka0s Skin Tester -> General -> Skin.
  Open the Font outline dropdown's list, then left-click an empty part of the page. → The list closes and
  the click does nothing else. Do the same with the Font and Texture pickers. → Each closes. (Amended by
  QFE-ST1, 2026-11-10: the Sample controls page it ran on is gone, so the Skin tab's dropdowns take its
  place.) Open one list and click another dropdown on the page. → The
  first closes and the second opens. Open a list and click inside it, scroll it, drag its scrollbar,
  then click the dropdown that owns it. → It stays open until the owning dropdown toggles it shut or a
  row is picked, and a pick applies and closes as before. On Profiles, open Existing Profiles and click
  outside it. → It closes. In the showroom (`/st show`, Controls), open each of the five dropdowns and
  click the showroom's body outside it. → Each closes. Repeat one of them in combat. → The same, with
  no `ADDON_ACTION_BLOCKED`. Escape is not part of this change: on a settings page it still closes the
  panel. Fail: a list that stays open after an outside press, an outside press that also lands as a
  pick, a press inside the list that closes it without a pick, or a Lua error. Result: passed (owner, 2026-11-10)
- **PANEL-18. Another author's AceGUI dropdown keeps its stock behavior (R4-L1; LibKa0s R4-L1).**
  With a non-Ka0s addon installed whose settings use AceGUI dropdowns (any Ace3 addon's AceConfig
  page), open one of its dropdown lists and click outside it. → It behaves as it did before this
  round (AceGUI's own behavior: the list stays open until it is toggled, a row is picked, or the page
  hides). Then open a Ka0s dropdown (PANEL-17) and click outside it. → The Ka0s one closes. Fail: the
  other author's list now closing on an outside press, or a Lua error naming LibKa0s. Result:
- **PANEL-19. Master controls draws no Sim mode box here (R6-RV2; LibKa0s R6-SIM-L).** `/st diagnostics`,
  then open the settings panel's General page. → The identity header's LibKa0s running line lists `OptionsCompose 19`,
  not 18, with every other Ka0s addon loaded too (Outfitter's own copy stays at 18, and the client runs 19).
  The Master controls rows are exactly the ones round 5 drew: this addon has no simulation and passes no
  sim hooks, so no Sim mode checkbox appears beside any of them. Fail: `OptionsCompose 18`, a Sim mode box,
  a moved or missing Master controls row, or a Lua error. Result:
- **PANEL-20. Another addon's copy leaves this addon's Scope alone (SF1-ST; LibKa0s v1.90.0, SF1-L2;
  the run bundle's SM-10).** With Ka0s Loot History (or any other Ka0s addon) loaded, tick Ignore
  settings panel in that addon's Skin tab, and untick Ignore settings panel on this addon's General ->
  Skin (the default since SR2-STP). In the other addon, pick Obsidian and press "Apply to all Ka0s addons" in its skin
  picker (`/<its slash> skin`). → This addon wears Obsidian, and its Ignore settings panel and Ignore
  fonts boxes are as they were (unticked); open the showroom on Controls → the three "PaintAce (Scope:
  panel)" cells (AceGUI Dropdown, Ka0sMedia_Font, Ka0sMedia_Statusbar) and the TreeGroup wear Obsidian.
  Repeat with the other addon's Skin tab "Copy to every Ka0s addon..." and Glass. → The same: the skin
  moves, the boxes and the painted cells stay. Then from this addon's own Skin tab, copy to every Ka0s
  addon. → The other addon takes this addon's Scope as before. Fail: either box ticked here after a copy
  from the other addon, a stock "(Scope: panel)" cell, the skin not arriving, or a Lua error. Result:
- **PANEL-21. Only the showroom window wears the skin on a fresh profile (QFE-ST2; owner ruling R8 of
  2026-11-10).** **Retired by SR2-STP (2026-11-17): the owner's answer 4 of smoke round 2 puts the default back to unticked; PANEL-22 checks the new one. Nothing to run, and the number is not reused.** Was: Create a new profile on the Profiles page (or reset this one) and `/reload`. Close
  the first-run skin picker with Apply on Obsidian. → General -> Skin shows Ignore settings panel
  ticked and Ignore fonts unticked. Every page of Settings -> AddOns -> Ka0s Skin Tester (the landing
  page, General's tabs, Profiles) is in the game's own look: stock checkboxes, dropdowns, tabs and
  tooltip colors. `/st show` → the showroom window wears Obsidian, and its "(Scope: panel)" cells on
  Controls (AceGUI Dropdown, Ka0sMedia_Font, Ka0sMedia_Statusbar) and the Addon surfaces TreeGroup are
  in the game's look. Untick Ignore settings panel. → The settings pages and those four cells take
  Obsidian at once, no reload; tick it → they go back. Untick it once more and exit the client
  completely, then start it again. → It is still unticked (a stored choice is kept). A profile from
  before this change takes the ticked default unless it had stored the box ticked: AceDB never stored
  the old unticked default. Fail:
  a skinned settings page or "(Scope: panel)" cell on the fresh profile, a showroom window in the
  game's look, a toggle that needs a reload, or a stored unticked box flipped back on. Result: passed (owner, 2026-11-10)
- **PANEL-22. The tester skins its own panel on a fresh profile (SR2-STP; the owner's answer 4 of smoke
  round 2, 2026-11-17).** Create a new profile on the Profiles page (or reset this one) and `/reload`.
  Close the first-run skin picker with Apply on Obsidian. → General -> Skin shows Ignore settings
  panel unticked and Ignore fonts unticked. Every page of Settings -> AddOns -> Ka0s Skin Tester (the
  landing page, General's tabs, Profiles) wears Obsidian. `/st show` → the showroom window wears
  Obsidian, and so do its "(Scope: panel)" cells on Controls (AceGUI Dropdown, Ka0sMedia_Font,
  Ka0sMedia_Statusbar) and the Addon surfaces TreeGroup. Tick Ignore settings panel. → The settings
  pages and those four cells go to the game's look at once, no reload; untick it → they take Obsidian
  again. Tick it once more and exit the client completely, then start it again. → It is still ticked
  (a stored choice is kept). Open another Ka0s addon's Skin tab on a new profile → its Ignore
  settings panel is still ticked (the change is this addon's only). A profile from before this change
  that left the box at the old ticked default takes the new unticked one: AceDB never stored the old
  default. Fail: a stock settings page or "(Scope: panel)" cell on the fresh profile, a toggle that
  needs a reload, a stored ticked box flipped back off, or another addon defaulting the box off.
  Result:
- **PANEL-23. The Window tab (FF-2; LibKa0s v1.134.0, OptionsAppearance minor 9, LibKa0s#98; options-ui-§24).**
  Settings -> AddOns -> Ka0s Skin Tester -> General. → The tab strip reads Master controls, Window, Skin,
  Keybindings, in that order. Click Window → three rows: a "Fade windows and displays" checkbox, ticked,
  then "Fade-in duration (s)" and "Fade-out duration (s)" sliders at 0.2, each running 0 to 1 in 0.05
  steps; hover each → its tooltip says what it does. Untick the checkbox → both sliders gray out at once;
  tick it → they come back. Set Fade-in to 0.5, `/reload`, reopen → still 0.5. `/st list` → under
  `[general]`, `general.fade`, `general.fadeIn` and `general.fadeOut`. Switch to a new profile on the
  Profiles page → the tab reads ticked, 0.2 and 0.2 again. Fail: no Window tab or one out of that order, a
  row missing or worded otherwise, a slider that stays live with the fade off, a value lost across
  `/reload`, a setting that follows one profile into another, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **PANEL-24. General's tabs draw above the fold first and keep their rows through a skin change (IR-R-LibKa0sSkinTester; LibKa0s v1.138.0, OptionsTabbed minor 5, LibKa0s#160).** `/reload`, then Settings -> AddOns -> Ka0s Skin Tester -> General and click each tab in turn (Master controls, Window, Skin, Keybindings). → Each tab's first visit shows the rows in view at once and the rest land within a frame or two as you scroll, never a blank page and never rows in the wrong order; scroll straight down on a first visit → the rows under the view are drawn, with no gap. Go back to a tab already visited → its rows are there at once, scrolled where you left them. On the Skin tab pick Obsidian, then Ka0s Default → the page repaints in place, no row missing or doubled. Fail: an empty page, a row drawn twice or out of order, a gap left after a quick scroll, a row lost after a skin change, or a Lua error. Result: owner reported pass (2026-12-25)
- **PANEL-25. Tool window scale (RV-ST; LibKa0s v1.148.0, LibKa0s#167).** Both clients. General -> Window
  → a fourth row, "Tool window scale", 0.5 to 2, at 1. Set it to 1.5 with the debug console open (`/st
  debug`) → the console grows around its own center. Open the copy window (the console's Copy), the
  performance panel (`/st perf`) and the skin picker (`/st skin`) → each is larger, and each opens where it
  did before. The showroom does not change size (its own is Master scale). Set the row back to 1 → every
  open window returns to its size. Fail: a window that jumps, one that opens somewhere else or off screen,
  the showroom changing size, or a Lua error. Result: pass (owner-marked 2026-12-29)
- **PANEL-26. A composed row's tooltip says its default (RV-ST; LibKa0s v1.148.0, LibKa0s#168).** Both
  clients. Hover General -> Master controls → "Master scale", then General -> Window → "Fade-in duration
  (s)" and "Tool window scale". → Each tooltip gives the default once ("Default: 1.", "Default: 0.2
  seconds." and "Default: 1."), before any "Needs ..." line. Fail: no default, the default twice, or a Lua
  error. Result: pass (owner-marked 2026-12-29)
- **PANEL-27. Tool window scale names this addon's windows (R2-ST; LibKa0s v1.149.0, LibKa0s#179).** Both
  clients. General -> Window → hover "Tool window scale". → "Scales this addon's debug console, copy,
  performance and skin picker windows. Separate from Master scale.", then "Default: 1." Open each: `/st debug`,
  the console's Copy, `/st perf` and `/st skin`. Fail: an export, simulator or icon window named, one of the
  four missing, or a Lua error. Result: pass (the owner's word, 2027-01-01)

## Profiles

- **PROFILE-1. Switch carries the skin.** Create a profile, give it another skin, switch back and
  forth on the Profiles page. → The showroom follows each profile's skin. Result: pass (owner-marked 2026-10-30)
- **PROFILE-2. The verb.** `/st profile`, then `/st profile <name>`. → Lists, then switches.
  Result: pass (owner-marked 2026-10-30)
- **PROFILE-3. The delete confirmation (FS-ST-FIX, cause A4; LibKa0s v1.85.0).** With two profiles,
  with Ignore settings panel unticked (the default since SR2-STP), pick Obsidian, open Profiles and press Delete a Profile on the spare
  one. → The confirmation wears Obsidian; nothing else on the page moved. Cancel it, tick Ignore
  settings panel and press Delete again. → The stock box. Open another, non-Ka0s addon's Ace dialog
  that raises the same box. → Stock under every setting. Fail: a Ka0s box stock with the panel skinned,
  a skinned box with the panel ignored, or another addon's box skinned. Result: Passed (owner, 2026-11-02)

## Enable and disable

- **STATE-1. Disable closes the showroom.** With the showroom open, untick Enable. → It closes; the
  launcher's menu grays Show window. Result: pass (owner-marked 2026-10-30)
- **STATE-2. Key binding refuses.** While disabled, press the bound key. → The disabled line; nothing
  opens. Result: pass (owner-marked 2026-10-30)
- **STATE-3. A performance capture refuses the feature verbs (SKT-12, SKT-13).** Start `/st perf` and follow
  it to the step that measures with the addon off. In that step type `/st show`, `/st widths` and `/st skin`,
  and pick Open skin selector from the minimap button's menu. → Each prints one line, "Not available during a
  performance capture.", and nothing opens. Finish or cancel the run, then type `/st skin`. → The picker opens.
  Fail: a picker, a showroom or a widths report during the capture, or two lines for one command.
  Result: pass (the owner's word, 2027-01-01)

## Combat

- **COMBAT-1. Showroom in combat.** Enter combat, open the showroom and switch skins on the Skin tab
  (the panel is locked in combat; use `/st set skin.skin obsidian`). → It opens and repaints; no
  `ADDON_ACTION_BLOCKED`. Result: pass (owner-marked 2026-10-30)
- **COMBAT-2. Panel refuses.** In combat, `/st config`. → The gray refusal notice; no panel. Result: pass (owner-marked 2026-10-30)
- **COMBAT-3. Reset confirmation refuses in combat (options-ui-§2, LibKa0s v1.130.0).** Out of combat, set
  Master scale to 1.5, then press General -> Master controls -> *Reset all settings*; leave the Yes/No
  popup up, enter combat and press Yes. → Nothing resets (scale stays 1.5), at most one gray "settings are
  locked during combat" line, and no "all settings reset to defaults" line. Out of combat press it again
  and Yes. → The profile resets. Then, in combat, `/st resetall` and Yes. → It resets (the slash verb keeps
  its own rule). Fail: a reset in the first case, or a host-worded combat line. Result: not yet run

## Diagnostics

- **DIAG-1. Console.** `/st debug`, `/st debug on`, open and close the showroom. → `[Showroom]` lines
  for built, shown and hidden. Result: pass (owner-marked 2026-10-30)
- **DIAG-2. Report.** `/st diagnostics`. → The report in the console, with the `skin` section naming
  the stored and applied skin. Result: pass (owner-marked 2026-10-30)
- **DIAG-3. Charts in the report.** `/st diagnostics`. → The identity header lists Charts between
  Toast and Media, in the same `File minor` form as its neighbors. Result: owner reported pass (2026-12-25)
- **DIAG-4. No line under the console's title (R4-SEP; LibKa0s R4-SEP; round 4, image 28).** `/st debug`
  in Ka0s Default, then Obsidian and Glass, and press Copy. → The console's title bar runs straight
  into the log, as the showroom's title bar runs into its body (image 27), and the copy window has no
  line under its title either; the rule over the console's footer stays. Fail: a 1 px line under
  either window's title bar in any skin. Result: owner reported pass (2026-12-25)
- **DIAG-5. The console, copy window and perf panel headers sit on their band (R5-RV; LibKa0s R5-L2, R5-L3).** `/st debug`, press Copy, and run `/st perf` until its step panel shows, in Ka0s Default, then WoW Midnight. → Each window shows exactly one title band, its title and close mark vertically centered on it; under WoW Midnight they sit 1 px lower than in round 4, still centered. Fail: two bands or none, or a title or close mark off the band's middle. Result: owner reported pass (2026-12-25)
- **DIAG-6. The copy window carries the close alone (FB-ST-01; LibKa0s v1.112.0, WidgetsCopyWindow 7; standalone-windows' *Settings is on every window but a companion*, standard v2.119.0; Ka0sAddonsCommonTasks S-T1).** `/st debug`, press Copy. → The copy window's title bar carries the close mark alone, with no gear beside it; the close hides it. The debug console itself still carries its gear, and the gear opens this addon's page. Fail: a gear on the copy window, a console without its gear, or a close that leaves the copy window up. Result: owner reported pass (2026-12-25)
- **DIAG-7. A perf report names its client (RV-ST; LibKa0s v1.132.0, Perf minor 19, LibKa0s#136).** Run `/st perf` through to its report, once on Retail and once on WoW Forever. → The report's context block leads with a `client:` line, `client:    Retail (<interface>)` on Retail and `client:    WoW Forever (<interface>)` on Forever, and on Forever the `who:` line reads the character's full name and ruleset, not `Name-`. Fail: no `client:` line, the wrong client named, or a Forever `who:` line that still reads the old `Name-, level …` form. Result: pass (owner-marked 2026-12-16)
- **DIAG-8. The console folds to its title bar (RV133-ST; LibKa0s v1.133.0, DebugLogWindow minor 6, LibKa0s#139).** `/st debug`, drag the console's resize grip to make it taller, then press the minimize mark. → The title bar reads Copy, Clear, minimize, settings, close from left to right; the minimize mark folds the window to its title bar (the log, the scrollbar, the footer and the grip hide) without the title bar moving, and the mark turns to expand; pressing expand gives back the taller height you set, at the same width. Close and reopen the console: it keeps the fold; `/reload`: it opens expanded. Press Copy: the copy window has no minimize mark. Fail: a mark out of that order, a title bar that jumps, a body or grip left showing when folded, a height lost on expand, or a mark on the copy window. Result: pass (owner-marked 2026-12-16)
- **DIAG-9. The library's windows fade at this addon's speed (FF-1, FF-2; LibKa0s v1.134.0, WidgetsFade minor 1, LibKa0s#98).** On General -> Window set Fade-in and Fade-out to 1. `/st debug` → the console fades in over about a second; untick Debug console on Master controls → it fades out the same way. Open it again, press Copy → the copy window fades in; close it with its X → it fades out. Run `/st perf` → the perf panel fades in. Untick "Fade windows and displays" → each of the three opens and closes at once. Tick it again and set both sliders back to 0.2. Fail: a window that blinks while the fade is on, one that still fades with it off, a speed that ignores the sliders, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **DIAG-10. The title bars read the bare name (WT-ST).** `/st show` → the showroom's title bar reads
  **Skin Tester · Skin showroom** (a middle dot since SKT-16; DIAG-12), not *Ka0s Skin Tester · …*. `/st debug` → the console reads **Skin
  Tester — Debug**; `/st perf` → the step panel reads **Skin Tester — Perf Run**. The brand stays where
  the addon sits beside others: the settings category, the key-binding header and the broker label still
  read *Ka0s Skin Tester*. Fail: any of these title bars reading *Ka0s Skin Tester*, or a Lua error.
  Result: pass (owner-marked 2026-12-19)
- **DIAG-11. The showroom's open and the long-frame watch in the debug console (PL-R-LibKa0sSkinTester; LibKa0s v1.137.0 DebugLogTiming).** `/reload`, `/st debug on`, then `/st show`. → The console has a [TIMING] line "showroom (first): <ms> ms (build <ms>) heap +<n> MB 2 of 12 sections, 10 stepped", under 50 ms (no "over the 50 ms budget"), and then one "showroom sections: 10 steps, ... largest step <ms> ms" line. Close and reopen → no second "(first)" line. `/st diagnostics` → its timing section reads "showroom: 1x, first <ms> ms, ..." and the showroom line reads "pending=0". Fail: no TIMING line, a line marked over its budget, pending above 0 once the window has been open a second, or a Lua error. Result: owner reported pass (2026-12-25)
- **DIAG-12. The showroom's title joins its name and view with a middle dot (SKT-16).** `/st show` in Ka0s Default, then in Glass and WoW Forever. → The title bar reads **Skin Tester · Skin showroom**, the dot drawn in that skin's title font. The library's own windows keep their dash, as in **Skin Tester — Debug**. Fail: a dash in the showroom's title, or an empty box in place of the dot.
  Result: pass (the owner's word, 2027-01-01)
- **DIAG-13. The console explains what the showroom did (DC-2, DC-5, DC-7, DC-10 of `docs/debug-coverage/2026-12-30/`).** `/st debug on`, `/st show`, and press Escape. → "[Showroom] shown", then "[Showroom] hidden (Escape)" (Escape closes the console too; `/st debug` brings it back). `/st show`, click the Obsidian card, then click it again. → The first click writes "[Showroom] redrawn in ka0s:obsidian" and no [Selector] line; the second writes only "[Selector] obsidian is already worn". Close the window, `/st set skin.skin glass`, `/st show`. → "look changed to ka0s:glass: redraw waits for the window", then "held redraw done" and "shown". Close it, `/st set alpha 0`, then press the showroom's key or pick Show window in the minimap menu. → "[Showroom] not opened: opacity is 0". `/st set alpha 1` afterwards. Fail: a close with no line, "hidden" twice for one close, or two lines for the second click.
  Result: pass (the owner's word, 2027-01-01)
- **DIAG-14. The console explains a skin that is not worn, and the skin picker (DC-3, DC-6, DC-9 of `docs/debug-coverage/2026-12-30/`).** Without EllesmereUI installed, `/st debug on`, then choose EllesmereUI in the showroom's Source dropdown. → "[Skin] EllesmereUI chosen, still wearing Ka0s Default: EllesmereUI and its Blizzard Skin module are not loaded" (with the skin you wear), once; `/st diagnostics` has "EllesmereUI: painting=no" with the same reason. Choose Ka0s skins again. `/st skin`, then close it. → "[Skin] picker shown (/st skin)". On General -> Skin pick a font, then put it back to the skin's own. → No "not installed" line for a font from the list, and the last line reads "[Set] skin.font = (the skin's own)". With EllesmereUI and its Blizzard Skin module installed, if you have them: choose it, then go back to Ka0s skins. → No "still wearing" line while it paints, then "[Skin] reload needed to finish changing the skin". Fail: a "not installed" line for a shipped font, the same line twice in a row, or a reload asked for by `/st diagnostics`.
  Result: pass (the owner's word, 2027-01-01)

## Degraded install

- **DEGRADED-1. Library absent.** Rename `libs/LibKa0s` and `/reload`. → No Lua error; one line says
  the library is missing; `/st show` opens nothing useful but raises nothing. Restore the folder.
  Result: pass (owner-marked 2026-10-30)

## Showroom

- **SHOW-1. Window.** `/st show`. → A window titled "Skin Tester · Skin showroom" (the bare name since WT-ST, 2026-12-18, DIAG-10; the middle dot since SKT-16, 2026-12-31, DIAG-12), closed by its
  close button and by Escape, with a footer reading "Wearing Ka0s Default" (the skin you wear) and the
  sections scrolling under the mouse wheel and by the scrollbar at the right edge (ST-03). Result: pass (owner-marked 2026-10-30)
- **SHOW-2. Position.** Drag it by the title bar, `/reload`, reopen. → Same place. Master controls ->
  Reset position centers it. Result: pass (owner-marked 2026-10-30)
- **SHOW-3. Scale and opacity.** Move Master scale and Master opacity. → The window follows. Result: pass (owner-marked 2026-10-30)
- **SHOW-4. Two addons, one copy.** With Ka0s Loot History also installed and on the same skin, open
  both. → Both wear the skin the same way. Result: pass (owner-marked 2026-10-30)
- **SHOW-5. Swatch selector.** `/st show`. → Nine cards across the top, Ka0s Default first, each with
  its name and four color swatches; the card of the skin you are wearing has its name in the skin's
  accent. No EllesmereUI card; a Source dropdown sits at the right of the cards. Result: Passed (owner, 2026-11-02)
- **SHOW-37. Source dropdown (SF-ST-1).** With EllesmereUI installed, `/st show`, open the Source dropdown at the right of the cards and pick EllesmereUI. → The showroom wears EllesmereUI's look and no card reads selected; picking Ka0s skins asks for a `/reload` if EllesmereUI painted. Without EllesmereUI the pick falls back to the Ka0s skin. Result: Passed (owner, 2026-11-02)
- **SHOW-38. The library does the work (SF-ST-2; LibKa0s #70, #71, #72).** `/st show`, Library widgets, in Obsidian. → The line chart's first series has a soft area under its line; the Blizzard dropdown shows no gold button, a flat box and one chevron at its right, and its label stays the skin's color while you hover and press it; drag the "Drag the corner" grip → the box keeps its top left and scrolls with its cell. Fail: a flat chart line, a gold button or a doubled arrow, a white label on hover, or a box that comes off its cell. Result: Passed (owner, 2026-11-02)
- **SHOW-39. The icon samples zoom and wear a 1 px outline (R3-L3; LibKa0s R3-L3).** With the re-vendored LibKa0s, `/st show` in Ka0s Default, then Azeroth, WoW Default and Obsidian. → The Overlays IconBorder sample and Controls' SquareIcon (crop) + IconBorder (the Addon surfaces duplicate is gone, R4-ST3) each show the question-mark icon zoomed in, its own art edge gone, inside a 1 px outline in the skin's icon outline color (icon.outline since R4-L3, SHOW-46), the same thickness in every skin. Fail: the icon's own gray frame showing inside the outline, a 2 px edge in Ka0s Default, Azeroth or WoW Midnight, or a tooltip-style edge in WoW Default. Result: not run
- **SHOW-40. A stored pick of the deleted Friz lands on Ka0s Ubuntu (R3-FRIZ).** Before you update, set General's A font picker to Ka0s Friz Quadrata TT and log out. Install the re-vendored build and fully restart the client (a new font file), then `/st show` and open the settings panel. → A font picker reads Ka0s Ubuntu, drawn in Ubuntu, and `/dump LibKa0sSkinTesterDB.global.schemaVersion` prints 2. A profile that picked Blizzard's own Friz Quadrata TT keeps it. Fail: the picker empty, on the game's default face, or still naming Ka0s Friz Quadrata TT. Result: not run
- **SHOW-41. The zoom keeps a tighter crop, and the outline stays 1 px after a scale change (R3-FIX; LibKa0s R3-FIX).** `/st show`, Controls, in Obsidian: look at SquareIcon (crop) + IconBorder, then switch skins twice. → Its icon stays cropped as tightly as SquareIcon left it (no more of the art's edge showing after a switch), inside a 1 px outline. Then change Options → Graphics → UI Scale and come back. → Every IconBorder outline and FadeNineSlice edge in the showroom is still exactly 1 px. Fail: the art's own edge creeping back in after a switch, or a 2 px or blurred edge after the scale change. Result: not run
- **SHOW-42. The TreeGroup sample keeps its height and shows a page (R4-ST2; round 4, images 4-7).** `/st show`, Addon surfaces, the "TreeGroup via PaintAce (Scope: panel)" cell, in each of the nine skins with Ignore settings panel unticked (the sample skinned; the default since SR2-STP), then again with it ticked (the client's look). → Both boxes are the full 120 tall, side by side; General, Skin, Strings and About sit inside the left box; the right box reads "The General page". Fail: either box collapsed to a thin strip, a row hanging below the boxes, or an empty right pane. Result:
- **SHOW-43. One IconBorder sample in Overlays, none beside the caution box (R4-ST3; round 4, image 22).** `/st show` in Ka0s Default, then Obsidian. → Overlays shows its "IconBorder, fromSkin" sample beside ApplyBarFill, and Controls shows SquareIcon (crop) + IconBorder; in Addon surfaces the "Waiting for the pull" box is followed by the next row (the TreeGroup), with no icon cell beside it. Fail: an icon border cell beside the Waiting for the pull box, or either remaining sample missing. Result:
- **SHOW-44. The showroom's title band is painted once (R4-ST4).** `/st show` in Glass, then Ka0s Default and Obsidian, and compare the title band with Drop Watcher's or Loot History's window in the same skin. → The band is the same strength in all of them; Glass's reads as a faint white wash (title.bg at 0.10), not a noticeably brighter strip. Fail: the showroom's band clearly brighter or more opaque than another Ka0s window's in the same skin. Result:
- **SHOW-45. Ka0s Default's header is the dark gold band (R4-L2; LibKa0s R4-L2; owner's mockup option E).** With the re-vendored LibKa0s, `/st show` in Ka0s Default. → The showroom's title band is a dark gold gradient, lighter at the top than at the bottom, with no line under it, and the Ka0s Default card's second swatch is the same dark gold, not black. (Option E's shade is retired by R5-L1; SHOW-48 checks round 5's darker one.) Fail: a black or near-black band, a flat band where the other Ka0s windows show the gradient, or a black second swatch. Result:
- **SHOW-46. The icon samples' outline takes the new icon.outline colors (R4-L3; LibKa0s R4-L3).** `/st show`, Overlays' "IconBorder, fromSkin" and Controls' SquareIcon (crop) + IconBorder, in each skin. → The 1 px outline reads gray #4D4D57 in Ka0s Default, a soft white (0.35) in Glass, #5A5048 in WoW Forever, #8A3C1C in Ember and #7A6532 in WoW Midnight; Obsidian, Azeroth, High Contrast and WoW Default look as they did. Fail: a black outline in Ka0s Default, any outline thicker than 1 px, or the icon's own art edge showing inside it. Result:
- **SHOW-47. The icon samples keep the window outline after the HUD edge option (R4-RV3; LibKa0s R4-L4).** With the re-vendored LibKa0s, `/st show` in Ka0s Default, then Glass and Ember, and look at Overlays' "IconBorder, fromSkin" and Controls' SquareIcon (crop) + IconBorder. → Both still wear the 1 px window outline of SHOW-46: gray #4D4D57 in Ka0s Default, not black; the HUD edge (`opts.hud`) is for HUD icons in other addons and this addon draws none. Fail: a black outline in Ka0s Default, or either sample's outline changing color from SHOW-46. Result:
- **SHOW-48. Ka0s Default's header is darker than round 4 (R5-RV; LibKa0s R5-L1; the owner's option C).** With the re-vendored LibKa0s, `/st show` in Ka0s Default, and open Loot History's or Drop Watcher's window beside it. → The showroom's title band is a dark gold gradient visibly darker than round 4's, the same shade as the other Ka0s windows' bands, and the Ka0s Default card's second swatch is that darker gold, not black. The other skins' bands look as they did. Fail: a band no darker than round 4, a black band, a showroom band of another shade than the other Ka0s windows', or another skin's band changing. Result:
- **SHOW-49. The showroom's header sits on its band (R5-RV; LibKa0s R5-L3; feedback item 5).** `/st show` in Ka0s Default, then WoW Midnight (its 2 px edge), Glass and WoW Default, and, with EllesmereUI installed, its source. → In each, the title bar fills the band flush inside the window's edge with no strip of body color above or beside it, and the title and the close mark are vertically centered on the band (within 1 px, the title's capitals against the close mark's middle); the title follows the skin's title alignment. Fail: a title or close mark visibly above or below the band's middle in any skin, or a gap between the edge and the band. Result:
- **SHOW-50. Every showroom window matches Loot History's (R5-WIN; LibKa0s R5-L2, R5-L3; feedback items 2 and 5).** `/st show` in Ka0s Default, then WoW Midnight and Glass, beside Loot History's window. → The showroom's body starts 6 px inside its title bar and footer, as Loot History's content does. On Addon surfaces, the "Shell on SettingsFrameTemplate" sample's title and close mark are vertically centered on its title band, not near its top edge. On Overlays, the "Confirm popup" sample shows one title band flush inside its edge, with "Reset every setting?" centered on it and its two buttons below. Fail: a strip of body color between any edge and its band, a title or close mark off its band's middle, two bands on one window, or the popup's question off its band. Result:
- **SHOW-51. The menu cascade (V89A-ST; LibKa0s v1.89.0, Widgets 23; bundle SM-06).** `/st show`, Library widgets, in Ka0s Default, then Obsidian, Glass and WoW Default: press "Open a menu cascade". → The menu shows A plain row, A disabled row (grayed, no highlight, its tooltip on hover), Size with a small arrow at its right, a Shown heading over Bags (ticked), Bank and Mail, and Nested with its arrow. Hover Size: a child level opens beside the row with Small, Medium (ticked) and Large, and the parent stays drawn. Hover Nested, then Deeper: a third level opens beside it, all three drawn. Click Bank: the menu stays and Bank gains a tick. Pick Large: every level closes; reopen and Size's child ticks Large. In each skin the menu, its ticks and its rows wear that skin. With the menu open, press Escape: the showroom and every level close. Fail: a child replacing its parent, no arrow or no tick column, a multi pick that closes the menu, a level left floating after Escape, or a menu in another skin's colors. Result:
- **SHOW-52. The hot state in every skin (ST-82; LibKa0s v1.105.0, #82 and #84; R5 D-9).** `/st show`, Overlays, the "Hot: mark rest, hot; at text.heading, hot; ListRow stripe, hover, both" row, in each of the nine skins (Ka0s Default, Obsidian, Azeroth, Glass, High Contrast, Ember, WoW Default, WoW Midnight, WoW Forever). → The second info mark is plainly brighter than the first; beside "A heading" the hot mark is plainly told apart from the mark in the heading color (High Contrast, its one exemption, may be close in lightness but white against yellow); under WoW Forever the hot mark is white. The Striped row reads against the window, the Hovered row is stronger than it, and Both is visibly stronger than Striped. In Ka0s Default the striped row is visible at a glance, not barely there. Then compare Lists' ListRow (normal, stripe, hover, selected): the four states are told apart in every skin. Fail: a hot mark that matches its rest or the heading mark, a stripe that disappears into the window, a Both row that looks like Striped, or any of them keeping the previous skin's color. Result:
- **SHOW-53. The footer is the library's (AD-89-ST; LibKa0s#89, `W.Footer`; standalone-windows' *The footer*).** `/st show` in Ka0s Default, then Obsidian, Azeroth and High Contrast. → The showroom's footer still reads "Wearing <the skin you wear>" on its left, in the skin's muted text, and is a touch taller than before (24 px). It has no band of its own: the window's background runs through it, under a thin 1 px rule along its top in the skin's divider color, flush with the window's edges. The sections end 6 px above that rule. Pick another card: the line names the new skin. Then on Window chrome, the "Footer (the facade's band, a specimen)" sample shows the skin's footer band with "Wearing the skin's foot.bg" on it in muted text, and follows each skin change. Fail: a dark band under the window's footer, no rule or a rule off the edges, the line in another color or stale after a pick, a section running under the rule, or the specimen blank. Result:
- **SHOW-54. The title marks are the library's strip (AD-86-ST; LibKa0s#86, `W.HeaderButtons`; standalone-windows' *Title-bar controls*).** `/st show` in Ka0s Default, then Obsidian, Azeroth, Glass and WoW Midnight. → The showroom's title bar carries two marks at its right, a gear (settings) and the X (close), the X in the corner and the gear 6 px to its left, both on the bar's middle. Hover the gear: "Open settings" shows above it, in the skin's tooltip title color, and the gear turns the skin's link color (orange in Ka0s Default), then goes back to gray on leave. Hover the X: "Close" above it, the X turns red. Click the gear: the settings panel opens on this addon's page, over the showroom, which stays open behind it. Close the panel, click the X: the showroom closes. Fail: a mark missing or out of order, a gear off the bar's middle, no tooltip or a tooltip at the cursor, a hover that stays gray, a gear that opens nothing or another addon's page, or a showroom that hides when the gear is clicked. Result:
- **SHOW-55. The sample tooltip opens beside the showroom (AD-92-ST; LibKa0s#92, `PlaceBeside`; standalone-windows' *Tooltip placement*).** `/st show` in Ka0s Default, with the window in the middle of the screen. Scroll to Overlays and hover "Hover me". → The sample tooltip opens outside the showroom's right edge, a hair (2 px) off it, its top level with the button's top, covering nothing of the window; it keeps its skin's tooltip background, border, title and line colors. Move the pointer about on the button: the tooltip does not move. Drag the showroom to the right edge of the screen and hover again. → The tooltip opens outside the window's left edge instead, top still level with the button. Repeat in Obsidian and Glass. Fail: a tooltip at or following the cursor, one on the button's top-right corner, one over the showroom's rows, a top not level with the button, or the tooltip's colors changed. Result:
- **SHOW-56. The drag handle specimen wears the library's default marks (AF-RV-ST, AF-WVR-ST; LibKa0s v1.107.0, WidgetsDragHandle 15; standalone-windows' *The drag strip's marks*).** `/st show`, Library widgets, in Ka0s Default, then Obsidian, Glass and WoW Midnight. → The strip "Hover me: a drag handle" carries two marks at its right, left to right a `?` and a gear (settings), the gear in the corner, about 6 px of air between the two arts, and no X; its label stays centered and whole, and the strip stays inside its 220 px cell. At rest both marks are the skin's icon gray. Hover the `?`, then the gear: each turns the skin's link color (orange in Ka0s Default) and its tooltip opens centered above the strip, then the mark goes back to gray on leave. Hover the strip's body: its tooltip ("Drag handle", the body and the footer lines) opens above the strip too, not beside it. Click the gear: the settings panel opens on this addon's page. Fail: the marks in another order, an X on the strip, a mark lighting white or staying gray under the pointer, a tooltip below, beside or at the cursor while there is room above, a clipped or off-center label, or a gear that opens nothing or another addon's page. Result:
- **SHOW-57. The Values GetFont line follows the skin (SD-RV-ST, SD-SK-ST.3; LibKa0s v1.108.0, test kit revision 58; skinning-§9 *Every option default follows the skin*).** `/st show`, Values, the "GetFont" cell, in Ka0s Default, then Obsidian, Azeroth and High Contrast, with General -> Skin's Font outline on HUD only, then on All text. → "Body font: <path>" is drawn in the skin's body text color (not the client's stock white in a skin whose body text is not white), at the same 14 px in the skin's body face; under HUD only it has no outline, and under All text it takes the skin's window outline, live. Fail: the line stays white or keeps the previous skin's color after a pick, changes size, or ignores the Font outline. Result: passed (owner, 2026-11-24)
- **SHOW-58. The menu cascade's submenu arrows wear the skin (SD-RV-ST; LibKa0s v1.108.0, WidgetsDropdown 3).** `/st show`, Library widgets, in Ka0s Default, then Obsidian, Glass and WoW Default: press "Open a menu cascade". → The small arrows at the right of Size and Nested, and of Deeper in the second level, are drawn in the skin's icon arrow tint (a desaturated tone of the menu, not a flat stock gray), and change with each skin; the rest of SHOW-51 still holds. Fail: a gray arrow that never changes between skins, an arrow missing, or a level that does not open. Result: passed (owner, 2026-11-24)
- **SHOW-59. The face lines take the worn skin's text colors (SD-SK-ST.1; skinning-§9).** `/st show`, Faces and widths, in Ka0s Default, then Obsidian, Azeroth and High Contrast. → In each of the nine face lines the body sample is drawn in the worn skin's body text color and the title sample in its heading color (gold in Ka0s Default), changing with each pick, while every line keeps its own skin's face and size as SHOW-26 has it. Fail: a sample in stock white under a skin whose text is not white, a color that stays the previous skin's after a pick, or a line that changes face with the worn skin. Result: passed (owner, 2026-11-24)
- **SHOW-60. The HUD face lines take the worn skin's HUD text color (SD-SK-ST.2; skinning-§9).** `/st show`, HUD faces, in Ka0s Default, then Obsidian, Azeroth and High Contrast. → The nine per-skin lines are drawn in the worn skin's HUD text color, the same color as the "HudFont: HudTextColor" sample below them, and change with each pick; each keeps its own skin's HUD face, size and outline. Fail: a line in stock white where the HUD text sample is not, a color that stays the previous skin's, or a line that changes face with the worn skin. Result: passed (owner, 2026-11-24)
- **SHOW-61. A right-click on the drag handle specimen opens what its gear opens (SRC-ST-01; LibKa0s v1.111.0, WidgetsDragHandle 17; standalone-windows' *A right-click opens what the gear opens*, standard v2.118.0; Ka0sAddonsCommonTasks SRC-S8).** `/st show`, Library widgets, out of combat, the settings panel closed. Left-click the strip "Hover me: a drag handle"'s gear and note the page it opens (this addon's page, SHOW-56), then close the panel. Right-click the strip's body (the label) → the same page opens. Close the panel and right-click the `?`, then the gear → each opens the same page. Fail: a right-click that opens nothing, another page, or another addon's page. Result:
- **SHOW-62. A disabled primary button looks like the Disabled sample (FB-ST-01; LibKa0s v1.112.0, SkinPaintControls 21; Ka0sAddonsCommonTasks S-O2b, the owner's O2 of 2026-11-24, image 38).** `/st show`, Controls, in Ka0s Default, then Ember, Glass, Obsidian, High Contrast and WoW Default. → Beside Normal, Primary and Disabled sits "Button (primary, disabled)": its box is the Disabled sample's plain button box and its label the same dim disabled text, never the Primary sample's bright fill under dim text; Primary beside it keeps its fill. Hover it → nothing lights. Fail: the primary fill under the disabled label in any skin, a box that differs from Disabled's, or a hover that lights it. Result:
- **SHOW-63. High Contrast's HUD text keeps a 1 px shadow (FB-ST-01; LibKa0s v1.112.0, SkinDefsOthers 11; the owner's A of 2026-11-24, images 45-48).** `/st show`, HUD faces, pick High Contrast. → The HUD samples draw their outline and a 1 px black shadow down and to the right, like every other skin, with no second, offset black copy of each letter; pick Obsidian → the same 1 px. Fail: a 2 px shadow block under High Contrast's HUD text, or a Lua error. Result:
- **SHOW-64. A selected menu row reads apart from the rest (FB2-ST-01; LibKa0s v1.113.0, WidgetsDropdown 4; skinning-§4, standard v2.120.0; Ka0sAddonsCommonTasks R2 decision D3).** `/st show`, in Ka0s Default, then Azeroth, Obsidian, Glass, High Contrast and WoW Forever (on Forever, the default WoW Forever skin first). Open the Source dropdown under the skin cards → "Ka0s skins" (the applied source) is drawn in Ka0s Default's gold, plainly different from "EllesmereUI" below it, in every skin: the selection no longer takes the skin's accent (amended by FB2-ST-02, the owner's ruling of 2026-11-24 on round 2: "leave it as gold"). Controls: open the Dropdown → "First choice" is in that gold and "Second choice" is not. Library widgets: press "Open a menu cascade" → Bags (ticked) is in the gold and Bank and Mail are not; hover Size → Medium (ticked) is in it and Small and Large are not. Fail: a selected or ticked row whose text reads like the plain rows in any skin, a tick beside unchanged text, or a selection in a skin's own accent instead of the gold (for instance WoW Forever's tan). Result:
- **SHOW-65. The sample tooltip still opens beside the showroom, through one PlaceOr call (RV124A-ST; LibKa0s v1.124.0, Tooltip minor 2 `PlaceOr`; standalone-windows' *Tooltip placement*).** `/st show` in Ka0s Default, with the window in the middle of the screen. Scroll to Overlays and hover "Hover me". → Exactly as SHOW-55: the sample tooltip opens outside the showroom's right edge, 2 px off it, its top level with the button's top, in its skin's tooltip colors, and it does not move while the pointer moves on the button. Drag the showroom to the right edge of the screen and hover again → it opens outside the left edge instead. Hover, leave and hover again a few times, then repeat in Obsidian and Glass. Fail: a tooltip at or following the cursor, one on the button's top-right corner, one over the showroom's rows, a top not level with the button, a tooltip that stays shown after the pointer leaves, or a Lua error. Result:
- **SHOW-66. A toast row as a feed draws it, in every skin (ST-FEED; LibKa0s v1.124.0, Feed `PreviewRow`, FeedPreview minor 1).** `/st show` in Ka0s Default and scroll to Library widgets, to the last row, captioned "Feed.PreviewRow (a toast row: ...)". → One toast row, 320 wide, exactly as a Loot History toast draws it: a question-mark icon with its HUD edge and "639" on its top-left corner, a dim "Loot" before the title "A sample toast" and an "x3" chip after it, a secondary line "A secondary line" on the left and "right part" on the right, "The sub line" under it, a countdown bar standing still at about 60% along its foot, and a still glow edge around the row. Pick Obsidian, Glass, Azeroth, High Contrast and the rest in turn → the fill, the edge, the faces, the text colors, the bar and the glow change with each skin at once, with no reload; under Ignore fonts (the Scope) the text falls back to the plain face and the colors still follow. Close the showroom with Escape and reopen it → the row is back, drawn in the skin worn now, with no second row stacked on it. Fail: an empty cell, a row running over its caption in any skin, a row that keeps the previous skin after a switch, a bar that moves or fades, a row left on screen after the window closes, or a Lua error. Result:
- **SHOW-67. Badged header marks, a turned crop and a hidden mark, in every skin (ST-HB; LibKa0s v1.123.0, WidgetsHeader 3: `badge`, `texCoord`, `shown`).** `/st show` in Ka0s Default and scroll to Library widgets, to the last row, the cell captioned "HeaderButtons (badges: icon.tint, sem.good; a turned crop; a hidden mark)". → A small title bar reading "Header marks" on the left, in the skin's title fill, and five marks on its right, 6 px from the corner and 6 px apart, left to right: an eye in the plain mark gray; a copy mark on a filled square in that same gray, its art drawn dark (the window background) on the square; a tick on a filled green (`sem.good`) square, its art dark too; a chevron pointing **down** (the up chevron turned 180 degrees by its crop), the same size as the others; and in the corner the minimize mark (MIN-ST, checked by SHOW-71). No settings mark and no X. Hover each → a tooltip above it naming what it shows; a badged mark's square lights orange while the pointer is on it and its art stays dark; the eye lights orange. Click the eye → an info mark appears just inward of the minimize mark and the four marks left of it shift one slot left; click it again → the info mark goes and they shift back. Pick Obsidian, Glass, Azeroth, High Contrast and the rest in turn → each square takes the new skin's color at once (the gray square the skin's own mark color, the green square its `sem.good`) and stays badged, the art on them stays the skin's window background, and the chevron still points down. The showroom's own title bar carries no extra and no badge: minimize, settings and X only. Fail: an empty cell, a mark that loses its square after a switch, a square repainted plain gray in place of green, a chevron pointing up or drawn larger or smaller than its neighbors, the info mark visible before the eye is clicked, a gap left where the hidden mark sits, a badge or extra on the showroom's own title bar, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SHOW-68. Opacity 0 closes the showroom (LKST-16).** `/st show`, then drag General -> Master opacity
  to 0. → The showroom closes, and the row's tooltip says it will not open at 0. Click where the window was:
  the world or the frame under it takes the click. `/st show` → nothing opens, and one chat line says "The
  skin showroom's opacity is 0: raise Master opacity on General > Master controls to open it." Raise Master opacity, `/st show` → the window opens at that opacity. Fail: a click
  swallowed where the invisible window sat, or the window opening at opacity 0. Result:
- **SHOW-69. The dropped place survives a reload and a scale change (LKST-20).** `/st show`, drag the
  showroom by its title bar to the top-left quarter of the screen and note where its corner sits. `/reload`,
  `/st show` → it opens where you dropped it, not centered and not somewhere the game remembered on its own.
  Drag General -> Master scale to its minimum, then its maximum → the window grows and shrinks but its
  anchored corner stays on the same spot of the screen. General -> Reset position → it centers, and after a
  `/reload` it opens centered. Fail: the window jumping when the scale moves, opening somewhere other than the
  drop after a reload, or coming back to an old place after Reset position. Result:
- **SHOW-70. The showroom folds to its title bar (MIN-ST; LibKa0s v1.133.0, WidgetsHeader 5's `spec.minimize` and `Fold`; standalone-windows' *The minimize mark*).** `/st show` in Ka0s Default. → The title bar reads minimize, settings, X from left to right on its right side, the minimize mark a dash, 6 px apart like the others; hover it → "Minimize window". Click it → the window folds to its title bar: the skin cards, the sections, the scrollbar and the footer hide, the title bar stays exactly where it was (it does not jump toward the middle of the screen), the window keeps its width, and the mark turns to a plus whose tip reads "Expand window". Drag the folded bar somewhere else, then click the plus → the window opens downward from the bar at its full 960 x 640, the bar staying where you dropped it. Fold it again, close it with X, `/st show` → it opens folded; `/reload`, `/st show` → still folded; click to expand, `/reload`, `/st show` → it opens expanded where you left it. Fold it, enter combat (a training dummy) and click the mark → it expands with no error line (the showroom has no secure parts); click again → it folds. Switch to a new profile (Profiles page) → the showroom opens expanded; switch back → folded. Move Master scale while folded → it stays folded, its bar on the same spot. Pick Obsidian, Glass and High Contrast while folded → the mark repaints in each and keeps its plus. Fail: no mark, a mark out of that order, a title bar that moves on a fold or an expand, a body, card row or footer left showing when folded, a window that comes back at the wrong height or place, a fold that is forgotten across a close or `/reload`, a combat refusal or Lua error, or a fold that follows one profile into another. Result: pass (owner-marked 2026-12-16)
- **SHOW-71. The header-mark sample's minimize mark shows both faces (MIN-ST; WidgetsHeader 5's `btn:SetMinimized`).** `/st show`, scroll to Library widgets, the "HeaderButtons" cell. → The minimize mark sits in the strip's corner (a dash, tip "Minimize window"); click it → it turns to a plus, tip "Expand window", and nothing else moves or folds; click again → the dash. Pick Ka0s Default, Obsidian, Glass, Azeroth and High Contrast in turn and click it under each → both faces draw in that skin's mark color, at the same size as the strip's other marks, and light under the pointer like them. Fail: no mark, a face that does not turn, a click that folds or hides anything, a face drawn as a blank square or in the wrong color after a switch, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SHOW-72. Reset position while folded (TS-4 of `docs/test-sim/2026-12-14/`; MIN-ST).** `/st show` in Ka0s Default, drag the window toward a screen corner, then fold it with its minimize mark. Settings -> General -> Master controls -> Reset position. → The folded bar moves to where the top of a centered window sits (its top edge about 320 px above the screen's middle, centered across), and the window stays folded, the mark still a plus. Click the plus → the window opens downward at its full 960 x 640, centered on the screen, the bar not moving. `/reload`, `/st show` → it opens centered, expanded (nothing was saved by the reset). Fail: the reset expanding the window, the folded bar placed in the middle of the screen so that an expand pushes the bar upward, an expanded window off-center, a place restored after `/reload` that the reset should have forgotten, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SHOW-73. The fold through `/st set minimized` and Reset all settings (TS-5 of `docs/test-sim/2026-12-14/`; MIN-ST).** `/st show` in Ka0s Default, expanded. `/st set minimized true` → the open showroom folds to its title bar at once, the bar not moving, the mark a plus. `/st set minimized false` → it expands to 960 x 640, the mark a dash. `/st set minimized toggle` twice → it folds, then expands. `/st list` → under `[general]`, in the same section as scale and opacity, a `minimized` row reading its current value (false). Fold it with its mark, then Settings -> General -> Master controls -> Reset all settings and confirm → the showroom expands to 960 x 640 and `/st get minimized` reads false. Fail: a set that writes the value but leaves the window as it was until the next open, no `minimized` row in `/st list` or one under another section, a reset that leaves the window folded, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SHOW-74. The showroom fades in (FF-2; LibKa0s v1.134.0, WidgetsFade minor 1, LibKa0s#98; standalone-windows' *Fading in and out*).** On General -> Window set Fade-in to 1 and Master opacity to 0.6. `/st show` → the showroom fades in over about a second and stops at the same see-through look it has at 0.6 opacity, never brighter. Close it, then open it with the launcher's Show window entry and with the key binding → the same fade each time. Fail: a window that blinks in, a fade that ends at full opacity and then drops, a fade that ignores the slider, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SHOW-75. The showroom fades out (FF-2).** Fade-out at 1, Master opacity back to 1. With the showroom open, close it with its X, then again with `/st show`, the key binding and the launcher entry → each time it fades out over about a second and is gone (nothing under it takes clicks once it is gone). Open it again and press Escape → it closes at once (Escape skips the fade). Open it again → it shows at full opacity. Fail: a window that blinks out, one that stays on screen faded but taking clicks, a reopened window left see-through or invisible, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SHOW-76. A second toggle during the fade-out reverses it (FF-2; plan call C5).** Fade-out at 1. With the showroom open, press the key binding, then press it again about half a second later → the window stops fading out and fades back in from where it was, never vanishing; it ends at full opacity and stays open. Repeat with `/st show` typed twice quickly → the same. Fail: the second press hiding a window already fading out, the window vanishing and popping back, a jump to full opacity, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SHOW-77. A duration of 0 is no fade (FF-2; plan call C1).** On General -> Window set both sliders to 0. `/st show` → the showroom appears at once; `/st show` again → it goes at once. Set them back to 0.2. Fail: any fade at 0, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SHOW-78. With the fade off the showroom shows and hides at once (FF-2).** Untick "Fade windows and displays" (sliders at 0.5). `/st show` → the showroom appears at once at its Master opacity; close it → it goes at once. Tick the box again → `/st show` fades in again. Fail: a fade while the box is unticked, a window shown at the wrong opacity, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **SHOW-79. The search box sample's clear mark (PL-R-LibKa0sSkinTester; LibKa0s v1.137.0, WidgetsSearchBox minor 1, LibKa0s#148).** `/st show` in Ka0s Default and look at Controls: beside "EditBox (SearchBox, with its hint)", the cell "EditBox (SearchBox, with text and its clear mark)" holds the word Prototype and a small "x" inside its right edge, the text stopping short of it. Hover the "x" → it lights and a tooltip reads Clear. Click it → the box empties, its gray hint "Search the showroom" comes back and the "x" goes; type a letter → the "x" returns. Pick Obsidian, Glass and WoW Forever in turn → the "x" stays, in each skin's mark color. The empty box beside it never shows an "x". Fail: no "x" on the filled box, an "x" on the empty one, text running under the "x", or a Lua error. Result: owner reported pass (2026-12-25)
- **SHOW-80. The first open builds what you see first, the rest a moment later (PL-R-LibKa0sSkinTester F1; LibKa0s v1.137.0 Stepper, LoadingState).** `/reload`, `/st debug on`, then `/st show`. → The window opens with the skin cards, Window chrome and Controls drawn at once; scroll down straight away → each lower section's title shows, and a section not built yet reads a gray "Loading..." under its title for a moment, then fills in. Within about half a second every section is drawn, as before the change, with no gap or overlap between sections, and the scrollbar knob settles to the full length. Fail: a section left on "Loading...", two sections drawn over each other, a missing section, or a Lua error. Result: owner reported pass (2026-12-25)
- **SHOW-81. A skin change paints the lower sections as they scroll in (PL-R-LibKa0sSkinTester F3, THE CULL; LibKa0s v1.137.0 Skin minor 20).** `/st show` at the top in Ka0s Default, click Obsidian, then scroll slowly to the bottom. → Every section reaches the screen in Obsidian: Values, Textures, Faces and widths and HUD faces all read Obsidian's colors, faces and figures (the HUD faces' worn line names Obsidian's face), with no section flashing Ka0s Default first. Click Ember while at the bottom and scroll back up → the top sections are in Ember. Click three cards quickly in a row → the window ends in the last one's skin. Fail: a section that keeps the old skin after it scrolls in, a flash of the old skin, a stale value line, or a Lua error. Result: owner reported pass (2026-12-25)
- **SHOW-82. Closing the showroom stops its build; a skin change closes an open menu at once, never on a later scroll (PL-R-LibKa0sSkinTester review).** `/reload`, `/st debug on`, `/st show` and press Escape straight away; wait two seconds, then `/st show` again. → The window reopens and any section still on "Loading..." fills in, as in SHOW-80; the debug console shows no showroom section built while the window was closed. Then, at the top in Ka0s Default, click Obsidian, open the Controls section's Dropdown and scroll the mouse wheel over the sections down to Library widgets. → The dropdown's menu stays open until you click; it closes at a skin change, not on the scroll. Fail: sections building while the window is closed, a menu that vanishes on the scroll, a section left on "Loading...", or a Lua error. Result: owner reported pass (2026-12-25)
- **SHOW-83. Game icon art is cropped 0.08 a side, through the library (IR-R-LibKa0sSkinTester; LibKa0s v1.138.0, CoreIcon 1, skinning-§11).** `/st show` in Ka0s Default. Look at Controls' "SquareIcon (crop) + IconBorder" and Overlays' "IconBorder, fromSkin" (both the question-mark icon). → Each icon fills its box with the art's own beveled gray edge gone on all four sides, a touch tighter than before (8% a side, was 7%), inside the skin's 1 px outline; the question mark itself is whole, not clipped. Pick Obsidian, Glass and High Contrast → the crop stays the same in every skin. Fail: the art's gray bevel showing on any side, a question mark cut off, the two samples cropped differently, a crop that loosens after a switch, or a Lua error. Result: owner reported pass (2026-12-25)
- **SHOW-84. Game icon art in a line (IR-R-LibKa0sSkinTester; LibKa0s v1.138.0, `W.IconText`).** `/st show`, Overlays, the cell "IconText (game icon art, 0.08 crop)" beside Mark and MarkText. → A 16 px question-mark icon, then "Game icon in a line" in the skin's body text; the icon shows no gray bevel on any side and sits level with the text. Pick Obsidian and Azeroth → the text takes each skin's body color and face; the icon keeps its own colors (markup takes no tint) and its crop. Fail: an empty cell, raw `|T` text, the icon's bevel showing, a misaligned icon, or a Lua error. Result: owner reported pass (2026-12-25)
- **SHOW-85. Header titles stay whole under the library's title bounding (IR-R-LibKa0sSkinTester; LibKa0s v1.138.0, SkinPaintTitle 1, LibKa0s#140).** `/st show` in Ka0s Default. → The showroom's title sits centered on its band, whole, clear of the minimize, settings and X marks. On Addon surfaces, the "Settings-style window" sample's title reads whole on its band beside its close; on Overlays, the confirm popup's "Reset every setting?" reads whole and centered on its band. Pick Obsidian, Glass, High Contrast, WoW Default and an EllesmereUI skin if installed → every one of those titles stays whole and centered, never ending in "...", never under a mark. Fold the showroom with its minimize mark → the title stays whole on the folded bar. Change Master scale to 0.8 and 1.2 → the same. Fail: a title cut short with an ellipsis, a title slid left when it fits, a title running under a mark, or a Lua error. Result: owner reported pass (2026-12-25)
- **SHOW-6. Pick a skin.** Click Obsidian, then `/reload` and reopen. → The window repaints in Obsidian
  at the click, Obsidian's card reads selected, and after the reload it is still Obsidian. Fail: a
  card that repaints nothing, or a reload that comes back in Default. Result: pass (owner-marked 2026-10-30)
- **SHOW-7. A pick made elsewhere.** With the showroom open, pick Glass on General -> Skin. →
  The window repaints and the Glass card becomes the selected one. Result: pass (owner-marked 2026-10-30)
- **SHOW-8. Every section, every skin.** Click through all nine cards and scroll the whole window on
  each. → Chrome, Controls, Lists, Text, Panels, Overlays, Addon surfaces, Library widgets, Values, Textures and HUD faces are all legible in every skin.
  Record an illegible sample as a skin defect (skin, section, caption), not as a showroom failure.
  Result: pass (owner-marked 2026-10-30)
- **SHOW-9. Live samples.** Hover "Hover me", click the dropdown, click the second and third tabs. →
  A tooltip in the skin's tooltip background and border, its title and line in the skin's tooltip
  colors, the skinned popup menu, and the tab selection moving. (Amended by FS-ST-FIX, 2026-11-01: the
  sample is now a frame of this addon's, so the pass of 2026-10-30, on the GameTooltip sample, no
  longer stands.) Result: Passed (owner, 2026-11-02)
- **SHOW-10. Values.** Look at the Values section in Ka0s Default, then Azeroth. → The swatches and the
  `sem.*` lines change color with the skin, and the body-font line changes face where the skin sets
  one. Result: pass (owner-marked 2026-10-30)
- **SHOW-16. Quality tiers (ST-01).** Scroll to the Values section in Ka0s Default. → Below the
  getters, two headings in the heading color, "Semantic colors (sem.*)" over the `sem.*` lines and
  "Quality tiers (q.*)" over six lines in order: `q.poor` gray, `q.common` white, `q.uncommon` green,
  `q.rare` blue, `q.epic` purple, `q.legendary` orange, each label and swatch in that tier's color,
  the client's item colors. Click Obsidian, then Ember. → The tiers keep the client's colors (no
  shipped skin moves them), and every label is still drawn. Fail: a missing tier, tiers out of order,
  a label whose color differs from its swatch, or a heading in body text. Result: pass (owner-marked 2026-10-30)
- **SHOW-11. Card names on one line (R5-05).** `/st show`, then click High Contrast. → Every card's
  name stays on one line above its swatches; a long name such as "High Contrast" is drawn a little
  smaller rather than wrapped or cut. Click Ka0s Default. → The names are back at full size. Fail: a
  name on two lines, a name cut off with "...", or text over the swatches. Result: pass (owner-marked 2026-10-30)
- **SHOW-12. Textures.** Scroll to the Textures section in Ka0s Default, then Obsidian. → Three
  status bars (the accent at 72%, a green at 45%, a red at 88%), a five-row bar chart and a
  five-segment stacked bar in the skin's chart colors, every fill drawn in the skin's bar texture
  over a dark track, and each sample labeled "Texture: <key>". On the switch the colors, the
  texture and the labels change at once. Fail: a flat fill where the skin names a texture, or a label
  naming a key the bars do not show. Result: pass (owner-marked 2026-10-30)
- **SHOW-13. Ka0s Default's face and bar.** Fully restart the client (new font and texture files),
  then `/st show` in Ka0s Default. → Every title and the body text are in Prototype (LibKa0s v1.82.0,
  D-02; Oxanium before), titles larger than the body, not Ka0s Ubuntu; the Textures section's labels read "Texture:
  Ka0s Default" and every fill shows that bar, dim at the top with a highlight low on the bar and a
  short lip, not the flat Blizzard bar. Click Obsidian, then WoW Default. → Their own faces and bars;
  WoW Default is the shipped Ka0s Ubuntu (LibKa0s R3-L6; Ka0s Friz Quadrata TT before), visibly unlike Prototype, with the Blizzard bar. Fail: a square where a glyph should be,
  or a flat or missing fill. Result: not run (re-opened by R3-FRIZ)
- **SHOW-14. Every skin's own bar (ST-02; LibKa0s SO-04).** Fully restart the client (new texture
  files), clear any Texture override on General → Skin, then `/st show` and scroll to Textures. Click
  each card in turn → every label reads "Texture: <key>" for that skin and every fill shows it: Ka0s
  Default: Ka0s Default; Obsidian: Ka0s Matte; Azeroth: Ka0s Parchment; Glass: Ka0s Glass Bar; High
  Contrast: Ka0s Solid; Ember: Ka0s Forge; WoW Midnight: Ka0s Satin; WoW Forever: Ka0s Classic; WoW
  Default: Blizzard. The seven new textures are visibly distinct (Parchment mottled, Solid flat, Glass
  Bar glossy, Classic like the client's bar). Fail: a label and a fill that disagree, a fill left on
  the previous skin's texture, a white or missing fill, or a visible seam where a texture tiles.
  Result: pass (owner-marked 2026-10-30)
- **SHOW-15. The showroom's scrollbar (ST-03).** `/st show` in Ka0s Default. → A thin scrollbar,
  a corridor and one knob, runs down the right edge beside the sections, never over them. Roll the
  wheel over the sections, then over the bar → both scroll, and the knob follows. Drag the knob to
  the bottom → the Textures section is in view; click the corridor above the knob → the sections
  move back up. Click Obsidian, then High Contrast → the corridor and knob take each skin's colors.
  The sections always overflow the fixed window, so the bar is always there; the headless suite
  covers the bar hiding when they fit. Fail: no bar, a knob that does not move with the wheel, a
  drag that leaves the sections still, a bar over the section content, or a bar in another skin's
  colors. Result: pass (owner-marked 2026-10-30)

- **SHOW-17. Addon surfaces (ST-01; LibKa0s v1.80.0).** Scroll to the Addon surfaces section in Ka0s
  Default. → "A note in this addon's own gray" in a mid gray (0.53, darker than the captions); a
  "Delete run" button on a dark red fill with a red edge and a white label; a "Waiting for the pull"
  callout on a faint orange wash with an orange edge and an orange title; a question-mark icon with a
  2px black border; a TreeGroup with General (expanded to Skin), Strings and About, in the client's
  stock look; and a small window titled "Settings-style window" in Ka0s Default's window colors and
  title, the client's settings-window frame art faded (LibKa0s v1.81.0, ruling R-2: Ka0s Default
  looks like Ka0s Default everywhere). Click High Contrast. → The
  note turns a light gray (0.85, the token's own High Contrast value), the button keeps its red edge
  on the skin's button fill with a red label, the callout takes the skin's card fill with an orange
  edge and title, the icon border follows the skin, and the small window takes High Contrast's window
  colors and title. Click Obsidian → the icon border is 1px. Click Ka0s Default → the small window
  is in Ka0s Default's colors again, never the client's frame. Clicking its close button does
  nothing. Fail: a sample in another skin's colors, the client's settings-window frame showing under
  any skin, or an error. (Since 2026-11-03 the section has no icon border, R4-ST3, and its
  TreeGroup started skinned from R4-ST1 until QFE-ST2 put it back to the client's look on a new
  profile, and skinned again from SR2-STP; the pass of 2026-10-30 stands for the rest.) Result: pass (owner-marked 2026-10-30)
- **SHOW-18. The TreeGroup follows the Scope (ST-01).** With the showroom open on Addon surfaces,
  open General -> Skin, set Scope -> Ignore settings panel, then clear it (a new profile has it
  clear since SR2-STP). → The TreeGroup sample repaints at once: both panes in the skin's navigation fill and edge, the row labels in the skin's navigation
  text and body font, the selected row (General) tinted. Click a row → the selection moves and stays
  tinted. Click Glass → it follows. Set Ignore settings panel again → the TreeGroup is stock again.
  Fail: a TreeGroup that needs a reload to change, a row that loses its paint after a click, or a
  stock TreeGroup while the panel is skinned. Result: pass (owner-marked 2026-10-30)
- **SHOW-19. Every skin's HUD face (ST-01; LibKa0s v1.81.0, LK-04, ruling R-4).** Fully restart the
  client, clear any Font override on General -> Skin, then `/st show` and scroll to HUD faces, the
  last section. → Nine lines, two to a row, each "<skin>  12,345  0:42  98%  (<face>)" in that skin's
  own face, at its own HUD size (LibKa0s v1.82.0, D-09) with a dark outline, whatever skin is worn:
  Ka0s Default Prototype, Obsidian Expressway (v1.82.0; Oxanium SemiBold and Inter SemiBold before), Azeroth Open Sans Semibold, Glass Avant Garde, High Contrast Doris PP, Ember
  Emblem, WoW Default Ka0s Ubuntu (LibKa0s R3-L6; Ka0s Friz Quadrata TT before), WoW Midnight Segoe UI Semibold, WoW
  Forever Fira Sans SemiBold. Judge each face as a HUD face: digits legible under the outline, no
  closed-up counters. The tenth line, under them, is the worn skin's face: click Ember → it reads
  Emblem. Fail: a square where a glyph should be, a line in another skin's face, two skins
  sharing a face, or a face you reject for a HUD (record which skin and
  why: the owner's call, R-4). Result: not run (re-opened by R3-FRIZ)
- **SHOW-20. Ignore fonts reaches the HUD (ST-01; LibKa0s v1.81.0, LK-01, ruling R-1).** On HUD
  faces in Obsidian, tick Ignore fonts on General -> Skin. → The last line drops to the game's own
  face and reads "(Ignore fonts: the host's own face)" at once; the nine skin lines keep their faces
  (they show the skins). Untick it. → The last line is Expressway again. Fail: the last line
  keeping Expressway under Ignore fonts, or a skin line losing its face. Result: Owner reported pass, 2026-10-31
- **SHOW-21. Library widgets (ST-01; LibKa0s v1.81.0, LK-06a, LK-08).** Scroll to Library widgets in
  Ka0s Default. → A drag strip "Hover me: a drag handle" with its label in Prototype (v1.82.0), a box with an
  input, a line chart with two series and its axis labels, a resizable panel, a drawer head with a
  chevron and a nav entry. Hover the strip → the tooltip's title "Drag handle" in gold, the body in
  white, a blank line, then the footer in 0.6 gray. Type "o" in the box → a list of the skins whose
  name holds an "o", in the body face (Prototype). Click Azeroth and hover again → the title, body and
  footer take Azeroth's tooltip colors, the strip's label, the suggestion rows and the chart's axis
  labels take Open Sans. Also open the Controls section's dropdown → its rows are in the skin's body
  face, and the Overlays test strip's line is in the accent color and the body face. Tick Ignore
  fonts → the strip label, suggestion rows, chart labels, dropdown rows and test strip line go back to
  the game's fonts, live, and their colors stay. Fail: a tooltip in Ka0s Default's gold, white and
  gray under Azeroth, or any of those strings left in Friz Quadrata under a skin. Result: Owner reported pass, 2026-10-31
- **SHOW-22. Hover art and the resize grip (ST-01; LibKa0s v1.81.0, LK-06b, LK-06c).** On Library
  widgets in Ka0s Default, hover the drawer head and the nav entry → the client's own highlight
  wash; the chevron is gold; the grip in the panel's bottom-right corner is the client's own art.
  Click Glass → the hover washes take Glass's accent, the chevron its arrow color and the grip its
  icon tint, each desaturated first. Click WoW Default → the client's art again. Drag the grip → the
  panel resizes. Fail: a tinted wash or grip under Ka0s Default or WoW Default, or the client's own
  colors under Glass. Result: pass (owner-marked 2026-10-30)
- **SHOW-23. Tool windows (ST-01; LibKa0s v1.81.0, LK-06b).** On Library widgets press "Open a copy
  window" → a copy window in the skin, its resize grip bottom right in the skin's icon tint (the
  client's own art under Ka0s Default and WoW Default). Press "Open the console" → the debug console
  opens; its title-bar labels (the logging toggle, Diagnostics, Copy and Clear where drawn as words)
  are in the skin's body face, Prototype under Ka0s Default (v1.82.0), and its grip follows the skin as the copy
  window's. Run `/st perf` and follow it until its step panel shows → the panel's step and command columns are
  in the body face too. Tick
  Ignore fonts → those labels go back to the game's fonts, live; tick Ignore settings panel and
  untick it again → the windows keep their skin either way (they are windows). Fail: a label in Friz
  Quadrata while fonts are not ignored, or a window going stock with Ignore settings panel. Result: Owner reported pass, 2026-10-31
- **SHOW-24. The skin picker's layout (ST-01; LibKa0s v1.81.0, LK-11, ruling R-11).** On Library
  widgets press "Show the picker" (on any profile) → the skin picker titled "Choose a skin", with
  "Ka0s Skin Tester" on its own line in the heading color above the dropdown, whole and never cut off.
  Its rows still preview each skin in its own face, Ignore fonts or not. Close it → the skin worn is
  unchanged. In combat the button opens nothing and prints the gray "cannot open the skin picker
  during combat" line, every press (v1.82.0: the button runs `/st skin`'s act). Fail: the addon's
  name in the title, a cut-off owner line, or a picker mid-combat. Result: Owner reported pass, 2026-10-31
- **SHOW-25. Tooltip colors and art tints (ST-01; LibKa0s v1.81.0).** Scroll to Values in Ka0s
  Default. → Below Quality tiers, a "Tooltip colors (gtip.*)" heading over one labeled swatch per
  `gtip.*` token, `gtip.footer` a 0.6 gray, and an "Art tints (false: the client's art)" heading over
  `list.hoverArt` and `icon.grip`, each reading ": false, the client's art" in muted text with no
  swatch. Click Obsidian → `gtip.footer` takes `gtip.muted`'s color and both art tints show a swatch
  in their own color. Fail: a missing token, or a swatch under Ka0s Default's art tints. Result: pass (owner-marked 2026-10-30)

- **SHOW-26. Faces and widths (ST-01; LibKa0s v1.82.0, D-02, D-06, D-08).** Fully restart the
  client (new font files), clear any Font override, then `/st show` and scroll to Faces and widths,
  just above HUD faces. → The Font outline line, then nine face lines, each a body sample in the
  skin's body face and size and a title sample in its title face and size, naming both, with a muted
  "body <ratio>x  title <ratio>x  hud <ratio>x" line under them. Ka0s Default reads Prototype for
  both and 1.000x; Obsidian Expressway for both; WoW Forever Fira Sans Medium for the body and Fira
  Sans SemiBold for the title. Judge width parity by the ratio lines, not by where the samples end
  (each sample is followed by its own face name and size, so the line ends differ by design): every
  ratio should read close to 1.000x. Fail: a square where a glyph should be, a line in another skin's face, Inter
  or Oxanium anywhere, or a ratio reading "unmeasured". Result: Owner reported pass, 2026-10-31
- **SHOW-27. FontFlags and HudFontSize (ST-01; LibKa0s v1.82.0, D-07, D-09).** Scroll to Values in
  Ka0s Default. → After ChartStyle, "HUD OUTLINE   window ""   picked THICKOUTLINE THICKOUTLINE"
  (captioned FontFlags, under the default HUD text only) and "12 draws at 12   24 draws at 24" (captioned HudFontSize). Pick All
  text on the Skin tab's Font outline → the window value reads OUTLINE; Off → both read `""`, the picked
  flag still THICKOUTLINE. Click Obsidian → HudFontSize shows Obsidian's own sizes for a stored 12 and
  24. Fail: a From skin value that does not follow the Font outline, or a picked flag that changes.
  Result: Owner reported pass, 2026-10-31
- **SHOW-28. Every dropdown kind (ST-D1).** `/st show` in Obsidian and scroll to the dropdown rows of
  Controls. → Five dropdowns, each captioned: Dropdown (click: MenuFrame), WowStyle1DropdownTemplate,
  AceGUI Dropdown, Ka0sMedia_Font and Ka0sMedia_Statusbar, the last two reading a real key (Ka0s
  Prototype, Ka0s Default), and no LSM30 cell anywhere. The first two wear
  Obsidian's input fill and edge, with a small down arrow in its arrow color and no gold button; hover
  and open the WowStyle1 one → it stays that way, and its list is the client's own, as its caption
  says. AceGUI Dropdown and the two pickers wear the skin too once Scope -> Ignore settings panel is
  clear (the default since SR2-STP). Open General -> Skin, tick Scope -> Ignore
  settings panel → those three go to the client's stock look; clear it. → Those three repaint at once
  like the first two (LibKa0s R3-L1): the
  skin's input fill and edge, the text left-aligned, one chevron in the skin's arrow color and no gold
  button, with no client art behind them; open each → the list wears the skin, the font picker's rows in their own
  faces, the bar picker's rows with their swatches. Click Glass → all five follow. Set Ignore settings
  panel again → those three are stock again and the first two stay skinned. Tick Ignore fonts → the
  first two go to the game's fonts. Scroll the section → every dropdown moves with it and clips at the window's
  edge. Fail: a dropdown that stays put, a gold button or client text holder showing under the skin
  on any of the five while it wears the skin (record the state: idle, hover or open), one that needs a reload to
  change, or an empty cell. Result: owner reported pass (2026-12-25)
- **SHOW-29. The resize sample stays in its cell (ST-D2).** On Library widgets drag the "Drag the
  corner" box's grip to make it larger. → It resizes and its top left stays put. Roll the wheel → it
  scrolls with its caption. Drag it again, then move the window by its title bar → it stays with the
  section. Close the showroom and reopen it → the box is back at its first size, in its cell. Close
  with Escape in the middle of a drag, then reopen → the same, and the grip still works. Fail: a box
  that stays put while the section scrolls, or a size that survives a close. Result: Passed (owner, 2026-11-02)
- **SHOW-30. The HUD primitives (FS-ST-RV; LibKa0s v1.85.0).** Scroll to HUD faces, below the worn
  line, in Ka0s Default. → White sample numbers, a gold HUD label, "HudShadow: none in this skin" and a
  blue bar with no shine. Pick Azeroth, then Obsidian, then High Contrast with no reload. → The
  numbers, the label and the bar change color with each skin, and the shadow line reads 1, -1, then
  2, -2 on High Contrast, with a visible shadow on the text. Pick Glass. → The bar shines over its
  fill's top half. Tick Ignore fonts. → The shadow line reads nil. Fail: a color that stays between
  skins, a shine under any skin but Glass, or a needed reload. Result: Passed (owner, 2026-11-02)
- **SHOW-31. Marks (FS-ST-RV; LibKa0s v1.85.0).** Scroll to Overlays. → An info mark, a green tick and
  a line holding the info mark, the first and the line's mark in the skin's icon tint. Pick Azeroth. →
  All follow with no reload. Fail: a blank mark, a client icon, or a line left on the old tint.
  Result: Passed (owner, 2026-11-02)
- **SHOW-32. The samples tell the truth (FS-ST-FIX, cause A5).** In Obsidian: the Overlays ApplyBarFill
  bar wears Ka0s Matte in the accent color; the Faded label is body text beside the stock twin; the
  IconBorder sample and Controls' SquareIcon carry the skin's icon edge. In Values, every getter
  readout, the BarStyle line, the FontFlags and HudFontSize lines and, in Faces and widths, the Font
  outline line are body text, and the BarStyle bar has its fill color. In HUD faces the worn line is
  body text. On Panels, NavItem (selected) shows a filled selection. On Controls, the slider shows one
  track. The window's title bar is 30 high, its band ending where the bar does. Pick Azeroth. →
  All of them follow. Fail: gold or white stock text on a readout, a white or unfilled bar, a doubled
  slider track, or a band running past the title bar. Result: Failed (owner, 2026-11-02): re-opened as R3-L3
- **SHOW-33. The strip's look (LibKa0s v1.85.0, releasing Step 5).** On Overlays, in Azeroth: the test
  strip's icon takes the skin's icon tint. Hover the drag handle on Library widgets. → Its title is in
  the skin's tooltip title color. Fail: a strip icon or a tooltip title on the old color. Result: Passed (owner, 2026-11-02)

- **SHOW-34. BarBorder (LibKa0s v1.85.0).** Scroll to Values in Ka0s Default. → The BarBorder line reads
  "Draws Solid, shown false, 2 thick": a skin's None hands the stored three back. Pick Azeroth. → "Draws
  Solid, shown true, 1 thick". Pick WoW Default. → "Draws Blizzard Tooltip, shown true, 2 thick". Pick
  Obsidian. → The stored three again. Fail: a line that stays between skins, or a needed reload.
  Result: Passed (owner, 2026-11-02)
- **SHOW-35. HoverArt (LibKa0s v1.85.0).** On Library widgets in Ka0s Default, hover the HoverArt sample.
  → The client's own highlight wash, as on the drawer head. Pick Glass and hover it. → The wash takes
  `list.hoverArt`, desaturated first. Fail: a tinted wash under Ka0s Default, or the client's own color
  under Glass. Result: Passed (owner, 2026-11-02)
- **SHOW-36. Every skin's own bar, glow and cover (LibKa0s v1.85.0, the owner's rulings of 2026-11-01).**
  Click through every card with the Textures, Values and Panels sections in view. → Each non-default
  skin's bar track, GlowColor swatch and Cover dim are its own, from its palette; Ka0s Default's are what
  they were. Fail: two skins sharing all three, or Ka0s Default's moving. Result: Passed (owner, 2026-11-02)
- **SHOW-86. The Source dropdown on its own row (SF-FIX, not run).**
  Open the showroom: the Source dropdown sits under the skin cards, inside the window's right edge, and still switches between Ka0s and EllesmereUI skins. Result: Passed (owner, 2026-11-02)
- **SHOW-87. The save box in its four states (LibKa0s v1.152.0, `W.SaveBox`).** `/st show` in Ka0s Default and look at Controls, under the search boxes. → Four boxes in a row. "SaveBox (empty)" shows the gray hint "A note" and a muted Save. "SaveBox (unsaved)" holds "Prototype two" with an orange edge and a lit Save. "SaveBox (just saved)" holds "Prototype" with a green edge, a check mark and Saved, and the green stays for as long as you look, with no flicker. "SaveBox (saved)" holds "Prototype" with a plain edge, a check mark and Saved. Click Save on the unsaved box → its edge turns green, then plain after two seconds. Type in the empty box → orange; press Escape → it empties. Click into the just saved box and type → you keep the cursor and it turns orange. Pick Obsidian, Glass and WoW Forever in turn → each box keeps its state, in that skin's colors, with all four edges drawn. Fail: a box in another state, a missing bottom line, text running under the button, a green that blinks or goes out while you watch, the cursor taken from you, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)
- **SHOW-88. The figure box (SKT-15, skinning-§12).** `/st show` in Ka0s Default and scroll to Panels. → "Card" shows a gold "A card" over "Its text". Beside it "Figure box" shows a small gray "Items seen" with a larger white "1,024" under it, both centered in the box. Pick Obsidian, Glass and WoW Forever in turn. → The label and the figure stay readable in each, the figure brighter than its label. Fail: a gold figure, a figure over its label, or text touching the box's edge.
  Result: pass (the owner's word, 2027-01-01)
- **SHOW-89. A folded window's mode word (TS-1 of `docs/test-sim/2026-12-30/`; LibKa0s `W.Fold`'s marker).** `/st show` in Ka0s Default and scroll to Overlays. → Under "Folded windows in test and sim mode" two small title bars read "A window TEST MODE" and "A window SIM", the first word in amber, the second in cyan, each on the title's line and in its font, clear of the bar's right edge. Pick Obsidian, Glass and WoW Forever in turn. → Both words take that skin's strip colors and title font and stay readable. Fail: a missing word, a word over the title or off the bar, or a color left from the skin before.
  Result: pass (the owner's word, 2027-01-01)
- **SHOW-90. The block Ka0s addons add to a tooltip (TS-2 of `docs/test-sim/2026-12-30/`; `LibKa0s-TooltipBlock-1.0`).** `/st show` in Ka0s Default, scroll to Overlays and hover the button over "Addon block in a tooltip (hover)". → A tooltip in the game's own frame opens beside the showroom: "A tooltip of the game's", a thin separator, "Sample addon: a block" in gold and larger, then a line for each role (heading, group, row, subrow, rate, note) with "its value" on the right, a small gap, and "Shift-click: what the key does" in small text, the key in yellow. Move off → it closes; hover again → the same lines, once each. Pick Obsidian, Glass and WoW Forever in turn and hover again. → The separator and every line take that skin's tooltip colors and stay readable on the game's frame. Fail: lines doubled, a separator across a line of text, a color left from the skin before, or the game's own tooltip changed on a bag item.
  Result: pass (the owner's word, 2027-01-01)
- **SHOW-91. The text colors (TS-3 of `docs/test-sim/2026-12-30/`).** `/st show` in Ka0s Default and scroll to Values. → Under Tooltip colors a "Text colors (text.*)" group lists every text color, `text.body` first, each a swatch with its name in that color, `text.value`, `text.bodyAlt`, `text.highlight`, `text.subtle`, `text.faint`, `text.strong` and `text.command` among them. Pick Obsidian, then Ember. → Every swatch and name changes with the skin. Fail: a name with no swatch, a line reading "none", two lines running into each other, or a color left from the skin before.
  Result: pass (the owner's word, 2027-01-01)
- **SHOW-92. Escape stops the showroom's unfinished build (SHOW-82 for Escape).** The build takes well under a second, so a macro does what Escape does, in the open's own frame. Make a macro of two lines, `/st show` and `/run LibKa0sSkinTesterShowroom:Hide()`. `/reload`, run it once, then `/st diagnostics`. → The showroom line reads "shown=false" with "pending" above 0; wait two seconds and run `/st diagnostics` again → "pending" is the same number. `/st show`, wait a second, then `/st diagnostics` → "pending=0", and every section is there when you scroll. Press Escape → the showroom closes. Fail: "pending" falling while the showroom is closed, a section left on its loading line, or a Lua error.
  Result: pass (the owner's word, 2027-01-01)

## First-run skin picker

- **PICKER-1. A fresh profile.** Create a new profile on the Profiles page (or log in on a character
  that never ran the tester), with no other Ka0s addon loaded. → A small window titled "Choose a skin"
  opens in the skin worn, its center about three quarters of the way up the screen: "Ka0s Skin
  Tester" on a line of its own in the heading color, whole, above a dropdown showing that skin, with
  the eye and the gear beside it, an Apply button and a close control. No "Apply to all Ka0s addons"
  button. Fail: a window centered on the screen, a title that still names the addon, or an owner
  line that is missing, cut off or does not name the tester. Result: pass (owner-marked 2026-10-30)
- **PICKER-2. Its list, and a pick previews.** Click the dropdown. → The list opens over the
  window's rows, which stay where they are (LK-A3): every skin, each row three color swatches and the skin's name in
  that skin's own font and size. Pick Ember. → The window and the showroom repaint in Ember, the
  list closes, the dropdown reads Ember and the window stays up. Open General -> Skin. → It still
  shows the skin you had: a pick is only a preview. `/reload`. → The skin you had, and the picker
  opens again. Result: pass (owner-marked 2026-10-30)
- **PICKER-3. The eye (re-opened by R6-PV).** On a fresh profile the picker comes up with the showroom open beside it. Pick Ember, then click the eye. → The showroom closes; the picker stays up with Ember still pending. Click it again. → The showroom opens in Ember, below the
  picker, which it does not cover. Result: owner reported pass (2026-12-25)
- **PICKER-4. The gear lands on General -> Skin.** Pick Glass, then click the gear. → The settings
  panel opens on General (not the Ka0s Skin Tester landing page) with the Skin tab selected, Glass
  ticked there and worn. The picker closes; `/reload` keeps Glass and does not open it again. In
  combat, the gear does nothing and the picker stays. Result: pass (owner-marked 2026-10-30)
- **PICKER-5. Close puts the old skin back.** On a fresh profile, pick Ember, then close the picker
  with its close control. → The tester goes back to the skin it wore when the window opened, and
  General -> Skin still shows that skin. On another fresh profile, do the same with Escape. → The
  same. `/reload` on either. → It does not open again on that profile. Result: pass (owner-marked 2026-10-30)
- **PICKER-6. After a reset, and a disabled profile.** Reset the profile (Reset all settings, or
  the Profiles page). → The picker opens again. A reset restores `enabled` to on, so it opens even
  if the addon was disabled before. Now close the picker on profile A, create profile B (the picker
  opens), run `/st disable` instead of closing it, switch to A, then back to B.
  → It does not open on B while B is disabled; `/st enable` on B and switch to A and back. → It opens
  on B, because B never closed it. Result: pass (owner-marked 2026-10-30)
- **PICKER-7. Taken down, not closed.** On a fresh profile with the picker up, run `/st disable`.
  → The picker goes away with the showroom. `/st enable`, then switch to a profile that has closed it, and back.
  → It opens again: the addon taking it down did not mark the profile seen. With it up on a profile
  that has not closed it, switch to one that has. → It goes away, and switching back opens it
  again. Result: pass (owner-marked 2026-10-30)
- **PICKER-8. Apply saves.** On a fresh profile, pick Obsidian, then press Apply. → The picker
  closes and the tester keeps Obsidian; General -> Skin shows it. `/reload`. → Still Obsidian, and
  the picker does not open. Result: pass (owner-marked 2026-10-30)
- **PICKER-9. Apply to all Ka0s addons.** With Ka0s Loot History installed (on this library
  branch) and both on profiles that have seen their pickers, create a fresh profile here only. → The
  picker shows "Apply to all Ka0s addons" beside Apply. Pick Azeroth and press it. → The picker
  closes, both addons wear Azeroth, and Loot History's Skin tab shows Azeroth with its Scope and its
  font and texture as they were. If either needs a reload, one popup names it. Result: pass (owner-marked 2026-10-30)
- **PICKER-10. One window at a time.** With Ka0s Loot History installed, give both addons fresh
  profiles and `/reload`. → One skin picker shows, never two, its owner line naming one addon. Close
  it (or press Apply). → The other addon's picker opens, its owner line naming that addon. Close it. → No
  third window. `/reload`. → Neither opens again. Result: pass (owner-marked 2026-10-30)
- **PICKER-11. Apply to all ends the queue.** As PICKER-10, but on the first picker pick Glass and
  press "Apply to all Ka0s addons". → No second picker opens, and both addons wear Glass.
  `/reload`. → Neither picker opens again. Result: pass (owner-marked 2026-10-30)
- **PICKER-12. Taken down while waiting.** As PICKER-10, with Loot History's picker up first and the
  tester's waiting behind it, run `/st disable`, then close Loot History's picker. → The tester's
  picker does not open. `/st enable`. → The picker still does not open: enabling is not a trigger.
  Switch the tester to a profile that has closed its picker (for example the one PICKER-8 applied
  on), then back to this one. → Its picker opens: waiting and being taken down did not mark the
  profile seen. Load order decides which picker comes first: if the tester's is up first, close it,
  then create a fresh tester profile while Loot History's is up, and continue from there. Result: pass (owner-marked 2026-10-30)
- **PICKER-13. Apply and close in combat.** On a fresh profile, pick Ember, then enter combat (a
  training dummy). Press Apply. → Nothing happens: the window stays up with Ember pending. With
  Ka0s Loot History installed, "Apply to all Ka0s addons" does the same. Press the close control.
  → The window closes and the tester goes back to the skin it wore when the window opened; General
  -> Skin still shows that skin. Repeat on another fresh profile with Escape instead. → The same.
  Result: pass (owner-marked 2026-10-30)
- **PICKER-14. A pending preview meets another write.** On a fresh profile, pick Ember (keep it
  pending). Then, in turn on fresh profiles: (a) `/st show` and click the Obsidian card; (b) on
  General -> Skin pick Obsidian; (c) run `/st set skin.skin obsidian`. Close the picker each time.
  → The tester wears Obsidian, the skin stored. Then pick Ember on a fresh profile and switch to a
  profile that has closed its picker and stores another skin (Glass, say). → The picker goes and
  the tester wears Glass. Switch instead to a fresh profile. → A new showing: the dropdown names
  that profile's skin, not Ember, and the close control or Apply leaves that skin on and stored.
  Fail: the tester wearing a skin other than the one General -> Skin shows, or (a), (b) or (c)
  putting back the skin the window opened with (the close undoes only the unsaved preview, so a
  skin stored while the window was up stays). Result: pass (owner-marked 2026-10-30)
- **PICKER-15. Apply's reload popup.** Only where a pick needs a reload (EllesmereUI installed and
  the tester on the EllesmereUI source, painted by it this session). Pick a skin that needs a
  reload, then another, then press Apply. → One reload popup naming the tester, once, not one per
  pick. A pick alone raises none. Result: pass (owner-marked 2026-10-30)
- **PICKER-16. A queued picker in combat.** As PICKER-10, with the tester's picker waiting behind
  Loot History's. Enter combat and close Loot History's picker with its close control. → Loot
  History's picker closes, and the tester's does not open while combat lasts. Leave combat. → The
  tester's picker opens, its owner line naming the tester. Repeat, and run `/st disable` while in
  combat after the close. → Nothing opens when combat ends. Fail: any picker opening mid-combat.
  Result: pass (owner-marked 2026-10-30)
- **PICKER-17. The Skin tab's rows (LibKa0s v1.83.0, LK-A3).** `/st skin`. → Under the skin dropdown:
  Font and Texture, each with a small refresh-arrow button at its right; Font outline; Scope, with
  Ignore settings panel and Ignore fonts side by side; then Apply to all and Apply. Nothing cut off
  or wrapped, in every skin; the window is about 10% wider than it was and taller. Check the arrow
  draws at all: it is the client's own art, in a size the harness cannot judge. Fail: a blank
  reset button, a wrapped check box label, or rows without the skin. Result: Owner reported pass, 2026-10-31
- **PICKER-18. Rows and pull-outs over the window.** Open the skin list. → It lays over the rows and
  the buttons, on top, and may hang below the window. Open Font. → Every row in its own face,
  "Skin's default (X)" first; the list opens over the window and is not hidden behind any of it.
  Open Texture. → Each row beside its bar. Fail: a list behind a row, or a blank face on the second
  open. Result: Owner reported pass, 2026-10-31
- **PICKER-19. Preview, Apply, close.** Pick a font, a texture, All text and Ignore fonts. → The
  showroom follows each one, and Font outline grays with Ignore fonts on. Close with the X. →
  Everything is back. Do it again and press Apply; `/reload`. → All four kept. Fail: a change that
  saves without Apply, or one that survives the X. Result: Owner reported pass, 2026-10-31
- **PICKER-20. Another skin clears the font and texture.** With a font override in force, pick
  another skin. → Font and Texture read "Skin's default (X)", naming the new skin's face. Pick the
  first skin back. → The override returns. A reset button is gray while its row is on the skin's
  default, and live otherwise. Result: Owner reported pass, 2026-10-31
- **PICKER-21. Apply to all carries them,** with a second Ka0s addon loaded. Pick a skin, font,
  texture, outline and scope, then Apply to all. → The second addon wears all of them, and its Skin
  tab shows them after a `/reload`. Result: Owner reported pass, 2026-10-31
- **PICKER-22. Ignore settings panel on.** Tick it in the picker (a new profile has it unticked since SR2-STP). → The picker's own rows keep the
  skin, as the window does; the settings pages go to the game's look. Result: Owner reported pass, 2026-10-31
- **PICKER-23. Combat.** Start combat with the picker up, then change a row. → Refused, the row reads
  what is worn, one gray line. A picker raised in combat draws its rows disabled. Result: Owner reported pass, 2026-10-31
- **PICKER-24. The skin list closes on a press outside it (R5-RV; LibKa0s R5-L4; feedback item 6, images 46 and 47).** `/st skin`, open the skin list, then press the picker window's body. → The list closes. Open it again and press the game world. → It closes. Open it before each press, then press the picker's title, its eye, then its gear. → Each press closes the list and the eye and gear still do what they do. On General -> Skin, open the settings page's skin list, then press the Font dropdown. → The list closes and the Font list opens. With the picker and the settings page both up, open the picker's list, then press the settings page's skin list button. → The picker's list closes (that press is outside it) and the settings page's list opens and stays open until it is itself pressed outside; the two lists never open or close each other by any other route. (Both cannot be open at once in game: opening one is a press outside the other.) Escape still closes the window. Fail: a list that stays open after an outside press, a press that closes the list but drops the button's own click, or a Lua error. Result: owner reported pass (2026-12-25)
- **PICKER-25. The picker's title sits on its band (R5-RV; LibKa0s R5-L3).** `/st skin` in Ka0s Default, then WoW Midnight. → "Choose a skin" and the close mark are vertically centered on the window's title band. Fail: the title TOP-aligned above the band's middle, or the close mark off it. Result: owner reported pass (2026-12-25)
- **PICKER-26. The picker's file runs at minor 11 (R6-RV; LibKa0s R6-L1).** `/st diagnostics`. → The identity header's Options line lists `OptionsSkinPicker 11`, not 10, with every other Ka0s addon loaded too (Outfitter's own copy stays at 10, and the client runs 11). Fail: `OptionsSkinPicker 10`, or a Lua error on load. Result: owner reported pass (2026-12-25)
- **PICKER-27. The eye is the showroom: window mode (R6-PV; LibKa0s R6-L1; round 6, images 62, 63 and 66).** Close the showroom, then `/st skin`. → The showroom opens with the picker (the mode is the showroom window: this addon has no test mode and no unlock), and the picker stays in front of it; the eye is lit and its tooltip reads "Preview: the skin showroom is open. Click to close it." Click the eye. → The showroom closes, the eye dims and its tooltip reads "... is closed. Click to open it." Click it again. → The showroom opens, the eye lit. Close the picker with its close control. → The showroom closes again. Repeat with Escape, Apply, the gear and the launcher's Open skin selector entry followed by Apply: each close puts the showroom back to closed. Now open the showroom (`/st show`) and press its "Show the picker" button. → The showroom stays open and the eye is lit. Click the eye (the showroom closes), then close the picker. → The showroom opens again, as it was when the picker opened. With the picker up and the showroom open, close the showroom with its own close mark, then close the picker. → The showroom stays closed. `/reload` while the picker is up. → Nothing is left open: the showroom's shown state is not stored. Fail: the picker opening over a closed showroom, the eye only ever opening it, a showroom left open after a close that the picker or the eye opened, a showroom the player had open hidden by the close, or a Lua error. Result: owner reported pass (2026-12-25)
- **PICKER-28. The picker over a folded showroom (TS-1 of `docs/test-sim/2026-12-14/`; MIN-ST).** With the showroom closed and the profile storing it folded (fold it with its minimize mark, then close it with X), `/st skin`. → The showroom opens with the picker as its title bar alone: no skin cards, sections or footer, the mark a plus whose tip reads "Expand window", and the bar where the folded window last sat; the eye is lit and its tooltip reads "Preview: the skin showroom is open. Click to close it." Pick Obsidian in the picker → the bar and its marks repaint in Obsidian and the window stays folded. Close the picker with its close control → the showroom closes. `/st show` → it opens folded still. Click the plus → it expands to its full 960 x 640 in the skin worn. Fail: the picker opening the showroom expanded (that would be a change to SF-1's behavior, which the owner has not ruled), a dimmed eye over the open bar, the close leaving the bar on screen, the fold forgotten after the close, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **PICKER-29. The first-run picker comes a few seconds after the loading screen, not with it (PL-R-LibKa0sSkinTester F2; LibKa0s v1.137.0 Stepper idle queue).** Make a new profile for this character on Profiles (or log in a character with no Skin Tester profile), then `/reload`. → The loading screen ends with no picker and no showroom; about five seconds later the picker opens, with the showroom beside it as its preview. Repeat, but enter combat before the five seconds pass → nothing opens in combat; the picker comes up shortly after combat ends. On a profile that has closed the picker, `/reload` → nothing opens. Fail: the picker or showroom opening during the loading screen or in combat, no picker at all on the new profile, or a Lua error. Result: owner reported pass (2026-12-25)

## WoW Forever

**Client: WoW Forever** (1.60.1, interface 16001), every check here. The rest of this file is Retail's;
these checks re-run its core on Forever, which draws its own Blizzard frames and keeps its own `WTF`.
A check fails on any Lua error.

**Setup.** Link the checkout into the Forever client once, from an elevated Windows prompt, then fully
restart the client:
`mklink /d "G:\Games\Blizzard\World of Warcraft\_forever_\Interface\AddOns\LibKa0sSkinTester" "D:\Profile\Users\Tushar\Documents\GIT\LibKa0sSkinTester"`.
Forever's SavedVariables are `_forever_/WTF/Account/<ACCOUNT>/SavedVariables/LibKa0sSkinTester.lua`.

- **FOREVER-1. The AddOns list.** At character select → **Ka0s Skin Tester** is listed with its logo
  and is **not** marked *Out of date*. Result: passed (owner, 2026-11-08)
- **FOREVER-2. A clean first load.** With no `LibKa0sSkinTester.lua` in Forever's SavedVariables, log
  in → no Lua error, the minimap button shows the fanned-swatch logo, and the first-run skin picker
  shows as PICKER-1 describes. Result: passed (owner, 2026-11-08)
- **FOREVER-3. The showroom.** `/st show` → the window opens centered, as SHOW-1. Scroll through every
  section, Chrome to HUD faces → each draws, with no Lua error and no blank or white-square sample.
  Result: passed (owner, 2026-11-08)
- **FOREVER-4. Every skin.** Click each swatch card in turn → the showroom repaints in that skin each
  time, its faces and textures included; WoW Forever's card draws Fira Sans. Result: passed (owner, 2026-11-08)
- **FOREVER-5. Checkboxes and the color picker.** In the showroom's Controls and the panel's General
  page, tick and untick the checkboxes, a disabled one among them → each draws its check and its
  grayed state, with no `SetDesaturation` error (the Ace3 CheckBox fix). Open a color swatch, set its
  opacity to about 25% and accept → the sample is faint, not nearly opaque (the ColorPicker alpha fix).
  (The color swatch half ran on the Sample controls page, retired by QFE-ST1 on 2026-11-10, and has
  nowhere left to run; the pass below stands for both halves as run.)
  Result: passed (owner, 2026-11-08)
- **FOREVER-6. The panel.** Settings -> AddOns -> Ka0s Skin Tester → the landing page, as PANEL-1; open
  General's tabs, Skin and Keybindings → each draws. Bare `/st` → the same landing page. Result: passed (owner, 2026-11-08)
- **FOREVER-7. Profiles across a full restart.** Create a profile, give it another skin, then **exit the
  client completely** and start it again → the same profile and skin are active, as PROFILE-1. The
  Profiles page names this character's profile key with no error. Result: passed (owner, 2026-11-08)
- **FOREVER-8. Position.** Drag the showroom, `/reload`, reopen → the same place, as SHOW-2. Result: passed (owner, 2026-11-08)
- **FOREVER-9. The launcher.** Right-click the minimap button → the menu with **Enabled** and **Show
  window**; **Show window** toggles the showroom. Result: passed (owner, 2026-11-08)
- **FOREVER-10. Combat.** In combat, open the showroom and switch skins → as COMBAT-1 on Retail, with no
  Lua error and no taint warning. Result: passed (owner, 2026-11-08)
- **FOREVER-11. Enable and disable.** With the showroom open, untick Enable → it closes, as STATE-1;
  tick it → `/st show` opens it again. Result: passed (owner, 2026-11-08)
- **FOREVER-12. Diagnostics.** `/st debug`, then `/st diagnostics` → the console opens and the report's
  `client:` line reads `version=1.60.1` and `interface=16001`, with no Lua error. Result: passed (owner, 2026-11-08)
- **FOREVER-13. The default skin is WoW Forever.** Move `LibKa0sSkinTester.lua` out of Forever's
  SavedVariables and log in → the first-run picker and `/st show` wear **WoW Forever**, its card
  selected. On **Retail**, the same with Retail's SavedVariables → **Ka0s Default** (LibKa0s v1.94.0,
  skinning-§2). Result: passed (owner, 2026-11-08)
- **FOREVER-14. The showroom folds to its title bar (TS-2 of `docs/test-sim/2026-12-14/`; MIN-ST, as SHOW-70
  and SHOW-71).** In the WoW Forever skin, `/st show` → the title bar reads minimize, settings, X on its
  right. Click the minimize mark → the window folds to its title bar (cards, sections, scrollbar and
  footer hidden), the bar does not move, and the mark turns to a plus whose tip reads "Expand window".
  Drag the folded bar elsewhere and click the plus → the window opens downward at 960 x 640 from where
  the bar was dropped. Fold it, `/reload`, `/st show` → it opens folded; expand it, `/reload`, `/st
  show` → it opens expanded. Fold it, enter combat (a training dummy) and click the mark twice → it
  expands and folds with no error line. Scroll to Library widgets, the "HeaderButtons" cell, and click
  its minimize mark twice → a dash, then a plus with tip "Expand window", then the dash again, and
  nothing folds. Pick Obsidian and repeat the fold, the expand and the specimen's two faces → the same,
  in Obsidian's mark color. Fail: no mark, a title bar that moves on a fold or an expand, anything of
  the body or footer left showing when folded, the fold forgotten across `/reload`, a combat refusal,
  a specimen click that folds anything, a face drawn as a blank square, or a Lua error. Result: pass (owner-marked 2026-12-16)
- **FOREVER-15. The fade on WoW Forever (FF-2; as PANEL-23, SHOW-74 to SHOW-76 and DIAG-9).** On a live
  WoW Forever client, General -> Window shows the three rows (ticked, 0.2, 0.2). Set both sliders to 1:
  `/st show` fades the showroom in, its X fades it out, and the key binding pressed twice during a
  fade-out reverses it; `/st debug` fades the console in and out. Untick the box → both open and close at
  once. Set the sliders back to 0.2. Fail: no Window tab, a window that blinks with the fade on, a second
  press that hides a fading window, or a Lua error. Result: pass (owner-marked 2026-12-16)

## Non-English client

- **LOC-1. A deDE or frFR client.** The addon reads no localized global, parses no tooltip line and
  keys nothing off a display string: every label is its own English text, and the skins' fonts are
  shipped faces. On a German or French client, open the showroom and the settings panel. → English
  labels everywhere, the skins' fonts drawn (no fallback squares), and no `%s` or `%d` left in any
  line. Fail: a label in German or French (this addon ships no translation, so one would mean a
  client string leaked in), a square where a glyph should be, or a stray `%s` or `%d`. The headless suite stands in for the strings (`test_prose`, the locale suite); on English,
  INSTALL-1 and PANEL-3 cover the rest, so this can be signed off without a language pack. Result: pass (owner-marked 2026-10-30)

## Pending sign-off

On 2026-10-30 the owner reported that every check of the v0.1.0 scaffold, the showroom and settings
work (ST-03, ST-05 to ST-07, SF-40, SF-43, SF-46, R5-05), the skin overrides and picker (2026-10-28),
the skinning rollout (2026-10-29) and the skin library follow-ups (2026-10-30) passed: INSTALL-1..3,
SLASH-1..4, PANEL-1..11, PROFILE-1..2, STATE-1..2, COMBAT-1..3, DIAG-1..2, DEGRADED-1, SHOW-1..25,
PICKER-1..16 and LOC-1, each recorded on its `Result:` line as pass (owner-marked 2026-10-30). Nothing
was owed then.

LibKa0s v1.82.0 (ST-01 of the skin fonts and feedback run, 2026-10-30) adds SLASH-5, SLASH-6,
PANEL-12, SHOW-26 and SHOW-27, and re-opens SHOW-13, SHOW-19, SHOW-20, SHOW-21, SHOW-23 and SHOW-24,
whose expected faces (Prototype and Expressway for Oxanium and Inter) or combat behavior changed;
their `Result:` lines are empty until the owner runs them.

LibKa0s v1.83.0 (ST-F01 of the font pickers and skin faces run, 2026-10-31) adds PANEL-13 and
re-opens PANEL-5, PANEL-6 and PANEL-7, whose expected rows, faces or wording changed; SHOW-13,
SHOW-19, SHOW-21, PANEL-12, SHOW-26 and SHOW-27 stay open and now state v1.83.0's faces and the HUD
text only default.

The owner reported the 2026-10-30 and 2026-10-31 runs' lists passed on 2026-10-31
("everythings works as expected"), recorded here line by line by the findings remediation
(FX-ST-DOCS). That remediation changed nothing a player sees: its perf fix is in the test mock and
`tests/perf.lua`, and the export it removed was read only by tests. So it adds no check.

LibKa0s v1.84.0 (XX-RV of the findings remediation, M2, 2026-10-31) adds DIAG-3. Its other changes
to this addon draw what they drew: the peels are pure moves, and the showroom's drag handle already
sat on a floor wider than its title.

ST-D1 and ST-D2 (2026-11-01) add SHOW-28 and SHOW-29; their `Result:` lines are empty until the owner
runs them.

M3-MEDIA (2026-11-01) removes the two LSM30 cells from SHOW-28 and adds PANEL-14, whose `Result:` line
is empty until the owner runs it.

The full skinning run (FS-ST-RV, FS-ST-FIX, 2026-11-01, LibKa0s v1.85.0) adds PANEL-15, PROFILE-3 and
SHOW-30 to SHOW-33, and re-opens PANEL-5, PANEL-13 and SHOW-9, whose expected rows or sample changed.

The FS-ST-GATE commit (2026-11-01, LibKa0s v1.85.0 re-cut) adds SHOW-34 to SHOW-36. Its slider sample
starts in the slider tokens, which S.Slider paints over, so no expected result moved, and no owner
pass mark goes: the bar tracks SHOW-12 names stay dark on both its skins.

R3-L3 of the owner's third smoke round (2026-11-02) adds SHOW-39, whose `Result:` line reads not run
until the owner runs it. SHOW-32's IconBorder samples keep their pass: they still carry the skin's
icon edge.

R3-FRIZ of the same round (LibKa0s R3-L6, R3-L7: Ka0s Friz Quadrata TT deleted, WoW Default on Ka0s
Ubuntu) adds SHOW-40 and re-opens SHOW-13 and SHOW-19, whose WoW Default face changed.

Owed: PANEL-5, PANEL-6, PANEL-13, PANEL-14, PANEL-15, PROFILE-3, SHOW-9, SHOW-13, SHOW-19, SHOW-28, SHOW-29, SHOW-30, SHOW-31,
SHOW-32, SHOW-33, SHOW-34, SHOW-35, SHOW-36, SHOW-37, SHOW-38, SHOW-39, SHOW-40, SHOW-41, PANEL-16, SHOW-42, SHOW-43, SHOW-44,
DIAG-4, SHOW-45, SHOW-46, SHOW-47, PANEL-17, PANEL-18, SHOW-48, SHOW-49, DIAG-5, PICKER-24, PICKER-25, SHOW-50, PICKER-26, PICKER-3, PICKER-27, PANEL-19, SHOW-51, PANEL-20.

On 2026-11-02 the owner reported that every check on the smoke lists of the full skinning run and its smoke feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` and `docs/2026-11-01-SMOKE_FEEDBACK/`) passed, apart from DpsRace's clock font, the skinned look of the AceGUI Dropdown and the Ka0sMedia_Font and Ka0sMedia_Statusbar pickers, FadeNineSlice and IconBorder (`docs/2026-11-02-SMOKE_ROUND3/`, R3-SMOKE). Passed, recorded on each `Result:` line as `Passed (owner, 2026-11-02)`: PANEL-6, PANEL-13, PANEL-15, PROFILE-3, SHOW-5, SHOW-9, SHOW-29, SHOW-30, SHOW-31, SHOW-33, SHOW-34, SHOW-35, SHOW-36, SHOW-37 and SHOW-38. Failed, re-opened as R3-L3 (IconBorder's 1 px outline and zoom) and recorded as `Failed (owner, 2026-11-02): re-opened as R3-L3`: SHOW-32. Failed, re-opened as R3-L1 (the skinned AceGUI and media-picker dropdowns) and recorded as `Failed (owner, 2026-11-02): re-opened as R3-L1`: PANEL-5 and PANEL-14. Still owed: SHOW-28, whose expected result the third smoke round itself changed after the owner's run.

R4-ST1 of the owner's fourth smoke round (2026-11-03) defaults Ignore settings panel off in this addon
only (a documented deviation, docs/ARCHITECTURE.md). It adds PANEL-16 and re-opens PANEL-6, whose
expected starting state changed. The other steps that told the owner to untick the box now say it
starts unticked; what they check is unchanged, so their results stand.

R4-ST2 of the same round (2026-11-03) adds SHOW-42: the TreeGroup sample keeps its 120 height
(SetAutoAdjustHeight(false), as PrettyChat's) and its content pane shows a placeholder page.

R4-ST3 of the same round (2026-11-03) removes the Addon surfaces IconBorder sample, a duplicate of
Overlays' one (image 22), and adds SHOW-43. SHOW-39 drops it from its list; SHOW-17 keeps its pass
with a note.

R4-ST4 of the same round (2026-11-03) paints the showroom's Shell with `noTopBar`, as every other
Ka0s window whose title bar paints its own band does, and adds SHOW-44.

R4-RV2 of the same round (2026-11-03) re-vendors LibKa0s v1.85.0 at its fourteenth re-cut (bea4ac8),
which brings the library's R4-L2 (Ka0s Default's dark gold header), R4-L3 (the new icon.outline
token that IconBorder and SquareIcon outlines read) and R4-SEP (no line under any window title the
library draws). It adds DIAG-4, SHOW-45 and SHOW-46, and SHOW-39 now names the outline color. This
addon draws no header line of its own, so R4-SEP needs no host change here.

R4-RV3 of the same round (2026-11-03) re-vendors LibKa0s v1.85.0 at its fifteenth re-cut (2a78817),
which brings R4-L4: S.IconBorder's `opts.hud = true` draws a HUD icon's edge in `icon.border` and
never `icon.outline`. Both of this addon's IconBorder samples sit in the showroom window, so they keep
the outline and pass no `hud`; R4-HUD needs no host change here. It adds SHOW-47.

R4-L1 of the same round (LibKa0s OptionsCombat minor 4, 2026-11-03; LibKa0s has no smoke file, so its
in-client steps live here) adds PANEL-17, a dropdown list on a Ka0s settings page, the Profiles page
or a Ka0s window closing on a press outside it, and PANEL-18, another author's AceGUI dropdown keeping
its stock behavior.

R5-RV of the owner's fifth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, 2026-11-03)
re-vendors LibKa0s v1.85.0 at its sixteenth re-cut (17d18aa), which brings R5-L1 (Ka0s Default's
darker header, option C), R5-L2 (Shell's band over a backdrop window's fill), R5-L3 (`S.Band` and
`S.Header`: every header child on the band's middle), R5-L4 (the skin list's outside-press close) and
R5-L5 (the icon rule). The showroom's own header moves onto the band in the same commit, because the
showroom shows every `lib.VOCAB` name. It adds SHOW-48, SHOW-49, DIAG-5, PICKER-24 and PICKER-25, and
SHOW-45 drops option E's hexes. LibKa0s has no smoke file, so the library's checks live here.

R5-WIN of the same round (2026-11-03) brings every window this addon builds to Loot History's look:
the showroom's body gutter moves from 8 to 6 px, the SettingsFrameTemplate sample's title and close
move from the template's anchors onto `S.Band` through `S.Header`, and the confirm popup, which
R5-L2 now gives a title band, carries its question on the band's middle. It adds SHOW-50.

R6-RV of the owner's sixth smoke round (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`, 2026-11-04)
re-vendors LibKa0s v1.85.0 at its seventeenth re-cut (79d043d), which moves `OptionsSkinPicker.lua` alone,
to minor 11, for R6-L1 (the skin picker's preview contract, `spec.preview`). It adds PICKER-26.

R6-PV of the same round (2026-11-04) moves the picker's eye from the one-shot `onPreview` to
`spec.preview` in window mode: the showroom opens with a picker that finds it closed, the eye closes
and opens it, and every close puts it back. It adds PICKER-27 and re-opens PICKER-3, whose eye now
closes the showroom the picker opened before it opens it again.

R6-RV2 of the same round (2026-11-04) re-vendors LibKa0s v1.85.0 at its eighteenth re-cut (550ef68),
which moves `OptionsCompose.lua` alone, to minor 19, for R6-SIM-L (the Master controls Sim mode checkbox,
drawn only for a host that passes `isSimMode` and `toggleSim`). This addon has no simulation, so it passes
neither and owes nothing; it adds PANEL-19.

V89A-ST of the LibKa0s v1.89.0 re-vendor (Ka0sAddonsCommonTasks `docs/2026-11-06-REVENDOR_LIBKA0S_V1_89/`,
2026-11-06) adds a skinned `W.ContextMenu` cascade to Library widgets (Widgets 23's `submenu`, `radio`,
`selected` and stacked levels). It adds SHOW-51, the bundle's SM-06.

SF1-RV-ST and SF1-ST of the same run (the owner's first smoke feedback, `SF1_SMOKE_FEEDBACK.md`,
2026-11-06) re-vendor LibKa0s v1.90.0, whose Widgets edges are one physical pixel at any UI scale
(SF1-L1; feedback item 3, the EditBox edge), and register this addon's skin owner with `keepScope =
true` (SF1-L2; feedback item 2), so another addon's Apply to all or Skin-tab copy brings the skin and
media but never the Scope. It adds PANEL-20, the bundle's SM-10.

FU-RV-ST of the v1.91.0 follow-ups (Ka0sAddonsCommonTasks `docs/2026-11-06-FOLLOWUPS_V1_91/`,
2026-11-06) re-vendors LibKa0s v1.91.0, whose line chart draws its axis, grid, markers, crosshair and
series in physical pixels at any UI scale (FU-L1); its four new files (CorePixel, SkinPaintHud,
SkinAceConfirm, WidgetsDropdown) are peels that move code and change no behavior. It adds no check
here: the bundle's SM-1 covered the showroom's chart and SM-2 the peels.

QFE-ST1 (Ka0sAddonsCommonTasks `docs/2026-11-10-QUICKCOMMS_FOREVER_EMOTES/`, 2026-11-10) removes the
Sample controls settings page at the owner's request. It retires PANEL-5, PANEL-13, PANEL-14 and
PANEL-15, which ran only on that page; their numbers are not reused and their results stay as the
record. PANEL-17 moves to the Skin tab's dropdowns and FOREVER-5 to the General page's checkboxes;
the checkbox half is unchanged and its color swatch half has nowhere left to run, so FOREVER-5's pass stands as the record. The showroom window's settings-panel
samples are untouched.

QFE-ST2 of the same run (2026-11-10, the owner's ruling R8) puts Ignore settings panel back on by
default, as skinning-§3 has it, and keeps the toggle: a new profile shows the tester's settings
pages and the showroom's "(Scope: panel)" samples in the game's look and skins only the showroom
window. It retires R4-ST1's deviation, retires PANEL-16, which checked the old default, adds
PANEL-21 and re-opens PANEL-6, whose starting state changed. The other steps that said the box starts
unticked now say to clear it first; what they check is unchanged, so their results stand. A box
ticked or unticked from now on is stored and kept; a profile from before the change that left the box
at the old unticked default takes the new one, since AceDB never stored the old default.

On 2026-11-10 the owner reported that every check owed from the same run passed: PANEL-6, PANEL-17 and PANEL-21, recorded on each `Result:` line as `passed (owner, 2026-11-10)`.

RV-ST of the 2026-12-13 issue batch (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`) re-vendors LibKa0s v1.132.0. Its one change this addon shows is the perf report's new `client:` line (Perf minor 19), so it adds DIAG-7, whose `Result:` line is empty until the owner runs it. The muted tab, the minimize mark and fold, the frame picker and the EllesmereUI checkbox keys are opt-in and this addon passes none of them, and the sample "you" has nothing to replace: no test or sim view here names the player (a headless guard now holds that). No other check moves.

RV133-ST of the M6 minimize rollout (Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`, 2026-12-14) re-vendors LibKa0s v1.133.0, whose debug console carries the stock minimize mark and folds to its title bar (DebugLogWindow minor 6, ruling D9). It adds DIAG-8, whose `Result:` line is empty until the owner runs it. No other check moves.

MIN-ST of the same rollout (standalone-windows' *The minimize mark*, WowAddonStandards v2.132.0) gives the showroom the stock minimize mark and one `Fold`: the window folds to its title bar, the folded state is stored in the profile (`minimized`), and a fold never moves or saves the window. It also adds the mark to the Library widgets header-mark sample, whose click flips its face. It adds SHOW-70 and SHOW-71, whose `Result:` lines are empty until the owner runs them, and amends SHOW-67 in place (five marks in the sample, the minimize mark in its corner, and the showroom's own title bar reading minimize, settings, X); SHOW-67's `Result:` line was empty and stays so. No other check moves.

The test and sim re-look of 2026-12-14 (TS-1 to TS-6 of `docs/test-sim/2026-12-14/`, on MIN-ST) adds no test mode, state word or scenario: this addon has neither by design, and every part of the showroom is already a sample. It closes the fold's gaps with headless cases and these checks instead: PICKER-28 (the picker over a folded showroom), FOREVER-14 (the fold and the specimen's faces on a live WoW Forever client), SHOW-72 (Reset position while folded) and SHOW-73 (the fold through `/st set minimized` and Reset all settings), whose `Result:` lines are empty until the owner runs them. No other check moves.

FF-1 and FF-2 of the fade and folded-marker run (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, 2026-12-15, LibKa0s#98) re-vendor LibKa0s v1.134.0, whose own windows fade, and give the General page its Window tab and the showroom its fade in and out. They add PANEL-23, DIAG-9, SHOW-74 to SHOW-78 and FOREVER-15, whose `Result:` lines are empty until the owner runs them. FF-3 (the fold's mode marker) changes nothing here: the showroom has no test or sim mode and so no folded mode word. No other check moves.

LKST-16 of the 2026-12-08 collection sweep (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, the owner's ruling: option (a), host-side) closes the showroom at Master opacity 0 and refuses to open it there, so it never sits invisible over the screen taking clicks. It adds SHOW-68, whose `Result:` line is empty until the owner runs it.

LKST-20 of the same sweep clears the client's user-placed flag at the showroom's drag stop, so `db.global.windows` is the one store of its place, and saves the dropped offsets in UIParent units, re-anchoring them whenever the Master scale changes, so the window keeps its screen point. Whether the client's layout cache would otherwise restore a lazily created user-placed frame is in-game-only; SHOW-69 checks the result. It adds SHOW-69, whose `Result:` line is empty until the owner runs it.

ST-FEED of the LibKa0s v1.124.0 re-vendor run (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, 2026-12-01; the owner's ruling "Skin Tester samples: Adopt a Feed preview row") adds a "Toast feed row" sample to Library widgets: `LibKa0s-Feed-1.0`'s `PreviewRow` (FeedPreview minor 1) draws one toast row owned by this addon, repainted on every looks change, released when the showroom hides and taken again when it shows, and left out where the library has no `PreviewRow`. It replaces no host code: no toast sample existed. It adds SHOW-66, whose `Result:` line is empty until the owner runs it; no other check changes.

ST-HB of the LibKa0s v1.124.0 re-vendor run (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, 2026-12-01; the owner's ruling "Skin Tester samples: Adopt a badged HeaderButtons strip") adds a header-mark sample to Library widgets: a `W.HeaderButtons` companion strip on a title bar of its own with a badged extra, a `sem.good`-badged one, a crop-turned chevron and a mark built hidden that the eye mark shows and hides (WidgetsHeader 3), left out where the library's header marks are older than minor 3. It replaces no host code: no header-mark sample existed, and the showroom's own title strip is left as it was. It adds SHOW-67, whose `Result:` line is empty until the owner runs it; no other check changes.

RV124A-ST of the LibKa0s v1.124.0 re-vendor run (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, 2026-12-01) places the Overlays sample tooltip through `LibKa0s-Tooltip-1.0`'s `PlaceOr` (minor 2), the library's own copy of the beside-else-attached-else-above chain this addon wrote by hand, and retires the host chain and its `TIP_GAP`. Its test-only half hands `Kit.keybindThroughTab` each case's mock (kit revision 68) and drops the write to the kit's private field; it owes no in-game check. It adds SHOW-65, whose `Result:` line is empty until the owner runs it. SHOW-55 keeps its result: the placement it checks is meant to be unchanged, which SHOW-65 confirms.

FB2-ST-02 (the owner's ruling of 2026-11-24 on round 2: on Forever, Loot History's Character dropdown still marked its selection in the WoW Forever skin's tan accent, so the issue "has not been fixed"; of the gold, "leave it as gold") re-vendors the re-cut LibKa0s v1.113.0, whose menus paint a selected row in Ka0s Default's gold in every skin, taking a skin's own `menu.textSel` only where the gold sits under 20 CIEDE2000 from that skin's `menu.text` (no shipped skin does). It amends SHOW-64 in place, whose `Result:` line stays empty until the owner runs it; no check is renumbered and no other result moves.

FB2-ST-01 of round 2 of the same feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`) re-vendors LibKa0s v1.113.0, whose menus paint a selected row, and a ticked context-menu row, in a color that always stands off a plain row: the skin's `menu.textSel` while it stands at least 20 CIEDE2000 off `menu.text`, else Ka0s Default's gold (only Azeroth takes it). Every menu the showroom draws is the library's, so the change arrives with the re-vendor and no code moves. The library's other v1.113.0 changes (every sim start shows its step panel, the sample crowd) reach nothing here: the addon has no sim mode and draws no named sample person. It adds SHOW-64, whose `Result:` line is empty until the owner runs it. SHOW-28 and SHOW-51 keep their results: the dropdown kinds, the cascade's rows, levels and ticks are unchanged; only the selected rows' text color moves.

FB-ST-01 of the owner's 2026-11-24 feedback batch (Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`) re-vendors LibKa0s v1.112.0: a disabled primary paints the plain button box with the disabled text (SkinPaintControls 21), High Contrast's HUD shadow is 1, -1 (SkinDefsOthers 11), and the copy window is a companion that carries the close alone (WidgetsCopyWindow 7). The Controls section adds a "Button (primary, disabled)" sample beside Disabled. It adds DIAG-6, SHOW-62 and SHOW-63, whose `Result:` lines are empty until the owner runs them. DIAG-5 and the Controls checks keep their results: the headers and the other button samples are unchanged.

SRC-ST-01 of the strip right-click run (Ka0sAddonsCommonTasks `docs/2026-11-23-STRIP_RIGHT_CLICK/`, 2026-11-23) re-vendors LibKa0s v1.111.0, whose drag strip answers a right-click, on the strip and each mark, with the gear's own action when the host passes no `onRightClick`. The showroom's specimen passes none and keeps the default gear, so its right-click, which did nothing, now opens this addon's page as the gear does. It adds SHOW-61, whose `Result:` line is empty until the owner runs it. SHOW-56 keeps its wording: the marks, their tints and the gear's left click are unchanged.

SD-RV-ST of the LibKa0s #94, #97, #99 and #100 run (Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`, 2026-11-20) re-vendors LibKa0s v1.108.0, whose defaults follow the skin and whose test kit (revision 58) asks every string whose face moves to have its color set. The Values GetFont line now takes the skin's body color and window flags (SD-SK-ST.3, landed with the re-vendor because the new kit check fails without it), and the menu cascade's submenu arrows take the skin's arrow tint. It adds SHOW-57 and SHOW-58, whose `Result:` lines are empty until the owner runs them. SHOW-51 keeps its result: the cascade's rows, levels and ticks are unchanged.

SD-SK-ST of the same run fixes the audit's rows for this addon (Ka0sAddonsCommonTasks `docs/2026-11-20-SKIN_DEFAULTS_AUDIT/`): the Faces and widths lines take the worn skin's `text.body` and `text.heading` (SD-SK-ST.1) and the per-skin HUD lines its HUD text color (SD-SK-ST.2), each keeping its own skin's face. It adds SHOW-59 and SHOW-60, whose `Result:` lines are empty until the owner runs them. SHOW-26 and the HUD faces checks keep their results: the faces, sizes and outlines they judge are unchanged.

On 2026-11-24 the owner reported that every check owed from that run passed (run SKIN 11-20 of the owner's smoke sheet, a copy of `Ka0sPendingSmoke-2026-11-23.csv`), recorded on the owner's word: SHOW-57, SHOW-58, SHOW-59 and SHOW-60, recorded on each `Result:` line as `passed (owner, 2026-11-24)`.

AF-RV-ST and AF-WVR-ST of the adoption feedback run (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`, 2026-11-19) re-vendor LibKa0s v1.107.0, whose drag strip reads `?` · settings · close in the window header's tints with the gear on by default and its tooltip always above, and record the owner's waiver of the showroom's lock mark (docs/ARCHITECTURE.md, Documented deviations). The Library widgets specimen keeps the library's default strip, so it now shows the gear and still no X. It adds SHOW-56, whose `Result:` line is empty until the owner runs it. SHOW-54 is unchanged: the showroom's header marks stay settings · close, with no lock by the waiver.

AD-92-ST of the LibKa0s v1.105.0 adoption (Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`, wave C, 2026-11-17) places the Overlays sample tooltip, the one tooltip this addon places itself, by the body rule through `LibKa0s-Tooltip-1.0`'s `PlaceBeside` (beside the showroom, right then left, top level with the button) in place of its corner offset on the button. It adds SHOW-55, whose `Result:` line is empty until the owner runs it. SHOW-9 keeps its result: it checks the sample's colors, which are unchanged.

AD-86-ST of the LibKa0s v1.105.0 adoption (Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`, wave B, 2026-11-17) builds the showroom's title marks with the library's `W.HeaderButtons` (settings · close), adding the settings mark beside the close. It adds SHOW-54, whose `Result:` line is empty until the owner runs it. SHOW-50's close mark and the SR-ST tooltip and color checks keep their results: the close is the same Core mark at the same 6 px from the corner.

AD-89-ST of the LibKa0s v1.105.0 adoption (Ka0sAddonsCommonTasks `docs/2026-11-17-LIBKA0S_V1_105_ADOPTION/`, wave A, 2026-11-17) builds the showroom's footer with the library's `W.Footer` (24 px, no fill, a `divider` hairline, the muted left line) in place of the hand-built 22 px band, and shows the facade's Footer band as a specimen on Window chrome. It adds SHOW-53, whose `Result:` line is empty until the owner runs it. SHOW-1 and SHOW-50 keep their results: the footer's words and the body's 6 px gap are unchanged.

ST-82 of the LibKa0s #75+ run (Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, design 3.4, R5 D-9, 2026-11-16) adds one Overlays row that shows the hot state, so LibKa0s#82 (`icon.hot` against rest and against `text.heading`) and #84 (the list stripe and hover) are smoked in one window across all nine skins. It adds SHOW-52, whose `Result:` line is empty until the owner runs it.

SR2-STP of the LibKa0s #75+ run (Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, the owner's answer 4 of smoke round 2, 2026-11-17) defaults Ignore settings panel off again in this addon only, a documented deviation from skinning-§3 (docs/ARCHITECTURE.md), so the showroom's "(Scope: panel)" samples and the settings pages wear the skin on a new profile. Every other Ka0s addon keeps the box ticked by default. It retires PANEL-21, which checked the old default, adds PANEL-22 and re-opens PANEL-6, whose starting state changed; both `Result:` lines are empty until the owner runs them. The other steps that said to clear the box first now say it starts clear; what they check is unchanged, so their results stand. A stored choice is kept; a profile that left the box at the old ticked default takes the new one, since AceDB never stored the old default.

WT-ST of the window-titles run (Ka0sAddonsCommonTasks `docs/2026-12-18-WINDOW_TITLES/`, 2026-12-18) adds DIAG-10 (the showroom, console and perf panel title bars read the bare name, Skin Tester) and amends SHOW-1's quoted title to match; DIAG-10's `Result:` line is empty until the owner runs it.

PL-R-LibKa0sSkinTester of the perf, loads and windows run (Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, 2026-12-20) re-vendors LibKa0s v1.137.0, whose search box carries a clear mark (LibKa0s#148), and adds a second SearchBox sample on Controls that holds text, so the mark is on show. It adds SHOW-79, whose `Result:` line is empty until the owner runs it.

PL-R-LibKa0sSkinTester's fixes of the same run (2026-12-20, the run's 01_AUDIT SkinTester ranks 1-3): the showroom's first open builds the first view's sections at once and the rest one a frame after, each with the library's loading state (F1); the first-run picker waits for the library's idle moment instead of opening in the login frame (F2); a skin change repaints and redraws only the sections in view, the rest as they scroll in (F3); and the debug console times the open, watches for long frames and lists the timing in diagnostics. It adds SHOW-80, SHOW-81, DIAG-11 and PICKER-29, whose `Result:` lines are empty until the owner runs them. No other check moves.

PL-R-LibKa0sSkinTester's review fixes (2026-12-20): closing the showroom cancels its stepped section build, which the next open resumes, and a skin change closes the library's shared menu in the change itself, never on a later scroll that brings Library widgets into view. It adds SHOW-82, whose `Result:` line is empty until the owner runs it. No other check moves.

IR-R-LibKa0sSkinTester of the Item Search redesign and LibKa0s #140+ run (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, 2026-12-22) re-vendors LibKa0s v1.138.0 and draws game icon art cropped Core's `ICON_CROP` (0.08 a side, was 0.07) through the library: the showroom's two icon samples set their art through `NS.SetIcon` (Core.SetIcon), and Overlays gains an IconText line (`W.IconText`). The library's header-title bounding (#140) and its first-visit stepping and kept tab bodies (#160) reach the showroom's titles and the General page with no host change. It adds SHOW-83, SHOW-84, SHOW-85 and PANEL-24, whose `Result:` lines are empty until the owner runs them. SHOW-39 and SHOW-41 keep their wording: the samples still zoom past the art's edge inside a 1 px outline, now 0.08 a side (SHOW-83).

RV-ST of the 2026-12-28 issue batch (Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, `docs/revendor/2026-12-28-v1.148.0/`) re-vendors LibKa0s v1.148.0 and adds the Window tab's fourth row, Tool window scale (LibKa0s#167); the library's composed rows now say their default in the tooltip (LibKa0s#168). It adds PANEL-25 and PANEL-26, whose `Result:` lines are empty until the owner runs them. PANEL-23 and FOREVER-15 keep their wording and their passes: their three rows are as they were, with the fourth below them.

R2-ST of the second issue batch (Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`, `docs/revendor/2026-12-29-v1.149.0/`) re-vendors LibKa0s v1.149.0 and names this addon's own tool windows in Tool window scale's tooltip (LibKa0s#179). It adds PANEL-27, whose `Result:` line is empty until the owner runs it. No other check moves.

The LibKa0s v1.151.1 re-vendor of 2026-12-31 (`docs/revendor/2026-12-31-v1.151.1/`) adds four save box samples to Controls. v1.152.0, the same day, keeps the save box to an addon's own windows and gives it a bottom line that holds at every UI scale. This addon's settings have no text box, so nothing there can be checked. They add SHOW-87, whose `Result:` line is empty until the owner runs it.

The fixes the owner accepted for the 2026-12-31 pre-release run (`docs/audits/2026-12-30/`, `docs/test-sim/2026-12-30/`) add the checks below, each with an empty `Result:` line until the owner runs it:

- STATE-3: `/st show`, `/st widths`, `/st skin`, Open skin selector and the first-run picker refuse during a performance capture (SKT-12, SKT-13).
- SHOW-88: the Panels section's Card sample is a text card, and a figure box sample stands beside it (SKT-15).
- SHOW-89: two folded title bars in Overlays show the TEST MODE and SIM words (TS-1 of the test and sim re-look).
- SHOW-90: a second hover button in Overlays opens a tooltip with the block Ka0s addons add to game tooltips (TS-2 of that re-look).
- SHOW-91: a Text colors group in Values lists every text color a skin can set (TS-3 of that re-look).
- DIAG-12: the showroom's title reads Skin Tester · Skin showroom, with a middle dot (SKT-16). SHOW-1 and DIAG-10 quote the new title.
- SHOW-92: Escape stops an unfinished showroom build, as SHOW-82 says every close does.

The debug rows the owner accepted for the same run (`docs/debug-coverage/2026-12-30/`) add these checks, each with an empty `Result:` line until the owner runs it:

- DIAG-13: the console names why the showroom did not open, the skin it was redrawn in, a redraw that waited, and Escape (DC-2, DC-5, DC-7, DC-10).
- DIAG-14: the console and the report say why a chosen skin or font is not worn, and what the skin picker did (DC-3, DC-6, DC-9).

The settings review of 2026-12-30 (`docs/settings/2026-12-30/`, D-3) corrects two chat lines. It adds SLASH-7, whose `Result:` line is empty until the owner runs it, and SHOW-68, still owed, now quotes the corrected line.

## Release load check

- **REL-LOAD-1. The release build loads clean on each client (releasing-§2.B7).** With Lua errors on
  (`/console scriptErrors 1`, or BugSack), log in to the world on Retail, then `/reload`; repeat on WoW
  Forever. No Lua error and no taint warning at login or after the reload, on either client. **Fail:**
  any Lua error naming this addon or LibKa0s, at login or after the reload.
  Result: Retail: owner reported pass (2027-01-01); Forever: owner reported pass (2027-01-01)
