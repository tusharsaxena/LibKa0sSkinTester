# Skin Tester: debug coverage, inventory, 2026-12-30

- **Standard:** v2.153.1
- **Evaluated:** d124905a455139cacb7f3795a22b3222bfa41173
- **Clients:** Retail and WoW Forever (`standards/ADDONS.md`), one codebase. Everything was measured under both kit
  profiles.
- **LibKa0s:** v1.150.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (2a41941c).

`main` marks a class debug-logging-§8 names. The rest is `minor`. The addon registers no game event and records nothing, so
its core flow is a skin being chosen and worn, and the showroom that displays it.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data, migration, the stored skin put on, the launcher, who owns `/st` | `core/LibKa0sSkinTester.lua:66`, `:122`, `core/Database.lua:39`, `settings/Slash.lua:250` | main |
| F2 | Switched off and on, by the setting, a profile or a performance capture | `core/LifecycleSetup.lua:78`, `core/LibKa0sSkinTester.lua:157` | main |
| F3 | The showroom opened, or refused: stood down, opacity 0 | `modules/Showroom.lua:735` | main |
| F4 | The sections built, some at once and the rest a frame each; one that fails | `modules/Showroom.lua:399`, `:419`, `:453` | main |
| F5 | The showroom closed: its mark, the command, Escape, opacity 0 | `modules/Showroom.lua:764`, `:668` | main |
| F6 | A skin or source chosen and worn, or not worn: EllesmereUI cannot paint, an unknown stored skin, a font or texture that is not installed, a reload owed | `modules/Selector.lua:144`, `:151`, `core/SkinSetup.lua:231-275` | main |
| F7 | The showroom redrawn for a new look, or the redraw held while it is closed | `modules/Showroom.lua:816`, `:838` | main |
| F8 | Settings changes | `settings/Schema.lua:321` | main |
| F9 | The profile switched, copied, reset | `core/LibKa0sSkinTester.lua:53`, `:59`, `:89`, `settings/Schema.lua:494` | main |
| F10 | Settings pages opened, or refused | `settings/Slash.lua:170` | main |
| F11 | The skin picker: due, held by combat, shown, queued, taken down, closed | `settings/Panel.lua:210`, `:222`, `:248`, `:265` | minor |
| F12 | The window folded, dragged, put back in the center | `modules/Showroom.lua:156`, `:176`, `:690` | minor |
| F13 | Something the client does not have: a template, AceGUI | `modules/ShowroomOwner.lua:112`, `modules/ShowroomControls.lua:85`, `:106`, `:122` | minor |
| F14 | Errors a `pcall` of the addon caught | `modules/Showroom.lua:401`, `settings/OptionsSetup.lua:373`, `settings/Panel.lua:213` | minor |
| F15 | Commands refused by the addon itself | `settings/Slash.lua:173`, `:194` | minor |
| F16 | Scrolling, and the samples a player can click | `modules/Showroom.lua:316`, `modules/ShowroomWidgets.lua` | minor |

There is no test mode and no simulator: the samples are what the window is for.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Migrate]` | `core/Database.lua:52` | from and to version | once, when it ran |
| `[Profile]` | `core/LibKa0sSkinTester.lua:54` | switched, with the name | an event |
| `[Set]` | `core/LibKa0sSkinTester.lua:60`, `:96`, `:98`, `settings/Schema.lua:505` | profile copied, reset | an event |
| `[Showroom]` | `modules/Showroom.lua:660`, `:696`, `:759`, `:768` | built, position reset, shown, hidden | an event |
| `[Showroom]` | `modules/Showroom.lua:845` | skin changed, with no name | one per change while the window is open |
| `[Showroom]` | `modules/Showroom.lua:406` | a section that failed, and the error | once per error, only when logging was on at the time |
| `[Selector]` | `modules/Selector.lua:147`, `:155` | a card or source picked, and whether it changed the look | an event |
| `[Cfg]` | `settings/OptionsSetup.lua:378` | a settings page that failed to draw | once per error |
| `[Skin]` | `settings/Panel.lua:215` | the picker could not be taken down | once per error |
| `[Widths]` | `modules/ShowroomFonts.lua:174` | `/st widths`, a report the player asks for | one per command |
| `[Perf]` | `core/PerfSetup.lua:54` | a performance run | only during one |

Written by the library through the sink the addon hands it: `[Set]` from the write seam (`settings/Schema.lua:325`), `[Cmd]`
(`settings/Slash.lua:144`), `[Cfg]` (`settings/OptionsSetup.lua:260`), `[Launcher]` (`core/LauncherSetup.lua:60`),
`[Lifecycle]` (`core/LifecycleSetup.lua:83`), `[TIMING]` (`modules/Showroom.lua:742`, `:746`), the stepped build's one line
(`modules/Showroom.lua:446`), long frames (`core/DebugLogSetup.lua:164`) and the `[Init]` summary
(`core/DebugLogSetup.lua:142`).

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `identity` | schema, profile, enabled, stood down, the holds |
| `settings` | what differs from the defaults, and always the switch, the source and the skin |
| `skin` | the engine, the stored and applied choice, whether a reload is owed, the skins there are |
| `showroom` | built, shown, sections, how many wait, primitives painted |
| `timing` | the library's timed opens |
| `rejected` | events the client refused (none: the addon registers none) |
