-- tests/test_showroom_fade.lua — the fade (LibKa0s#98, FF-2): the General page's Window tab, the
-- config the fader reads, and the showroom window shown and hidden through the fader.
--
-- Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER (calls C1-C5, C8); standalone-windows'
-- *Fading in and out* and options-ui-§24 (WowAddonStandards v2.133.0). The kit (revision 76) runs every
-- fade instantly, so the end-state cases need nothing; the ramp cases set W.FadeMode("live"), step the
-- clock with W.FadeStep and always restore with an explicit W.FadeMode(nil).

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local ADDON = "LibKa0sSkinTester"
local NAME = "LibKa0sSkinTesterShowroom"

local function W(mock) return mock.LibStub("LibKa0s-Widgets-1.0") end

local function near(a, b) return type(a) == "number" and math.abs(a - b) < 1e-6 end

local function opened()
    local NS, _, mock = T.enableSeen()
    NS.Showroom.Show()
    return NS, mock, mock.frames[NAME]
end

--- Run `fn` with the fader in live mode, restoring the mode whatever `fn` does.
local function live(mock, fn)
    local w = W(mock)
    w.FadeMode("live")
    local ok, err = pcall(fn, w)
    w.FadeFinish()
    w.FadeMode(nil)
    if not ok then error(err, 0) end
end

local function rowAt(NS, path)
    for _, row in ipairs(NS.addon.Settings.Schema) do
        if row.path == path then return row end
    end
end

-- ── the Window tab (C1, C2; options-ui-§24) ──────────────────────────────────────────────────

test("fade: the General page carries the Window tab's library rows, in order", function()
    -- red under: no O.FadeRows in the schema, so the General page has no Window tab.
    local NS = T.newAddon()
    local want = {
        { "general.fade",    "bool",   true, "Fade windows and displays" },
        { "general.fadeIn",  "number", 0.2,  "Fade-in duration (s)" },
        { "general.fadeOut", "number", 0.2,  "Fade-out duration (s)" },
        { "general.toolScale", "number", 1,  "Tool window scale" },
    }
    local at
    for i, row in ipairs(NS.addon.Settings.Schema) do
        if row.path == "general.fade" then at = i end
    end
    assertTrue(at ~= nil, "the fade row is in the schema")
    for k, w in ipairs(want) do
        local row = NS.addon.Settings.Schema[at + k - 1]
        assertEqual(row.path, w[1], "row " .. k .. "'s path")
        assertEqual(row.type, w[2], w[1] .. "'s type")
        assertEqual(row.default, w[3], w[1] .. "'s default")
        assertEqual(row.label, w[4], w[1] .. "'s label, the library's word")
        assertEqual(row.group, "Window", w[1] .. " sits on the Window tab")
        assertEqual(row.page or "general", "general", w[1] .. " is the General page's")
        assertEqual(row.section, "general", w[1] .. " lists under general")
    end
    local slider = rowAt(NS, "general.fadeIn")
    assertEqual(slider.min, 0, "the slider's floor")
    assertEqual(slider.max, 1, "the slider's ceiling")
    assertEqual(slider.step, 0.05, "the slider's step")
end)

-- LibKa0s#167 (v1.148.0): FadeRows' opt-in fourth row.
test("window tab: Tool window scale is the fourth row, 0.5 to 2, default 1", function()
    -- red under: FadeRows without `toolScale = true` (three rows), or no `general.toolScale` default.
    local NS, _, mock = T.enableSeen()
    local rows, w = {}, W(mock)
    for _, r in ipairs(NS.addon.Settings.Schema) do
        if r.group == "Window" then rows[#rows + 1] = r end
    end
    assertEqual(#rows, 4)
    local row = rows[4]
    assertEqual(row.path, "general.toolScale")
    assertEqual(row.default, 1)
    assertEqual(row.min, 0.5)
    assertEqual(row.max, 2)
    assertTrue(near(row.step, 0.05), "step")
    assertEqual(row.disabledIf, nil, "the fade switch does not dim it")
    assertEqual(NS.C.general.toolScale, 1, "the default is written once, in NS.C")
    assertEqual(NS.addon.db.profile.general.toolScale, 1, "the profile default")
    assertEqual(w.ToolScale(ADDON), 1)
    NS.SchemaRuntime.Set("general.toolScale", 1.5)
    assertTrue(near(w.ToolScale(ADDON), 1.5), "the library reads the profile")
end)

test("window tab: a new Tool window scale reaches the open debug console at once", function()
    -- red under: a host onChange put over the library's (the console keeps its size until reopened).
    local NS = T.enableSeen()
    NS.DebugLog:Show()
    local f = NS.DebugLog._frameForTest
    assertTrue(f ~= nil and f:IsShown(), "the console is open")
    local got = {}
    f.SetScale = function(_, s) got[#got + 1] = s end
    f.GetScale = function() return got[#got] or 1 end
    NS.SchemaRuntime.Set("general.toolScale", 1.5)
    NS.SchemaRuntime.Set("general.toolScale", 1)
    NS.DebugLog:Hide()
    assertEqual(#got, 2, "resized on each write, while open")
    assertTrue(near(got[1], 1.5) and near(got[2], 1), table.concat(got, ","))
end)

-- LibKa0s#179 (v1.149.0): the tooltip is composed from the windows settings/Panel.lua names. This addon opens
-- four of the library's seven, and its Master controls hold a Master scale row.
test("window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale", function()
    -- red under: `toolScale = true` (no window named), a window this addon cannot open named, one it
    -- opens left out, or masterScale left out.
    local NS = T.newAddon()
    local tip = rowAt(NS, "general.toolScale").desc
    for word, here in pairs({ ["debug console"] = true, copy = true, performance = true, ["skin picker"] = true,
                              export = false, simulator = false, icon = false }) do
        assertEqual(tip:find(word, 1, true) ~= nil, here, word .. ": " .. tip)
    end
    assertEqual(rowAt(NS, "scale").label, "Master scale", "the row the last sentence speaks of")
    assertEqual(tip, "Scales this addon's debug console, copy, performance and skin picker windows. " ..
        "Separate from Master scale.")
end)

-- LibKa0s#168 (v1.148.0): the library adds "Default: <value>." to a composed row's tooltip at the hover.
test("window tab: a composed row's tooltip says its default once", function()
    -- red under: a row rebuilt without the library's stamp, or words that already say the default.
    local NS, _, mock = T.enableSeen()
    local H = NS.addon.Settings.Helpers
    local ctx, tip = H.__panelFor("general"), mock.GameTooltip
    for path, want in pairs({ scale = "Default: 1.", ["general.fadeIn"] = "Default: 0.2 seconds.",
                              ["general.toolScale"] = "Default: 1." }) do
        local widget, body = H.RenderField(ctx, rowAt(NS, path), H.EnsureScroll(ctx)), ""
        tip.AddLine = function(_, text) body = body .. tostring(text) end
        widget:__fire("OnEnter")
        tip.AddLine = nil
        local _, n = body:gsub("Default: ", "")
        assertEqual(n, 1, path .. ": " .. body)
        assertTrue(body:find(want, 1, true) ~= nil, path .. ": " .. body)
    end
end)

test("fade: a new profile stores the fade on, 0.2 s in and 0.2 s out", function()
    -- red under: no general.* keys in defaults/Profile.lua (the profile would hold no fade settings).
    local NS = T.enableSeen()
    local g = NS.addon.db.profile.general
    assertTrue(type(g) == "table", "the profile's general table")
    assertEqual(g.fade, true, "fade on")
    assertEqual(g.fadeIn, 0.2, "fade-in")
    assertEqual(g.fadeOut, 0.2, "fade-out")
    assertEqual(NS.C.general.fade, true, "the default is written once, in NS.C")
end)

test("fade: the fader reads this addon's profile, so a setting write takes at once", function()
    -- red under: no W.RegisterFade in OnInitialize (FadeConfig answers the library defaults whatever
    -- the profile says, and the library's own windows ignore the setting).
    local NS, _, mock = T.enableSeen()
    local w = W(mock)
    NS.SchemaRuntime.Set("general.fadeIn", 0.5)
    NS.SchemaRuntime.Set("general.fadeOut", 0.35)
    local on, fin, fout = w.FadeConfig(ADDON)
    assertEqual(on, true, "on")
    assertTrue(near(fin, 0.5), "the fade-in follows the write")
    assertTrue(near(fout, 0.35), "the fade-out follows the write")
    NS.SchemaRuntime.Set("general.fade", false)
    assertEqual((w.FadeConfig(ADDON)), false, "off follows the write")
end)

-- ── the showroom through the fader (C3, C5) ──────────────────────────────────────────────────

test("fade: the showroom fades in on show and ends at its Master opacity", function()
    -- red under: a bare f:Show() in NS.Showroom.Show (the window blinks in at full alpha, no fade).
    local NS, mock = T.enableSeen()
    NS.SchemaRuntime.Set("alpha", 0.6)
    live(mock, function(w)
        NS.Showroom.Show()
        local f = mock.frames[NAME]
        assertTrue(f:IsShown(), "shown at once")
        assertEqual(w.FadeIsFading(f), "in", "fading in")
        assertTrue(near(f:GetAlpha(), 0), "from alpha 0")
        w.FadeStep(0.1)
        assertTrue(near(f:GetAlpha(), 0.3), "half way at half the time")
        w.FadeStep(0.2)
        assertEqual(w.FadeIsFading(f), nil, "the fade is over")
        assertTrue(near(f:GetAlpha(), 0.6), "resting at the Master opacity")
    end)
end)

test("fade: the showroom fades out on hide, reads hidden at once and keeps its opacity after", function()
    -- red under: a bare frame:Hide() in NS.Showroom.Hide, or R.IsShown reading frame:IsShown().
    local NS, mock, f = opened()
    NS.SchemaRuntime.Set("alpha", 0.8)
    live(mock, function(w)
        NS.Showroom.Hide()
        assertTrue(not NS.Showroom.IsShown(), "logically hidden from the start of the fade-out")
        assertTrue(f:IsShown(), "still on screen while it fades")
        assertEqual(w.FadeIsFading(f), "out", "fading out")
        w.FadeStep(0.25)
        assertTrue(not f:IsShown(), "hidden at the end")
        assertTrue(near(f:GetAlpha(), 0.8), "the resting alpha is put back on the hidden frame")
    end)
end)

test("fade: a second toggle during the fade-out reverses it rather than hiding again", function()
    -- red under: R.Toggle reading frame:IsShown(), which stays true during the fade-out, so the
    -- second press hides an already-hiding window.
    local NS, mock, f = opened()
    live(mock, function(w)
        NS.Showroom.Toggle()
        assertEqual(w.FadeIsFading(f), "out", "the first press fades out")
        w.FadeStep(0.1)
        NS.Showroom.Toggle()
        assertEqual(w.FadeIsFading(f), "in", "the second press reverses it")
        assertTrue(NS.Showroom.IsShown(), "logically shown again")
        w.FadeStep(0.5)
        assertTrue(f:IsShown(), "never hidden")
        assertTrue(near(f:GetAlpha(), 1), "back at its resting alpha")
    end)
end)

test("fade: a duration of 0 shows and hides the showroom at once", function()
    -- red under: a host fade that ignores the setting (any ramp at 0 s).
    local NS, mock = T.enableSeen()
    NS.SchemaRuntime.Set("general.fadeIn", 0)
    NS.SchemaRuntime.Set("general.fadeOut", 0)
    live(mock, function(w)
        NS.Showroom.Show()
        local f = mock.frames[NAME]
        assertEqual(w.FadeIsFading(f), nil, "no fade-in")
        assertTrue(near(f:GetAlpha(), 1), "at full alpha at once")
        NS.Showroom.Hide()
        assertTrue(not f:IsShown(), "hidden at once")
    end)
end)

test("fade: with the fade off the showroom shows and hides at once", function()
    -- red under: the showroom faded by a path that does not read the registered config.
    local NS, mock = T.enableSeen()
    NS.SchemaRuntime.Set("general.fade", false)
    live(mock, function(w)
        NS.Showroom.Show()
        local f = mock.frames[NAME]
        assertEqual(w.FadeIsFading(f), nil, "no fade-in")
        NS.Showroom.Hide()
        assertTrue(not f:IsShown(), "hidden at once")
    end)
end)

test("fade: an opacity change while shown is the fader's resting alpha, kept through the next fade", function()
    -- red under: ApplyWindowSettings setting the alpha bare (the next fade-in ends at the old opacity).
    local NS, mock, f = opened()
    NS.SchemaRuntime.Set("alpha", 0.5)
    assertTrue(near(f:GetAlpha(), 0.5), "the open window takes the new opacity")
    live(mock, function(w)
        NS.Showroom.Hide()
        w.FadeStep(0.5)
        NS.Showroom.Show()
        w.FadeStep(0.5)
        assertTrue(near(f:GetAlpha(), 0.5), "the fade-in ends at the new opacity")
        assertTrue(near(w.FaderOf(f):RestingAlpha(), 0.5), "the fader's resting alpha")
    end)
end)
