# Skin Tester: debug coverage, coverage and counts, 2026-12-31 (second)

## Each flow against the output

| Flow | Trace | Report | Not covered |
|---|---|---|---|
| F1 login | `[Init]`, `[Migrate]`, `[Launcher]`, `[Cmd]` | `identity` | |
| F2 off and on | `[Set]`, `[Lifecycle]` | `identity` | |
| F3 opened | `[Showroom]`, `[TIMING]`, the library's `[Cmd]` | `showroom`, `timing` | |
| F4 sections | the build's one line, a section's error | how many wait, what failed | |
| F5 closed | `[Showroom]` | `showroom` | |
| F6 skin chosen | `[Set]`, `[Showroom]`, `[Skin]`, `[Selector]` | `skin` | |
| F7 redrawn | `[Showroom]` | none | |
| F8 settings | `[Set]` | `settings` | |
| F9 profile | `[Profile]`, `[Set]` | `identity` | |
| F10 pages | `[Cfg]` | none | |
| F11 skin picker | `[Skin]`, `[Set]` when the player closes it, the library's combat refusal of `/st skin` | `settings` | a queued picker that comes up later (the library's, `03_FIX_LIST.md`) |
| F12 fold, drag, center | `[Set]`, `[Showroom]` | `settings` | a drag, left out on purpose |
| F13 missing in the client | `[Showroom]` | none | |
| F14 errors | once per error | sections that failed | |
| F15 commands | `[Cmd]`, `[Cfg]` | none | |
| F16 scrolling, samples | none | none | left out on purpose |

The flows left out on purpose stand in `docs/debug.md`, under `## Not traced on purpose`, as ruled on 2026-12-31. A save
box sample is one of its "clicks on the samples": it changes nothing outside itself.

## Bug reports tried

There is nothing to draw on: the repository has two issues and neither is a bug (`gh issue list --state all`), and the addon was never
published on CurseForge. The five are the ones the two earlier bundles tried.

| Report | From the log and the report today |
|---|---|
| "The key does not open the showroom" | Yes. `[Showroom] not opened:` and the reason. |
| "I picked EllesmereUI and it looks the same" | Yes. `[Skin] EllesmereUI chosen, still wearing High Contrast: EllesmereUI and its Blizzard Skin module are not loaded`, and the same reason in the report. |
| "A section says it could not be built" | Yes. The window says to run `/st diagnostics`, and the report names the section and its error whether or not logging was on. |
| "The skin picker never came up" | Yes, when it was held or queued while logging was on. The first asking at login comes before logging can be on, and `/st skin` asks again. |
| "`/st` opens another addon" | Yes, through `/skintester debug on` and `/skintester diagnostics`. |

## The counts

Made headless, with the suite's fakes, by the script below. They are not counts from the game. Retail and WoW Forever gave the
same output, line for line. The script is the one of `docs/debug-coverage/2026-12-31/`, unchanged, and so is every line of its output.

| | Retail | WoW Forever |
|---|---|---|
| Lines in a normal session (steps 1 to 3) | 124 | 124 |
| Lines in a steady state of 100 passes (step 4) | 0 | 0 |
| Lines in the report, showroom open | 34, of 1200 allowed (19 are the library's) | 34 |
| Lines in the report, stood down | 34 | 34 |
| Lines in the report, EllesmereUI chosen, a font missing and `/st` taken | 38 | 38 |
| Lines written with logging off | 11, all of them the `/st widths` report the player asked for | 11 |
| Calls made on the way to a debug call with logging off | 1, `GetCurrentProfile`, which only reads a name | 1 |

A hundred opens and closes are two hundred lines and a hundred clicks on the worn card are a hundred. Both are counted apart:
each is something the player did, not a steady state.

```text
cap: 1200
Lines per step, logging on:
   4  1 login, then debug on
   1  2 first-run picker: due in combat
   5  2 first-run picker: shown at the idle moment
   6  2 first-run picker: switched off under it, and on
   4  2 first-run picker: asked again, closed
   2  2 showroom: opened and closed
   2  2 showroom: opened, closed with Escape
   3  2 showroom: refused at opacity 0
   5  2 showroom: the key refused while switched off
   3  2 showroom: refused during a capture
   4  2 showroom: the key during a capture
   4  2 showroom: opacity 0 while open
   2  2 showroom: folded and unfolded
   0  2 showroom: dragged
   1  2 showroom: position reset
   3  2 skin: a card
   1  2 skin: the same card again
   2  2 skin: by command
   1  2 skin: a name that is not there
   3  2 skin: EllesmereUI, which is not installed
   2  2 skin: back to the Ka0s skins
   4  2 skin: a font, then the skin's own
   5  2 skin: a font that is not installed
   8  2 skin: outline and scope, and back
   5  2 skin: changed while the showroom is closed, then opened
   3  2 skin: a stored key no skin carries
   7  2 profile: switched and back
   1  2 profile: copied
   5  2 profile: reset
   2  2 /st skin: opened, closed
   1  2 /st skin: refused in combat
  11  2 /st widths
   1  2 /st reset with no path
   1  2 /st taken by another addon
   1  2 a client with no settings page
   0  2 showroom: a tooltip sample hovered
   1  3 settings: opened
   1  3 settings: refused in combat
   2  3 a setting
   1  3 a setting refused
   6  3 off, a verb refused, on
   0  (first) scrolling the sections
   0  4 scrolling the sections x100
   0  (first) the just saved sample saving itself again
   0  4 the just saved sample saving itself again x100
   0  (first) the stored skin applied again
   0  4 the stored skin applied again x100
   0  (first) the first-run picker asked for, already seen
   0  4 the first-run picker asked for, already seen x100
   0  (first) the window settings applied again
   0  4 the window settings applied again x100
 200  (acts) 100 opens and closes
 100  (acts) 100 clicks on the card already worn
the just saved sample saved itself 142 times
normal session (steps 1 to 3): 124 lines
steady state (step 4, 100 passes): 0 lines
report, showroom open: 34 lines, capped=false
      identity       4 lines
      settings       4 lines
      skin           4 lines
      showroom       1 lines
      timing         1 lines
      rejected       1 lines
      (library)      19 lines
report, stood down: 34 lines, capped=false
      identity       4 lines
      settings       4 lines
      skin           4 lines
      showroom       1 lines
      timing         1 lines
      rejected       1 lines
      (library)      19 lines
report, EllesmereUI chosen, a font missing, /st taken: 38 lines, capped=false
      identity       5 lines
      settings       5 lines
      skin           6 lines
      showroom       1 lines
      timing         1 lines
      rejected       1 lines
      (library)      19 lines
a section that raises, logging on first: 2 lines name the error
a section that raises, logging on later, with a report: 2 lines name the error
Escape on the first open: 10 sections pending, 10 after 40 frames
logging off: 11 lines in the buffer, 1 calls made on the way to a debug call
     1  core/LibKa0sSkinTester.lua:67 GetCurrentProfile
```

Not measured by the script: EllesmereUI painting and the reload it then asks for, another Ka0s addon's picker ahead in the
queue, a client without the templates or AceGUI, a fade that takes time. `tests/test_debug_skin.lua` and
`tests/test_debug_showroom.lua` play the reload, the queue's answer, the missing templates and the fade. A section that fails
in the client is not measured. The stepped build ran on a fake timer.

The commit gate before the bundle: 1129 passed, 0 failed, 1 skipped, under Retail and WoW Forever, serial and with `--jobs 4`;
luacheck 0 warnings, 0 errors in 97 files. The one case fewer than last time tested the settings pages' unsaved text, which is gone.
The offline perf run and the complexity suite were not run again here.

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

local saves = 0   -- of the just saved sample, so a silent step is known to have run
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
  step("2 showroom: the key during a capture", function()
    NS.Lifecycle:Hold(NS.HOLD_PERF) R.Toggle() NS.RunSkinVerb() NS.Lifecycle:Release(NS.HOLD_PERF)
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
  step("2 skin: a font, then the skin's own", function()
    -- the suite's mock ships no LibSharedMedia; one that holds this one font
    m.__libs["LibSharedMedia-3.0"] = {
      Fetch = function(_, kind, key) return kind == "font" and key == "Ka0s Ubuntu" and "ubuntu.ttf" or nil end,
    }
    set("skin.font", "Ka0s Ubuntu") set("skin.font", "")
    m.__libs["LibSharedMedia-3.0"] = nil
  end)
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
    NS.stTaken = nil
  end)

  step("2 a client with no settings page", function()
    local kept = H.OpenOptionsPanel
    H.OpenOptionsPanel = nil NS.addon:OpenSettings() H.OpenOptionsPanel = kept
  end)
  step("2 showroom: a tooltip sample hovered", function()
    for _, cell in pairs(R.Section("overlays").cells) do
      for _, b in ipairs({ cell, cell.button }) do
        local on = b.GetScript and b:GetScript("OnEnter")
        if on then on(b) end
      end
    end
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
  local greenBox
  local Wd = m.LibStub("LibKa0s-Widgets-1.0")
  warm("scrolling the sections", function() wheel(scroll, -1) wheel(scroll, 1) end)
  warm("the just saved sample saving itself again", function()
    if not greenBox then
      greenBox = R.Section("controls").saveBoxes.justSaved
      rawset(greenBox, "HasFocus", function() return false end)
      local submit = Wd.SaveBoxSubmit
      Wd.SaveBoxSubmit = function(...) saves = saves + 1 return submit(...) end
      greenBox.__fire("OnShow")
    end
    m.fireCTimers()
  end)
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
    Sel.PickSource("eui") set("skin.font", "Gone Font") NS.stTaken = true
    report("EllesmereUI chosen, a font missing, /st taken")
    Sel.PickSource("ka0s") set("skin.font", "") NS.stTaken = nil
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
print(("the just saved sample saved itself %d times"):format(saves))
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
