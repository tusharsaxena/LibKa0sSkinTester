-- tests/test_showroom_values.lua — the Values section (ST-06): what the getters answer, every
-- semantic color and every item quality tier (ST-01 of the skinning rollout), each category under its
-- own heading, displayed and redrawn on a skin change.

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local OWNER = "LibKa0sSkinTester"
local installPaint = dofile("tests/_kit/mock_paint.lua")
local GETTERS = { "GetAccentColor", "GetPanelColor", "GetFont", "GlowColor", "ChartStyle", "BarStyle",
                  "FontFlags", "HudFontSize", "BarBorder" }

local function opened()
    local NS, _, mock = T.enableAddon{ mock = function(m) installPaint(m) end }
    NS.Showroom.Show()
    -- Every section in view: this mock has no scroll model, and these cases read the paint and redraws
    -- of sections below the first view after a skin change (THE CULL, PL-R-LibKa0sSkinTester F3).
    NS.Showroom.SetCull(false)
    return NS, mock
end

local function semKeys(mock)
    local Skin, n = mock.LibStub("LibKa0s-Skin-1.0"), 0
    local _, key = Skin:GetChoice(OWNER)
    for k in pairs(Skin:ResolveSkin(key)) do
        if k:find("^sem%.") then n = n + 1 end
    end
    return n
end

local function near(a, b) return type(a) == "number" and math.abs(a - b) < 1e-6 end

test("values: every getter is displayed", function()
    local NS = opened()
    for _, name in ipairs(GETTERS) do
        assertTrue(NS.Values.shown[name] == true, name .. " is displayed")
    end
end)

test("values: every sem token has a line", function()
    local NS, mock = opened()
    local lines = 0
    for key in pairs(NS.Values.lines) do
        assertTrue(key:find("^sem%.") ~= nil, key)
        lines = lines + 1
    end
    assertEqual(lines, semKeys(mock), "one line per sem token")
    assertTrue(lines >= 20, "the resolved table carries the semantic colors")
end)

test("values: a skin change redraws them", function()
    local NS, mock = opened()
    NS.Selector.Pick("azeroth")
    local r, g, b = mock.LibStub("LibKa0s-Skin-1.0"):Color(OWNER, "sem.good")
    local line = NS.Values.lines["sem.good"]
    local got = mock.__paint(line.text).textColor
    assertTrue(near(got[1], r) and near(got[2], g) and near(got[3], b), "the label wears azeroth's sem.good")
    local sw = mock.__paint(line.swatch).color
    assertTrue(near(sw[1], r) and near(sw[2], g) and near(sw[3], b), "and so does the swatch")
end)

test("values: the two token categories each have a heading, in the heading role", function()
    local NS, mock = opened()
    local r, g, b = mock.LibStub("LibKa0s-Skin-1.0"):Color(OWNER, "text.heading")
    for key, text in pairs({ sem = "Semantic colors (sem.*)", q = "Quality tiers (q.*)" }) do
        local head = NS.Values.heads[key]
        assertTrue(head ~= nil, key .. " has a heading")
        assertEqual(head:GetText(), text)
        local got = mock.__paint(head).textColor
        assertTrue(near(got[1], r) and near(got[2], g) and near(got[3], b), key .. "'s heading is text.heading")
    end
end)

test("values: every quality tier in the schema has a line, poor to legendary", function()
    -- red under: a Values section that lists sem.* only.
    local NS, mock = opened()
    local want = {}
    for _, entry in ipairs(mock.LibStub("LibKa0s-Skin-1.0").SCHEMA) do
        if entry.name:find("^q%.") then want[#want + 1] = entry.name end
    end
    assertEqual(table.concat(want, ","), "q.poor,q.common,q.uncommon,q.rare,q.epic,q.legendary")
    for _, key in ipairs(want) do
        assertTrue(NS.Values.tiers[key] ~= nil, key .. " has a line")
    end
    local n = 0
    for _ in pairs(NS.Values.tiers) do n = n + 1 end
    assertEqual(n, #want, "one line per tier, and nothing else")
end)

test("values: each tier line wears its own color, and follows a skin change", function()
    local NS, mock = opened()
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    local function check(skin)
        for key, tier in pairs(NS.Values.tiers) do
            local r, g, b = Skin:Color(OWNER, key)
            assertTrue(r ~= nil, skin .. " resolves " .. key)
            assertEqual(tier.text:GetText(), key)
            local got = mock.__paint(tier.text).textColor
            assertTrue(near(got[1], r) and near(got[2], g) and near(got[3], b), skin .. ": " .. key .. "'s label")
            local sw = mock.__paint(tier.swatch).color
            assertTrue(near(sw[1], r) and near(sw[2], g) and near(sw[3], b), skin .. ": " .. key .. "'s swatch")
        end
    end
    check("ka0s")
    NS.Selector.Pick("ember")
    check("ember")
end)

test("values: a tier the skin leaves unset reads none, with no swatch", function()
    -- The schema lets a skin leave a tier nil (the client's own color stands); every shipped skin sets
    -- all six, so the read is stubbed for one tier around a redraw.
    local NS, mock = opened()
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    local color = Skin.Color
    Skin.Color = function(self, owner, name)
        if name == "q.poor" then return nil end
        return color(self, owner, name)
    end
    NS.Selector.Pick("glass")
    Skin.Color = color
    local tier = NS.Values.tiers["q.poor"]
    assertEqual(tier.text:GetText(), "q.poor: none")
    assertTrue(mock.__paint(tier.swatch).shown == false, "the swatch is hidden")
    local r, g, b = Skin:Color(OWNER, "text.muted")
    local got = mock.__paint(tier.text).textColor
    assertTrue(near(got[1], r) and near(got[2], g) and near(got[3], b), "the label is muted text")
end)

-- ── LibKa0s v1.81.0's tokens (ST-01 of the skin library follow-ups) ─────────────────────────

test("values: the tooltip colors category lists every gtip.* token, gtip.footer included", function()
    -- red under: a Values section without the gtip.* category, or LibKa0s before LK-08 (no gtip.footer).
    local NS, mock = opened()
    local want = {}
    for _, entry in ipairs(mock.LibStub("LibKa0s-Skin-1.0").SCHEMA) do
        if entry.name:find("^gtip%.") then want[#want + 1] = entry.name end
    end
    assertTrue(#want >= 5, "the schema carries the tooltip tokens")
    for _, key in ipairs(want) do
        assertTrue(NS.Values.tips[key] ~= nil, key .. " has a line")
    end
    assertTrue(NS.Values.tips["gtip.footer"] ~= nil, "gtip.footer is shown")
    assertEqual(NS.Values.heads.gtip:GetText(), "Tooltip colors (gtip.*)")
end)

test("values: gtip.footer is Ka0s Default's 0.6 gray and follows gtip.muted under Obsidian", function()
    local NS, mock = opened()
    local line = NS.Values.tips["gtip.footer"]
    local got = mock.__paint(line.swatch).color
    assertTrue(near(got[1], 0.6) and near(got[2], 0.6) and near(got[3], 0.6), "Ka0s Default's 0.6 gray")
    NS.Selector.Pick("obsidian")
    local r, g, b = mock.LibStub("LibKa0s-Skin-1.0"):Color(OWNER, "gtip.muted")
    got = mock.__paint(line.swatch).color
    assertTrue(near(got[1], r) and near(got[2], g) and near(got[3], b), "Obsidian's gtip.muted")
end)

test("values: the art tokens read the client's art under Ka0s Default and a color under Obsidian", function()
    -- red under: a Values section without list.hoverArt and icon.grip (LK-06b, LK-06c).
    local NS, mock = opened()
    assertEqual(NS.Values.heads.art:GetText(), "Art tints (false: the client's art)")
    for _, key in ipairs({ "list.hoverArt", "icon.grip" }) do
        local line = NS.Values.art[key]
        assertTrue(line ~= nil, key .. " has a line")
        assertEqual(line.text:GetText(), key .. ": false, the client's art")
        assertTrue(mock.__paint(line.swatch).shown == false, key .. ": no swatch under Ka0s Default")
    end
    NS.Selector.Pick("obsidian")
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    for _, key in ipairs({ "list.hoverArt", "icon.grip" }) do
        local line = NS.Values.art[key]
        local r, g, b = Skin:Color(OWNER, key)
        assertEqual(line.text:GetText(), key)
        local got = mock.__paint(line.swatch).color
        assertTrue(near(got[1], r) and near(got[2], g) and near(got[3], b), key .. ": Obsidian's color")
    end
end)

test("values: FontFlags shows From skin on a HUD and in a window, and a picked flag winning", function()
    -- red under: LibKa0s before v1.82.0 (SkinPaintExtras minor 7, D-07), which had no FontFlags.
    local NS, mock = opened()
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    local text = NS.Values.flags:GetText()
    assertEqual(text, 'HUD OUTLINE   window ""   picked THICKOUTLINE THICKOUTLINE',
        "Ka0s Default under the default outline mode, HUD text only")
    Skin:SetOutline(OWNER, "all")
    assertEqual(NS.Values.flags:GetText(), "HUD OUTLINE   window OUTLINE   picked THICKOUTLINE THICKOUTLINE",
        "All text gives the window text its outline, live")
    Skin:SetOutline(OWNER, "off")
    assertEqual(NS.Values.flags:GetText(), 'HUD ""   window ""   picked THICKOUTLINE THICKOUTLINE',
        "Off takes both away; a picked flag still wins")
end)

test("values: HudFontSize shows a stored 12 and 24 scaled by the worn skin's HUD size", function()
    -- red under: LibKa0s before v1.82.0 (SkinPaintExtras minor 7, D-09), which had no HudFontSize.
    local NS, mock = opened()
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    local function want()
        return ("12 draws at %s   24 draws at %s"):format(
            tostring(Skin:For(OWNER).HudFontSize(12)), tostring(Skin:For(OWNER).HudFontSize(24)))
    end
    assertEqual(NS.Values.hudSize:GetText(), "12 draws at 12   24 draws at 24", "Ka0s Default is the baseline")
    NS.Selector.Pick("obsidian")
    assertEqual(NS.Values.hudSize:GetText(), want(), "redrawn for Obsidian")
    local base = Skin:ResolveSkin("ka0s")["hud.fontSize"]
    local own = Skin:ResolveSkin("obsidian")["hud.fontSize"]
    if own ~= base then
        assertTrue(NS.Values.hudSize:GetText() ~= "12 draws at 12   24 draws at 24", "a skin with its own HUD size scales")
    end
end)

test("values: without the skin engine FontFlags and HudFontSize still answer what SetFont takes", function()
    -- red under: a degradation facade whose FontFlags or HudFontSize is a no-op (nil reaches SetFont).
    local NS = T.enableAddon{ skip = { "libs/LibKa0s/Skin.lua" } }
    assertEqual(NS.Skin.FontFlags("@skin"), "OUTLINE", "From skin")
    assertEqual(NS.Skin.FontFlags(nil), "OUTLINE", "nothing stored")
    assertEqual(NS.Skin.FontFlags("@skin", "window"), "", "From skin in a window: its stock flags")
    assertEqual(NS.Skin.FontFlags(nil, "window"), "", "nothing stored in a window")
    assertEqual(NS.Skin.FontFlags("OUTLINE", "window"), "OUTLINE", "a picked flag in a window")
    assertEqual(NS.Skin.FontFlags(""), "", "a picked none")
    assertEqual(NS.Skin.FontFlags("THICKOUTLINE"), "THICKOUTLINE", "a picked flag")
    assertEqual(NS.Skin.HudFontSize(18), 18, "a stored size as is")
    assertEqual(NS.Skin.HudFontSize(0), 12, "a zero size is none")
    assertEqual(NS.Skin.HudFontSize(nil), 12, "no size")
    NS.Showroom.Show()
    assertEqual(NS.Values.hudSize:GetText(), "12 draws at 12   24 draws at 24")
end)

test("values: BarBorder defers to the stored three under None and a real style wins", function()
    -- red under: a sample that reads the token, which would hide what a skin's None hands back.
    local NS, mock = opened()
    assertEqual(NS.Values.barBorder:GetText(), "Draws Solid, shown false, 2 thick", "Ka0s Default's None")
    NS.Selector.Pick("azeroth")
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    local style, size = Skin:Token(OWNER, "bar.borderStyle"), Skin:Token(OWNER, "bar.borderSize")
    assertTrue(style ~= "None", "Azeroth states a real style")
    assertEqual(NS.Values.barBorder:GetText(),
        ("Draws %s, shown true, %s thick"):format(style, tostring(size)), "the skin's own")
end)

test("values: without the skin engine BarBorder answers the stored three", function()
    local NS = T.enableAddon{ skip = { "libs/LibKa0s/Skin.lua" } }
    local style, show, size = NS.Skin.BarBorder("Solid", false, 2, true)
    assertEqual(style, "Solid", "the style")
    assertEqual(show, false, "the show")
    assertEqual(size, 2, "the size")
end)

test("values: the GetFont line draws in text.body, at 14 px, under the window's From skin flags (SD-SK-ST.3)", function()
    -- red under: the line before SD-SK-ST.3, never colored and always typed "" flags.
    local NS, mock = opened()
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    local LSM = mock.LibStub:NewLibrary("LibSharedMedia-3.0", 1) or mock.LibStub("LibSharedMedia-3.0")
    LSM.Fetch = function(_, kind, key) return ("Fonts\\%s\\%s.ttf"):format(kind, tostring(key)) end
    for _, worn in ipairs({ "obsidian", "azeroth" }) do
        NS.Selector.Pick(worn)
        local fs = NS.Values.fontLine
        local r, g, b = fs:GetTextColor()
        local wr, wg, wb = Skin:Color(OWNER, "text.body")
        assertEqual(("%.3f %.3f %.3f"):format(r, g, b), ("%.3f %.3f %.3f"):format(wr, wg, wb), worn .. ": text.body")
        local font = mock.__paint(fs).font
        assertTrue(font ~= nil, worn .. ": a face is set")
        assertEqual(font[2], 14, worn .. ": the fixed 14 px")
        assertEqual(font[3], NS.Skin.FontFlags(NS.Skin.FROM_SKIN, "window"), worn .. ": the window's From skin flags")
    end
    NS.Selector.Pick("ka0s")
    Skin:SetOutline(OWNER, "all")
    local font = mock.__paint(NS.Values.fontLine).font
    assertEqual(font[3], "OUTLINE", "All text: Ka0s Default's window outline, live")
    Skin:SetOutline(OWNER, "hud")
end)

test("values: the text colors group lists every text.* token in the schema", function()
    -- TS-3 of docs/test-sim/2026-12-30. red under: a text token left out, or one the library adds
    -- that a hand-written list misses.
    local NS, mock = opened()
    local Skin, want = mock.LibStub("LibKa0s-Skin-1.0"), 0
    assertEqual(NS.Values.heads.text:GetText(), "Text colors (text.*)")
    for _, entry in ipairs(Skin.SCHEMA) do
        if entry.name:find("^text%.") then
            want = want + 1
            assertTrue(NS.Values.texts[entry.name] ~= nil, entry.name .. " has a line")
        end
    end
    local n = 0
    for _ in pairs(NS.Values.texts) do n = n + 1 end
    assertEqual(n, want, "one line per text color, and nothing else")
    for _, key in ipairs({ "value", "bodyAlt", "highlight", "subtle", "faint", "strong", "command" }) do
        assertTrue(NS.Values.texts["text." .. key] ~= nil, "text." .. key .. ", which no sample showed")
    end
end)

test("values: each text color line wears its own color, and follows a skin change", function()
    local NS, mock = opened()
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    for _, skin in ipairs({ "ka0s", "obsidian" }) do
        NS.Selector.Pick(skin)
        for key, line in pairs(NS.Values.texts) do
            local r, g, b = Skin:Color(OWNER, key)
            assertTrue(r ~= nil, skin .. " resolves " .. key)
            assertEqual(line.text:GetText(), key)
            local got, sw = mock.__paint(line.text).textColor, mock.__paint(line.swatch).color
            assertTrue(near(got[1], r) and near(got[2], g) and near(got[3], b), skin .. ": " .. key .. "'s label")
            assertTrue(near(sw[1], r) and near(sw[2], g) and near(sw[3], b), skin .. ": " .. key .. "'s swatch")
        end
    end
end)
