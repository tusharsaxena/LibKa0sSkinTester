# 03 — Evidence: Ka0s Skin Tester

Every line below was read from the tree at `480666d` when this file was written.

## Mechanical checks

| Check | Result |
|---|---|
| `ka0s-bounded lua tests/run.lua --jobs 4` | 1129 passed, 0 failed, 1 skipped, 1130 total |
| `KA0S_KIT_CLIENT=forever`, the same | 1129 passed, 0 failed, 1 skipped, 1130 total |
| `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 97 files. `exclude_files` leaves out `libs/`, `tests/_kit/`, `_dev/` and three frozen `docs/` folders |
| `ka0s-bounded lua tests/perf.lua` | 29 budget checks, 0 over |
| `bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | pass, 0 warnings, max CCN 14, 2385 functions, 16623 NLOC. The newest bundle, `20261226-114613`, has 2166 functions and max CCN 14, and is 56 commits behind HEAD. No function crossed a threshold |
| `diff -r` of tag v1.152.0's `LibKa0s/` against `libs/LibKa0s` | No differing file. Only-in-library lines: undeclared icons, the sounds, and the ten Forever data files |
| `diff -r` of that tag's `testkit/` against `tests/_kit` | Empty |
| Line-ending check (e), over `git ls-files -z` | 0 files disagree with the pin |
| `.gitattributes` | 85 lines, every one in line-endings-§5's canonical text |
| Quirks blocks against `client-quirks.md` and `forever-quirks.md` | Every line of each block is in its section; both stamped v2.154.0 |
| Re-vendor store | 41 vendored tags since the first bundle, none unrecorded |
| README | `## Usage` 787 words, largest sub-section 162; no `Bundles [LibKa0s]` line; three linked badges; Open Iconic credited |
| Launcher logo | TGA type 2, 128 by 128, 32-bit |
| `gh issue list --state all` | #1 open, #2 closed; no `will-not-do` |
| Tag `2.2.0-release` | Same object on origin and here; on the commit that records the after-bump check, whose summary reads *ready* |

### Line census

```
git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -n | tail -3
    841 tests/perf.lua
    910 modules/Showroom.lua
  23975 total
```

Scope: every tracked, authored `.lua`, `tests/` included; `libs/` and `tests/_kit/` excluded. 97 files.

### Registration and timer census

```
grep -rnE 'Register(Unit)?Event|RegisterMessage|RegisterBucketEvent|RegisterCallback|EventRegistry|AddTooltipPostCall|hooksecurefunc' --include=*.lua core modules settings defaults locales
grep -rnE 'C_Timer|OnUpdate|ScheduleTimer|WhenIdle' --include=*.lua core modules settings defaults locales
```

Scope: every authored file the TOC loads. The first finds the `NS.SafeRegisterEvent` definitions in `core/CoreSetup.lua`, which
nothing calls, and AceDB's three profile callbacks. The second finds the settings page's two next-frame calls and the
first-run picker's idle job. The addon's own files arm nothing else; SKT-22's timer is armed inside the library.

## SKT-21

`LibKa0sSkinTester.toc:46`

```
core\EnvSetup.lua
```

`core/PerfSetup.lua:37`

```
version   = NS.Version and NS.Version() or nil,
```

`LibKa0sSkinTester.toc:71`

```
modules\Showroom.lua
```

`LibKa0sSkinTester.toc:68`

```
# Conventional: reads core\ members only at file scope. Publishes NS.BINDINGS, which
```

`modules/ShowroomChrome.lua:9`

```
R.AddSection("chrome", L["Window chrome"], function(body, paint)
```

`modules/Showroom.lua:206`

```
sections[#sections + 1] = { key = key, title = title, build = buildFn }
```

`modules/Showroom.lua:397`

```
for _, sec in ipairs(sections) do
```

`docs/module-map.md:15`

```
| `core/EnvSetup.lua` | `NS.Meta`, `NS.Version` (LibKa0s-Env-1.0) | Conventional |
```

`docs/ARCHITECTURE.md:25`

```
the TOC, where each load-bearing position carries the reason.
```

```
grep -c '^R.AddSection(' modules/Showroom?*.lua     # one in each of the twelve section files
```

The 14 positions are `core\EnvSetup.lua`, `modules\Showroom.lua` and the twelve section lines after it.

**Measured** in a scratch copy of the tree, never in the repo. The copy is no git checkout, so 19 cases that need one fail
in it before any change; the counts are against that baseline.

| TOC change in the copy | Result |
|---|---|
| None | 1107 passed, 19 failed |
| `core\EnvSetup.lua` moved below `core\PerfSetup.lua` | 1107 passed, the same 19 failed: nothing notices |
| `modules\ShowroomHud.lua` moved above `modules\ShowroomChrome.lua` | 1105 passed, 21 failed: the two new ones are about dropdown samples and do not name the order |
| `modules\Showroom.lua` moved below `modules\ShowroomChrome.lua` | Raises at load: `attempt to index local 'R' (a nil value)` |

## SKT-22

`modules/ShowroomControls.lua:99`

```
box:HookScript("OnShow", again)
```

`libs/LibKa0s/WidgetsSaveBox.lua:158`

```
timers.After(JUST, function() expire(slot, mark) end)
```

`tests/wow_mock.lua:543`

```
After = function(_delay, fn) mock.timers[#mock.timers + 1] = fn end,
```

`tests/wow_mock.lua:41`

```
--     (`mock.timers`, below), because a suite has to be able to fire one without the other.
```

`tests/test_disabled.lua:89`

```
local function timerCount(mock) return #mock.__timers() end
```

`tests/test_disabled.lua:141`

```
assertEqual(T_on, 0, "T_on: the running showroom arms no timer, ticker or OnUpdate")
```

`tests/test_disabled.lua:177`

```
assertEqual(#mock.__timers(), 0, "nothing is still going to wake up")
```

`core/LibKa0sSkinTester.lua:150`

```
-- DISABLED MEANS THE ADDON IS NOT RUNNING. The tester registers no game event and runs no timer, so
```

The sample submits its text as it is built (`justSavedBox`, a few lines above the first citation), which starts the timer.

**Measured** with a probe case in the scratch copy, which opened the showroom, disabled the addon through the write seam and
then fired the queue with the box out of sight:

```
showroom up:  C_Timer.After queue 1, __timers() 0
stood down:   C_Timer.After queue 1, __timers() 0
fired:        1 callback; box "justSaved" -> "saved"; 0 SavedVariables writes, 0 printed lines, 0 timers left
```

## The disabled state

`core/LibKa0sSkinTester.lua:157`

```
function NS.StandDown()
```

`settings/Slash.lua:138`

```
isEnabled    = function() return not NS.IsDisabled() end,
```

`settings/Slash.lua:139`

```
isPerfHeld   = function() return NS.Lifecycle:IsHeld(NS.HOLD_PERF) end,
```

`settings/Panel.lua:247`

```
if seen or not db.profile.enabled or NS.IsStoodDown() then
```

`modules/Showroom.lua:881`

```
if NS.IsStoodDown() or not frame:IsShown() then
```

`core/LauncherSetup.lua:57`

```
isEnabled  = function() return not NS.IsDisabled() end,
```

`tests/test_disabled.lua:124`

```
test("disabled 1: enabled, the addon holds NO registration, and that is pinned", function()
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

`tests/test_disabled.lua:273`

```
test("disabled 7: every verb in COMMANDS gives its normal answer or exactly one refusal line",
```

`tests/test_disabled.lua:339`

```
test("disabled 7: under the perf hold every feature verb answers the capture line and does nothing else",
```

`tests/test_disabled.lua:396`

```
test("disabled 8: left-click opens the panel; right-click's menu grays Show window", function()
```

`tests/test_disabled.lua:486`

```
test("disabled 9: re-enabling restores the (empty) registration set and reopens nothing", function()
```

`tests/test_disabled.lua:509`

```
test("disabled 10: releasing the perf hold does NOT resurrect an addon `disabled` still holds down",
```

## The library wiring

Each setup file looks its module up silently and has a stub branch:

`core/DebugLogSetup.lua:10`

```
local lib = LibStub and LibStub("LibKa0s-DebugLog-1.0", true)
```

`core/LifecycleSetup.lua:14`

```
local lib = LibStub and LibStub("LibKa0s-Lifecycle-1.0", true)
```

`core/PerfSetup.lua:15`

```
local lib = LibStub and LibStub("LibKa0s-Perf-1.0", true)
```

`core/LauncherSetup.lua:11`

```
local lib = LibStub and LibStub("LibKa0s-Launcher-1.0", true)
```

`settings/OptionsSetup.lua:17`

```
local lib = LibStub and LibStub("LibKa0s-Options-1.0", true)
```

`settings/Slash.lua:53`

```
local lib = LibStub and LibStub("LibKa0s-Slash-1.0", true)
```

`CLAUDE.md:42`

```
Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.152.0 (MIT).
```

`CLAUDE.md:43`

```
LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye, info, minimise, move, reset, settings, volume-high.
```

`CLAUDE.md:44`

```
LibKa0s forever: no.
```
