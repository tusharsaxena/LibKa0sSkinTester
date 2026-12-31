-- tests/test_disabled.lua — the stand-down conformance suite (slash-commands-§7 MUST).
--
-- Every assertion is on what the kit's recording mocks saw (the registration set, the live timer
-- set, the shown frames, the SavedVariables writes and the printed lines), never on what a
-- function returned: a suite written against a handler's early return certifies a draw gate.
--
-- THIS ADDON REGISTERS NO EVENT, MESSAGE OR BUCKET. So step 1's "R_on is non-empty" is replaced
-- by a pin that R_on IS empty, enabled and disabled alike (docs/ARCHITECTURE.md, Documented
-- deviations). The day a first registration is added, step 1 turns red, and its teardown has to
-- arrive with it. The stand-down here is the showroom: it closes, and every route back to the
-- screen refuses while either hold is held.
--
-- Step 7 is the slash surface and it is NOT the stand-down. Steps 1-6 and 10 are.

local T = _G.SKINTESTER_TEST
local test         = T.test
local assertEqual  = T.assertEqual
local assertTrue   = T.assertTrue
local assertFalse  = T.assertFalse
local assertNil    = T.assertNil

local NAME    = "LibKa0sSkinTester"
local WINDOW  = "LibKa0sSkinTesterShowroom"
local BUTTON  = "LibKa0sSkinTesterToggleShowroom"
local REFUSAL = "Ka0s Skin Tester is disabled"
local PERF_LINE = "Not available during a performance capture."

-- ── surveys: every one reads THROUGH the mock ────────────────────────────────────────────────

--- Every registration the kit's survey sees, plus raw frame registrations from this repo's stub.
--- ONE frame is excluded, by identity: LibKa0s-Skin-1.0's EllesmereUI retry frame
--- (`lib.__euiEventFrame`, SkinEUI.lua), which the LIBRARY makes at RegisterOwner to hand owners to
--- EllesmereUI. It is skin-owner setup, which survives a stand-down like the launcher's
--- registration does, and it is the library's to tear down, not this addon's.
--- Since LibKa0s v1.137.0 two more library frames are excluded the same way: LibKa0s-ForeverDB-1.0's
--- load scheduler frame (`lib.__loadFrame`, ForeverDBLoad.lua, made at file load and listening for
--- PLAYER_ENTERING_WORLD) and LibKa0s-Stepper-1.0's idle frame (`lib.__idleFrame`, Stepper.lua).
--- Both are made by the library for every copy, whatever the host does, and are the library's.
local function regNames(mock)
    local out = {}
    for _, r in ipairs(mock.__registrations()) do out[#out + 1] = r.kind .. ":" .. r.event end
    local libFrames = {}
    local Skin = mock.LibStub("LibKa0s-Skin-1.0", true)
    local FDB = mock.LibStub("LibKa0s-ForeverDB-1.0", true)
    local Stepper = mock.LibStub("LibKa0s-Stepper-1.0", true)
    if Skin and Skin.__euiEventFrame then libFrames[Skin.__euiEventFrame] = true end
    if FDB and FDB.__loadFrame then libFrames[FDB.__loadFrame] = true end
    if Stepper and Stepper.__idleFrame then libFrames[Stepper.__idleFrame] = true end
    for _, f in ipairs(mock.frames) do
        if not libFrames[f] then
            for event in pairs(f.__events or {}) do out[#out + 1] = "frame:" .. event end
        end
    end
    table.sort(out)
    return out
end

local function joined(list) return table.concat(list, ", ") end

--- F: every frame ON SCREEN, read through the mock. A frame counts when it and every ancestor are
--- shown, it hangs off UIParent, it is not fully transparent and it is larger than 1x1. The size
--- floor leaves out the library's own measuring frames (LibKa0s-Options' 1x1 font preload host,
--- parked off the left edge, and its nav/tab text probes), which are shown by design, never seen,
--- and the library's to keep; a Font object is no frame at all. Creation order, so two snapshots
--- compare line for line.
local function onScreen(mock)
    local out = {}
    for _, f in ipairs(mock.frames) do
        local visible, p = true, f
        while p do
            if not p.__shown then visible = false; break end
            p = p.__parent
        end
        if visible and f.__kind ~= "Font" and f.__parent == mock.UIParent
            and (f.__alpha or 1) > 0 and (f.__w or 0) > 1 and (f.__h or 0) > 1 then
            out[#out + 1] = f
        end
    end
    return out
end

local function frameNames(list)
    local out = {}
    for i, f in ipairs(list) do out[i] = f.__name or ("<unnamed #" .. i .. ">") end
    return joined(out)
end

--- T: the live timer set, read through the mock's TWO queues: AceTimer's (timers, tickers, OnUpdate
--- scripts) and the client's own C_Timer.After, whose callbacks have no handle to cancel.
local function timerCount(mock) return #mock.__timers() + #mock.timers end

--- On screen: the showroom, shown and not faded to nothing.
local function showroomVisible(mock)
    local f = mock.frames[WINDOW]
    return f ~= nil and f:IsShown() and f:GetAlpha() > 0
end

local function up()
    local NS, _, mock = T.enableAddon()
    return NS, mock
end

local function helpers(NS) return NS.addon.Settings.Helpers end

--- Disable through THE SINGLE WRITE SEAM, the route the checkbox and the verb both take, and never
--- by calling NS.StandDown directly.
local function switchOff(NS) helpers(NS).Set("enabled", false) end
local function switchOn(NS)  helpers(NS).Set("enabled", true)  end

local function lines(NS, mock, input)
    local mark = #mock.prints
    NS.addon:OnSlashCommand(input)
    local out = {}
    for i = mark + 1, #mock.prints do out[#out + 1] = mock.prints[i] end
    return out
end

local function anyLine(ls, needle)
    for _, l in ipairs(ls) do if l:find(needle, 1, true) then return true end end
    return false
end

-- ── 1. Baseline ──────────────────────────────────────────────────────────────────────────────

test("disabled 1: enabled, the addon holds NO registration, and that is pinned", function()
    -- red under: any RegisterEvent / RegisterMessage added without updating this suite, which is the
    -- point: a first registration must come with its teardown and its own steps 3, 6 and 9.
    local NS, mock = up()
    NS.Showroom.Show()
    assertEqual(joined(regNames(mock)), "", "the enabled addon watches nothing")
    assertTrue(showroomVisible(mock), "and it is doing something: the showroom is open")
end)

test("disabled 1: the baseline snapshots T_on and F_on, and F_on holds both of the addon's windows",
function()
    -- red under: a survey that reads a handler's return instead of the mock (F_on comes back empty),
    -- or a login that no longer opens the first-run skin picker beside the showroom.
    local NS, mock = up()
    NS.Showroom.Show()
    local T_on = timerCount(mock)
    local F_on = onScreen(mock)
    -- The one: LibKa0s' save box ends its "just saved" state with a C_Timer.After of two seconds, and
    -- the Controls section's just saved sample saves as it is built (modules/ShowroomControls.lua).
    assertEqual(T_on, 1, "T_on: the just saved sample's library timer, and nothing of the addon's own")
    assertEqual(#mock.timers, 1, "and it is the C_Timer.After, not a timer, ticker or OnUpdate")
    assertTrue(#F_on > 0, "F_on is non-empty: the addon is doing something on screen")
    local names = frameNames(F_on)
    assertTrue(names:find(WINDOW, 1, true) ~= nil, "F_on holds the showroom: " .. names)
    assertTrue(names:find("LibKa0sSkinPicker", 1, true) ~= nil,
        "and the first-run skin picker: " .. names)
end)

-- ── 2 + 3. Disable through the seam ──────────────────────────────────────────────────────────

test("disabled 3: the registration set stays empty, by count and by name", function()
    -- red under: a stand-down that registers anything (an owed-Hide event, a combat watcher).
    local NS, mock = up()
    switchOff(NS)
    assertEqual(joined(regNames(mock)), "", "still nothing registered")
    assertTrue(NS.Lifecycle:IsHeld(NS.HOLD_DISABLED), "and the write took the disabled hold")
end)

test("disabled 3: the write seam is the route — the checkbox and the verb reach the same latch",
function()
    -- red under: wiring `/st disable` to db.profile.enabled directly, or to a second teardown path.
    local NS = up()
    NS.addon:OnSlashCommand("disable")
    assertTrue(NS.IsStoodDown(), "the verb stands the addon down")
    assertTrue(NS.Lifecycle:IsHeld(NS.HOLD_DISABLED), "through the same named hold")
end)

-- ── 4. Nothing is left armed ─────────────────────────────────────────────────────────────────

test("disabled 4: no timer, ticker or OnUpdate survives, and none is armed afterwards", function()
    -- One C_Timer.After does outlive the stand-down: the save box's two seconds, which LibKa0s arms and
    -- nothing can cancel. So it is counted, fired, and shown to do nothing and to arm no other.
    -- red under: a showroom refresh ticker that StandDown does not cancel, or a just saved sample that
    -- saves again with no IsVisible check (modules/ShowroomControls.lua), a timer every two seconds in
    -- a disabled addon.
    local NS, mock = up()
    NS.Showroom.Show()
    local box = NS.Showroom.Section("controls").saveBoxes.justSaved
    -- The mock's IsVisible reads the box alone; the client's reads the window it is in too.
    rawset(box, "IsVisible", function() return showroomVisible(mock) end)
    rawset(box, "HasFocus", function() return false end)
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    local T_on = timerCount(mock)
    switchOff(NS)
    assertTrue(timerCount(mock) <= T_on, "no timer was added by the stand-down")
    assertEqual(#mock.__timers(), 0, "nothing of the addon's is still going to wake up")
    assertEqual(#mock.timers, 1, "only the library's save box timer is left")

    mock.__resetSvWrites()
    local marked = #mock.prints
    assertEqual(W.SaveBoxState(box), "justSaved", "the sample is green until it fires")
    assertEqual(mock.fireCTimers(), 1, "it fires, in the disabled addon")
    assertEqual(W.SaveBoxState(box), "saved", "and it was the save box's: the green ran out")
    assertEqual(#mock.__svWrites(), 0, "zero SavedVariables writes")
    assertEqual(#mock.prints - marked, 0, "zero printed lines")
    assertEqual(frameNames(onScreen(mock)), "", "zero frames shown")
    assertEqual(timerCount(mock), 0, "and it armed no other: both queues are empty")

    mock.__fire("PLAYER_REGEN_DISABLED")
    mock.__fire("PLAYER_REGEN_ENABLED")
    NS.Showroom.Show()
    assertEqual(timerCount(mock), 0, "and none was armed by anything that arrived afterwards")
end)

-- ── 5. Every frame that was shown is hidden ──────────────────────────────────────────────────

test("disabled 5: the showroom is hidden, and every route back to the screen refuses", function()
    -- red under: delete the StandDownRefusal check at the top of NS.Showroom.Show; the first half
    -- still passes on the imperative Hide, and the routes below reopen the window.
    local NS, mock = up()
    NS.Showroom.Show()
    assertTrue(showroomVisible(mock), "on screen while the addon is running")
    switchOff(NS)
    assertFalse(showroomVisible(mock), "off screen once it is not")
    NS.Showroom.Show()
    assertFalse(showroomVisible(mock), "Show did not bring it back")
    NS.Showroom.Toggle()
    assertFalse(showroomVisible(mock), "nor did the launcher's toggle seam")
    NS.addon:OnSlashCommand("show")
    assertFalse(showroomVisible(mock), "nor did /st show")
end)

test("disabled 5: every frame in F_on is hidden after the stand-down, the skin picker included",
function()
    -- red under: drop `NS.StandDownSkinPicker()` from NS.StandDown (core/LibKa0sSkinTester.lua);
    -- the showroom still closes, and the first-run picker stays on screen.
    local NS, mock = up()
    NS.Showroom.Show()
    local F_on = onScreen(mock)
    assertTrue(#F_on >= 2, "baseline: the showroom and the picker are up: " .. frameNames(F_on))
    switchOff(NS)
    for _, f in ipairs(F_on) do
        assertFalse(f.__shown, (f.__name or "an F_on frame") .. " is hidden")
    end
    assertEqual(frameNames(onScreen(mock)), "", "and nothing of the addon's is left on screen")
end)

-- ── 6. Fire anyway: no write, no line, no frame ──────────────────────────────────────────────

test("disabled 6: combat edges and a skin change write nothing, say nothing, show nothing", function()
    -- The addon watches no event, so no fire can reach a handler of its own (the deviation row).
    -- What CAN still reach it while disabled is the skin engine's OnLooksChanged, through a skin
    -- change another addon's "Copy to every Ka0s addon" makes; that must open nothing.
    -- The one-way listener gates on the disabled state (slash-commands-§7, the one-way exception):
    -- a showroom built earlier and stood down since runs no section redraw on that change.
    -- red under: an OnLooksChanged handler that builds or shows the showroom, or one that runs the
    -- section redraws without its stood-down / hidden gate (modules/Showroom.lua).
    local NS, mock = up()
    NS.Showroom.Show()
    local redrawn = 0
    NS.Showroom.OnRedraw(function() redrawn = redrawn + 1 end)
    switchOff(NS)
    mock.__resetSvWrites()
    local marked = #mock.prints
    assertEqual(mock.__fire("PLAYER_REGEN_DISABLED"), 0, "the combat edge reached nobody")
    assertEqual(mock.__fire("PLAYER_REGEN_ENABLED"), 0, "nor did its end")
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    Skin:SetChoice(NAME, "ka0s", "obsidian")
    assertEqual(#mock.__svWrites(), 0, "zero SavedVariables writes")
    assertEqual(#mock.prints - marked, 0, "zero printed lines")
    assertFalse(showroomVisible(mock), "zero frames shown")
    assertEqual(redrawn, 0, "zero section redraws")
end)

-- ── 7. The slash surface (not the stand-down) ────────────────────────────────────────────────

test("disabled 7: every reserved verb answers normally, and the bare /st opens the panel", function()
    local NS, mock = up()
    switchOff(NS)
    local H = helpers(NS)
    assertTrue(anyLine(lines(NS, mock, "version"), "v" .. NS.addon.VERSION), "version prints")
    assertTrue(#lines(NS, mock, "list") > 1, "list reads the schema")
    assertTrue(anyLine(lines(NS, mock, "get skin.skin"), "skin.skin"), "get reads a setting")
    lines(NS, mock, "set scale 1.5")
    assertEqual(H.Get("scale"), 1.5, "set REPAIRS a setting while the addon is off")
    lines(NS, mock, "reset scale")
    assertEqual(H.Get("scale"), NS.C.scale, "reset restores its default")
    assertFalse(anyLine(lines(NS, mock, "debug on"), REFUSAL), "debug is a diagnostic, not a feature")
    NS.addon:OnSlashCommand("debug off")
    assertFalse(anyLine(lines(NS, mock, "diagnostics"), REFUSAL), "`diagnostics` is not refused")
    assertFalse(anyLine(lines(NS, mock, "perf"), REFUSAL), "`perf` is reserved and live")
    assertTrue(#lines(NS, mock, "help") > #NS.addon.COMMANDS, "the whole index prints")
    local opened = #mock.openedTo
    NS.addon:OnSlashCommand("")
    assertTrue(#mock.openedTo > opened, "the bare /st opens the settings panel")
    NS.addon:OnSlashCommand("config")
    assertTrue(#mock.openedTo > opened + 1, "and so does `config`")
end)

--- The feature verbs: the COMMANDS entries outside the dispatcher's live set (the library's
--- LIVE_VERBS plus `profile`, settings/Slash.lua). Every other verb answers normally while disabled.
local FEATURE_VERBS = { show = true, widths = true, skin = true }

test("disabled 7: every verb in COMMANDS gives its normal answer or exactly one refusal line",
function()
    -- red under: a feature verb that runs while disabled (widths measuring, skin opening the
    -- picker), a live verb the dispatcher starts refusing, or a new verb added to COMMANDS without
    -- a class here (it lands in the normal branch and must not answer with the refusal).
    local NS, mock = up()
    local refusalLine = NS.PREFIX .. " " .. NS.SlashCommands:DisabledLine()
    local refused, seen = {}, {}
    for _, entry in ipairs(NS.addon.COMMANDS) do
        local verb = entry[1]
        seen[verb] = true
        switchOff(NS)
        mock.__resetSvWrites()
        local out = lines(NS, mock, verb)
        local isRefusal = #out == 1 and out[1] == refusalLine
        if FEATURE_VERBS[verb] then
            assertTrue(isRefusal, "`" .. verb .. "` answers exactly one refusal line, got "
                .. #out .. ": " .. tostring(out[1]))
            assertEqual(#mock.__svWrites(), 0, "`" .. verb .. "`'s refusal writes nothing")
            assertFalse(showroomVisible(mock), "`" .. verb .. "`'s refusal shows nothing")
            refused[#refused + 1] = verb
        else
            assertFalse(isRefusal, "`" .. verb .. "` is live and answers normally, not with the refusal")
        end
    end
    for verb in pairs(FEATURE_VERBS) do
        assertTrue(seen[verb], "`" .. verb .. "` is still a COMMANDS entry (the table above is not stale)")
    end
    assertEqual(joined(refused), "show, widths, skin", "the refused verbs, in help order")
end)

test("disabled 7: the feature verb answers exactly one refusal line by hold, and writes nothing",
function()
    local NS, mock = up()
    switchOff(NS)
    mock.__resetSvWrites()
    local out = lines(NS, mock, "show")
    assertEqual(#out, 1, "`show` answers on exactly one line")
    assertTrue(out[1]:find(REFUSAL, 1, true) ~= nil, "saying the addon is disabled")
    assertTrue(out[1]:find("/st enable", 1, true) ~= nil, "naming the verb that undoes it")
    assertEqual(#mock.__svWrites(), 0, "and the refusal reached no write seam")

    switchOn(NS)
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    out = lines(NS, mock, "show")
    assertEqual(#out, 1, "under the perf hold alone, one line")
    assertEqual(out[1], NS.PREFIX .. " " .. PERF_LINE, "the collection's perf line, pinned")
    assertNil(out[1]:find(REFUSAL, 1, true), "never the disabled line")
    NS.Lifecycle:Release(NS.HOLD_PERF)
end)

--- The first-run skin picker's window, when it is on screen.
local function pickerVisible(mock)
    return frameNames(onScreen(mock)):find("LibKa0sSkinPicker", 1, true) ~= nil
end

--- Up, the profile not yet asked, and the perf hold taken alone, with the console logging.
local function capturing()
    local NS, mock = up()
    NS.StandDownSkinPicker()
    NS.State.debug = true
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    assertFalse(pickerVisible(mock), "the picker is down as the capture starts")
    return NS, mock
end

test("disabled 7: under the perf hold every feature verb answers the capture line and does nothing else",
function()
    -- red under: no isPerfHeld on the slash descriptor (widths writes its report, and the log has
    -- no [Cmd] line for the refusal).
    local NS, mock = capturing()
    for _, verb in ipairs({ "show", "widths", "skin" }) do
        mock.__resetSvWrites()
        local mark = #NS.DebugLog.buffer
        local out = lines(NS, mock, verb)
        assertEqual(#out, 1, "`" .. verb .. "` answers on exactly one line")
        assertEqual(out[1], NS.PREFIX .. " " .. PERF_LINE, "`" .. verb .. "`: the perf line")
        assertFalse(pickerVisible(mock), "`" .. verb .. "` opens no picker")
        assertFalse(showroomVisible(mock), "`" .. verb .. "` opens no showroom")
        assertEqual(#mock.__svWrites(), 0, "`" .. verb .. "` writes nothing")
        assertEqual(#NS.DebugLog.buffer - mark, 1, "`" .. verb .. "` leaves the refusal in the log, and no report")
        assertTrue(NS.DebugLog.buffer[#NS.DebugLog.buffer]:find("refused " .. verb, 1, true) ~= nil,
            "the dispatcher's own line")
    end
    NS.Lifecycle:Release(NS.HOLD_PERF)
end)

test("disabled 7: the routes past the dispatcher refuse under the perf hold too", function()
    -- red under: no StandDownRefusal check in NS.RunSkinVerb (the launcher's Open skin selector
    -- opens the picker mid-capture) or in NS.Fonts.PrintWidths (the measurement runs).
    local NS, mock = capturing()
    local mark = #mock.prints
    mock.ldbObjects[NAME].OnClick(mock.UIParent, "RightButton")
    mock.menu.last:Press("Open skin selector")
    assertEqual(#mock.prints - mark, 1, "the menu entry answers on one line")
    assertEqual(mock.prints[#mock.prints], NS.PREFIX .. " " .. PERF_LINE, "the perf line")
    assertFalse(pickerVisible(mock), "and opens no picker")

    local win, why = NS.RunSkinVerb()
    assertNil(win, "the verb's act shows nothing")
    assertEqual(why, "suspended", "and says why")

    mark = #mock.prints
    local logged = #NS.DebugLog.buffer
    assertEqual(#NS.Fonts.PrintWidths(), 0, "nothing measured")
    assertEqual(#mock.prints - mark, 1, "one line")
    assertEqual(mock.prints[#mock.prints], NS.PREFIX .. " " .. PERF_LINE, "the perf line")
    assertEqual(#NS.DebugLog.buffer, logged, "and no report")
    NS.Lifecycle:Release(NS.HOLD_PERF)
end)

test("disabled 7: a profile switch during a capture does not bring the first-run picker up", function()
    -- red under: NS.MaybeShowSkinPicker reading `enabled` and not the latch (SKT-13).
    local NS, mock = capturing()
    NS.addon.db:SetProfile("Fresh")
    assertFalse(pickerVisible(mock), "no picker mid-capture")
    NS.Lifecycle:Release(NS.HOLD_PERF)
    assertTrue(NS.MaybeShowSkinPicker(), "asked again once it is over, it shows")
    assertTrue(pickerVisible(mock), "the profile was not marked seen")
end)

-- ── 8. The launcher and the key binding ──────────────────────────────────────────────────────

test("disabled 8: left-click opens the panel; right-click's menu grays Show window", function()
    local NS, mock = up()
    switchOff(NS)
    local object = mock.ldbObjects[NAME]
    assertTrue(object ~= nil, "the broker object survives the stand-down")
    mock.__resetSvWrites()
    local mark, opened = #mock.prints, #mock.openedTo
    object.OnClick(mock.UIParent, "LeftButton")
    assertEqual(#mock.openedTo, opened + 1, "left-click opens the panel, in either state")
    assertEqual(#mock.prints - mark, 0, "and prints no refusal")
    object.OnClick(mock.UIParent, "RightButton")
    local menu = mock.menu.last
    assertTrue(menu ~= nil, "right-click opens the options menu")
    assertTrue(menu:Find("Enabled").enabled, "Enabled stays live")
    assertFalse(menu:Find("Show window").enabled, "Show window is grayed while disabled")
    menu:Click("Show window")
    assertEqual(#mock.__svWrites(), 0, "a click on a disabled addon writes NOTHING")
    assertFalse(showroomVisible(mock), "and shows nothing")
end)

test("disabled 8: the Show window key press refuses by hold: the disabled line, then the perf line",
function()
    local NS, mock = up()
    local button = mock.frames[BUTTON]
    assertTrue(button ~= nil, "the binding's button survives the stand-down")
    local function press() return button:GetScript("OnClick")(button, "LeftButton", true) end

    switchOff(NS)
    mock.__resetSvWrites()
    local mark = #mock.prints
    press()
    assertEqual(#mock.prints - mark, 1, "a press while disabled answers on exactly one line")
    assertTrue(mock.prints[#mock.prints]:find(REFUSAL, 1, true) ~= nil, "the disabled line")
    assertEqual(#mock.__svWrites(), 0, "and the press wrote NOTHING")
    assertFalse(showroomVisible(mock), "and showed nothing")

    switchOn(NS)
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    mark = #mock.prints
    press()
    assertEqual(#mock.prints - mark, 1, "under the perf hold, one line")
    assertEqual(mock.prints[#mock.prints], NS.PREFIX .. " " .. PERF_LINE, "the perf line")
    assertFalse(showroomVisible(mock), "and the showroom stayed down")
    NS.Lifecycle:Release(NS.HOLD_PERF)
end)

test("disabled 8: under the perf hold alone the launcher still reads Enabled, as the panel does",
function()
    -- launcher-§1/§2: the menu tick and the tooltip status read the DISABLED hold, the same state
    -- the panel's Master-controls row and the dispatcher read, never the either-hold latch. A
    -- capture is not the player turning the addon off.
    -- red under: core/LauncherSetup.lua's isEnabled reading `not NS.IsStoodDown()` again.
    local NS, mock = up()
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    assertTrue(NS.IsStoodDown(), "the perf hold stands the addon down")
    assertFalse(NS.IsDisabled(), "but it is not the disabled state")
    local object = mock.ldbObjects[NAME]
    object.OnClick(mock.UIParent, "RightButton")
    assertTrue(mock.menu.last:Checked("Enabled"), "the menu's Enabled entry stays ticked")
    local tt = { lines = {} }
    function tt:AddLine(text) self.lines[#self.lines + 1] = text end
    object.OnTooltipShow(tt)
    local status
    for _, l in ipairs(tt.lines) do
        local p = l:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        if p:find("^Enabled:") then status = p end
    end
    assertEqual(status, "Enabled: Yes", "the tooltip reports Enabled: Yes, as the panel does")
    NS.Lifecycle:Release(NS.HOLD_PERF)
end)

test("disabled 8: with LibKa0s absent the button still exists and a press refuses on the stub's line",
function()
    local NS, _, mock = T.newAddon{ skip = T.loadAddon.libFiles }
    local button = mock.frames[BUTTON]
    assertTrue(button ~= nil, "the button is created without the library")
    NS.Lifecycle:Hold(NS.HOLD_DISABLED)
    local mark = #mock.prints
    button:GetScript("OnClick")(button, "LeftButton", true)
    local own = {}
    for i = mark + 1, #mock.prints do
        if not mock.prints[i]:find("library is missing", 1, true) then own[#own + 1] = mock.prints[i] end
    end
    assertEqual(#own, 1, "one line")
    assertEqual(own[1], NS.PREFIX .. " " .. NS.SlashCommands:DisabledLine(), "the stub's disabled line")
    NS.Lifecycle:Release(NS.HOLD_DISABLED)
end)

-- ── 9. Re-enable from current state ──────────────────────────────────────────────────────────

test("disabled 9: re-enabling restores the (empty) registration set and reopens nothing", function()
    local NS, mock = up()
    NS.Showroom.Show()
    switchOff(NS)
    switchOn(NS)
    assertEqual(joined(regNames(mock)), "", "the same set: still empty")
    assertFalse(showroomVisible(mock), "the window opens only when the player asks")
    NS.Showroom.Show()
    assertTrue(showroomVisible(mock), "and it does open again")
end)

test("disabled 9: a setting changed WHILE DISABLED is what the rebuild reflects", function()
    local NS, mock = up()
    NS.Showroom.Show()
    switchOff(NS)
    NS.addon:OnSlashCommand("set scale 1.5")
    switchOn(NS)
    NS.Showroom.Show()
    assertEqual(mock.frames[WINDOW]:GetScale(), 1.5, "the scale changed while off is the one shown")
end)

-- ── 10. The latch ────────────────────────────────────────────────────────────────────────────

test("disabled 10: releasing the perf hold does NOT resurrect an addon `disabled` still holds down",
function()
    -- red under: a Release that stands the addon up without asking the latch whether a hold remains.
    local NS = up()
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    switchOff(NS)
    NS.Lifecycle:Release(NS.HOLD_PERF)
    assertTrue(NS.IsStoodDown(), "still down: `disabled` is still held")
    switchOn(NS)
    assertFalse(NS.IsStoodDown(), "and only the LAST release stands it up")
end)

test("disabled 10: the other order — disabled first, perf released last", function()
    local NS = up()
    switchOff(NS)
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    switchOn(NS)
    assertTrue(NS.IsStoodDown(), "still down: the perf hold outlived the player's switch")
    assertEqual(joined(NS.Lifecycle:Holds()), "perf", "and it is the only one left")
    NS.Lifecycle:Release(NS.HOLD_PERF)
    assertFalse(NS.IsStoodDown(), "now it stands up")
end)

test("disabled 10: the latch persists nothing", function()
    local NS, mock = up()
    mock.__resetSvWrites()
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    NS.Lifecycle:Release(NS.HOLD_PERF)
    assertEqual(#mock.__svWrites(), 0, "a perf hold and its release wrote nothing to disk")
end)

-- ── what survives ────────────────────────────────────────────────────────────────────────────

test("disabled: the chat command, the db, the launcher and the skin owner all survive", function()
    local NS, mock = up()
    switchOff(NS)
    local console = mock.__libs["AceConsole-3.0"]
    assertTrue(console.commands["st"] ~= nil, "the chat command is still registered")
    assertTrue(console.commands["skintester"] ~= nil, "and so is its alias")
    assertTrue(NS.addon.db ~= nil, "the AceDB handle survives")
    assertTrue(mock.ldbObjects[NAME] ~= nil, "the launcher registration survives")
    assertTrue(mock.LibStub("LibKa0s-Skin-1.0"):IsOwner(NAME), "and so does the skin owner")
end)

test("disabled: a profile switch that flips `enabled` is re-evaluated, both ways", function()
    local NS = up()
    NS.addon.db:SetProfile("off-profile")
    helpers(NS).Set("enabled", false)
    assertTrue(NS.IsStoodDown())
    NS.addon.db:SetProfile("Default")
    assertFalse(NS.IsStoodDown(), "the enabled default profile stood it back up")
end)
