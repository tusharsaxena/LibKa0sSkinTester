# Skin Tester: debug coverage, fix list, 2026-12-30

Twelve rows, four of them blocking. Every row is for both clients, and there is no earlier bundle. The newest audit
(`docs/audits/2026-12-30`) lists none of them; its SKT-17 corrects `docs/debug.md`, the page these rows would also change.
Values in the examples are invented.

## Blocks a release

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Showroom.lua:R.Show` | F3, F4, F6, F9 | `modules/Showroom.lua:746`, `:406`, `:446`, `modules/Selector.lua:147`, `:155`, `core/LibKa0sSkinTester.lua:54` | debug-logging-§4 |
| DC-2 | `DEBUG:missing:modules/Showroom.lua:R.Show` | F3 | `modules/Showroom.lua:736`, `:738` | debug-logging-§8 |
| DC-3 | `DEBUG:missing:core/SkinSetup.lua:ApplySkinChoice` | F6 | `core/SkinSetup.lua:262`, `:235`, `:241`, `:210`, `modules/Diagnostics.lua:40` | debug-logging-§8, §14 |
| DC-4 | `DEBUG:missing:modules/Showroom.lua:buildSection` | F4, F14 | `modules/Showroom.lua:399`, `:407`, `modules/Diagnostics.lua:55` | debug-logging-§8, §14 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-1 | The first open formats "2 of 12 sections, 10 stepped", a failed section joins its name, and four lines turn values to text, all before the debug check | The values are passed as they are, since the console turns them to text itself and safely. The two built texts are built only while logging is on. The lines do not change | as today | logging off: no text is built on a debug call's own lines |
| DC-2 | A chat line alone | `[Showroom] not opened: switched off`, `[Showroom] not opened: a performance capture is running`, `[Showroom] not opened: opacity is 0` | per attempt | each reason played: one line each. The dispatcher's own `[Cmd]` refusal of `/st show` gets no second line |
| DC-3 | `[Selector] source eui changed=true`, and the report reads `applied=eui:ka0s`, while the window still wears the Ka0s skin | `[Skin] EllesmereUI chosen, still wearing Ka0s Default: EllesmereUI and its Blizzard Skin module are not loaded`, `[Skin] stored skin 'gone' is unknown: Ka0s Default is worn`, `[Skin] font 'Gone Font' is not installed: the skin's own is drawn`, `[Skin] reload needed to finish changing the skin`. In the report: `EllesmereUI: painting=no, missing: EllesmereUI and its Blizzard Skin module` | on change; one line more in the report, only with the EllesmereUI source | each end played; the stored skin applied 100 times writes nothing more |
| DC-4 | The error is written only when logging was on before the window first opened. The section's caption says "/st debug on, then /reload, says why", and a `/reload` turns logging off, so following it shows nothing | The error is kept until logging is turned on, `[Showroom] section hud failed: <error>`, and the report lists it, `failed sections: hud: <error>`. The caption reads "This section could not be built. /st diagnostics says why." | once per failed section; one report line, only when there is one | a planted error with logging off: turning logging on writes it once, and the report names it |

Notes on the four:

- **DC-1.** All six places were found by reading; five also show in the count of `02_COVERAGE.md`. The cost is tiny. The rule
  has no smaller size.
- **DC-3.** The library already knows why EllesmereUI does not paint (`GetEUIStatus`), and offers a `log` field for a
  paint that EllesmereUI breaks, which `core/SkinSetup.lua:210` does not pass. Reading the status after EllesmereUI
  painted can ask for a reload, so the report must read it only while EllesmereUI has not painted.
- **DC-4.** By the letter, a line exists when logging is on early enough. It blocks because the window is built once a
  session: a player who sees the failure and then turns logging on can get no line at all, and the instruction on the window
  leads nowhere. The count of `02_COVERAGE.md` shows both cases, 1 line and 0.

## Does not block

| Row | Stable id | Flow | Where | Rule |
|---|---|---|---|---|
| DC-5 | `DEBUG:missing:modules/Showroom.lua:OnLooksChanged` | F7 | `modules/Showroom.lua:838-845`, `:749` | debug-logging-§8 |
| DC-6 | `DEBUG:missing:settings/Panel.lua:MaybeShowSkinPicker` | F11 | `settings/Panel.lua:210`, `:222`, `:248`, `:265` | debug-logging-§8 |
| DC-7 | `DEBUG:missing:modules/Showroom.lua:R.Hide` | F5 | `modules/Showroom.lua:764` | debug-logging-§8 |
| DC-8 | `DEBUG:missing:settings/Slash.lua:CheckSlashCollision` | F1, F10, F15 | `settings/Slash.lua:246-270`, `:173`, `:194`, `modules/Diagnostics.lua:23` | debug-logging-§8, §14 |
| DC-9 | `DEBUG:missing:settings/Schema.lua:SchemaRuntime:skin.font` | F8 | `settings/Schema.lua:321` | debug-logging-§10 |
| DC-10 | `DEBUG:noise:modules/Selector.lua:Pick` | F6 | `modules/Selector.lua:147`, `:155` | debug-logging-§10 |
| DC-11 | `DEBUG:missing:modules/ShowroomOwner.lua:stockWindow` | F13 | `modules/ShowroomOwner.lua:112`, `modules/ShowroomControls.lua:85`, `:106`, `:122` | debug-logging-§8 |
| DC-12 | `DEBUG:missing:modules/Showroom.lua:onDragStop` | F12, F16 | `modules/Showroom.lua:176`, `:316`, `modules/ShowroomWidgets.lua` | debug-logging-§8 |

| Row | Before | After, with an example | Fires | Test |
|---|---|---|---|---|
| DC-5 | `[Showroom] skin changed`, whatever changed, and nothing when the window is closed | `[Showroom] redrawn in ka0s:obsidian`, or `[Showroom] look changed to ka0s:obsidian: redraw waits for the window`, then `[Showroom] held redraw done` as it opens | as today; two lines more for a change made while the built window is closed | open: one line with the skin. Closed: one held line for several changes to the same skin, one flush |
| DC-6 | Nothing. The showroom opens by itself with the first-run picker, and the log shows only `[Showroom] built` | `[Skin] picker shown (first run)`, `[Skin] picker shown (/st skin)`, `[Skin] picker not shown: in combat`, `[Skin] picker queued behind another addon's`, `[Skin] picker taken down by the addon` | a few per session at most | each played with the picker replaced by a recorder; a profile that has seen it writes none |
| DC-7 | Escape closes the window with no line, so the log reads `shown`, `shown` | `[Showroom] hidden (Escape)` | per close | Escape: one line. The mark, the command and the stand-down keep their one line |
| DC-8 | Chat only | `[Cmd] /st belongs to another addon: answering to /skintester only`, held until logging is on, and `slash: /st taken=yes` in the report; `[Cmd] refused reset: no path`; `[Cfg] open refused: no settings page` | per event; the report line only when `/st` is taken | each played; one line each |
| DC-9 | `[Set] skin.font = ` and nothing after it | `[Set] skin.font = (the skin's own)`, and the same for the texture | as today | both written empty: the words are there; a named font still prints its name |
| DC-10 | One card click writes four lines, and the last, `[Selector] pick obsidian changed=true`, repeats what the first three say | That line only when nothing changed: `[Selector] obsidian is already worn` | 3 fewer lines in the measured session | a real pick writes no `[Selector]` line, a second click on the same card writes one |
| DC-11 | Nothing. The sample shows a caption, or silently a plain frame | `[Showroom] SettingsFrameTemplate is not in this client: a plain frame is shown` | once per missing thing, held until logging is on | each made to fail: one line each |
| DC-12 | These flows have no line, and `docs/debug.md` does not list them as left out | They stand in `docs/debug.md` under `## Not traced on purpose`, with their reasons and the date | never | none; words only |

### Better left untraced (DC-12)

| Flow | Why |
|---|---|
| Dragging the window | The standard asks for no line, and the place is stored. |
| Scrolling, and the sections shown and hidden with it | It happens all the time and changes nothing but the view. |
| A section redrawn as it scrolls into view | The look change that caused it has its line. |
| Clicks on the samples, such as a menu row or a sample button | They change nothing outside the sample. |
| A confirmation the player declines | Nothing happened, and the accepted one has its line. |

## What the fixes would add

By count of the steps that end in nothing today, DC-2, DC-3 and DC-5 to DC-8 would add about twenty lines to the measured
session, and DC-10 takes 3 away. The report grows by at most three lines, each only when there is something wrong. The steady
state stays at 0.

## For LibKa0s

Nothing new. Two known ones show here as well, and neither is asked again: the open timer formats its text before the debug
check (`libs/LibKa0s/DebugLogTiming.lua:121`; `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`, already asked in the
Absorb Tracker and Bank Ledger checks), and so does the stepper's one line per finished build
(`libs/LibKa0s/Stepper.lua:236`; noted in the Better Who bundle of 2026-12-28).

## Side findings

Seen while playing the flows. Not fixed here, and not asked.

- **Escape does not stop the showroom's build.** Closed with Escape right after its first open, the window goes on building
  its sections while hidden: 10 were waiting and none were left 40 fake frames later. Only `R.Hide` cancels the build
  (`modules/Showroom.lua:764`), and Escape hides the frame without it. The smoke check SHOW-82
  (`docs/smoke-tests.md:395`) says Escape stops it, and the suite tests `R.Hide` alone. Reproduced from fakes, not in the game.
