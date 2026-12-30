# Skin Tester: debug coverage, coverage and counts, 2026-12-30

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Init]`, `[Migrate]`, `[Launcher]` | `identity` | `/st` left to another addon (DC-8) |
| F2 off and on | `[Set]`, `[Lifecycle]` | `identity` | |
| F3 opened | `[Showroom]`, `[TIMING]` | `showroom`, `timing` | refused (DC-2) |
| F4 sections | the build's one line, a section's error | how many wait | a section that failed before logging was on (DC-4) |
| F5 closed | `[Showroom]` | `showroom` | Escape (DC-7) |
| F6 skin chosen | `[Selector]`, `[Set]` | `skin` | chosen and not worn (DC-3); written twice (DC-10) |
| F7 redrawn | `[Showroom]` | none | which look, and a held redraw (DC-5) |
| F8 settings | `[Set]` | `settings` | an empty font or texture reads as nothing (DC-9) |
| F9 profile | `[Profile]`, `[Set]` | `identity` | |
| F10 pages | `[Cfg]` | none | no settings page in the client (DC-8) |
| F11 skin picker | `[Set]` when closed; the library's combat refusal of `/st skin` | `settings` | held, shown, queued, taken down (DC-6) |
| F12 fold, drag, center | `[Set]`, `[Showroom]` | `settings` | a drag, left out on purpose (DC-12) |
| F13 missing in the client | none | none | DC-11 |
| F14 errors | once per error | none | DC-4 |
| F15 commands | the library's `[Cmd]` | none | `/st reset` with no path (DC-8) |
| F16 scrolling, samples | none | none | left out on purpose (DC-12) |

## Bug reports tried

There is nothing to draw on: the repository has two issues and neither is a bug (`gh issue list --state all`), and the addon was never
published on CurseForge. The five below are the ones its flows make likely.

| Report | From the log and the report today |
|---|---|
| "The key does not open the showroom" | No. A refusal writes nothing. The report shows `enabled` or the opacity, so a reader can guess. |
| "I picked EllesmereUI and it looks the same" | No. The log reads like a success, `source eui changed=true`, and the report says EllesmereUI is applied. |
| "A section says it could not be built" | Only when logging was on before the window first opened. The window itself says to turn logging on and then `/reload`, and a `/reload` turns logging off again. |
| "The skin picker never came up" | No. Nothing is written when it is held or queued. The report shows whether this profile has closed it. |
| "`/st` opens another addon" | No. Only a chat line at login says so. |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game. Retail and WoW Forever gave the
same output, line for line.

| | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session (steps 1 to 3) | 102 | 102 |
| Lines in a steady state of 100 passes (step 4) | 0 | 0 |
| Lines in the report, showroom open | 33, of 1200 allowed (18 are the library's) | 33 |
| Lines in the report, stood down | 33 | 33 |
| Lines written with logging off | 11, all of them the `/st widths` report the player asked for | 11 |
| Calls made on the way to a debug call with logging off | 426, of which 200 are the 100 clicks on one card | 426 |

A hundred opens and closes are two hundred lines and a hundred clicks on the worn card are a hundred. Both are counted apart:
each is something the player did, not a steady state.

`GetCurrentProfile` only reads a name. The rest of the 426 is DC-1.

```text
cap: 1200
Lines per step, logging on:
   4  1 login, then debug on
   0  2 first-run picker: due in combat
   4  2 first-run picker: shown at the idle moment
   5  2 first-run picker: switched off under it, and on
   3  2 first-run picker: asked again, closed
   2  2 showroom: opened and closed
   1  2 showroom: opened, closed with Escape
   2  2 showroom: refused at opacity 0
   4  2 showroom: the key refused while switched off
   2  2 showroom: refused during a capture
   4  2 showroom: opacity 0 while open
   2  2 showroom: folded and unfolded
   0  2 showroom: dragged
   1  2 showroom: position reset
   4  2 skin: a card
   1  2 skin: the same card again
   2  2 skin: by command
   1  2 skin: a name that is not there
   3  2 skin: EllesmereUI, which is not installed
   3  2 skin: back to the Ka0s skins
   4  2 skin: a font, then the skin's own
   4  2 skin: a font that is not installed
   8  2 skin: outline and scope, and back
   3  2 skin: changed while the showroom is closed, then opened
   2  2 skin: a stored key no skin carries
   5  2 profile: switched and back
   1  2 profile: copied
   3  2 profile: reset
   1  2 /st skin: opened, closed
   1  2 /st skin: refused in combat
  11  2 /st widths
   0  2 /st reset with no path
   0  2 /st taken by another addon
   1  3 settings: opened
   1  3 settings: refused in combat
   2  3 a setting
   1  3 a setting refused
   6  3 off, a verb refused, on
   0  (first) scrolling the sections
   0  4 scrolling the sections x100
   0  (first) the stored skin applied again
   0  4 the stored skin applied again x100
   0  (first) the first-run picker asked for, already seen
   0  4 the first-run picker asked for, already seen x100
   0  (first) the window settings applied again
   0  4 the window settings applied again x100
 200  (acts) 100 opens and closes
 100  (acts) 100 clicks on the card already worn
normal session (steps 1 to 3): 102 lines
steady state (step 4, 100 passes): 0 lines
report, showroom open: 33 lines, capped=false
      identity       4 lines
      settings       4 lines
      skin           4 lines
      showroom       1 lines
      timing         1 lines
      rejected       1 lines
      (library)      18 lines
report, stood down: 33 lines, capped=false
      identity       4 lines
      settings       4 lines
      skin           4 lines
      showroom       1 lines
      timing         1 lines
      rejected       1 lines
      (library)      18 lines
a section that raises, logging on first: 1 lines name the error
a section that raises, logging on later, with a report: 0 lines name the error
Escape on the first open: 10 sections pending, 0 after 40 frames
logging off: 11 lines in the buffer, 426 calls made on the way to a debug call
     1  core/LibKa0sSkinTester.lua:60 GetCurrentProfile
     1  modules/Showroom.lua:746 string.format
     2  core/LibKa0sSkinTester.lua:54 ?
     2  core/LibKa0sSkinTester.lua:54 tostring
     2  modules/Showroom.lua:446 ?
     2  modules/Showroom.lua:446 tostring
     4  modules/Selector.lua:155 ?
     4  modules/Selector.lua:155 tostring
   204  modules/Selector.lua:147 ?
   204  modules/Selector.lua:147 tostring
```

Not measured: EllesmereUI painting and the reload it then asks for, another Ka0s addon's picker ahead in the queue, a section
that fails in the client, the Profiles page's own buttons (its copy event was fired by hand), a client without the templates.
The stepped build ran on a fake timer.

The commit gate before the bundle: 1062 passed, 0 failed, 1 skipped, under Retail and WoW Forever, plain and with `--jobs
auto`; luacheck 0 warnings, 0 errors in 90 files.

## The measuring script

```lua
-- measure.lua: one normal session of Ka0s Skin Tester, headless, with its console lines counted.
-- From the addon's root: [KA0S_KIT_CLIENT=forever] ka0s-bounded lua <this file> [lines]
local VERBOSE = arg and arg[1] == "lines"
local buildMocks = dofile("tests/wow_mock.lua")
local newAddon = dofile("tests/loader.lua")(".", buildMocks)
local FILES = newAddon.tocFiles

-- The lines of the addon's own files that belong to a debug call: [file][line] = true.
local spans = {}
for _, file in ipairs(FILES) do
  local fh = assert(io.open(file, "rb"))
  local src = fh:read("*a")
  fh:close()
  for _, sink in ipairs({ "NS%.Debug[A-Z]?%a*%s*%b()", "timer:Done%b()" }) do
    local at = 1
    while true do
      local s, e = src:find(sink, at)
      if not s then break end
      local _, first = src:sub(1, s):gsub("\n", "")
      local _, more = src:sub(s, e):gsub("\n", "")
      spans[file] = spans[file] or {}
      for l = first + 1, first + 1 + more do spans[file][l] = true end
      at = e + 1
    end
  end
end

-- An addon whose C_Timer.NewTimer runs one frame at a time, so the stepped build is stepped.
local function boot()
  local queue = {}
  local NS, _, m = newAddon({ mock = function(mock)
    mock.C_Timer.NewTimer = function(_, fn)
      local t = { fn = fn }
      t.Cancel = function() t.off = true end
      queue[#queue + 1] = t
      return t
    end
  end })
  local function settle()
    for _ = 1, 40 do
      local due = queue
      queue = {}
      for _, t in ipairs(due) do if not t.off then t.fn() end end
      if m.fireCTimers then m.fireCTimers() end
    end
  end
  return NS, m, settle
end

local function session(logging)
  local NS, m, settle = boot()
  NS.addon:OnInitialize()
  NS.addon:OnEnable()
  local D, R, Sel, H = NS.DebugLog, NS.Showroom, NS.Selector, NS.addon.Settings.Helpers
  local St = m.LibStub("LibKa0s-Stepper-1.0")
  local buffer, rows = D.buffer, {}
  local function slash(s) NS.addon:OnSlashCommand(s) end
  local function set(path, v) NS.SchemaRuntime.Set(path, v) end
  local function step(name, fn, quiet)
    local before = #buffer
    local ok, err = pcall(fn)
    if not ok then io.stderr:write("STEP FAILED ", name, ": ", tostring(err), "\n") end
    rows[#rows + 1] = { name = name, n = #buffer - before, quiet = quiet }
    if VERBOSE and logging and not name:find("^%(acts") then
      print(("-- %s: %d"):format(name, #buffer - before))
      for i = before + 1, #buffer do print("   " .. buffer[i]) end
    end
  end
  local function win() return m.frames.LibKa0sSkinTesterShowroom end
  local function click(btn) btn:GetScript("OnClick")(btn, "LeftButton") end
  local function combat(on) m.combat = on end

  step("1 login, then debug on", function() if logging then slash("debug on") end end)

  step("2 first-run picker: due in combat", function() combat(true) NS.MaybeShowSkinPicker() combat(false) end)
  step("2 first-run picker: shown at the idle moment", function() St.RunIdle(NS.PICKER_IDLE_KEY) settle() end)
  step("2 first-run picker: switched off under it, and on", function() slash("disable") settle() slash("enable") end)
  step("2 first-run picker: asked again, closed", function()
    NS.MaybeShowSkinPicker() settle() H.HideSkinPicker() settle()
  end)
  R.Hide() settle()

  step("2 showroom: opened and closed", function() slash("show") settle() slash("show") settle() end)
  step("2 showroom: opened, closed with Escape", function() R.Show() settle() win():Hide() settle() end)
  step("2 showroom: refused at opacity 0", function() set("alpha", 0) slash("show") set("alpha", 1) end)
  step("2 showroom: the key refused while switched off", function()
    set("enabled", false) R.Toggle() set("enabled", true)
  end)
  step("2 showroom: refused during a capture", function()
    NS.Lifecycle:Hold(NS.HOLD_PERF) slash("show") NS.Lifecycle:Release(NS.HOLD_PERF)
  end)
  step("2 showroom: opacity 0 while open", function() R.Show() settle() set("alpha", 0) settle() set("alpha", 1) end)
  R.Show() settle()
  step("2 showroom: folded and unfolded", function() click(win().minimizeButton) click(win().minimizeButton) end)
  step("2 showroom: dragged", function()
    local b = win().titleBar
    b:GetScript("OnDragStart")(b) b:GetScript("OnDragStop")(b)
  end)
  step("2 showroom: position reset", function() R.ResetPosition() end)

  step("2 skin: a card", function() Sel.Pick("obsidian") end)
  step("2 skin: the same card again", function() Sel.Pick("obsidian") end)
  step("2 skin: by command", function() slash("set skin.skin contrast") end)
  step("2 skin: a name that is not there", function() slash("set skin.skin nosuch") end)
  step("2 skin: EllesmereUI, which is not installed", function() Sel.PickSource("eui") end)
  step("2 skin: back to the Ka0s skins", function() Sel.PickSource("ka0s") end)
  step("2 skin: a font, then the skin's own", function() set("skin.font", "Ka0s Ubuntu") set("skin.font", "") end)
  step("2 skin: a font that is not installed", function() set("skin.font", "Gone Font") set("skin.font", "") end)
  step("2 skin: outline and scope, and back", function()
    set("skin.outline", "all") set("skin.ignoreFonts", true) set("skin.ignoreFonts", false) set("skin.outline", "hud")
  end)
  step("2 skin: changed while the showroom is closed, then opened", function()
    R.Hide() settle() slash("set skin.skin obsidian") R.Show() settle()
  end)
  step("2 skin: a stored key no skin carries", function()
    local p = NS.addon.db.profile.skin
    p.skin = "gone" NS.ApplySkinChoice() p.skin = "obsidian" NS.ApplySkinChoice()
  end)

  step("2 profile: switched and back", function()
    set("skin.pickerSeen", true)
    NS.addon.db:SetProfile("Alt") NS.StandDownSkinPicker() NS.addon.db:SetProfile("Default")
  end)
  step("2 profile: copied", function() NS.addon:OnProfileCopied("OnProfileCopied", NS.addon.db, "Alt") end)
  step("2 profile: reset", function() H.RestoreAllDefaults() NS.StandDownSkinPicker() set("skin.pickerSeen", true) end)
  step("2 /st skin: opened, closed", function() slash("skin") settle() H.HideSkinPicker() settle() end)
  step("2 /st skin: refused in combat", function() combat(true) slash("skin") combat(false) end)
  step("2 /st widths", function() slash("widths") end)
  step("2 /st reset with no path", function() slash("reset") end)
  step("2 /st taken by another addon", function()
    local list = m.SlashCmdList
    local kept = list.ACECONSOLE_ST
    list.ACECONSOLE_ST = function() end
    NS.CheckSlashCollision()
    list.ACECONSOLE_ST = kept
  end)

  step("3 settings: opened", function() slash("config") settle() end)
  step("3 settings: refused in combat", function() combat(true) slash("config") combat(false) end)
  step("3 a setting", function() slash("set scale 1.2") slash("set scale 1") end)
  step("3 a setting refused", function() slash("set scale banana") end)
  step("3 off, a verb refused, on", function() slash("disable") slash("show") slash("enable") end)

  local function warm(name, fn)
    step("(first) " .. name, fn)
    step("4 " .. name .. " x100", function() for _ = 1, 100 do fn() end end, true)
  end
  R.Show() settle()
  local scroll = win().scroll
  local wheel = scroll:GetScript("OnMouseWheel")
  warm("scrolling the sections", function() wheel(scroll, -1) wheel(scroll, 1) end)
  warm("the stored skin applied again", function() NS.ApplySkinChoice() end)
  warm("the first-run picker asked for, already seen", function() NS.MaybeShowSkinPicker() end)
  warm("the window settings applied again", function() R.ApplyWindowSettings() end)
  -- acts of the player, not a steady state: counted apart
  step("(acts) 100 opens and closes", function() for _ = 1, 100 do R.Hide() R.Show() end end)
  step("(acts) 100 clicks on the card already worn", function()
    for _ = 1, 100 do Sel.Pick((select(2, NS.SkinChoice()))) end
  end)
  settle()

  local reports = {}
  if logging then
    local function report(label)
      local r, per, order = D:BuildDiagnostics(), {}, {}
      if VERBOSE then
        print("## " .. label)
        for _, l in ipairs(r.lines) do
          print("   | " .. tostring(type(l) == "table" and (l.text or l.msg or l[2]) or l))
        end
      end
      local real = NS.Diagnostics.Sections
      NS.Diagnostics.Sections = function() return {} end
      local bare = #D:BuildDiagnostics().lines
      for _, sec in ipairs(real()) do
        NS.Diagnostics.Sections = function() return { sec } end
        per[sec[1]], order[#order + 1] = #D:BuildDiagnostics().lines - bare, sec[1]
      end
      NS.Diagnostics.Sections = real
      per["(library)"], order[#order + 1] = bare, "(library)"
      reports[#reports + 1] = { label = label, n = #r.lines, capped = r.capped, per = per, order = order }
    end
    report("showroom open")
    slash("disable") report("stood down") slash("enable")
    print("cap: " .. tostring(m.LibStub("LibKa0s-DebugLog-1.0").DIAG_MAX_LINES))
  end
  return rows, reports, #buffer
end

local rows, reports = session(true)
local normal, steady = 0, 0
print("Lines per step, logging on:")
for _, r in ipairs(rows) do
  print(("%4d  %s"):format(r.n, r.name))
  if r.quiet then steady = steady + r.n elseif not r.name:find("^%(") then normal = normal + r.n end
end
print(("normal session (steps 1 to 3): %d lines"):format(normal))
print(("steady state (step 4, 100 passes): %d lines"):format(steady))
for _, r in ipairs(reports) do
  print(("report, %s: %d lines, capped=%s"):format(r.label, r.n, tostring(r.capped)))
  for _, s in ipairs(r.order) do print(("      %-14s %d lines"):format(s, r.per[s])) end
end

-- A section that raises, the console read afterwards, as the window's own caption tells the player.
local function planted(before)
  local NS, _, settle = boot()
  NS.addon:OnInitialize()
  NS.addon.db.profile.skin.pickerSeen = true
  NS.addon:OnEnable()
  NS.Showroom.AddSection("broken", "Broken", function() error("a planted error") end)
  if before then NS.addon:OnSlashCommand("debug on") end
  NS.Showroom.Show() settle()
  NS.addon:OnSlashCommand("diagnostics")
  local found = 0
  for _, l in ipairs(NS.DebugLog.buffer) do if l:find("planted error", 1, true) then found = found + 1 end end
  return found
end
print(("a section that raises, logging on first: %d lines name the error"):format(planted(true)))
print(("a section that raises, logging on later, with a report: %d lines name the error"):format(planted(false)))

-- Escape while the sections are still being built: how many are pending, then and 40 frames later.
do
  local NS, m, settle = boot()
  NS.addon:OnInitialize()
  NS.addon.db.profile.skin.pickerSeen = true
  NS.addon:OnEnable()
  NS.Showroom.Show()
  m.frames.LibKa0sSkinTesterShowroom:Hide()
  local then_ = NS.Showroom.Snapshot().pending
  settle()
  print(("Escape on the first open: %d sections pending, %d after 40 frames"):format(then_, NS.Showroom.Snapshot().pending))
end

-- Logging off: the buffer stays empty, and what is called on a debug call's own lines is counted.
local calls, total = {}, 0
local names = { [tostring] = "tostring", [string.format] = "string.format", [table.concat] = "table.concat" }
local function hook()
  local caller = debug.getinfo(3, "Sl")
  if not caller then return end
  local file = caller.source:gsub("^@", ""):gsub("^%./", "")
  if not (spans[file] and spans[file][caller.currentline]) then return end
  local callee = debug.getinfo(2, "fSn")
  if (callee.source or ""):find("DebugLog", 1, true) then return end
  local id = file .. ":" .. caller.currentline .. " " .. (names[callee.func] or callee.name or "?")
  calls[id], total = (calls[id] or 0) + 1, total + 1
end
debug.sethook(hook, "c")
local _, _, off = session(false)
debug.sethook()
print(("logging off: %d lines in the buffer, %d calls made on the way to a debug call"):format(off, total))
local list = {}
for id, n in pairs(calls) do list[#list + 1] = ("%6d  %s"):format(n, id) end
table.sort(list)
for _, l in ipairs(list) do print(l) end
```
