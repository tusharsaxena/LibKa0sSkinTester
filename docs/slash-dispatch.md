# Slash dispatch

`/st`, with `/skintester` as the alias, dispatched by LibKa0s-Slash-1.0 from the ordered `COMMANDS`
table in `settings/Slash.lua`. Bare `/st` opens the settings panel.

| Verb | Does | While disabled |
|---|---|---|
| `help` | Lists the commands | answers |
| `show` | Shows or hides the skin showroom | refused with the disabled line |
| `widths` | A report (LibKa0s#79): writes each skin's measured widths of a fixed corpus per role (body, title, HUD) against Ka0s Default to the debug console through `D:Report`, ungated, revealing the console and printing one chat pointer (`NS.Fonts.PrintWidths`, D-08's in-client check). Without the skin engine it prints one line in chat and writes nothing | refused with the disabled line |
| `config` | Opens the settings panel | answers |
| `skin` | Opens the skin picker a new profile shows, whatever `skin.pickerSeen` says (`NS.RunSkinVerb`, LibKa0s's `O.SkinVerb`); in combat a gray line on every call | refused with the disabled line |
| `enable` / `disable` | Writes `enabled` through the write seam | answers |
| `version` | Prints the version | answers |
| `list` | Every setting and its value | answers |
| `get <path>` | One setting's value | answers |
| `set <path> <value>` | Writes one setting through the write seam; `toggle` flips a bool | answers |
| `reset <path>` | One setting back to its default | answers |
| `resetall` | The profile back to defaults, after a confirmation | answers |
| `profile [name]` | Lists profiles, or switches to one | answers |
| `debug [on\|off\|diagnostics]` | Toggles the console window; `on`/`off` toggle logging | answers |
| `diagnostics` | Writes the diagnostics report to the console | answers |
| `perf` | The guided performance run | answers |

While a performance capture holds the addon down (`/st perf`), the three feature verbs `show`, `widths`
and `skin` answer "Not available during a performance capture." and do nothing else; every other verb
answers. The dispatcher refuses them (`isPerfHeld`), and `NS.StandDownRefusal` refuses the same acts on the
routes that pass no dispatcher: the launcher's menu, the key binding and the showroom's button.

The reserved verbs mean the same in every Ka0s addon (slash-commands-§2), `skin` among them (LibKa0s
v1.82.0, ruling D-16); `show` and `widths` are this addon's
feature verbs. The dispatcher's own refusals land in the debug console as `[Cmd]` lines.

The showroom's fold (MIN-ST) has no verb of its own: its state is the skip-render row `minimized`,
which `list` shows under `[general]`, so `set minimized true`, `false` or `toggle` folds or expands an
open showroom through the same write seam its minimize mark uses (the row's onChange lays the fold
out), and `resetall` opens it expanded. The headless suite pins both routes
(`tests/test_showroom_fold.lua`); SHOW-73 checks them in game.

## When another addon holds `/st`

`/st` is two letters, and another addon may already use it. Two kinds of holder are told apart:

- **Another AceConsole addon.** AceConsole keys a command by its name alone, so an Ace addon
  registering `st` writes the very key this addon writes, `SlashCmdList.ACECONSOLE_ST`. This addon
  registers `/st` with a kept function, `NS.SlashHandler`, so the key's handler says whose it is.
  If OnInitialize finds the key already taken, an addon that loaded first holds it and this addon
  registers no `/st` at all; if at login the key holds any handler but `NS.SlashHandler`, an addon
  that loaded later took it over. Either way the key is theirs and is never unregistered.
- **Any other addon.** At login (OnEnable, once every addon has registered) `NS.CheckSlashCollision`
  looks for any `SLASH_<NAME><n>` global spelling `/st` with a live `SlashCmdList[<NAME>]` that is
  not `ACECONSOLE_ST`. It walks `SlashCmdList`'s keys and probes each one's `SLASH_<NAME>1`, `2`, ...
  until one is nil, rather than scanning all of `_G`. On a hit, this addon unregisters its own
  `/st`, so the other addon keeps it.

Both print one line: "Another addon already uses /st, so this one answers only to /skintester." The
help text and the panel's landing rows still show `/st`; renaming them after a yield needs a display
hook the LibKa0s Slash library does not have yet.
