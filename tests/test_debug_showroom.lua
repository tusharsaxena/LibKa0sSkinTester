-- tests/test_debug_showroom.lua — what the debug trace says about the showroom window and its skin
-- cards (debug-logging-§4, §8, §9), row by row of docs/debug-coverage/2026-12-30/03_FIX_LIST.md:
-- DC-1 (nothing is built with logging off), DC-2 (a refused open names its reason), DC-4 (a section
-- that failed is kept for the log and the report), DC-5 (a redraw names the skin, and a held one says
-- so), DC-7 (Escape), DC-10 (a pick writes no line of its own) and DC-11 (a surface this client lacks).

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local NAME = "LibKa0sSkinTesterShowroom"

--- What the console gained while `fn` ran, as "[Tag] message" lines.
local function traced(NS, fn)
    local buf = NS.DebugLog.buffer
    local before, out = #buf, {}
    fn()
    for i = before + 1, #buf do out[#out + 1] = (buf[i]:gsub("^.- | ", "")) end
    return out
end

--- The lines of `tag` among `lines`, joined, so a case can state the whole of them.
local function of(lines, tag)
    local out = {}
    for _, l in ipairs(lines) do if l:find("[" .. tag .. "]", 1, true) == 1 then out[#out + 1] = l end end
    return table.concat(out, "\n")
end

--- A value that counts how often it is turned into text.
local function counted(text)
    local seen = { n = 0 }
    return setmetatable({}, { __tostring = function() seen.n = seen.n + 1; return text end }), seen
end

local function logging(opts)
    local NS, env, mock = T.enableSeen(opts)
    NS.State.debug = true
    return NS, mock, env
end

-- ── DC-1: logging off builds nothing ─────────────────────────────────────────────────────────

test("debug off: a profile switch turns no name into text (DC-1)", function()
    -- red under: tostring(key) in the call's own arguments (core/LibKa0sSkinTester.lua).
    local NS = T.enableSeen()
    local key, seen = counted("Alt")
    NS.addon:OnProfileChanged("OnProfileChanged", NS.addon.db, key)
    assertEqual(seen.n, 0, "nothing was stringified")
end)

test("debug off: the showroom's first open hands its timer no text (DC-1)", function()
    -- red under: the section counts formatted before timer:Done, which checks the flag inside.
    local NS = T.enableSeen()
    local extras = {}
    local function open(on)
        local fresh = on and logging() or NS
        fresh.DebugLog.OpenTimer = function()
            return { Mark = function() end, Done = function(_, extra) extras[#extras + 1] = extra or "none" end }
        end
        fresh.Showroom.Show()
    end
    open(false)
    assertEqual(extras[1], "none", "off: no text")
    open(true)
    assertTrue(tostring(extras[2]):find("of %d+ sections, %d+ stepped") ~= nil, "on: the counts, as before")
end)

test("debug off: the stepped build's forwarder turns nothing into text (DC-1)", function()
    -- red under: tostring(tag), tostring(msg) in the Stepper descriptor's `debug`.
    local NS, _, mock = T.enableSeen()
    local St, sink = mock.LibStub("LibKa0s-Stepper-1.0"), nil
    local real = St.New
    St.New = function(self, spec) sink = spec.debug; return real(self, spec) end
    mock.C_Timer.NewTimer = function() return { Cancel = function() end } end
    NS.Showroom.Show()
    St.New = real
    local msg, seen = counted("10 steps")
    sink("showroom sections", msg)
    assertEqual(seen.n, 0, "nothing was stringified")
    NS.State.debug = true
    assertEqual(of(traced(NS, function() sink("showroom sections", "10 steps") end), "Showroom"),
        "[Showroom] showroom sections: 10 steps", "and the line reads as it did")
end)

-- ── DC-2: a refused open ─────────────────────────────────────────────────────────────────────

test("debug: a refused open names its reason, one line each (DC-2)", function()
    -- red under: R.Show printing its refusal to chat alone.
    local NS = logging()
    local function refused(before, after)
        before()
        local lines = traced(NS, function() NS.Showroom.Show() end)
        after()
        return table.concat(lines, "\n")
    end
    local Set = NS.SchemaRuntime.Set
    assertEqual(refused(function() Set("alpha", 0) end, function() Set("alpha", 1) end),
        "[Showroom] not opened: opacity is 0")
    assertEqual(refused(function() Set("enabled", false) end, function() Set("enabled", true) end),
        "[Showroom] not opened: switched off")
    assertEqual(refused(function() NS.Lifecycle:Hold(NS.HOLD_PERF) end,
        function() NS.Lifecycle:Release(NS.HOLD_PERF) end),
        "[Showroom] not opened: a performance capture is running")
    NS.State.debug = false
    Set("alpha", 0)
    assertEqual(#traced(NS, function() NS.Showroom.Show() end), 0, "logging off writes nothing")
end)

test("debug: a `/st show` the dispatcher refuses gets no second line (DC-2)", function()
    -- red under: a host line beside the library's own [Cmd] refusal (debug-logging-§4).
    local NS = logging()
    NS.SchemaRuntime.Set("enabled", false)
    local lines = traced(NS, function() NS.addon:OnSlashCommand("show") end)
    assertEqual(of(lines, "Showroom"), "", "the dispatcher's line stands alone")
    assertEqual(#lines, 1)
end)

-- ── DC-4: a section that failed ──────────────────────────────────────────────────────────────

local function broken()
    local NS, _, mock = T.enableSeen()
    NS.Showroom.AddSection("broken", "Broken", function() error("a planted error", 0) end)
    return NS, mock
end

test("debug: a section that failed with logging off is said once logging is on, once (DC-4)", function()
    -- red under: NS.DebugErrorOnce alone, which forgets an error nobody was logging.
    local NS = broken()
    assertEqual(#traced(NS, function() NS.Showroom.Show() end), 0, "logging off writes nothing")
    local lines = traced(NS, function() NS.addon:OnSlashCommand("debug on") end)
    assertEqual(of(lines, "Showroom"), "[Showroom] section broken failed: a planted error")
    NS.addon:OnSlashCommand("debug off")
    assertEqual(of(traced(NS, function() NS.addon:OnSlashCommand("debug on") end), "Showroom"), "", "once")
end)

test("debug: with logging on a failed section writes its line as it fails (DC-4)", function()
    local NS = broken()
    NS.State.debug = true
    local lines = of(traced(NS, function() NS.Showroom.Show() end), "Showroom")
    assertTrue(lines:find("[Showroom] section broken failed: a planted error", 1, true) ~= nil, lines)
end)

test("debug: the report names a failed section, and the window's caption points at it (DC-4)", function()
    -- red under: no failure kept on the showroom, or the caption still sending the player to /reload.
    local NS = broken()
    local caption
    local real = NS.Showroom.Caption
    NS.Showroom.Caption = function(parent, text) caption = text; return real(parent, text) end
    NS.Showroom.Show()
    NS.Showroom.Caption = real
    assertEqual(caption, "This section could not be built. /st diagnostics says why.")
    local lines = traced(NS, function() NS.addon:OnSlashCommand("diagnostics") end)
    assertTrue(of(lines, "Diag"):find("failed sections: broken: a planted error", 1, true) ~= nil,
        "the report names the section and its error")
end)

test("debug: the report has no failed-sections line when none failed (DC-4)", function()
    local NS = T.enableSeen()
    NS.Showroom.Show()
    local lines = traced(NS, function() NS.addon:OnSlashCommand("diagnostics") end)
    assertTrue(of(lines, "Diag"):find("failed sections", 1, true) == nil)
end)

-- ── DC-5: the redraw ─────────────────────────────────────────────────────────────────────────

test("debug: a redraw names the skin worn (DC-5)", function()
    -- red under: the bare "skin changed".
    local NS = logging()
    NS.Showroom.Show()
    local lines = traced(NS, function() NS.ApplySkinChoice("ka0s", "obsidian") end)
    assertEqual(of(lines, "Showroom"), "[Showroom] redrawn in ka0s:obsidian")
end)

test("debug: a change under a closed window is one held line, and the open flushes it (DC-5)", function()
    -- red under: the closed window's early return with no line, so a held redraw never shows.
    local NS = logging()
    NS.Showroom.Show()
    NS.Showroom.Hide()
    local held = "[Showroom] look changed to ka0s:obsidian: redraw waits for the window"
    local function change()
        return of(traced(NS, function()
            NS.ApplySkinChoice("ka0s", "obsidian")
            NS.ApplySkinIgnore(true, nil)
            NS.ApplySkinIgnore(false, nil)
        end), "Showroom")
    end
    assertEqual(change(), held, "three changes to one skin, one line")
    assertEqual(of(traced(NS, function() NS.Showroom.Show() end), "Showroom"),
        "[Showroom] held redraw done\n[Showroom] shown")
    NS.Showroom.Hide()
    NS.ApplySkinChoice("ka0s", "ka0s")
    NS.Showroom.Show()
    NS.Showroom.Hide()
    assertEqual(change(), held, "held again later, said again")
    NS.State.debug = false
    assertEqual(#traced(NS, function() NS.ApplySkinChoice("ka0s", "glass") end), 0, "logging off writes nothing")
end)

-- ── DC-7: Escape ─────────────────────────────────────────────────────────────────────────────

test("debug: Escape leaves its own line, and every other close keeps its one (DC-7)", function()
    -- red under: no line in the window's OnHide, or one there that R.Hide's own hide sets off too.
    local NS, mock = logging()
    local R = NS.Showroom
    R.Show()
    local f = mock.frames[NAME]
    local function closing(fn) return of(traced(NS, fn), "Showroom") end
    assertEqual(closing(function() f:Hide() end), "[Showroom] hidden (Escape)")   -- UISpecialFrames' Hide
    R.Show()
    assertEqual(closing(function() R.Hide() end), "[Showroom] hidden")
    R.Show()
    assertEqual(closing(function() NS.SchemaRuntime.Set("enabled", false) end), "[Showroom] hidden")
    NS.SchemaRuntime.Set("enabled", true)
    R.Show()
    assertEqual(closing(function() f.__fire("OnHide") end), "", "the whole interface hidden is no close")
end)

test("debug: a close that fades out is one line, and Escape during the fade adds none (DC-7)", function()
    -- red under: the fader's own Hide at the end of the ramp read as Escape.
    local NS, mock = logging()
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    W.FadeMode("live")
    local R = NS.Showroom
    local function step() for _ = 1, 40 do W.FadeStep(0.1) end end
    R.Show() step()
    assertEqual(of(traced(NS, function() R.Hide() step() end), "Showroom"), "[Showroom] hidden")
    R.Show() step()
    assertEqual(of(traced(NS, function()
        R.Hide()
        mock.frames[NAME]:Hide()
        step()
    end), "Showroom"), "[Showroom] hidden")
    R.Show() step()
    -- reopened while it fades out, then Escape: that one is Escape's
    assertEqual(of(traced(NS, function()
        R.Hide()
        R.Show()
        step()
        mock.frames[NAME]:Hide()
        step()
    end), "Showroom"), "[Showroom] hidden\n[Showroom] shown\n[Showroom] hidden (Escape)")
    W.FadeMode(nil)
end)

-- ── DC-10: a pick ────────────────────────────────────────────────────────────────────────────

test("debug: a pick that changed the skin writes no [Selector] line; one that did not writes one (DC-10)", function()
    -- red under: "pick <key> changed=true" beside the [Set] and [Showroom] lines that say the same.
    local NS = logging()
    NS.Showroom.Show()
    local Sel = NS.Selector
    assertEqual(of(traced(NS, function() Sel.Pick("obsidian") end), "Selector"), "")
    assertEqual(of(traced(NS, function() Sel.Pick("obsidian") end), "Selector"),
        "[Selector] obsidian is already worn")
    assertEqual(of(traced(NS, function() Sel.PickSource("eui") end), "Selector"), "")
    assertEqual(of(traced(NS, function() Sel.PickSource("eui") end), "Selector"),
        "[Selector] source eui is already chosen")
end)

-- ── DC-11: what this client lacks ────────────────────────────────────────────────────────────

--- An addon whose client refuses the templates in `lacks` (template or frame kind → true).
local function lacking(lacks)
    return T.enableSeen{ mock = function(m)
        local create = m.CreateFrame
        m.CreateFrame = function(kind, name, parent, template, ...)
            if lacks[kind] or lacks[template or ""] then error("unknown template") end
            return create(kind, name, parent, template, ...)
        end
    end }
end

test("debug: a template this client lacks is named once, held until logging is on (DC-11)", function()
    -- red under: the silent fallbacks in modules/ShowroomOwner.lua and modules/ShowroomControls.lua.
    local NS = lacking{ SettingsFrameTemplate = true, DropdownButton = true }
    assertEqual(#traced(NS, function() NS.Showroom.Show() end), 0, "logging off writes nothing")
    local lines = of(traced(NS, function() NS.addon:OnSlashCommand("debug on") end), "Showroom")
    assertEqual(lines, "[Showroom] WowStyle1DropdownTemplate is not in this client: a label is shown\n"
        .. "[Showroom] SettingsFrameTemplate is not in this client: a plain frame is shown")
end)

test("debug: a client without AceGUI is one line, not one a sample (DC-11)", function()
    -- red under: a line in each of the four samples that asks for AceGUI.
    local NS, mock = logging()
    local real = mock.LibStub
    mock.LibStub = setmetatable({}, {
        __index = real,
        __call = function(_, major, silent)
            if major == "AceGUI-3.0" then return nil end
            return real(major, silent)
        end,
    })
    local lines = of(traced(NS, function() NS.Showroom.Show() end), "Showroom")
    mock.LibStub = real
    local _, n = lines:gsub("AceGUI%-3%.0 is not in this client: its samples are not drawn", "")
    assertEqual(n, 1, lines)
end)

test("debug: a client with everything names nothing missing (DC-11)", function()
    local NS = logging()
    local lines = of(traced(NS, function() NS.Showroom.Show() end), "Showroom")
    assertTrue(lines:find("not in this client", 1, true) == nil, lines)
end)
