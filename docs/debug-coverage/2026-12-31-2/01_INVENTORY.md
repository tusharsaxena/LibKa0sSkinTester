# Skin Tester: debug coverage, inventory, 2026-12-31 (second)

- **Standard:** v2.154.0
- **Evaluated:** 3a5f18b91788f8a8e98d2683bebc86f0f05d2d56
- **Clients:** Retail and WoW Forever (`standards/ADDONS.md`), one codebase. Everything was measured under both kit
  profiles.
- **LibKa0s:** v1.152.0, vendored
- **The standard's text** was read from the sibling checkout, clean and equal to `origin/master` (e0d5927b). Its
  `debug-logging` section is the same as at v2.153.1, and the new save box rule says nothing about logging.

This check follows `docs/debug-coverage/2026-12-31/`. The addon code that changed since then is one commit, `cf7347b`, which
took the save box off the settings side: `core/LibKa0sSkinTester.lua` and `settings/OptionsSetup.lua`, both read again in
full or in the part that changed, with the library's diff from v1.151.1 to v1.152.0. The rest of the inventory is carried over,
with every `file:line` checked again.

`main` marks a class debug-logging-§8 names. The rest is `minor`. The addon registers no game event and records nothing, so
its core flow is a skin being chosen and worn, and the showroom that displays it.

## The flows

| # | Flow | Where | Kind |
|---|---|---|---|
| F1 | Login: saved data, migration, the stored skin put on, the launcher, who owns `/st` | `core/LibKa0sSkinTester.lua:66`, `:122`, `core/Database.lua:38`, `settings/Slash.lua:257` | main |
| F2 | Switched off and on, by the setting, a profile or a performance capture | `core/LifecycleSetup.lua:79`, `core/LibKa0sSkinTester.lua:163` | main |
| F3 | The showroom opened, or refused: switched off, a capture, opacity 0 | `modules/Showroom.lua:757`, `:771` | main |
| F4 | The sections built, some at once and the rest a frame each; one that fails | `modules/Showroom.lua:413`, `:434`, `:468` | main |
| F5 | The showroom closed: its mark, the command, Escape, opacity 0 | `modules/Showroom.lua:804`, `:677`, `:691` | main |
| F6 | A skin or source chosen and worn, or not worn: EllesmereUI cannot paint, an unknown stored skin, a font or texture that is not installed, a reload owed | `modules/Selector.lua:144`, `:152`, `core/SkinSetup.lua:251-347` | main |
| F7 | The showroom redrawn for a new look, or the redraw held while it is closed | `modules/Showroom.lua:879`, `:784` | main |
| F8 | Settings changes | `settings/Schema.lua:324` | main |
| F9 | The profile switched, copied, reset | `core/LibKa0sSkinTester.lua:29`, `:53`, `:59`, `:88` | main |
| F10 | Settings pages opened, or refused | `settings/Slash.lua:171` | main |
| F11 | The skin picker: due, held by combat or a capture, shown, queued, taken down, closed | `settings/Panel.lua:213`, `:228`, `:243`, `:276`, `:294` | minor |
| F12 | The window folded, dragged, put back in the center | `modules/Showroom.lua:159`, `:179`, `:713` | minor |
| F13 | Something the client does not have: a template, AceGUI | `modules/ShowroomOwner.lua:71`, `:117`, `modules/ShowroomControls.lua:140`, `:186` | minor |
| F14 | Errors a `pcall` of the addon caught | `modules/Showroom.lua:415`, `settings/OptionsSetup.lua:373`, `settings/Panel.lua:217` | minor |
| F15 | Commands refused by the addon itself | `settings/Slash.lua:174`, `:199` | minor |
| F16 | Scrolling, and the samples a player can click, hover or type in, the save boxes and the just saved one's own repeat among them | `modules/Showroom.lua:328`, `modules/ShowroomControls.lua:84`, `modules/ShowroomOverlays.lua:68`, `:109` | minor |

There is no test mode and no simulator: the samples are what the window is for. The save boxes are samples in the
showroom only; no settings page has one.

## The lines

| Tag | Where | What it says | How often |
|---|---|---|---|
| `[Migrate]` | `core/Database.lua:51` | from and to version | once, when it ran, held until logging is on |
| `[Profile]` | `core/LibKa0sSkinTester.lua:54` | switched, with the name | an event |
| `[Set]` | `core/LibKa0sSkinTester.lua:60`, `:96`, `:98`, `settings/Schema.lua:512` | profile copied, reset | an event |
| `[Showroom]` | `modules/Showroom.lua:683`, `:719`, `:798`, `:809`, `:680` | built, position reset, shown, hidden, hidden by Escape | an event |
| `[Showroom]` | `modules/Showroom.lua:764` | not opened, and why | an event |
| `[Showroom]` | `modules/Showroom.lua:888`, `:883`, `:786` | redrawn in a skin; a redraw held; a held redraw done | one per change; the held line once per skin |
| `[Showroom]` | `modules/Showroom.lua:421` | a section that failed, and the error | once per section, held until logging is on |
| `[Showroom]` | `modules/Showroom.lua:215` | a template or AceGUI this client lacks | once per thing, held until logging is on |
| `[Selector]` | `modules/Selector.lua:148`, `:156` | a card or source that is already the one chosen | an event |
| `[Skin]` | `core/SkinSetup.lua:277` | EllesmereUI chosen and not painting, an unknown stored skin, a font or texture not installed, a reload needed | when it changes |
| `[Skin]` | `core/SkinSetup.lua:222` | the skin library's own lines | held until logging is on |
| `[Skin]` | `settings/Panel.lua:222`, `:231`, `:233`, `:250`, `:254`, `:297` | the picker taken down, shown, queued, not shown | an event |
| `[Skin]` | `settings/Panel.lua:220` | the picker could not be taken down | once per error |
| `[Cmd]` | `settings/Slash.lua:200`, `:253` | `/st reset` with no path; `/st` belongs to another addon | an event; the second once, held until logging is on |
| `[Cfg]` | `settings/Slash.lua:175`, `settings/OptionsSetup.lua:378` | no settings page; a page that failed to draw | an event; once per error |
| `[Widths]` | `modules/ShowroomFonts.lua:180` | `/st widths`, a report the player asks for | one per command |
| `[Perf]` | `core/PerfSetup.lua:54` | a performance run | only during one |

Written by the library through the sink the addon hands it: `[Set]` from the write seam (`settings/Schema.lua:329`), with
the addon's words for an empty font or texture, `[Cmd]` (`settings/Slash.lua:145`), `[Cfg]` (`settings/OptionsSetup.lua:260`),
`[Launcher]` (`core/LauncherSetup.lua:60`), `[Lifecycle]` (`core/LifecycleSetup.lua:84`), `[TIMING]`
(`modules/Showroom.lua:771`), the stepped build's one line (`modules/Showroom.lua:461`), long frames and the `[Init]`
summary (`core/DebugLogSetup.lua`).

## The report's sections (`modules/Diagnostics.lua`)

| Section | What it prints |
|---|---|
| `identity` | schema, profile, enabled, stood down, the holds; `/st` taken, only when it is |
| `settings` | what differs from the defaults, and always the switch, the source and the skin |
| `skin` | the engine, the stored and applied choice, whether a reload is owed, the skins there are; why EllesmereUI does not paint and what is not installed, each only when it is so |
| `showroom` | built, shown, sections, how many wait, primitives painted; the sections that failed with their errors, only when there are any |
| `timing` | the library's timed opens |
| `rejected` | events the client refused (none: the addon registers none) |
