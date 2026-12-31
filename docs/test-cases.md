# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_harness.lua (12)

- harness: the runner is on the shared kit and reports its revision
- harness: the addon's load list is DERIVED from the TOC, in TOC order (testing-§9)
- harness: every derived addon path exists on disk
- harness: no libs/ path leaked into the derived addon list
- harness: the explicit LibKa0s list matches LibKa0s.xml, in XML order (anti-patterns #48)
- harness: every LibKa0s file the runner loads exists on disk
- harness: the libraries load BEFORE the addon's own files
- harness: the addon is a named AceAddon the kit can look up
- harness: an undefined frame method reads as one cached stub, not a fresh closure
- harness: a registration naming a method the addon lacks is refused
- harness: the addon's AceTimer handles are the kit's, on the kit's queue
- events: the [Init] summary carries no rejected clause when every name registered

### test_libka0s.lua (40)

- libka0s: every vendored major registers under LibStub
- libka0s: MODULES names every file of every major, at a positive integer minor
- core: the published seams ARE the library's, not a lookalike
- core: the close button is the library's, told which addon folder is asking
- core: ApplySkin stays a bare bind, so its optional override survives
- core: the printer emits <prefix><space><body> as one line
- core: the prefix is read at CALL time, not captured at load
- core: the sink is the Lua global print, so the harness can see chat output
- debuglog: the console is the library's instance, and the sink is bound bare
- debuglog: the library is told the FOLDER name, not just the frame name
- debuglog: the descriptor keeps the frame globals the old console used
- debuglog: the composed window title is the bare name and the library's suffix (WT-ST)
- perf: the panel's title is the bare name, never the Ka0s brand (WT-ST)
- debuglog: the flag stays the addon's — the library never keeps a copy
- debuglog: the [Init] summary is the addon's, reached through the descriptor
- debuglog: the console's user-visible strings resolve to prose, not to their own keys
- debuglog: the gated sink survives a format its arguments cannot satisfy (WhatGroup WG-22)
- options: Settings.Helpers IS the library instance, decorated in place
- options: the library is told the FOLDER name, and the help-mark art is declared if drawn
- options: the host's data seams survived the move onto the instance
- options: the host's RestoreAllDefaults deliberately overrides the library's
- options: a panel write takes the addon's single write seam
- options: no layout constant is restated in this addon's own source
- options: the panel body still builds on the NEXT frame, not inside OnShow
- slash: the help header is the library's, with this addon's alias sentence
- slash: a help row is the one command-row formatter, indented two spaces
- slash: the landing page renders the SAME rows, un-indented (convergence #2)
- slash: the landing page draws those rows and nothing of its own
- slash: `list` renders through the shared key/value formatter
- slash: a number row still renders through its schema `fmt`
- slash: `toggle` survived the adoption, through the descriptor's parse adapter
- slash: the descriptor's L overrides exactly one string and nothing else
- slash: every user-visible CLI string resolves to prose, not to its own key
- libka0s: no seam re-spells the refusal line (slash-commands-§7)
- libka0s: the Master controls hook is keyed off the library's constant, not a copy of it
- libka0s: the L-trap matcher flags the table and the `or` spelling, not the `and` one
- libka0s: no seam file hands a descriptor this addon's locale table (the L trap)
- libka0s: Core has no STRINGS and reads no descriptor L (tripwire)
- libka0s: Options reads no descriptor L (tripwire)
- locale: every key enUS.lua defines has a reader

### test_libka0s_degraded.lua (18)

- degraded: the addon loads with LibKa0s absent
- degraded: the facade draws HudFont and answers MarkText, with no skin to read (LibKa0s v1.85.0)
- degraded: the cause clause is published on BOTH paths
- degraded: the printer announces the absence exactly ONCE, then prints normally
- degraded: the fallback printer still degrades a secret in place
- degraded: every DebugLog member the addon calls still answers
- degraded: the console stub copies NO library formatter
- degraded: every HAND-WRITTEN schema row survives the options library's absence (options-ui-§1)
- degraded: the STORED profile is the same shape with the library absent
- degraded: `/st disable` and `/st enable` print the library-absent line and write nothing (options-ui-§1, WhatGroup#22)
- degraded: `/st profile`, CliProfile and ProfileSwitch print the library-absent line and switch nothing (Slash 17)
- degraded: Reset all settings still resets the profile (options-ui-§1)
- degraded: the settings stub carries no widget maker and no layout constant
- degraded: the settings panel explains itself once at load and once per config
- degraded: a bare /st runs `config`, as the library's dispatcher does
- degraded: `/st debug on` still moves the flag and explains the missing window ONCE
- degraded: the Slash stub's DisabledLine uses the library's DISABLED_LINE_FORMAT bytes
- degraded: the Slash stub's PerfHeldLine answers the library's PERF_HELD_LINE bytes

### test_surface_parity.lua (9)

- parity: the Core seam's whole namespace surface survives the library's absence
- parity: the DebugLog stub carries the whole live surface
- parity: the Slash stub carries the whole live surface
- parity: the Options helpers stub carries the whole live surface
- parity: the Schema host stub's instance carries the whole live instance surface
- parity: the Schema host stub carries the library's own members
- parity: the Launcher stub carries the whole live surface
- parity: the Lifecycle stub carries the whole live surface
- parity: the degraded Skin facade carries every live lib.VOCAB name, in the library's order

### test_mediasetup.lua (13)

- mediasetup: NS.Icon answers the vendored path, EXTENSIONLESS
- mediasetup: an icon the library does not ship answers nil
- mediasetup: NS.MediaFont answers the vendored face, and only for a face it ships
- mediasetup: the face this addon names is the face the library registers
- mediasetup: the LSM registration is the library's, made at file load
- mediasetup: every icon this addon draws is one the library ships
- mediasetup: every icon this addon draws has a file in the vendored copy
- mediasetup: every declared icon has a file in the vendored copy, and nothing undeclared ships
- mediasetup: the declaration names every icon the library draws for this addon
- mediasetup: this addon ships no private copy of the shared art (anti-patterns #63)
- mediasetup: with no library there is no art and no face, and that is not an error
- mediasetup: a degraded install still gets a REAL font, never nil and never a dead path
- mediasetup: Ka0s Default's faces are Ka0s Prototype, and the vendored copy ships them

### test_envsetup.lua (9)

- envsetup: NS.Meta reads this addon's TOC
- envsetup: NS.Meta asks about this addon's FOLDER, not its title or its frame prefix
- envsetup: NS.Meta degrades to nil when the client exposes no manifest reader
- envsetup: NS.Version prefers the TOC over this addon's own constant
- envsetup: NS.Version falls back to this addon's own constant
- envsetup degraded: an install with no LibKa0s still reads its own TOC
- envsetup degraded: Meta never reads the bare GetAddOnMetadata global
- envsetup: no file inlines its own C_AddOns ladder any more
- envsetup: the library-absent ladder has two rungs, Env then C_AddOns

### test_util.lua (26)

- util: SafeToString handles nil / booleans / strings / numbers
- util: SafeToString yields <secret> for a value that raises in concat
- util: IsConcatSafe true for scalars, false for a raising value
- util: NS.Print prepends the [ST] prefix and stringifies each arg
- util: NS.Print degrades a secret-like arg in place, never raising
- util: Windows.Save/Restore round-trips a frame point through db.global (WhatGroup WG-26)
- util: Windows.Restore is a no-op when nothing is saved (WhatGroup WG-26)
- util: SafeToString renders a negative and a fractional number
- util: SafeToString degrades a function and a coroutine
- util: IsConcatSafe reports a boolean as unsafe
- util: IsConcatSafe reports nil as safe (concat of an empty table)
- util: NS.Print with no arguments still prints the prefix
- util: NS.Print joins several arguments with single spaces
- util: NS.Print stringifies nil and boolean arguments in place
- util: PointOf reads a frame's primary anchor
- util: PointOf defaults relPoint to the point and offsets to zero
- util: PointOf returns nil for a frame with no anchor yet
- util: PointOf returns nil for nil or a non-frame
- util: Save is a no-op before the db is ready
- util: Save skips a frame that has no anchor
- util: Save overwrites a previously stored point
- util: windows are stored under independent names
- util: Restore returns false for a frame that cannot be anchored
- util: Restore is a no-op before the db is ready
- util: Restore clears existing anchors before applying the saved one
- util: a Save/Restore round trip survives through the real frame stub

### test_database.lua (12)

- database: fresh DB lands at schemaVersion 2
- database: RunMigrations is idempotent
- database: RunMigrations re-seeds a missing schemaVersion
- database: defaults declare global.schemaVersion 0 (savedvariables-§1)
- database: the stamp survives AceDB's logout strip, so the first real migration runs
- database: a raising step leaves the stamp at the last completed version
- database: RunMigrations before the db exists is a no-op
- database: an older saved DB is stepped up to the current version
- database: a version move is logged, a no-op migration is silent (debug-logging-§8)
- database: migrations run before any profile read (OnInitialize order)
- database: the profile is untouched by a migration pass
- database: a stored pick of Ka0s Friz Quadrata TT moves to Ka0s Ubuntu, in every profile (R3-FRIZ)

### test_settings.lua (54)

- settings: BuildDefaults threads profile + global defaults
- settings: defaults source from NS.C (defaults/Profile.lua, WhatGroup WG-24)
- settings: BuildDefaults seeds an empty global.windows table (WhatGroup WG-26)
- settings: debug is not a persisted schema row (WhatGroup WG-12)
- settings: ValidateSchema reports zero errors
- settings: Get/Set round-trips through db.profile
- settings: RestoreAllDefaults resets a changed value
- settings: RestoreAllDefaults prunes orphaned profile keys (F1)
- settings: RestoreAllDefaults deep-copies table defaults (F2)
- settings: RestoreAllDefaults skips per-row onChange (F3)
- settings: every schema row declares the fields the panel and CLI need
- settings: schema paths are unique
- settings: every schema row carries a tooltip
- settings: every number row declares min, max and step
- settings: ValidateSchema counts each defect on a broken row
- settings: ValidateSchema reports a non-table row
- settings: a broken row does not stop the panel registering
- settings: BuildDefaults nests dotted paths into real subtables
- settings: BuildDefaults covers every schema row
- settings: BuildDefaults deep-copies table defaults
- settings: BuildDefaults is a fresh table each call
- settings: Get returns nil before the db exists
- settings: Set before the db exists is a harmless no-op
- settings: a write creates the intermediate tables it walks through
- settings: Get on an unknown deep path returns nil and creates no table
- settings: Resolve replaces a non-table intermediate
- settings: there is no RawSet; a write to `enabled` always runs its onChange
- settings: Set takes no skipOnChange option
- settings: a throwing onChange propagates, after the value landed
- settings: Set on a path with no schema row is refused and stores nothing
- settings: FindSchema matches on the exact path
- settings: RestoreAllDefaults restores every schema row
- settings: RestoreAllDefaults leaves db.global untouched
- settings: RefreshAll runs every refresher on the open page, in registration order
- settings: a throwing refresher does not abort the sweep
- settings: a hidden page is not refreshed — it is flagged dirty (options-ui-§11)
- settings: every Set re-syncs the widgets once; there is no skipRefresh
- settings: RestoreAllDefaults refreshes once, plus once per session-only row
- settings: EnsureResetPopup is idempotent
- settings: the reset dialog is a blocking, escapable confirmation
- settings: accepting the reset dialog acknowledges in chat
- settings: the page's tabs are the designed ones, in order, at the designed size
- settings: no tab holds fewer than two controls
- settings: every row's group is one of the designed tabs
- settings: there is no Sample controls page and no sample row (QFE-ST1)
- settings: the Master controls block is the FIRST group, in canonical order
- settings: the Master controls rows are the COMPOSER's, not hand-written
- settings: Enable names the addon, and the rows it has no state for are omitted
- settings: the master rows keep this addon's own shipped defaults
- settings: the debug console is a SESSION-ONLY row that never reaches db.profile (WhatGroup WG-12)
- settings: a global reset closes the console a profile reset cannot reach (options-ui-§12)
- settings: every row on every page carries a `group`
- settings: every color row is followed by its class-color companion, and none is disabled
- settings: the stored settings are exactly the pinned ones

### test_slash.lua (24)

- slash: COMMANDS order is the help order, seventeen positional triples
- slash: every description has an enUS entry
- slash: the chat command and its alias are registered through AceConsole
- slash: the help header is the library's, with this addon's alias sentence
- slash: version prints the tagged version
- slash: a bare /st opens the settings panel, and so does config
- slash: list groups the rows under their sections, with current values
- slash: get and set reach the write seam for a number row, clamped to its range
- slash: a bool row takes the library's words and `toggle`
- slash: the skin row accepts a registered skin and refuses an unknown key
- slash: reset takes a path; a bare reset explains itself and writes nothing
- slash: enable and disable write the Enable row and move the latch
- slash: debug toggles the WINDOW, `on`/`off` the flag, and an unknown word the window
- slash: perf is registered by the addon and answers through the library
- slash: show toggles the showroom while enabled
- slash: degraded, the CLI verbs name the missing library and nothing raises
- slash: degraded, a help row is plain `cmd  desc`, never FormatRow's em-dash row
- slash: /skintester opens the window
- slash: a foreign /st is reported once and left alone
- slash: a foreign /st as a later alias of its command is still found (LKST-22)
- slash: a /st global with no live SlashCmdList key is no collision
- slash: an AceConsole addon that took /st before this one keeps it, and it is reported once
- slash: an AceConsole addon that took /st after this one keeps it, and it is reported once
- slash: with no foreign /st, nothing is said and both commands stay

### test_selector.lua (14)

- selector: one card per Ka0s skin, in Skins() order
- selector: clicking a card applies and saves the skin
- selector: a pick made elsewhere moves the selection
- selector: the saved skin is applied at load
- selector: the saved Scope is applied at load, and /st set moves one half
- selector: a fresh profile skins this addon's settings panel (SR2-STP, a documented deviation)
- selector: a stored Ignore settings panel on is kept (SR2-STP)
- selector: a stored Ignore settings panel off is kept (QFE-ST2)
- selector: another addon's skin copy brings the skin, never the Scope (SF1-ST, keepScope)
- selector: an unknown saved skin falls back to the client's default skin
- selector: clicking the default card repairs an unknown stored skin key (LKST-23)
- selector: clicking the current card does nothing
- selector: no EllesmereUI card and no copy button
- selector: a source dropdown offers Ka0s skins and EllesmereUI (SF-ST-1)

### test_skin_default.lua (2)

- skin default: a fresh profile stores and wears the client's default skin
- skin default: Reset puts the profile back on the client's default skin

### test_showroom.lua (41)

- showroom: a section build that raises leaves a captioned gap, and the rest of the window builds
- showroom: the window is painted through the wrapper
- showroom: Paint answers the primitive's answer and records the name once
- showroom: sections lay out in registration order, each under its title
- showroom: a caption is muted text
- showroom: opened after a skin change, it wears the new skin
- showroom: a skin change repaints the open window
- showroom: a skin change while hidden redraws nothing, and the next open draws the new skin
- showroom: a skin card's label keeps to one line under any skin's type size
- showroom scrollbar: hidden while the sections fit, shown once they overflow
- showroom scrollbar: the wheel moves the sections and the knob together
- showroom scrollbar: dragging the knob scrolls the sections, and a sync does not scroll back
- showroom scrollbar: the corridor and the knob are the skin's
- a5: the hover tooltip is a frame of this addon's, in tooltip.* and gtip.*
- AD-92-ST: the sample tooltip is placed by PlaceBeside, on the button, against the showroom
- AD-92-ST: the sample tooltip opens right of the showroom, top level with the button, 2 px off
- AD-92-ST: with no room on the right the sample tooltip opens left of the showroom
- AD-92-ST: unreadable geometry attaches the sample above the button, never a corner or the cursor
- RV124A-ST: the sample tooltip is placed through one PlaceOr call, a body element's, against the showroom
- RV124A-ST: Tip.Replace re-runs the whole place-or-attach chain for the sample tooltip
- RV124A-ST: a Tooltip with no PlaceOr still attaches the sample above the button, 2 px off
- AD-92-ST: no tooltip of this addon follows the cursor or sits on a corner offset
- a5: the ApplyBarFill sample draws the skin's texture and accent, and follows a change
- a5: the fade's label and the icon border follow the skin
- a5: every IconBorder sample asks for the skin's own edge
- R4-L4: every IconBorder sample sits in a window, so none asks for the HUD's icon.border edge
- R3-L3: every IconBorder sample names its icon, so the library's 0.08 zoom reaches it
- R3-FIX: Controls' square keeps S.SquareIcon's 0.08 crop through IconBorder's zoom (0.08 since v1.138.0) and a switch
- IR-R icon: both game-icon samples set their art through Core.SetIcon (NS.SetIcon)
- IR-R icon: Overlays' framed icon is cropped exactly Core's ICON_CROP (0.08), before and after a switch
- IR-R icon: the IconText line draws game icon markup cropped 8..92 on a 100 grid
- a5: the slider's own track is handed over and a selected nav entry has a fill to tint
- a5: the scrollbar stands at scroll.width
- a5: every readout line is painted body text
- a5: the BarStyle sample's fill is colored from the skin
- FB-ST-01: a disabled primary sample looks like the Disabled sample, in every skin
- PL-R-ST: the SearchBox samples show the hint empty and the clear mark with text
- LKST-16: at opacity 0 the showroom closes and refuses to open, so it is never invisible but mouse-live
- LKST-16: the opacity refusal names the row and the tab that raise it
- LKST-20: a showroom drag clears the client's user-placed flag
- LKST-20: a saved place keeps its screen point when the Master scale changes

### test_showroom_chrome.lua (18)

- a5: the window's title bar stands at title.height
- R4-ST4: title.bg is one layer, the bar's, and stays one through a skin switch
- R5-RV: the showroom's title bar, title and close sit on S.Band in every skin
- R5-WIN: the confirm popup's one band carries its question on its middle, in every skin
- R5-WIN: the showroom's body sits 6 px in from its title bar and footer, as LootHistory's content
- SR-ST: every showroom title-bar control shows a tooltip in gtip.title, in every skin
- SR-ST: the showroom's close X rests in icon.tint and lights close.hot, in Ka0s Default and every skin
- AD-89-ST: the showroom's footer is W.Footer, FOOTER.HEIGHT tall, the skin worn on its left line
- AD-89-ST: the body ends FOOTER.HEIGHT plus its 6 px gap above the window's bottom edge
- AD-89-ST: with no library widgets the footer is a bare frame of the same height and line
- AD-89-ST: the facade's Footer band is on show as a specimen in the Window chrome section
- AD-86-ST: the showroom's marks are W.HeaderButtons', settings beside the close
- ST-HB: the showroom's own title strip carries no extras and no badge
- AD-86-ST: the settings mark sits on S.Band's middle with the close, in every skin
- AD-86-ST: the settings mark opens this addon's settings, and the showroom stays shown
- AD-86-ST: the settings mark says Open settings, rests in icon.tint and lights text.link, in every skin
- AD-86-ST: with no library widgets the close alone, on the bar's right
- showroom: the title bar reads Skin Tester · Skin showroom, never the Ka0s brand

### test_showroom_coverage.lua (6)

- showroom: every lib.VOCAB name is shown
- showroom: every section is built and none is empty
- showroom: the tabs sample moves its selection on a click
- showroom: the sections build without the library's widgets
- showroom: the slider sample is visible under Ka0s Default
- showroom: the slider sample's parts start in the worn skin's slider tokens

### test_showroom_savebox.lua (3)

- save box: the Controls section shows one in each of its four states, wearing the skin
- save box: the just saved sample stays green while on screen, and rests out of sight
- save box: a library without one leaves a label in each cell and the section whole

### test_showroom_samples.lua (9)

- SKT-15: the Card sample is a text card, never a figure over its label
- SKT-15: the figure box is the skin's own Card, its label over a larger figure
- SKT-15: the figure box reads text.muted and text.highlight, in every skin
- TS-1: the folded title bars show TEST MODE and SIM through the library's own fold
- TS-1: each word is in the title's font and its strip's color, in every skin
- TS-1: a library with no fold leaves the section building, without the samples
- TS-2: the block tooltip draws a separator, its title, a line per role and the key hint
- TS-2: a hover after a skin change draws the new skin's colors, and leaving hides it
- TS-2: a library with no tooltip block leaves the section building, without the sample

### test_showroom_dropdowns.lua (10)

- controls: the library's dropdown row is drawn, sized, labeled and in its cell
- controls: AceGUI's Dropdown is in its cell and follows the Scope's panel half, live
- controls: the media pickers are the library's types, painted and handed back like the Dropdown
- controls: the media pickers come from the library's public maker, lazy (LKST-17)
- controls: no showroom module reaches the Options library's internal media members
- controls: a media picker this client lacks is the plain Dropdown, and says so
- controls: each media picker reads a real key, and no other media kind has a cell
- controls: the Blizzard dropdown drops the template's art and wears the skin
- controls: the Blizzard dropdown's menu offers both choices and marks the pick
- controls: a client without the Blizzard template shows a label in its cell

### test_showroom_values.lua (18)

- values: every getter is displayed
- values: every sem token has a line
- values: a skin change redraws them
- values: the two token categories each have a heading, in the heading role
- values: every quality tier in the schema has a line, poor to legendary
- values: each tier line wears its own color, and follows a skin change
- values: a tier the skin leaves unset reads none, with no swatch
- values: the tooltip colors category lists every gtip.* token, gtip.footer included
- values: gtip.footer is Ka0s Default's 0.6 gray and follows gtip.muted under Obsidian
- values: the art tokens read the client's art under Ka0s Default and a color under Obsidian
- values: FontFlags shows From skin on a HUD and in a window, and a picked flag winning
- values: HudFontSize shows a stored 12 and 24 scaled by the worn skin's HUD size
- values: without the skin engine FontFlags and HudFontSize still answer what SetFont takes
- values: BarBorder defers to the stored three under None and a real style wins
- values: without the skin engine BarBorder answers the stored three
- values: the GetFont line draws in text.body, at 14 px, under the window's From skin flags (SD-SK-ST.3)
- values: the text colors group lists every text.* token in the schema
- values: each text color line wears its own color, and follows a skin change

### test_showroom_textures.lua (8)

- textures: the section is built with three bars, five rows and five segments
- textures: the status bars wear the accent, good and bad colors, in the bar texture
- textures: the chart rows and stacked segments wear the series colors
- textures: every label names the texture key in effect
- textures: a skin switch recolors the bars and relabels them
- textures: a texture override repaints every fill and relabels it, live
- textures: the section builds without the skin engine
- textures: Ka0s Default draws its own Ka0s Default bar, shipped in the vendored copy

### test_showroom_owner.lua (11)

- addon surfaces: the section is built, and every sample went through the wrapper
- addon surfaces: the owner tokens resolve: default, a skin's own entry, else the follow
- addon surfaces: the owner token line wears st.note, and follows a skin switch
- addon surfaces: the danger button paints its fill, edge and label from the named tokens
- addon surfaces: the caution callout paints its fill, edge and title from the named tokens
- addon surfaces: the TreeGroup follows the Scope's settings-panel half, live
- addon surfaces: the TreeGroup keeps its 120 height and shows a page (R4-ST2)
- overlays: the IconBorder sample draws a 1 px edge in icon.outline, in every skin
- addon surfaces: the settings-style window wears Ka0s Default under Ka0s Default
- addon surfaces: the settings-style window follows a skin switch and stays skinned back on Ka0s Default
- R5-WIN: the settings-style window's title and close sit on S.Band in every skin

### test_showroom_fonts.lua (16)

- fonts: the section is built, one face line per skin, in the library's order
- fonts: each line names its skin's body and title faces, the new faces among them
- fonts: the lines draw in each face at its size, under this addon's Font outline
- fonts: with Ignore fonts ticked the face lines draw window text's stock flags, as the mode line says
- fonts: the outline line follows the Font outline and says Ignore fonts wins
- fonts: Measure gives every skin a width per role and Ka0s Default a ratio of 1
- fonts: the widths are measured once per font set, not on every skin change (LKST-4)
- fonts: /st widths always measures afresh, whatever the cache holds (LKST-4)
- fonts: /st widths writes its report to the debug console, with one chat pointer
- fonts: /st widths without the skin engine answers in chat and writes no report
- fonts: /st widths without LibKa0s-DebugLog streams the report to chat, with no pointer
- fonts: a face the client cannot resolve reads unmeasured, and nothing raises
- fonts: a face the client refuses reads unmeasured, never the previous face's width
- fonts: /st widths is refused while the addon is disabled
- fonts: without the skin engine the section builds and the probe says why
- fonts: each skin's body and title lines draw in the worn skin's text.body and text.heading (SD-SK-ST.1)

### test_showroom_hud.lua (12)

- hud: the section is built, one line per skin, in the library's order
- hud: each skin's line names that skin's own HUD face, all nine of them
- hud: each skin's line is drawn in its face, at its hud.fontSize, under its hud.outline
- hud: the worn line follows the skin worn, through BarStyle
- hud: under Ignore fonts the worn line takes the host's own face, and the skin lines keep theirs
- hud: the v1.85.0 samples redraw on a skin change, through the drawing setters
- hud: HudShadow reads as its three answers, and both primitives are shown
- hud: a skin change redraws each string's font object, the shadow behind the cache included
- hud: BarGloss shows under a skin with gloss and only there
- overlays: S.Mark tints its marks and the MarkText line is written again
- overlays: the hot row shows rest, hot, heading and the row washes, in every skin
- hud: each skin's line draws in the worn skin's HudTextColor, its face its own skin's (SD-SK-ST.2)

### test_showroom_widgets.lua (33)

- widgets: the section is built with every sample
- widgets: the drag handle specimen wears the library's default marks, ? and settings, no X
- widgets: the drag handle's tooltip draws gtip.title, gtip.value and gtip.footer, per skin
- widgets: the chart sample fills the area under its first series (#70)
- widgets: the drag handle, chart and autocomplete are owned by this addon, off the panel
- widgets: the resize grip is the client's art under Ka0s Default and icon.grip under Obsidian
- widgets: a dragged resize grip leaves the box on its cell, at its new size
- widgets: closing the showroom forgets a drag, and ends one under way
- widgets: the drawer and nav hover art is the client's under Ka0s Default and list.hoverArt under Glass
- widgets: S.HoverArt's sample is the client's art under Ka0s Default and list.hoverArt under Glass
- widgets: the chart's tick labels and the autocomplete rows are in this addon's body face
- widgets: Ignore fonts gives the chart's tick labels and the autocomplete rows their template face
- widgets: Ignore settings panel leaves the section skinned (a window, decision D-01)
- widgets: the copy window opens owned by this addon
- widgets: the console button opens the debug console
- widgets: the picker button shows the skin picker on a profile that has closed it
- widgets: the picker button does nothing in combat
- widgets: the cascade sample hands W.ContextMenu a plain, a disabled, a radio submenu, a multi group and a nested submenu
- widgets: the cascade draws the arrow, the tick column and a child level beside its row, the parent kept
- widgets: the cascade's picks change only the sample's own state
- widgets: the cascade closes when the showroom hides and when the skin changes
- widgets: the section's captioned cells, each one a declared skin surface
- widgets: the toast row is a library preview row on its own cell, every part drawn
- widgets: the toast row repaints on a skin change
- widgets: the toast row is released when the showroom hides and taken again when it shows
- widgets: without libs/LibKa0s/FeedPreview.lua the toast cell stays empty and nothing raises
- widgets: without libs/LibKa0s/Feed.lua the toast cell stays empty and nothing raises
- widgets: the header strip is the library's, with a badged, a token-badged, a cropped and a hidden mark
- widgets: the header strip's badges follow the skin, the art on them in win.bg
- widgets: the eye mark shows and hides the hidden mark, and the strip re-lays
- MIN-ST: the header strip's minimize specimen flips between its two faces, under every skin
- widgets: under WidgetsHeader 2 the header strip cell stays empty
- widgets: without the library's WidgetsHeader the header strip cell stays empty and nothing raises

### test_showroom_fold.lua (16)

- fold characterization: the showroom opens at its fixed 960 x 640, body and footer shown
- fold characterization: the showroom has no resize grip (a fixed size)
- fold characterization: opening, closing and reopening write no place; only a drag does
- MIN-ST: the title strip carries the stock minimize mark inward of settings, expanded face
- MIN-ST: a click folds the window to its title bar and a second expands it
- MIN-ST: the folded state is the profile's: kept across a hide, read at the next open, per profile
- MIN-ST: a profile stored before the fold (no key) opens expanded; a stored true opens folded
- MIN-ST: `/st set minimized` and Reset all settings reach the fold through the schema seam
- MIN-ST: a fold never writes the saved place or size
- MIN-ST: folding pins the window by its top-left, so the title bar does not move
- MIN-ST: a drag while folded saves the top-left, which no height moves
- MIN-ST: the fold has no grip to hide and no secure flag; a scale change keeps it folded
- MIN-ST: no secure children, so the showroom folds and expands in combat with no refusal
- MIN-ST: a skin change while folded repaints the bar and leaves the window folded
- MIN-ST: Reset position while folded centers the expanded window's place and stays folded
- MIN-ST: a Widgets without Fold builds the showroom with no mark and no fold, as before

### test_showroom_fade.lua (13)

- fade: the General page carries the Window tab's library rows, in order
- window tab: Tool window scale is the fourth row, 0.5 to 2, default 1
- window tab: a new Tool window scale reaches the open debug console at once
- window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale
- window tab: a composed row's tooltip says its default once
- fade: a new profile stores the fade on, 0.2 s in and 0.2 s out
- fade: the fader reads this addon's profile, so a setting write takes at once
- fade: the showroom fades in on show and ends at its Master opacity
- fade: the showroom fades out on hide, reads hidden at once and keeps its opacity after
- fade: a second toggle during the fade-out reverses it rather than hiding again
- fade: a duration of 0 shows and hides the showroom at once
- fade: with the fade off the showroom shows and hides at once
- fade: an opacity change while shown is the fader's resting alpha, kept through the next fade

### test_showroom_stepped.lua (16)

- stepped open: without C_Timer.NewTimer every section builds in the open (the degradation)
- stepped open: the first open builds the first view's sections and leaves the rest pending
- stepped open: a pending section shows its title and the library's loading state
- stepped open: the stepper builds one section a frame until all are built, then stops
- stepped open: the content height grows to the built sections' sum as they land
- stepped open: a stand-down cancels the build; the next open goes on from where it stopped
- stepped open: the open writes one TIMING line through the debug console's open timer
- cull: after the open only the sections in the view are shown; the rest are hidden
- cull: scrolling to the end shows the last section and hides the first
- cull: a section holder is shown or hidden only when its state changes
- cull: a section's redraw is owed while it is out of view and runs as it scrolls in
- cull: R.SetCull(false) shows every section; on again culls to the view
- stepped open: a hide cancels the build; the next open goes on from where it stopped
- stepped open: Escape cancels the build too; the next open goes on from where it stopped
- stepped open: hiding the whole interface does not stop the build of an open showroom
- cull: the shared menu closes at the skin change, never later as Library widgets scrolls in

### test_perf_buckets.lua (4)

- perf buckets: with a capture recording, the first Show notes `build` once
- perf buckets: with the window shown, each skin change notes `repaint` once, sections inside
- perf buckets: no showroom section listens on OnLooksChanged around the bracket
- perf buckets: with capture off, neither bucket is noted

### test_menu_selected.lua (4)

- menu selected: the Controls dropdown's selected row stands off its plain row under every skin
- menu selected: the Selector's Source dropdown marks the applied source apart under every skin
- menu selected: the cascade's ticked rows paint selected, not a tick beside plain text
- menu selected: the selected row is Ka0s Default's gold in every skin, WoW Forever's included

### test_sample_names.lua (4)

- sample names: the matcher finds a hand-copied name and realm, and passes English and code names
- sample names: no Sample*/Mock* name literal lives outside tests/, libs/ and the frozen bundles
- sample names: the opened showroom, its Test mode and SIM strips included, never draws the real name
- sample names: the real-name guard sees a planted name in this harness

### test_skin_media.lua (9)

- media: a fresh profile stores the skin's own font and texture, and the picker unseen
- media: the write seam's fourth argument writes both keys, false as the empty string
- media: another addon's copy reaches the store through WriteChoice
- media: a row's write applies its own half live
- media: the stored overrides are applied at load
- media: a profile switch applies the incoming profile's overrides, and back
- media: a profile reset clears the overrides
- media: Ignore fonts wins over a font override
- media: without the skin engine the apply is a quiet no-op

### test_skin_outline.lua (9)

- outline: a fresh profile stores HUD text only, the library's default
- outline: the schema row offers the library's three modes, in its order
- outline: the write seam stores media.outline, and leaves it alone when it is nil
- outline: another addon's copy reaches the store through WriteChoice
- outline: the row's write applies the mode live
- outline: /st set refuses a mode the library does not know
- outline: the stored mode is applied at load
- outline: a profile switch applies the incoming profile's mode, and back
- outline: without the skin engine the apply is a quiet no-op

### test_skin_verb.lua (7)

- skin verb: the row sits right after config, with the library's help words
- skin verb: /st skin shows the picker on a profile that has closed it
- skin verb: NS.RunSkinVerb hands O.SkinVerb this addon's first-run spec
- skin verb: in combat every call prints the library's gray line and shows nothing
- skin verb: refused while the addon is disabled, and no picker shows
- skin verb: without LibKa0s the verb prints the library-absent line
- skin verb: the showroom's Show the picker goes through O.SkinVerb

### test_skin_picker.lua (34)

- picker: a fresh profile shows it once the addon is enabled
- picker: not before login
- picker: the spec names this owner's seams, the General page's Skin tab and the eye
- picker: closing it marks the profile, and the next login does not show it
- picker: the eye closes the showroom the picker opened and leaves the picker up
- picker: the gear saves the pick, opens the General page itself, and marks the profile
- picker: a pick previews: the skin moves live, the profile keeps its own and is not marked
- picker: Apply saves the pick through the schema runtime and marks the profile
- picker: the close control puts the old skin back, writes nothing, and marks the profile
- picker: the title is "Choose a skin" and the owner line names this addon
- picker: not while the addon is disabled
- picker: a login in combat skips it, and the next trigger shows it
- picker: a profile reset shows it again
- picker: a new profile shows it; one that closed it does not
- picker: /st disable hides it, and the profile stays unseen
- picker: a switch to a disabled profile hides it, and neither profile is marked
- picker: a switch to a profile that closed it hides it, and writes nothing
- picker: a switch to a seen profile under a pending preview wears that profile's skin
- picker: a switch to an unseen profile under a pending preview opens afresh on it
- picker: Apply after a switch under a pending preview writes nothing the dropdown did not show
- picker: a profile copy under a pending preview wears the copied skin
- picker: behind another Ka0s addon's picker it queues, and shows when that one closes
- picker: a stand-down while queued takes it out unseen, and nothing shows after
- picker: another addon's Apply to all marks this profile seen and gives it the skin
- picker: this addon's Apply to all saves here and gives the other addon the skin
- picker: Apply to all is hidden while this addon is the only skin owner
- picker: a skin General -> Skin stores under a pending preview stays on the close
- picker: a skin /st set stores under a pending preview stays on the close
- picker: another addon's picker closed in combat does not bring this one up until combat ends
- picker: a stand-down while it waits out combat leaves nothing to show after
- picker idle: OnEnable shows no picker and builds no showroom; the picker is queued
- picker idle: the idle moment after PLAYER_ENTERING_WORLD shows it and opens the showroom
- picker idle: a returning player's login queues nothing
- picker idle: an addon disabled before the idle moment shows nothing then

### test_skin_picker_preview.lua (14)

- picker preview: the spec passes spec.preview in window mode, and no one-shot onPreview
- picker preview: enter, exit and the reads go through the showroom's own seam
- picker preview: the first-run picker with the showroom closed opens it, the eye lit
- picker preview: the eye closes the showroom and opens it again, the picker staying up
- picker preview: the close control closes the showroom the picker opened
- picker preview: Escape closes the showroom the picker opened
- picker preview: Apply closes the showroom the picker opened
- picker preview: the gear closes the showroom the picker opened
- picker preview: HideSkinPicker closes the showroom the picker opened
- picker preview: the stand-down closes the showroom the picker opened
- picker preview: a showroom already open is left open, and the close does not hide it
- picker preview: an eye that closed a showroom open at the start opens it again on close
- picker preview: a showroom the player closes while the picker is up stays closed
- picker preview: over a folded profile the showroom opens folded, the eye lit, and the close leaves it closed and still folded

### test_panel.lua (40)

- panel: OnEnable registers the parent category and the General subcategory
- panel: the parent category is added to the AddOns list
- panel: Register is idempotent — a second call registers nothing more
- panel: a registration taken in combat is parked and lands at PLAYER_REGEN_ENABLED, with no second host call
- panel: a login taken in combat is parked and lands at combat end, with no second registration
- panel: registration validates the schema
- panel: both panels start hidden
- panel: registration creates no AceGUI widgets
- panel: OnShow itself builds nothing; the deferred hop does
- panel: the build is one-shot across repeated shows
- panel: two OnShows before the hop runs still build only once
- panel: the Defaults button is built lazily, on the General page only
- panel: the reset dialog is not registered before it is needed (taint)
- panel: the Debug console renders as an ordinary Master controls checkbox
- panel: ticking Debug console shows the window without touching db.profile
- panel: unticking Debug console hides the window
- panel: opening the console while General is OPEN moves the checkbox
- panel: re-opening General re-syncs the Debug console checkbox
- panel: a re-render REPLACES the refresher list rather than growing it
- panel: the scroll container is patched to always show its scrollbar
- panel: the patch is one-shot per widget
- panel: releasing the widget restores AceGUI's stock behavior
- panel: the landing page lists one row per slash command
- panel: the landing page shows the TOC Notes line
- panel: the landing page renders the Slash Commands heading and the logo
- panel: the landing logo path is built from the folder this copy loaded from
- panel: the landing page adds logo, notes, heading and command rows in that order
- panel: a dirty landing page re-renders in place instead of stacking a second copy
- panel: the landing page is drawn by the library's BuildLandingPage, logo and commands
- panel: the header Defaults tooltip is the library's Reset all settings wording (WHA-L12)
- panel: General's strip is Master controls, Window, Skin, then Keybindings
- panel: Master controls holds only the rows this addon has state for
- panel: the scale slider commits on release, through the write seam
- panel: unticking Enable stands the addon down through the row's onChange
- panel: Defaults raises the confirmation, and confirming restores the profile
- panel: in combat, Defaults and Reset all settings raise no confirmation
- panel: a confirmation accepted after combat starts writes nothing
- panel: /st resetall's confirmation keeps the slash verb's own rule in combat
- panel: Reset position forgets the saved point and centers the showroom
- panel: the Skin tab is the library's, for this owner, and a pick lands in the profile

### test_profiles.lua (19)

- profiles: the page registers this db's AceDBOptions table, as the LAST subcategory
- profiles: the page has no Defaults button
- profiles: without any one of the three libraries the page opts out
- profiles: nothing is built until the page is first shown, then the dialog fills a SHOWN container
- profiles: a switch made elsewhere re-draws an OPEN Profiles page into the same container
- profiles: a switch while the page is HIDDEN re-draws it on its next show
- profiles: a page first shown in combat draws nothing, then draws once at combat end
- profiles: a switch logs ONE [Profile] line naming the incoming profile (debug-logging-§10)
- profiles: a switch, a copy and a reset each forget the settings pages' unsaved text
- profiles: switching to a disabled profile stands the addon down, and back brings it up
- profiles: the Reset all settings tooltip says it is Profiles -> Reset Profile
- profiles: ONE named veto keeps the Profiles page and every profile row out of the reset walk
- profiles: /st resetall resets the active profile and leaves the list and the other profile alone
- profile verb: bare `/st profile` lists the profiles, the current one marked
- profile verb: `/st profile <name>` switches to an existing profile and runs the handler
- profile verb: an unknown name is refused, and no profile is created
- profile verb: surrounding quotes are stripped, case and inner spaces kept
- profile verb: a switch in combat is refused and nothing moves
- profiles: the page hands the group to the skin after AceConfigDialog fills it

### test_diagnostics.lua (12)

- diagnostics: identity names schema, profile, enabled, stood-down and the holds
- diagnostics: the always rows print at default, and a changed row prints with its default
- diagnostics: the skin section names the engine, the stored and applied skin, and the skins
- diagnostics: the showroom section reads the window and never builds it
- diagnostics: the timing section lists the showroom's timed open (performance-§13)
- diagnostics: the long-frame watch is asked for at setup, and arms only with logging on
- diagnostics: the report reads and never acts: no registration, hold, timer or save
- diagnostics: a raising section costs exactly one line, and the report still ends
- diagnostics: an over-cap report ends `truncated`, then the end marker
- diagnostics: with logging off, the enable ack then one localized chat line
- diagnostics: with logging already on, exactly one chat line
- diagnostics: without LibKa0s-DebugLog both forms print the library-absent line, writing nothing

### test_launcher.lua (36)

- launcher: it registers at login, and the broker object IS the minimap button's
- launcher: the object is a launcher, named for the FOLDER, wearing this addon's logo
- launcher: the label is the BRAND NAME in plain text (launcher-§1)
- launcher: the label is NOT wired to the TOC Title
- launcher: the name is the FOLDER this copy loaded from, not a hand-typed literal
- launcher: Register is idempotent -- a second call builds no second button
- launcher: the icon file exists and is an uncompressed 32-bit TGA
- launcher: the TOC's IconTexture is the same file the object wears
- launcher: LEFT-click opens the settings panel, and never the showroom
- launcher: LEFT-click opens the panel while disabled too, with no refusal line
- launcher: RIGHT-click opens a menu titled with the label, with its two entries in order
- launcher: the Enabled entry runs the /st disable|enable body, ack and all
- launcher: the Show window entry toggles the showroom through NS.Showroom.Toggle
- launcher: Bindings.xml carries one CLICK binding on the toggle button, no default, no Lua
- launcher: the binding button is plain, named, hidden and registered for the down edge
- launcher: the binding labels are the brand and the localized action
- launcher: a key press runs the Show window handler, once per press
- launcher: while disabled only Enabled is live; the rest are grayed and call nothing
- launcher: with no MenuUtil the right click falls back to the settings panel
- launcher: the descriptor passes the two pairs to the verbs' seams, and no retired field
- launcher: the tooltip reads title and status, then the two click hints
- launcher: while disabled the tooltip still draws, with the same two click hints
- launcher: the tooltip's version is the TOC's, not the in-code constant
- launcher: there is no host tooltip hook, and the retired label's locale row is gone
- launcher: the Minimap button row is stored, global, and LibDBIcon's OWN hide key
- launcher: the row's get/set invert, and the button follows immediately
- launcher: the row's CLI path reads in its own sense
- launcher: a legacy store with hide = true reads not-shown, and nothing moves
- launcher: a button the player hid survives Reset all settings (options-ui-§12)
- launcher: a button the player hid survives the General page's Defaults button
- launcher: a button the player hid survives the Master controls reset button
- launcher: LibDBIcon's own writes into the table are not disturbed
- launcher: an install with neither broker library loads, and says so once
- launcher: with no LibDBIcon the broker plugin still registers
- launcher: the row still stores with no broker library at all
- launcher: with LibKa0s absent the seam answers honestly and the store still moves

### test_launcher_skin_entry.lua (1)

- launcher descriptor passes openSkinPicker, which runs the skin verb

### test_keybinds.lua (9)

- keybinds: Bindings.xml files every binding in the addon's own category, labeled, brand-titled
- keybinds: NS.BINDINGS is the one table, Show window first, each with a localized tooltip
- keybinds: the General strip ENDS in Keybindings, after Window and Appearance
- keybinds: the tab's rows are NS.BINDINGS in order, labeled with the BINDING_NAME_ text
- keybinds: a key bound through the tab is the client's key (GetBindingKey), saved to the set in force
- keybinds: a key set on the client's page shows in the tab after UPDATE_BINDINGS
- keybinds: a second key, set on the client's page, reads '<key> +1' on the one key button
- keybinds: in combat the tab refuses, and no binding is written or saved
- RV124A-ST: the suites hand Kit.keybindThroughTab their mock, never the kit's private field

### test_lifecycle.lua (19)

- lifecycle: the addon exposes no public global (WhatGroup WG-01)
- lifecycle: NS IS the addon object (AceAddon mixes into the namespace)
- lifecycle: earlier files' fields survive NewAddon
- lifecycle: the shared chat prefix is the cyan [ST] tag
- lifecycle: NS.Print, LibKa0sSkinTester._print and NS.Util.print are one seam
- lifecycle: debug state is session-only and starts off
- lifecycle: OnInitialize builds the db from the schema defaults
- lifecycle: OnInitialize registers both slash verbs
- lifecycle: no events are registered before OnEnable
- lifecycle: InitSummary reflects live runtime state
- lifecycle: InitSummary is safe before the db exists
- lifecycle: /st config opens the parent settings category
- lifecycle: /st config is refused during combat (options-ui-§2)
- lifecycle: a login taken in combat registers the panel at combat end
- lifecycle: /st reset <path> resets one setting, with no confirmation
- lifecycle: a bare /st reset explains the change rather than resetting or erroring
- lifecycle: a bare /st reset names the page whose Defaults button resets everything
- lifecycle: /st resetall asks for confirmation rather than resetting outright
- lifecycle: /st resetall and the Defaults button share one OnAccept body

### test_debuglog.lua (37)

- debuglog: FONT_MONO points at the library payload's JetBrains Mono TTF
- debuglog: the console renders in the vendored TTF when the client can fetch it
- debuglog: FormatPlain wraps the tag in brackets, single-space separators
- debuglog: FormatPlain tolerates a nil tag
- debuglog: FormatColored colors timestamp + tag; pipe and content default
- debuglog: /st debug on enables session state
- debuglog: /st debug off disables session state
- debuglog: /st debug (no arg) toggles the window, not the state
- debuglog: header toggle click flips debug state
- debuglog: enabling writes a '[Debug] logging enabled' console line
- debuglog: enabling debug appends the [Init] session summary after the bracket (debug-logging-§5)
- debuglog: [Init] fires only on enable, not on disable (debug-logging-§5)
- debuglog: disabling still appends a '[Debug] logging disabled' line
- debuglog: NS.Debug survives an unsafe format arg without raising (WhatGroup WG-22)
- debuglog: NS.Debug is a no-op (no console write) when debug is off
- debuglog: debug-logging-§11 scrollbar + line-counter sync is a safe no-op under the mock
- debuglog: settings change logs one [Set] line at the write seam (debug-logging-§10)
- debuglog: RestoreAllDefaults logs one [Set] reset profile line counting the rows it changed (debug-logging-§10)
- debuglog: RestoreAllDefaults on a pristine profile counts 0 rows (debug-logging-§10)
- debuglog: a profile reset from outside the helper is logged once, without a count (debug-logging-§10)
- debuglog: the library's page reset is one [Set] line counting the rows it changed (debug-logging-§10)
- debuglog: an all-default page reset logs 0 rows, not a line per row (debug-logging-§10)
- debuglog: the bulk bracket adds no line when the act reset the profile (debug-logging-§10)
- debuglog: a nested bracket logs once, at the outermost close, with the summed tally (debug-logging-§10)
- debuglog: a nested bracket that reset the profile silences the outer line (debug-logging-§10)
- debuglog: a bracket that closes on an error still logs its tally and unmutes (debug-logging-§10)
- debuglog: a write that raises inside a bracket is not counted (debug-logging-§10)
- debuglog: a profile reset that raises logs one marked line and re-raises (debug-logging-§10)
- debuglog: a profile reset that raises leaves no count for a later reset (debug-logging-§10)
- debuglog: a profile reset inside an open bracket silences the bracket (debug-logging-§10)
- debuglog: a profile copy logs one [Set] copied line naming the source (debug-logging-§10)
- debuglog: InitSummary leads with the debug-logging-§5 identity fields, then runtime state
- debuglog: enable ack is color-coded green/red matching the header (debug-logging-§5)
- debuglog: pin — standing down logs one [Lifecycle] line naming the holds, the library's
- debuglog: pin — standing back up logs the library's [Lifecycle] stood-up line, once
- debuglog: a caught error logged while debug was off is still logged once it is on
- debuglog: neither the console nor its copy window draws a line under its title (R4-SEP)

### test_debug_showroom.lua (17)

- debug off: a profile switch turns no name into text (DC-1)
- debug off: the showroom's first open hands its timer no text (DC-1)
- debug off: the stepped build's forwarder turns nothing into text (DC-1)
- debug: a refused open names its reason, one line each (DC-2)
- debug: a `/st show` the dispatcher refuses gets no second line (DC-2)
- debug: a section that failed with logging off is said once logging is on, once (DC-4)
- debug: with logging on a failed section writes its line as it fails (DC-4)
- debug: the report names a failed section, and the window's caption points at it (DC-4)
- debug: the report has no failed-sections line when none failed (DC-4)
- debug: a redraw names the skin worn (DC-5)
- debug: a change under a closed window is one held line, and the open flushes it (DC-5)
- debug: Escape leaves its own line, and every other close keeps its one (DC-7)
- debug: a close that fades out is one line, and Escape during the fade adds none (DC-7)
- debug: a pick that changed the skin writes no [Selector] line; one that did not writes one (DC-10)
- debug: a template this client lacks is named once, held until logging is on (DC-11)
- debug: a client without AceGUI is one line, not one a sample (DC-11)
- debug: a client with everything names nothing missing (DC-11)

### test_debug_skin.lua (15)

- debug: EllesmereUI chosen and not painting names what is missing, once (DC-3)
- debug: the report says why EllesmereUI does not paint, and only under that source (DC-3)
- debug: the report asks for no reload while EllesmereUI has painted (DC-3)
- debug: a stored skin no library carries names the skin worn instead (DC-3)
- debug: a font or texture that is not installed is named, in the log and the report (DC-3)
- debug: a skin change that waits for a reload says so (DC-3)
- debug: the library's own skin lines reach the log, held until logging is on (DC-3)
- debug off: the skin's checks read nothing and build nothing (DC-3)
- debug: the picker says it was shown, by which route, and that the addon took it down (DC-6)
- debug: a picker that does not show says why (DC-6)
- debug: a picker behind another addon's says it is queued, and that it was taken out (DC-6)
- debug: the player's own close is not the addon's (DC-6)
- debug: /st owned by another addon is held for the log and named in the report (DC-8)
- debug: a bare /st reset and a client with no settings page name their refusal (DC-8)
- debug: a font or texture set back to the skin's own reads in words (DC-9)

### test_library_lines.lua (8)

- library lines: an unknown verb writes the library's [Cmd] refusal, once
- library lines: a feature verb refused by the disabled gate is one [Cmd] line
- library lines: a set the parser refuses writes one [Cmd] line naming the path
- library lines: a profile switch refused in combat writes one [Cmd] line
- library lines: a registration parked in combat logs the park and the flush, once each
- library lines: the launcher's registration lands the first time logging is turned on
- library lines: the login migration's [Migrate] line lands the first time logging is turned on
- library lines: a caught error logged once is logged again after a Clear

### test_docmap.lua (1)

- docmap: every Tier 2 row agrees with what docs/ holds

### test_lintconfig.lua (6)

- lintconfig: .luacheckrc sets no top-level ignore
- lintconfig: .luacheckrc switches no warning class off wholesale
- lintconfig: every files[...] ignore is narrowed to a file or a name
- lint: exclude_files carries the template's frozen stores
- lint: read_globals grants no removed or unread global
- lintconfig: no source file carries a bare inline luacheck ignore

### test_doc_structure.lua (9)

- docs/ARCHITECTURE.md carries the ten sections documentation-§3 names
- every mandated hub section that has a topic doc has spilled into it
- every anchor pointing into docs/ARCHITECTURE.md resolves to a heading
- the player-facing history has the ONE home documentation-§1 allows, and no second
- README.md's top-level sections are the ones documentation-§1 names, in its order
- README.md's Reporting a bug section is the standard's text with /st, and links nowhere
- the README's settings table is page-granular, not per-tab
- every settings tab the README sends a player to exists in the schema
- docs/smoke-tests.md carries a non-English-client section

### test_register.lua (1)

- every evidence id the register cites is assigned by its bundle in docs/audits/ or docs/reviews/

### test_disabled.lua (25)

- disabled 1: enabled, the addon holds NO registration, and that is pinned
- disabled 1: the baseline snapshots T_on and F_on, and F_on holds both of the addon's windows
- disabled 3: the registration set stays empty, by count and by name
- disabled 3: the write seam is the route — the checkbox and the verb reach the same latch
- disabled 4: no timer, ticker or OnUpdate survives, and none is armed afterwards
- disabled 5: the showroom is hidden, and every route back to the screen refuses
- disabled 5: every frame in F_on is hidden after the stand-down, the skin picker included
- disabled 6: combat edges and a skin change write nothing, say nothing, show nothing
- disabled 7: every reserved verb answers normally, and the bare /st opens the panel
- disabled 7: every verb in COMMANDS gives its normal answer or exactly one refusal line
- disabled 7: the feature verb answers exactly one refusal line by hold, and writes nothing
- disabled 7: under the perf hold every feature verb answers the capture line and does nothing else
- disabled 7: the routes past the dispatcher refuse under the perf hold too
- disabled 7: a profile switch during a capture does not bring the first-run picker up
- disabled 8: left-click opens the panel; right-click's menu grays Show window
- disabled 8: the Show window key press refuses by hold: the disabled line, then the perf line
- disabled 8: under the perf hold alone the launcher still reads Enabled, as the panel does
- disabled 8: with LibKa0s absent the button still exists and a press refuses on the stub's line
- disabled 9: re-enabling restores the (empty) registration set and reopens nothing
- disabled 9: a setting changed WHILE DISABLED is what the rebuild reflects
- disabled 10: releasing the perf hold does NOT resurrect an addon `disabled` still holds down
- disabled 10: the other order — disabled first, perf released last
- disabled 10: the latch persists nothing
- disabled: the chat command, the db, the launcher and the skin owner all survive
- disabled: a profile switch that flips `enabled` is re-evaluated, both ways

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_prose.lua (16)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_skin_switch.lua (265)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: the window's shell changes
- skin switch: the window's shell changes with the Scope ignored
- skin switch: the title bar changes
- skin switch: the title bar changes with the Scope ignored
- skin switch: the footer changes
- skin switch: the footer changes with the Scope ignored
- skin switch: the scroll bar changes
- skin switch: the scroll bar changes with the Scope ignored
- skin switch: the skin selector changes
- skin switch: the skin selector changes with the Scope ignored
- skin switch: chrome: the title changes
- skin switch: chrome: the title changes with the Scope ignored
- skin switch: chrome: Footer (the facade's band, a specimen) changes
- skin switch: chrome: Footer (the facade's band, a specimen) changes with the Scope ignored
- skin switch: chrome: Shell, Band, Header, TitleBar, CloseButton, W.Footer changes
- skin switch: chrome: Shell, Band, Header, TitleBar, CloseButton, W.Footer changes with the Scope ignored
- skin switch: chrome: Tab x3 + SetTabSelection (click one) changes
- skin switch: chrome: Tab x3 + SetTabSelection (click one) changes with the Scope ignored
- skin switch: controls: the title changes
- skin switch: controls: the title changes with the Scope ignored
- skin switch: controls: Button changes
- skin switch: controls: Button changes with the Scope ignored
- skin switch: controls: Button (disabled) changes
- skin switch: controls: Button (disabled) changes with the Scope ignored
- skin switch: controls: Button (primary) changes
- skin switch: controls: Button (primary) changes with the Scope ignored
- skin switch: controls: Button (primary, disabled) changes
- skin switch: controls: Button (primary, disabled) changes with the Scope ignored
- skin switch: controls: Checkbox (checked) changes
- skin switch: controls: Checkbox (checked) changes with the Scope ignored
- skin switch: controls: Checkbox (unchecked) changes
- skin switch: controls: Checkbox (unchecked) changes with the Scope ignored
- skin switch: controls: Dropdown (click: MenuFrame) changes
- skin switch: controls: Dropdown (click: MenuFrame) changes with the Scope ignored
- skin switch: controls: EditBox (SearchBox, with its hint) changes
- skin switch: controls: EditBox (SearchBox, with its hint) changes with the Scope ignored
- skin switch: controls: EditBox (SearchBox, with text and its clear mark) changes
- skin switch: controls: EditBox (SearchBox, with text and its clear mark) changes with the Scope ignored
- skin switch: controls: PageButton (prev, next) changes
- skin switch: controls: PageButton (prev, next) changes with the Scope ignored
- skin switch: controls: SaveBox (empty) changes
- skin switch: controls: SaveBox (empty) changes with the Scope ignored
- skin switch: controls: SaveBox (just saved) changes
- skin switch: controls: SaveBox (just saved) changes with the Scope ignored
- skin switch: controls: SaveBox (saved) changes
- skin switch: controls: SaveBox (saved) changes with the Scope ignored
- skin switch: controls: SaveBox (unsaved) changes
- skin switch: controls: SaveBox (unsaved) changes with the Scope ignored
- skin switch: controls: Slider changes
- skin switch: controls: Slider changes with the Scope ignored
- skin switch: controls: SquareIcon (crop) + IconBorder changes
- skin switch: controls: SquareIcon (crop) + IconBorder changes with the Scope ignored
- skin switch: controls: StateButtonLabel (off) changes
- skin switch: controls: StateButtonLabel (off) changes with the Scope ignored
- skin switch: controls: StateButtonLabel (on) changes
- skin switch: controls: StateButtonLabel (on) changes with the Scope ignored
- skin switch: controls: WhiteButtonLabel changes
- skin switch: controls: WhiteButtonLabel changes with the Scope ignored
- skin switch: controls: WowStyle1DropdownTemplate (its list: stock) changes
- skin switch: controls: WowStyle1DropdownTemplate (its list: stock) changes with the Scope ignored
- skin switch: lists: the title changes
- skin switch: lists: the title changes with the Scope ignored
- skin switch: lists: ListRow (normal, stripe, hover, selected) changes
- skin switch: lists: ListRow (normal, stripe, hover, selected) changes with the Scope ignored
- skin switch: lists: ScrollBar (track, thumb) changes
- skin switch: lists: ScrollBar (track, thumb) changes with the Scope ignored
- skin switch: lists: SortHeaderBar changes
- skin switch: lists: SortHeaderBar changes with the Scope ignored
- skin switch: text: the title changes
- skin switch: text: the title changes with the Scope ignored
- skin switch: text: Font changes
- skin switch: text: Text (accent) changes
- skin switch: text: Text (accent) changes with the Scope ignored
- skin switch: text: Text (body) changes
- skin switch: text: Text (body) changes with the Scope ignored
- skin switch: text: Text (disabled) changes
- skin switch: text: Text (disabled) changes with the Scope ignored
- skin switch: text: Text (heading) changes
- skin switch: text: Text (heading) changes with the Scope ignored
- skin switch: text: Text (headingAlt) changes
- skin switch: text: Text (headingAlt) changes with the Scope ignored
- skin switch: text: Text (link) changes
- skin switch: text: Text (link) changes with the Scope ignored
- skin switch: text: Text (linkHot) changes
- skin switch: text: Text (linkHot) changes with the Scope ignored
- skin switch: text: Text (muted) changes
- skin switch: text: Text (muted) changes with the Scope ignored
- skin switch: text: Text (title) changes
- skin switch: text: Text (title) changes with the Scope ignored
- skin switch: text: White changes
- skin switch: text: White changes with the Scope ignored
- skin switch: panels: the title changes
- skin switch: panels: the title changes with the Scope ignored
- skin switch: panels: Card changes
- skin switch: panels: Card changes with the Scope ignored
- skin switch: panels: Cover (text) changes
- skin switch: panels: Cover (text) changes with the Scope ignored
- skin switch: panels: Divider changes
- skin switch: panels: Divider changes with the Scope ignored
- skin switch: panels: Drawer (closed) changes
- skin switch: panels: Drawer (closed) changes with the Scope ignored
- skin switch: panels: Drawer (open, set) changes
- skin switch: panels: Drawer (open, set) changes with the Scope ignored
- skin switch: panels: Figure box changes
- skin switch: panels: Figure box changes with the Scope ignored
- skin switch: panels: Inset changes
- skin switch: panels: Inset changes with the Scope ignored
- skin switch: panels: NavItem changes
- skin switch: panels: NavItem changes with the Scope ignored
- skin switch: panels: NavItem (selected) changes
- skin switch: panels: NavItem (selected) changes with the Scope ignored
- skin switch: panels: Panel changes
- skin switch: panels: Panel changes with the Scope ignored
- skin switch: panels: Strip (sim) changes
- skin switch: panels: Strip (sim) changes with the Scope ignored
- skin switch: panels: Strip (test) changes
- skin switch: panels: Strip (test) changes with the Scope ignored
- skin switch: overlays: the title changes
- skin switch: overlays: the title changes with the Scope ignored
- skin switch: overlays: Addon block in a tooltip (hover) changes
- skin switch: overlays: Addon block in a tooltip (hover) changes with the Scope ignored
- skin switch: overlays: ApplyBarFill changes
- skin switch: overlays: ApplyBarFill changes with the Scope ignored
- skin switch: overlays: Confirm popup (Shell, Header + Button) changes
- skin switch: overlays: Confirm popup (Shell, Header + Button) changes with the Scope ignored
- skin switch: overlays: FadeRegions (left) beside stock changes
- skin switch: overlays: FadeRegions (left) beside stock changes with the Scope ignored
- skin switch: overlays: Folded windows in test and sim mode (W.Fold) changes
- skin switch: overlays: Folded windows in test and sim mode (W.Fold) changes with the Scope ignored
- skin switch: overlays: Hot: mark rest, hot; at text.heading, hot; ListRow stripe, hover, both changes
- skin switch: overlays: Hot: mark rest, hot; at text.heading, hot; ListRow stripe, hover, both changes with the Scope ignored
- skin switch: overlays: IconBorder, fromSkin changes
- skin switch: overlays: IconBorder, fromSkin changes with the Scope ignored
- skin switch: overlays: IconText (game icon art, 0.08 crop) changes
- skin switch: overlays: IconText (game icon art, 0.08 crop) changes with the Scope ignored
- skin switch: overlays: Mark (tint, sem.good), MarkText changes
- skin switch: overlays: Mark (tint, sem.good), MarkText changes with the Scope ignored
- skin switch: overlays: MenuFrame changes
- skin switch: overlays: MenuFrame changes with the Scope ignored
- skin switch: overlays: TestStrip (the library's) changes
- skin switch: overlays: TestStrip (the library's) changes with the Scope ignored
- skin switch: overlays: Tooltip (hover) changes
- skin switch: overlays: Tooltip (hover) changes with the Scope ignored
- skin switch: addon: the title changes
- skin switch: addon: the title changes with the Scope ignored
- skin switch: addon: Button, opts.tokens (danger) changes
- skin switch: addon: Button, opts.tokens (danger) changes with the Scope ignored
- skin switch: addon: Card, opts.tokens (caution) changes
- skin switch: addon: Card, opts.tokens (caution) changes with the Scope ignored
- skin switch: addon: Owner token (st.note) changes
- skin switch: addon: Owner token (st.note) changes with the Scope ignored
- skin switch: addon: Shell on SettingsFrameTemplate changes
- skin switch: addon: Shell on SettingsFrameTemplate changes with the Scope ignored
- skin switch: widgets: the title changes
- skin switch: widgets: the title changes with the Scope ignored
- skin switch: widgets: Autocomplete (type "o") changes
- skin switch: widgets: Autocomplete (type "o") changes with the Scope ignored
- skin switch: widgets: ContextMenu cascade (arrow, ticks) changes
- skin switch: widgets: ContextMenu cascade (arrow, ticks) changes with the Scope ignored
- skin switch: widgets: CopyWindow (its grip) changes
- skin switch: widgets: CopyWindow (its grip) changes with the Scope ignored
- skin switch: widgets: DragHandle (hover: gtip.title, gtip.value, gtip.footer) changes
- skin switch: widgets: DragHandle (hover: gtip.title, gtip.value, gtip.footer) changes with the Scope ignored
- skin switch: widgets: Drawer, opts.chevron + opts.hover changes
- skin switch: widgets: Drawer, opts.chevron + opts.hover changes with the Scope ignored
- skin switch: widgets: Feed.PreviewRow (a toast row: HudFont, HudTextColor, BarTexture, GlowColor) changes
- skin switch: widgets: Feed.PreviewRow (a toast row: HudFont, HudTextColor, BarTexture, GlowColor) changes with the Scope ignored
- skin switch: widgets: HeaderButtons (badges: icon.tint, sem.good; a turned crop; a hidden mark) changes
- skin switch: widgets: HeaderButtons (badges: icon.tint, sem.good; a turned crop; a hidden mark) changes with the Scope ignored
- skin switch: widgets: HoverArt (list.hoverArt) changes
- skin switch: widgets: HoverArt (list.hoverArt) changes with the Scope ignored
- skin switch: widgets: LineChart (tick labels: text.disabled, the body face; the first series filled) changes
- skin switch: widgets: LineChart (tick labels: text.disabled, the body face; the first series filled) changes with the Scope ignored
- skin switch: widgets: MakeResizable, opts.owner (icon.grip) changes
- skin switch: widgets: MakeResizable, opts.owner (icon.grip) changes with the Scope ignored
- skin switch: widgets: NavItem, opts.hover changes
- skin switch: widgets: NavItem, opts.hover changes with the Scope ignored
- skin switch: widgets: The debug console (its labels) changes
- skin switch: widgets: The debug console (its labels) changes with the Scope ignored
- skin switch: widgets: The skin picker (its layout) changes
- skin switch: widgets: The skin picker (its layout) changes with the Scope ignored
- skin switch: values: the title changes
- skin switch: values: the title changes with the Scope ignored
- skin switch: values:  changes
- skin switch: values:  changes with the Scope ignored
- skin switch: values: BarBorder (stored Solid, hidden, 2) changes
- skin switch: values: BarBorder (stored Solid, hidden, 2) changes with the Scope ignored
- skin switch: values: BarStyle changes
- skin switch: values: BarStyle changes with the Scope ignored
- skin switch: values: ChartStyle (series) changes
- skin switch: values: ChartStyle (series) changes with the Scope ignored
- skin switch: values: FontFlags (From skin: HUD, window; a picked flag) changes
- skin switch: values: FontFlags (From skin: HUD, window; a picked flag) changes with the Scope ignored
- skin switch: values: GetAccentColor changes
- skin switch: values: GetAccentColor changes with the Scope ignored
- skin switch: values: GetFont changes
- skin switch: values: GetFont changes with the Scope ignored
- skin switch: values: GetPanelColor changes
- skin switch: values: GetPanelColor changes with the Scope ignored
- skin switch: values: GlowColor changes
- skin switch: values: GlowColor changes with the Scope ignored
- skin switch: values: HudFontSize (stored 12, stored 24) changes
- skin switch: values: HudFontSize (stored 12, stored 24) changes with the Scope ignored
- skin switch: textures: the title changes
- skin switch: textures: the title changes with the Scope ignored
- skin switch: textures: Bar chart (series 1-5) changes
- skin switch: textures: Bar chart (series 1-5) changes with the Scope ignored
- skin switch: textures: Stacked bar (series 1-5) changes
- skin switch: textures: Stacked bar (series 1-5) changes with the Scope ignored
- skin switch: textures: StatusBar (accent, 72%) changes
- skin switch: textures: StatusBar (accent, 72%) changes with the Scope ignored
- skin switch: textures: StatusBar (bad, 88%) changes
- skin switch: textures: StatusBar (bad, 88%) changes with the Scope ignored
- skin switch: textures: StatusBar (good, 45%) changes
- skin switch: textures: StatusBar (good, 45%) changes with the Scope ignored
- skin switch: fonts: the title changes
- skin switch: fonts: the title changes with the Scope ignored
- skin switch: fonts: Azeroth: faces and width ratios changes
- skin switch: fonts: Azeroth: faces and width ratios changes with the Scope ignored
- skin switch: fonts: Ember: faces and width ratios changes
- skin switch: fonts: Ember: faces and width ratios changes with the Scope ignored
- skin switch: fonts: Glass: faces and width ratios changes
- skin switch: fonts: Glass: faces and width ratios changes with the Scope ignored
- skin switch: fonts: High Contrast: faces and width ratios changes
- skin switch: fonts: High Contrast: faces and width ratios changes with the Scope ignored
- skin switch: fonts: Ka0s Default: faces and width ratios changes
- skin switch: fonts: Ka0s Default: faces and width ratios changes with the Scope ignored
- skin switch: fonts: Obsidian: faces and width ratios changes
- skin switch: fonts: Obsidian: faces and width ratios changes with the Scope ignored
- skin switch: fonts: The Skin tab's Font outline, this addon's changes
- skin switch: fonts: The Skin tab's Font outline, this addon's changes with the Scope ignored
- skin switch: fonts: WoW Default: faces and width ratios changes
- skin switch: fonts: WoW Default: faces and width ratios changes with the Scope ignored
- skin switch: fonts: WoW Forever: faces and width ratios changes
- skin switch: fonts: WoW Forever: faces and width ratios changes with the Scope ignored
- skin switch: fonts: WoW Midnight: faces and width ratios changes
- skin switch: fonts: WoW Midnight: faces and width ratios changes with the Scope ignored
- skin switch: hud: the title changes
- skin switch: hud: the title changes with the Scope ignored
- skin switch: hud: BarFillColor, BarGloss changes
- skin switch: hud: BarFillColor, BarGloss changes with the Scope ignored
- skin switch: hud: BarStyle (the skin worn; Ignore fonts gives the host's face back) changes
- skin switch: hud: BarStyle (the skin worn; Ignore fonts gives the host's face back) changes with the Scope ignored
- skin switch: hud: HudFont: HudTextColor, HudLabelColor, HudShadow changes
- skin switch: hud: HudFont: HudTextColor, HudLabelColor, HudShadow changes with the Scope ignored
- skin switch: hud: hud.font (Azeroth) changes
- skin switch: hud: hud.font (Azeroth) changes with the Scope ignored
- skin switch: hud: hud.font (Ember) changes
- skin switch: hud: hud.font (Ember) changes with the Scope ignored
- skin switch: hud: hud.font (Glass) changes
- skin switch: hud: hud.font (Glass) changes with the Scope ignored
- skin switch: hud: hud.font (High Contrast) changes
- skin switch: hud: hud.font (High Contrast) changes with the Scope ignored
- skin switch: hud: hud.font (Ka0s Default) changes
- skin switch: hud: hud.font (Ka0s Default) changes with the Scope ignored
- skin switch: hud: hud.font (Obsidian) changes
- skin switch: hud: hud.font (Obsidian) changes with the Scope ignored
- skin switch: hud: hud.font (WoW Default) changes
- skin switch: hud: hud.font (WoW Default) changes with the Scope ignored
- skin switch: hud: hud.font (WoW Forever) changes
- skin switch: hud: hud.font (WoW Forever) changes with the Scope ignored
- skin switch: hud: hud.font (WoW Midnight) changes
- skin switch: hud: hud.font (WoW Midnight) changes with the Scope ignored

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

## Totals

| Suite | Cases |
|-------|------:|
| test_harness.lua | 12 |
| test_libka0s.lua | 40 |
| test_libka0s_degraded.lua | 18 |
| test_surface_parity.lua | 9 |
| test_mediasetup.lua | 13 |
| test_envsetup.lua | 9 |
| test_util.lua | 26 |
| test_database.lua | 12 |
| test_settings.lua | 54 |
| test_slash.lua | 24 |
| test_selector.lua | 14 |
| test_skin_default.lua | 2 |
| test_showroom.lua | 41 |
| test_showroom_chrome.lua | 18 |
| test_showroom_coverage.lua | 6 |
| test_showroom_savebox.lua | 3 |
| test_showroom_samples.lua | 9 |
| test_showroom_dropdowns.lua | 10 |
| test_showroom_values.lua | 18 |
| test_showroom_textures.lua | 8 |
| test_showroom_owner.lua | 11 |
| test_showroom_fonts.lua | 16 |
| test_showroom_hud.lua | 12 |
| test_showroom_widgets.lua | 33 |
| test_showroom_fold.lua | 16 |
| test_showroom_fade.lua | 13 |
| test_showroom_stepped.lua | 16 |
| test_perf_buckets.lua | 4 |
| test_menu_selected.lua | 4 |
| test_sample_names.lua | 4 |
| test_skin_media.lua | 9 |
| test_skin_outline.lua | 9 |
| test_skin_verb.lua | 7 |
| test_skin_picker.lua | 34 |
| test_skin_picker_preview.lua | 14 |
| test_panel.lua | 40 |
| test_profiles.lua | 19 |
| test_diagnostics.lua | 12 |
| test_launcher.lua | 36 |
| test_launcher_skin_entry.lua | 1 |
| test_keybinds.lua | 9 |
| test_lifecycle.lua | 19 |
| test_debuglog.lua | 37 |
| test_debug_showroom.lua | 17 |
| test_debug_skin.lua | 15 |
| test_library_lines.lua | 8 |
| test_docmap.lua | 1 |
| test_lintconfig.lua | 6 |
| test_doc_structure.lua | 9 |
| test_register.lua | 1 |
| test_disabled.lua | 25 |
| test_vendor_sync.lua | 3 |
| test_eol.lua | 2 |
| test_prose.lua | 16 |
| test_layout_cap.lua | 13 |
| test_diagnostics_contract.lua | 8 |
| test_lizard_sighted.lua | 9 |
| test_skin_values.lua | 3 |
| test_skin_switch.lua | 265 |
| test_client_globals.lua | 3 |
| test_toc_paths.lua | 2 |
| test_foreverdb_loads.lua | 3 |
| Skipped | 1 |
| **Total** | **1130** |
