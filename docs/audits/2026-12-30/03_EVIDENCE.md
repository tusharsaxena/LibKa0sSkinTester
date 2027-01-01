# 03 — Evidence: Ka0s Skin Tester

Every line below was read from the tree at `8a0a38b` when this file was written.

## Mechanical checks

| Check | Result |
|---|---|
| `ka0s-bounded lua tests/run.lua` | 1062 passed, 0 failed, 1 skipped, 1063 total |
| `KA0S_KIT_CLIENT=forever`, the same | 1062 passed, 0 failed, 1 skipped, 1063 total |
| `lua tests/run.lua --jobs auto` | 1062 passed, 0 failed, 1 skipped, 1063 total (16 shards); Retail only |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 90 files. `exclude_files` leaves out `libs/`, `tests/_kit/`, `_dev/` and three frozen `docs/` folders |
| `lua tests/perf.lua` | 28 budget checks, 0 over |
| `bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, max CCN 14, 2173 functions, 15524 NLOC. The `20261226-114613` bundle has 2166 functions, 15451 NLOC, max CCN 14. No function crossed a threshold |
| `diff -r` of tag v1.150.0's `LibKa0s/` against `libs/LibKa0s` | No differing file. Only-in-library lines: undeclared icons, the sounds, and the ten Forever data files `LibKa0s forever: no.` leaves out |
| `diff -r` of that tag's `testkit/` against `tests/_kit` | Empty |
| Line-ending check (e) of `AUDIT.md`, over `git ls-files -z` | 0 files disagree with the pin |
| `.gitattributes` against line-endings-§5's CRLF body | Identical, 85 lines |
| Quirks blocks against the fetched `client-quirks.md` and `forever-quirks.md` | Every line of each block is in its section; both stamped v2.153.1 |
| Re-vendor store | 39 vendored tags since the first bundle, none unrecorded |
| README | `## Usage` 758 words, largest sub-section 164; no numbered list; no `Bundles [LibKa0s]` line; three linked badges; Open Iconic credited |
| Launcher logo | TGA type 2, 128 by 128, 32-bit |
| `gh issue list --state all` | #1 open, #2 closed; no `will-not-do` |

### Line census

```
git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -n | tail -3
   1087 tests/test_libka0s.lua
   1133 tests/test_showroom.lua
  22536 total
```

Scope: every tracked, authored `.lua`, `tests/` included; `libs/` and `tests/_kit/` excluded. 90 files.

### Registration census

```
grep -rnE 'RegisterEvent|RegisterMessage|RegisterCallback' --include='*.lua' core modules settings defaults locales
```

Scope: every authored file the TOC loads. The hits are the `NS.SafeRegisterEvent` definitions in `core/CoreSetup.lua`, which
nothing calls, and AceDB's three profile callbacks in `core/LibKa0sSkinTester.lua`. No `C_Timer.NewTicker` and no `SetScript("OnUpdate"` is in
the addon's own files.

## SKT-12, SKT-13

`settings/Slash.lua:138`

```
isEnabled    = function() return not NS.IsDisabled() end,
```

`settings/Slash.lua:28`

```
function() NS.Fonts.PrintWidths() end},
```

`settings/Slash.lua:168`

```
function runSkin() NS.RunSkinVerb() end
```
`settings/Panel.lua:265`

```
function NS.RunSkinVerb()
```

`settings/Panel.lua:282`

```
local win, why = NS.RunSkinVerb()
```

`settings/Panel.lua:226`

```
NS.StandDownSkinPicker()
```

`settings/Panel.lua:222`

```
function NS.MaybeShowSkinPicker()
```

`settings/Panel.lua:253`

```
Stepper.WhenIdle(NS.PICKER_IDLE_KEY, function() NS.MaybeShowSkinPicker() end)
```
`core/LauncherSetup.lua:56`

```
openSkinPicker = function() if NS.RunSkinVerb then NS.RunSkinVerb() end end,
```
`modules/ShowroomFonts.lua:166`

```
function F.PrintWidths()
```
`modules/Showroom.lua:736`

```
local refusal = NS.StandDownRefusal()
```
`core/LibKa0sSkinTester.lua:48`

```
if NS.MaybeShowSkinPicker then NS.MaybeShowSkinPicker() end
```
`docs/performance.md:10`

```
capture still reads *Enabled* everywhere and the feature verbs refuse with the capture line.
```

The library asks for the hold through an optional descriptor field: `libs/LibKa0s/Slash.lua:489` documents `isPerfHeld`.
`grep -rn isPerfHeld core settings` finds nothing.

**Measured.** A probe case was added to a scratch copy of the tree at `8a0a38b`, never to the repo. It took the `perf` hold
alone, opened the console, and sent each verb through the real dispatcher:

```
show   -> [ST] Not available during a performance capture.
          on screen: LibKa0sSkinTesterDebugWindow
widths -> [ST] widths: 11 lines written to the debug console. Use Copy to share it.
          on screen: LibKa0sSkinTesterDebugWindow
skin   -> [ST] Not available during a performance capture.
          on screen: LibKa0sSkinPickerLibKa0sSkinTester1, LibKa0sSkinTesterDebugWindow
```

SKT-13 is read from the code, not measured. The suite's step 7 sends only `show` under this hold (`tests/test_disabled.lua:317`), so it stays green.

## SKT-14

`docs/automated-tests/RESULTS.md:144`

```
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1087 | Accepted: the LibKa0s adoption characterization suite, carried from the scaffold. Split by library major if it nears the cap. Carried forward at the 2.1.0 release run ...
```

`docs/automated-tests/RESULTS.md:145`

```
| 1000–1500 (on notice) | `tests/test_showroom.lua` | 1133 | Accepted: case count, not tangle; one case per showroom section. Split by section if it nears the cap. Carried forward at the 2.1.0 release run (`20261217-221938`): 1...
```

Both rows end "third release run in the band (2.0.0, 2.1.0, 2.2.0), owed a fix or a tracked deviation ID before the next
release (anti-pattern #53)."

## SKT-15

`modules/ShowroomPanels.lua:28`

```
local card = boxed(g:Add(140, 60, "Card"), 140, 60)
```

`modules/ShowroomPanels.lua:31`

```
title:SetText("1,024")
```

`modules/ShowroomPanels.lua:34`

```
text:SetText("items seen")
```

`modules/ShowroomPanels.lua:35`

```
paint("Card", card, { title = title, text = text })
```

## SKT-16

`modules/Showroom.lua:610`

```
bar.title:SetText(NS.BRAND_SHORT .. " \226\128\148 " .. L["Skin showroom"])
```
`tests/test_showroom.lua:1131`

```
assertEqual(window(mock).titleBar.title:GetText(), "Skin Tester \226\128\148 Skin showroom")
```
`docs/smoke-tests.md:314`

```
**Skin Tester — Skin showroom**, not *Ka0s Skin Tester — …*. `/st debug` → the console reads **Skin
```

`docs/smoke-tests.md:329`

```
- **SHOW-1. Window.** `/st show`. → A window titled "Skin Tester — Skin showroom" (the bare name since WT-ST, 2026-12-18; DIAG-10), closed by its
```

## SKT-17

`modules/Diagnostics.lua:78`

```
{ "timing",   function(out) return NS.DebugLog.TimingSection(out) end },
```
`docs/debug.md:19`

```
writes `Cmd`, `Cfg`, `Launcher` and `Lifecycle` lines itself; the addon repeats none of them.
```

`docs/debug.md:40`

```
- `showroom`: whether the window is built and shown, the sections registered, and how many distinct
```

`docs/debug.md:42`

```
- `rejected`: event names the client refused (none: the addon registers no event).
```
`settings/OptionsSetup.lua:378`

```
NS.DebugErrorOnce("Cfg", "settings page '" .. tostring(c.pageKey or "?")
```
`settings/Panel.lua:215`

```
if not ok then NS.DebugErrorOnce("Skin", "StandDownSkinPicker", err) end
```

`grep -ci timing docs/debug.md` and `grep -ci widths docs/debug.md` both answer 0.

## SKT-18

`docs/ARCHITECTURE.md:168`

```
Every `.md` under `docs/` appears in exactly one table below (`documentation-§3`). Frozen and
```

`docs/ARCHITECTURE.md:169`

```
generated directories are named once each and never enumerated per run: `docs/audits/`,
```

`docs/ARCHITECTURE.md:170`

```
`docs/reviews/`, `docs/automated-tests/`, `docs/revendor/`, `docs/perf-analysis/`, `docs/test-sim/`
```

`git ls-files docs/pre-release-checklist` lists five files under `2026-12-26/`; `grep -c pre-release-checklist
docs/ARCHITECTURE.md` answers 0.

## SKT-19

`docs/perf-analysis/README.md:55`

```
No capture has been taken yet: the addon has not been played. A fabricated first capture would be
```
`docs/smoke-tests.md:39`

```
the minimap button shows the fanned-swatch logo. Result: pass (owner-marked 2026-10-30)
```

## SKT-20

`locales/enUS.lua:7`

```
-- Not routed yet: the schema rows' labels and tooltips (settings/Schema.lua), the Master controls'
```

`locales/enUS.lua:8`

```
-- notes (settings/Panel.lua) and some chat lines (the slash dispatcher's unknown-command and version
```
`settings/Schema.lua:104`

```
label   = "Skin source",
```

`settings/Schema.lua:105`

```
tooltip = "Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI.",
```

`grep -c 'localization-§' ` over the register rows, `docs/ARCHITECTURE.md:223` to `:226`, answers 0.

## The disabled state

`core/LifecycleSetup.lua:26`

```
return NS.Lifecycle ~= nil and NS.Lifecycle:IsHeld(NS.HOLD_DISABLED) == true
```
`core/LibKa0sSkinTester.lua:157`

```
function NS.StandDown()
```

`core/LibKa0sSkinTester.lua:158`

```
if NS.Showroom and NS.Showroom.StandDown then NS.Showroom.StandDown() end
```

`core/LibKa0sSkinTester.lua:159`

```
if NS.StandDownSkinPicker then NS.StandDownSkinPicker() end
```
`modules/Showroom.lua:840`

```
if NS.IsStoodDown() or not frame:IsShown() then
```
`core/LauncherSetup.lua:57`

```
isEnabled  = function() return not NS.IsDisabled() end,
```
`tests/test_disabled.lua:151`

```
test("disabled 3: the registration set stays empty, by count and by name", function()
```

`tests/test_disabled.lua:170`

```
test("disabled 4: no timer, ticker or OnUpdate survives, and none is armed afterwards", function()
```

`tests/test_disabled.lua:202`

```
test("disabled 5: every frame in F_on is hidden after the stand-down, the skin picker included",
```

`tests/test_disabled.lua:219`

```
test("disabled 6: combat edges and a skin change write nothing, say nothing, show nothing", function()
```

`tests/test_disabled.lua:246`

```
test("disabled 7: every reserved verb answers normally, and the bare /st opens the panel", function()
```

`tests/test_disabled.lua:273`

```
test("disabled 7: every verb in COMMANDS gives its normal answer or exactly one refusal line",
```

`tests/test_disabled.lua:326`

```
test("disabled 8: left-click opens the panel; right-click's menu grays Show window", function()
```

`tests/test_disabled.lua:416`

```
test("disabled 9: re-enabling restores the (empty) registration set and reopens nothing", function()
```

`tests/test_disabled.lua:439`

```
test("disabled 10: releasing the perf hold does NOT resurrect an addon `disabled` still holds down",
```

## The library wiring

Each setup file looks its module up silently and has a stub branch:

`core/DebugLogSetup.lua:12`

```
if not lib then
```
`core/LifecycleSetup.lua:14`

```
local lib = LibStub and LibStub("LibKa0s-Lifecycle-1.0", true)
```

`core/LifecycleSetup.lua:39`

```
if not lib then
```
`core/PerfSetup.lua:17`

```
if not lib then
```
`core/LauncherSetup.lua:22`

```
if not lib then
```
`settings/OptionsSetup.lua:19`

```
if not lib then
```
`settings/Slash.lua:53`

```
local lib = LibStub and LibStub("LibKa0s-Slash-1.0", true)
```

`settings/Slash.lua:55`

```
if not lib then
```
`CLAUDE.md:42`

```
Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.150.0 (MIT).
```

`CLAUDE.md:43`

```
LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.
```

`CLAUDE.md:44`

```
LibKa0s forever: no.
```
