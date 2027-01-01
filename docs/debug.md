# Debug surfaces

## The console

The LibKa0s debug console (LibKa0s-DebugLog-1.0), wired in `core/DebugLogSetup.lua`.

| | |
|---|---|
| Open or close | `/st debug`, or Master controls -> Debug console |
| Logging on or off | `/st debug on`, `/st debug off`, or the console's title-bar toggle |
| The flag | `NS.State.debug`, session-only: off at every login, never in SavedVariables |
| `[Init]` line | Name, version, schema, profile, `enabled` and the skin, written when logging is turned on |

Tags this addon writes. A line marked *held* is written when logging is next turned on, if it was off at the time.

| Tag | Lines |
|---|---|
| `Showroom` | `built`, `shown`, `hidden`, `position reset`. |
| | `hidden (Escape)`: closed by the client's own hide, past the window's mark and `/st show`. |
| | `not opened: <reason>`: switched off, a performance capture is running, or opacity is 0. `/st show` refused by the dispatcher is its `Cmd` line instead. |
| | `redrawn in <source>:<skin>`, after a change of skin, font, texture, outline or scope with the window open. With it closed: `look changed to <source>:<skin>: redraw waits for the window`, once per skin, then `held redraw done` as it opens. |
| | `section <key> failed: <error>`, *held*. The section's place in the window says to run `/st diagnostics`. |
| | `<template or library> is not in this client: <what is shown instead>`, *held*, once for each thing missing. |
| | The stepped build's own line. |
| `Selector` | Only a pick that changed nothing: `<skin> is already worn`, `source <source> is already chosen`. A pick that did is told by its `Set` and `Showroom` lines. |
| `Set` | Every write through the seam, and profile resets and copies. |
| `Profile` | A switch, with the new profile's name. |
| `Migrate` | A stored-settings upgrade, *held*. |
| `Skin` | A choice that is not worn, once until it changes: `EllesmereUI chosen, still wearing <skin>: <reason>`, `stored skin '<key>' is unknown: <skin> is worn`, `font '<name>' is not installed: the skin's own is drawn` (and the same for a texture), `reload needed to finish changing the skin`. |
| | The skin picker: `picker shown (first run)` or `(/st skin)`, `picker not shown: <reason>`, `picker queued behind another addon's`, `picker taken down by the addon`. A profile that has closed the first-run picker writes none for it, and the player's own close is its `Set` line. |
| | A line of the skin library's own, *held*, such as an EllesmereUI paint that broke; and once per distinct error while the picker is taken down. |
| `Cmd` | `/st belongs to another addon: answering to /skintester only`, *held*. `refused reset: no path`. |
| `Cfg` | `open refused: no settings page`. `settings page '<page>': <error>`, once per distinct error a page's drawing raised. |

A `Set` line for an empty font or texture reads `(the skin's own)`.

The library writes `Launcher`, `Lifecycle` and `[TIMING]` lines and the other `Cmd` and `Cfg` lines itself; the addon
repeats none of them.

## Not traced on purpose

The owner ruled these out on 2026-12-31 (DC-12 of `docs/debug-coverage/2026-12-30/`).

| Flow | Why it has no line |
|---|---|
| Dragging the window | The standard asks for no line, and the place is stored. |
| Scrolling, and the sections shown and hidden with it | It happens all the time and changes nothing but the view. |
| A section redrawn as it scrolls into view | The look change that caused it has its line. |
| Clicks on the samples, such as a menu row or a sample button | They change nothing outside the sample. |
| A confirmation the player declines | Nothing happened, and an accepted one has its line. |

## Report verbs

Two verbs write a report to the console, whether logging is on or off. Each opens the console and prints
one line in chat that points to it (debug-logging-§15).

- `/st widths`: each skin's measured text widths against Ka0s Default, under the `Widths` tag
  (`NS.Fonts.PrintWidths`, `modules/ShowroomFonts.lua`). Refused while the addon is disabled or a
  performance capture is running.
- `/st diagnostics`: the diagnostics report, below.

## The diagnostics report

### Running it

`/st diagnostics`, `/st debug diagnostics`, or the console's orange **Diagnostics** link. No other
form. It runs while the addon is disabled and in combat.

### What it does to the console

It turns debug logging on for the session first when it is off, then appends the report; it never
clears the console. Copy the whole output with the console's **Copy** button.

### What it prints

The library's identity header and markers, then this addon's sections (`modules/Diagnostics.lua`):

- `identity`: schema stored and current, the profile, `enabled`, whether stood down, the holds, and
  `slash: /st taken=yes` when another addon owns `/st`.
- `settings`: every row that differs from its default, plus `enabled`, `skin.source`, `skin.skin`.
- `skin`: the skin engine's minor, the stored and applied choice, owner and reload state, the skins.
  While EllesmereUI is the chosen source and does not paint, a line says why; a chosen font or texture that
  is not installed is named on a `not installed:` line.
- `showroom`: whether the window is built and shown, the sections registered, how many of them are
  still `pending` in the stepped build, and how many distinct primitives have been painted through the
  wrapper. When a section could not be built, a `failed sections:` line names each with its error.
- `timing`: the library's timed opens, the showroom's first open among them (performance-§13).
- `rejected`: event names the client refused (none: the addon registers no event).

### Caps

The library's line cap and per-list caps apply; a capped report ends with its `truncated` line.

### What it does not do

It takes no hold, builds no window, changes no skin and registers nothing.
