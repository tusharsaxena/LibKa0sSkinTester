-- tests/test_showroom_fonts.lua — the Faces and widths section and the `/st widths` probe (LibKa0s
-- v1.82.0; ST-01 of Ka0sAddonsCommonTasks docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK, D-02, D-06, D-08).
--
-- LibSharedMedia is not in the harness, so a case that measures registers a stand-in that answers a
-- path per key, and gives the probe a width: the corpus's length times the size it was set at, times
-- a per-face factor, so a ratio is a number the case can work out.

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local OWNER = "LibKa0sSkinTester"
local installPaint = dofile("tests/_kit/mock_paint.lua")

local function opened()
    local NS, _, mock = T.enableAddon{ mock = function(m) installPaint(m) end }
    NS.Showroom.Show()
    -- Every section in view: this mock has no scroll model, and these cases read the paint and redraws
    -- of sections below the first view after a skin change (THE CULL, PL-R-LibKa0sSkinTester F3).
    NS.Showroom.SetCull(false)
    return NS, mock
end

local function lib(mock) return mock.LibStub("LibKa0s-Skin-1.0") end

local function fakeLSM(mock)
    local LSM = mock.LibStub:NewLibrary("LibSharedMedia-3.0", 1) or mock.LibStub("LibSharedMedia-3.0")
    LSM.Fetch = function(_, kind, key) return ("Fonts\\%s\\%s.ttf"):format(kind, tostring(key)) end
    return LSM
end

--- Give the probe a width: #text * size, so equal sizes give equal widths.
local function armProbe(NS, mock)
    local fs = NS.Fonts.Probe()
    rawset(fs, "GetUnboundedStringWidth", function(self)
        local font = mock.__paint(self).font
        return #(self:GetText() or "") * (font and font[2] or 0)
    end)
    return fs
end

local function corpusLength(NS)
    local n = 0
    for _, line in ipairs(NS.Fonts.CORPUS) do n = n + #line end
    return n
end

test("fonts: the section is built, one face line per skin, in the library's order", function()
    local NS, mock = opened()
    assertTrue(NS.Showroom.Section("fonts") ~= nil, "built")
    local want = {}
    for _, def in ipairs(lib(mock):Skins()) do want[#want + 1] = def.key end
    assertEqual(table.concat(NS.Fonts.order, ","), table.concat(want, ","))
    for _, key in ipairs(want) do assertTrue(NS.Fonts.lines[key] ~= nil, key .. " has a line") end
end)

test("fonts: each line names its skin's body and title faces, the new faces among them", function()
    -- red under: LibKa0s before v1.82.0 (SkinDefs minor 17), whose Ka0s Default drew Oxanium.
    local NS, mock = opened()
    for _, key in ipairs(NS.Fonts.order) do
        local t, line = lib(mock):ResolveSkin(key), NS.Fonts.lines[key]
        assertEqual(line.body.faceKey, t["font.body"], key .. "'s body face")
        assertEqual(line.title.faceKey, t["font.title"], key .. "'s title face")
        assertTrue(line.body:GetText():find(t["font.body"], 1, true) ~= nil, key .. " names its body face")
    end
    assertEqual(NS.Fonts.lines.ka0s.body.faceKey, "Ka0s Prototype")
    assertEqual(NS.Fonts.lines.obsidian.title.faceKey, "Ka0s Expressway")
    assertEqual(NS.Fonts.lines.forever.body.faceKey, "Ka0s Fira Sans Medium")
end)

test("fonts: the lines draw in each face at its size, under this addon's Font outline", function()
    local NS, mock = opened()
    fakeLSM(mock)
    NS.Selector.Pick("azeroth")   -- a skin change redraws the section
    local t = lib(mock):ResolveSkin("obsidian")
    local font = mock.__paint(NS.Fonts.lines.obsidian.body).font
    assertEqual(font[1], ("Fonts\\font\\%s.ttf"):format(t["font.body"]))
    assertEqual(font[2], t["font.bodySize"])
    assertEqual(font[3], "", "HUD text only, the default, leaves window text unoutlined")
    lib(mock):SetOutline(OWNER, "all")
    font = mock.__paint(NS.Fonts.lines.obsidian.title).font
    assertEqual(font[3], "OUTLINE", "All text gives window text its outline, live")
    lib(mock):SetOutline(OWNER, "hud")
    font = mock.__paint(NS.Fonts.lines.obsidian.title).font
    assertEqual(font[3], "", "HUD text only takes it away again, live")
    assertTrue(NS.Fonts.outline:GetText():find("HUD text only", 1, true) ~= nil, "the mode line says so")
end)

test("fonts: with Ignore fonts ticked the face lines draw window text's stock flags, as the mode line says", function()
    -- red under: windowFlags reading only the Font outline (OUTLINE under All text, Ignore fonts or not).
    local NS, mock = opened()
    fakeLSM(mock)
    NS.ApplySkinIgnore(nil, true)
    NS.Selector.Pick("azeroth")   -- a skin change redraws the section
    local font = mock.__paint(NS.Fonts.lines.obsidian.body).font
    assertEqual(font[3], "", "Ignore fonts wins over All text")
    assertTrue(NS.Fonts.outline:GetText():find('Window text draws ""', 1, true) ~= nil, NS.Fonts.outline:GetText())
end)

test("fonts: the outline line follows the Font outline and says Ignore fonts wins", function()
    local NS, mock = opened()
    assertTrue(NS.Fonts.outline:GetText():find('Font outline: HUD text only. Window text draws "", HUD text "OUTLINE"',
        1, true) ~= nil, NS.Fonts.outline:GetText())
    lib(mock):SetOutline(OWNER, "all")
    assertTrue(NS.Fonts.outline:GetText():find('Font outline: All text. Window text draws "OUTLINE", HUD text "OUTLINE"',
        1, true) ~= nil, NS.Fonts.outline:GetText())
    lib(mock):SetOutline(OWNER, "off")
    assertTrue(NS.Fonts.outline:GetText():find('Off. Window text draws "", HUD text ""', 1, true) ~= nil)
    NS.ApplySkinIgnore(nil, true)
    assertTrue(NS.Fonts.outline:GetText():find("Ignore fonts wins", 1, true) ~= nil)
end)

test("fonts: Measure gives every skin a width per role and Ka0s Default a ratio of 1", function()
    local NS, mock = opened()
    fakeLSM(mock)
    armProbe(NS, mock)
    local rows = NS.Fonts.Measure()
    assertEqual(#rows, #NS.Fonts.order, "one row per skin")
    local n = corpusLength(NS)
    for _, row in ipairs(rows) do
        local t = lib(mock):ResolveSkin(row.key)
        assertEqual(row.body.width, n * t["font.bodySize"], row.key .. "'s body width")
        assertEqual(row.title.width, n * t["font.titleSize"], row.key .. "'s title width")
        assertEqual(row.hud.width, n * t["hud.fontSize"], row.key .. "'s HUD width")
        if row.key == "ka0s" then
            assertEqual(row.body.ratio, 1, "the baseline")
            assertEqual(row.hud.ratio, 1)
        end
    end
end)

--- Count F.Width calls: Measure reaches it through the NS.Fonts table, so a wrapper sees every one.
local function countWidths(NS)
    local calls, real = { n = 0 }, NS.Fonts.Width
    NS.Fonts.Width = function(...)
        calls.n = calls.n + 1
        return real(...)
    end
    return calls
end

--- A stand-in LibSharedMedia that also answers List("font"), as the real one does.
local function listingLSM(mock, fonts)
    local LSM = fakeLSM(mock)
    LSM.List = function(_, kind) return kind == "font" and fonts or {} end
    return LSM
end

test("fonts: the widths are measured once per font set, not on every skin change (LKST-4)", function()
    -- red under: redraw() calling NS.Fonts.Measure() on every skin change, which re-measures nine
    -- skins x three roles although the result does not depend on the worn skin.
    local NS, mock = opened()
    local fonts = { "Ka0s Prototype", "Ka0s Expressway" }
    listingLSM(mock, fonts)
    armProbe(NS, mock)
    local calls = countWidths(NS)
    NS.Selector.Pick("azeroth")
    local first = calls.n
    assertTrue(first > 0, "the first skin change after LibSharedMedia arrived measures")
    NS.Selector.Pick("obsidian")
    assertEqual(calls.n, first, "the second skin change reuses the widths: no F.Width call")
    fonts[#fonts + 1] = "Some New Face"
    NS.Selector.Pick("azeroth")
    assertEqual(calls.n, 2 * first, "a font registration forces exactly one re-measure")
    NS.Selector.Pick("ka0s")
    assertEqual(calls.n, 2 * first, "and then the cache holds again")
end)

test("fonts: /st widths always measures afresh, whatever the cache holds (LKST-4)", function()
    -- red under: PrintWidths reading the section's cached rows without invalidating them first.
    local NS, mock = opened()
    listingLSM(mock, { "Ka0s Prototype" })
    armProbe(NS, mock)
    NS.Selector.Pick("azeroth")
    local calls = countWidths(NS)
    NS.addon:OnSlashCommand("widths")
    assertEqual(calls.n, #NS.Fonts.order * #NS.Fonts.ROLES, "every skin and role measured for the report")
end)

test("fonts: /st widths writes its report to the debug console, with one chat pointer", function()
    -- red under: the verb printing its lines to chat (LibKa0s#79, the owner's report-routing ruling
    -- of 2026-11-08: a report goes to the console, ungated, and chat gets exactly one pointer).
    local NS, mock = opened()
    fakeLSM(mock)
    armProbe(NS, mock)
    assertTrue(not NS.DebugLog:IsEnabled(), "logging starts off: the report is written ungated")
    assertTrue(not NS.DebugLog:IsShown(), "the console starts hidden")
    local mark, before = #mock.prints, #NS.DebugLog.buffer
    NS.addon:OnSlashCommand("widths")
    local buf, out = NS.DebugLog.buffer, {}
    for i = before + 1, #buf do out[#out + 1] = buf[i] end
    assertEqual(#out, 2 + #NS.Fonts.order, "the /st widths header, the corpus line and a line per skin")
    assertTrue(out[1]:find("/st widths", 1, true) ~= nil, out[1])
    assertTrue(out[2]:find("against Ka0s Default", 1, true) ~= nil, out[2])
    local base = lib(mock):ResolveSkin("ka0s")
    assertTrue(out[3]:find(("body %s %s 1.000x"):format(base["font.body"], tostring(base["font.bodySize"])), 1, true)
        ~= nil, out[3])
    assertEqual(#mock.prints - mark, 1, "exactly one chat line")
    assertTrue(mock.prints[#mock.prints]:find(("widths: %d lines written to the debug console"):format(#out), 1, true)
        ~= nil, mock.prints[#mock.prints])
    assertTrue(NS.DebugLog:IsShown(), "the report reveals the console")
    assertTrue(not NS.DebugLog:IsEnabled(), "and never turns logging on")
end)

test("fonts: /st widths without the skin engine answers in chat and writes no report", function()
    -- red under: the engine-absent line written as a one-line report (an error stays in chat).
    local NS, _, mock = T.enableAddon{ skip = { "libs/LibKa0s/Skin.lua" } }
    local mark, before = #mock.prints, #NS.DebugLog.buffer
    NS.addon:OnSlashCommand("widths")
    assertEqual(#NS.DebugLog.buffer, before, "nothing written to the console")
    assertEqual(#mock.prints - mark, 1, "one chat line")
    assertTrue(mock.prints[#mock.prints]:find("did not load", 1, true) ~= nil, mock.prints[#mock.prints])
    assertTrue(not NS.DebugLog:IsShown(), "the console stays hidden")
end)

test("fonts: /st widths without LibKa0s-DebugLog streams the report to chat, with no pointer", function()
    -- The ruling's library-absent arm: the stub's Report prints the body in chat.
    local NS, _, mock = T.enableAddon{
        skip = { "libs/LibKa0s/DebugLog.lua", "libs/LibKa0s/DebugLogDiagnostics.lua" },
        mock = function(m) installPaint(m) end,
    }
    local mark = #mock.prints
    NS.addon:OnSlashCommand("widths")
    assertEqual(#mock.prints - mark, 1 + #NS.Fonts.Measure(), "the corpus line and a line per skin")
    assertTrue(mock.prints[mark + 1]:find("against Ka0s Default", 1, true) ~= nil, mock.prints[mark + 1])
    for i = mark + 1, #mock.prints do
        assertTrue(mock.prints[i]:find("written to the debug console", 1, true) == nil, "no pointer")
    end
end)

test("fonts: a face the client cannot resolve reads unmeasured, and nothing raises", function()
    local NS = opened()
    local lines = NS.Fonts.Lines()
    assertTrue(lines[2]:find("unmeasured", 1, true) ~= nil, "no LibSharedMedia: nothing measured")
end)

test("fonts: a face the client refuses reads unmeasured, never the previous face's width", function()
    -- red under: F.Width ignoring SetFont's answer (the shared probe keeps the last face that took).
    local NS, mock = opened()
    fakeLSM(mock)
    local fs = armProbe(NS, mock)
    rawset(fs, "SetFont", function() return false end)
    for _, row in ipairs(NS.Fonts.Measure()) do
        assertEqual(row.body.width, nil, row.key .. "'s body")
        assertEqual(row.hud.ratio, nil, row.key .. "'s HUD ratio")
    end
    assertTrue(NS.Fonts.Lines()[2]:find("unmeasured", 1, true) ~= nil)
end)

test("fonts: /st widths is refused while the addon is disabled", function()
    local NS, mock = opened()
    NS.addon:OnSlashCommand("disable")
    local mark = #mock.prints
    NS.addon:OnSlashCommand("widths")
    assertEqual(#mock.prints - mark, 1, "one refusal line")
    assertTrue(mock.prints[#mock.prints]:find("is disabled", 1, true) ~= nil)
end)

test("fonts: without the skin engine the section builds and the probe says why", function()
    local NS = T.enableAddon{ skip = { "libs/LibKa0s/Skin.lua" } }
    NS.Showroom.Show()
    assertTrue(NS.Showroom.Section("fonts") ~= nil, "built, with no face lines")
    assertEqual(#NS.Fonts.Lines(), 1)
    assertTrue(NS.Fonts.Lines()[1]:find("did not load", 1, true) ~= nil)
end)

test("fonts: each skin's body and title lines draw in the worn skin's text.body and text.heading (SD-SK-ST.1)", function()
    -- red under: the lines before SD-SK-ST.1, which set a face and never a color, so a skin whose body
    -- text is not white still drew them in the template's stock white.
    local NS, mock = opened()
    fakeLSM(mock)
    for _, worn in ipairs({ "obsidian", "azeroth" }) do
        NS.Selector.Pick(worn)
        local br, bg, bb = lib(mock):Color(OWNER, "text.body")
        local hr, hg, hb = lib(mock):Color(OWNER, "text.heading")
        for _, key in ipairs(NS.Fonts.order) do
            local line = NS.Fonts.lines[key]
            local r, g, b = line.body:GetTextColor()
            assertEqual(("%.3f %.3f %.3f"):format(r, g, b), ("%.3f %.3f %.3f"):format(br, bg, bb),
                worn .. ": " .. key .. "'s body line in text.body")
            r, g, b = line.title:GetTextColor()
            assertEqual(("%.3f %.3f %.3f"):format(r, g, b), ("%.3f %.3f %.3f"):format(hr, hg, hb),
                worn .. ": " .. key .. "'s title line in text.heading")
        end
    end
end)
