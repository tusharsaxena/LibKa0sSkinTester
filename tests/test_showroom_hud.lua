-- tests/test_showroom_hud.lua — the HUD faces section (ST-01 of Ka0sAddonsCommonTasks
-- docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS; LibKa0s v1.81.0's LK-04, ruling R-4, and LK-01, ruling R-1):
-- one line per skin in that skin's own HUD face, size and outline, so every face can be judged side by
-- side, and one line in the face the worn skin hands a HUD (S.BarStyle), which Ignore fonts gives
-- back to the host's own face.
--
-- LibSharedMedia is not in the harness, so a case that checks the drawn face registers a stand-in
-- that answers a path per key, then asks the section to redraw with a skin pick.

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

--- A LibSharedMedia stand-in: every font key fetches as a path named after it.
local function fakeLSM(mock)
    local LSM = mock.LibStub:NewLibrary("LibSharedMedia-3.0", 1) or mock.LibStub("LibSharedMedia-3.0")
    LSM.Fetch = function(_, kind, key) return ("Fonts\\%s\\%s.ttf"):format(kind, tostring(key)) end
    return LSM
end

test("hud: the section is built, one line per skin, in the library's order", function()
    local NS, mock = opened()
    local sec = NS.Showroom.Section("hud")
    assertTrue(sec ~= nil and (sec:GetHeight() or 0) > 0, "built, with a height")
    local want = {}
    for _, def in ipairs(lib(mock):Skins()) do want[#want + 1] = def.key end
    assertEqual(table.concat(NS.Hud.order, ","), table.concat(want, ","))
    assertEqual(#want, 9, "every shipped skin")
end)

test("hud: each skin's line names that skin's own HUD face, all nine of them", function()
    -- red under: LibKa0s before LK-04 (v1.81.0), whose eight non-Ka0s skins left hud.font to Friz.
    local NS, mock = opened()
    local Skin = lib(mock)
    local faces = {}
    for _, key in ipairs(NS.Hud.order) do
        local fs = NS.Hud.lines[key]
        local face = Skin:ResolveSkin(key)["hud.font"]
        assertEqual(fs.faceKey, face, key .. "'s line")
        assertTrue(fs:GetText():find(face, 1, true) ~= nil, key .. "'s text names its face")
        faces[face] = (faces[face] or 0) + 1
    end
    -- D-02 of docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK (LibKa0s v1.82.0): Prototype for Ka0s Default,
    -- Expressway for Obsidian. Pinned once here; every other case reads the skin's own token.
    assertEqual(NS.Hud.lines.ka0s.faceKey, "Ka0s Prototype")
    assertEqual(NS.Hud.lines.obsidian.faceKey, "Ka0s Expressway")
    assertEqual(NS.Hud.lines.ember.faceKey, "Ka0s Emblem")
    assertEqual(NS.Hud.lines.wow.faceKey, "Ka0s Ubuntu", "WoW Default names the shipped face (LibKa0s R3-L6)")
    local n = 0
    for _ in pairs(faces) do n = n + 1 end
    assertEqual(n, 9, "nine skins, nine faces")
end)

test("hud: each skin's line is drawn in its face, at its hud.fontSize, under its hud.outline", function()
    local NS, mock = opened()
    fakeLSM(mock)
    NS.Selector.Pick("azeroth")   -- a skin change redraws the section
    local Skin = lib(mock)
    for _, key in ipairs(NS.Hud.order) do
        local t = Skin:ResolveSkin(key)
        local font = mock.__paint(NS.Hud.lines[key]).font
        assertTrue(type(font) == "table", key .. ": a face was set")
        assertEqual(font[1], ("Fonts\\font\\%s.ttf"):format(t["hud.font"]), key .. "'s face")
        assertEqual(font[2], t["hud.fontSize"], key .. "'s size")
        assertEqual(font[3], t["hud.outline"], key .. "'s outline")
    end
end)

test("hud: the worn line follows the skin worn, through BarStyle", function()
    local NS, mock = opened()
    assertTrue(NS.Showroom.used.BarStyle == true, "BarStyle went through the wrapper")
    local Skin = lib(mock)
    assertEqual(NS.Hud.worn.faceKey, Skin:ResolveSkin("ka0s")["hud.font"], "Ka0s Default's HUD face")
    NS.Selector.Pick("obsidian")
    assertEqual(NS.Hud.worn.faceKey, Skin:ResolveSkin("obsidian")["hud.font"], "Obsidian's")
    fakeLSM(mock)
    NS.Selector.Pick("ember")
    local font = mock.__paint(NS.Hud.worn).font
    assertEqual(font[1], ("Fonts\\font\\%s.ttf"):format(Skin:ResolveSkin("ember")["hud.font"]),
        "drawn in Ember's face")
end)

test("hud: under Ignore fonts the worn line takes the host's own face, and the skin lines keep theirs", function()
    -- red under: LibKa0s before LK-01 (v1.81.0), whose BarStyle kept the skin's face under Ignore fonts.
    local NS, mock = opened()
    local face = lib(mock):ResolveSkin("obsidian")["hud.font"]
    NS.Selector.Pick("obsidian")
    NS.ApplySkinIgnore(nil, true)
    assertEqual(NS.Hud.worn.faceKey, nil, "no skin face under Ignore fonts")
    assertTrue(NS.Hud.worn:GetText():find("Ignore fonts", 1, true) ~= nil, "the line says why")
    assertTrue(mock.__paint(NS.Hud.worn).fontObject ~= nil, "the host's own font object")
    assertEqual(NS.Hud.lines.obsidian.faceKey, face, "a skin's line still shows its face")
    NS.ApplySkinIgnore(nil, false)
    assertEqual(NS.Hud.worn.faceKey, face, "turning it off gives the skin's face back")
    assertEqual(lib(mock):Token(OWNER, "hud.font"), face)
end)

local function spyDraw(obj, method)
    local calls, real = {}, obj[method]
    rawset(obj, method, function(self, ...)
        calls[#calls + 1] = table.concat({ tostring(select(1, ...)), tostring(select(2, ...)), tostring(select(3, ...)) }, ",")
        return real(self, ...)
    end)
    return calls
end

test("hud: the v1.85.0 samples redraw on a skin change, through the drawing setters", function()
    local NS, mock = opened()
    local s, Skin = NS.Hud.surface, lib(mock)
    local text = spyDraw(s.text, "SetTextColor")
    local label = spyDraw(s.label, "SetTextColor")
    local shadow = spyDraw(s.shadow, "SetTextColor")
    local fill = spyDraw(s.bar, "SetStatusBarColor")
    NS.Selector.Pick("obsidian")
    local want = Skin:ResolveSkin("obsidian")
    local function rgb(c) return table.concat({ tostring(c[1]), tostring(c[2]), tostring(c[3]) }, ",") end
    assertEqual(text[#text], rgb(want["hud.text"]), "HudTextColor drew Obsidian's")
    assertEqual(label[#label], rgb(want["hud.label"]), "HudLabelColor drew Obsidian's")
    assertEqual(shadow[#shadow], rgb(want["hud.text"]), "the shadow readout in HudTextColor")
    assertEqual(fill[#fill], rgb(want["bar.fill"]), "BarFillColor drew Obsidian's")
end)

test("hud: HudShadow reads as its three answers, and both primitives are shown", function()
    local NS, mock = opened()
    assertTrue(NS.Showroom.used.HudFont == true and NS.Showroom.used.HudShadow == true, "both shown")
    assertTrue(NS.Hud.surface.shadow:GetText():find("none", 1, true) ~= nil, "Ka0s Default draws none")
    NS.Selector.Pick("obsidian")
    local t = lib(mock):ResolveSkin("obsidian")
    assertTrue(NS.Hud.surface.shadow:GetText():find(("%s, %s"):format(t["hud.shadowX"], t["hud.shadowY"]), 1, true) ~= nil,
        "Obsidian's offset")
    NS.ApplySkinIgnore(nil, true)
    assertTrue(NS.Hud.surface.shadow:GetText():find("nil", 1, true) ~= nil, "Ignore fonts: the host's")
    NS.ApplySkinIgnore(nil, false)
end)

--- Font objects that remember what S.HudFont writes. The library keeps one per string, so the three
--- strings' drawn objects are dropped first or this fake would see nothing (the Options doc's note).
local function fakeFontObjects(mock, strings)
    local cache, made = lib(mock).__hudFonts, {}
    for _, fs in ipairs(strings) do cache[fs] = nil end
    mock.CreateFont = function(name)
        local o = { name = name }
        function o:SetFont(...) self.font = { ... } end
        function o:SetShadowColor(...) self.shadowColor = { ... } end
        function o:SetShadowOffset(x, y) self.shadowX, self.shadowY = x, y end
        -- A real font object answers its face (LibKa0s R3-DR-1L reads it back to hold the face).
        function o:GetFont() return unpack(self.font or {}) end
        if name:find("LibKa0sHud_", 1, true) then made[#made + 1] = o end
        return o
    end
    return made
end

test("hud: a skin change redraws each string's font object, the shadow behind the cache included", function()
    local NS, mock = opened()
    fakeLSM(mock)
    -- The widgets section's toast row (ST-FEED) draws HUD looks of its own; it is released, as when
    -- the showroom hides, so only this section's looks are counted.
    local toast = "Feed.PreviewRow (a toast row: HudFont, HudTextColor, BarTexture, GlowColor)"
    NS.Showroom.Section("widgets").cells[toast].__fire("OnHide")
    local s, Skin = NS.Hud.surface, lib(mock)
    local strings = { s.text, s.label, s.shadow }
    local made = fakeFontObjects(mock, strings)
    local tex
    rawset(s.bar, "SetStatusBarTexture", function(_, path) tex = path end)
    NS.Selector.Pick("obsidian")
    assertEqual(#made, 1, "one object per look, shared by the three strings")
    local want = Skin:ResolveSkin("obsidian")
    local objects = {}
    for i, fs in ipairs(strings) do
        local o = fs:GetFontObject()
        objects[i] = o
        assertTrue(type(o) == "table" and o.font ~= nil, i .. ": the string wears its object")
        assertEqual(o.font[1], ("Fonts\\font\\%s.ttf"):format(want["hud.font"]), i .. "'s face")
        assertEqual(o.font[2], NS.Skin.BarStyle().fontSize, i .. "'s size")
        assertEqual(o.font[3], want["hud.outline"], i .. "'s outline")
        assertEqual(o.shadowX, want["hud.shadowX"], i .. "'s shadow x")
        assertEqual(o.shadowY, want["hud.shadowY"], i .. "'s shadow y")
        assertEqual(o.shadowColor[1], want["hud.shadow"][1], i .. "'s shadow color")
    end
    assertEqual(tex, NS.Skin.BarStyle().texture, "the bar sample draws the skin's texture")
    NS.Selector.Pick("ka0s")   -- Ka0s Default draws no shadow, so each string moves to a look without one
    local plain = strings[1]:GetFontObject()
    for i, fs in ipairs(strings) do
        assertTrue(fs:GetFontObject() == plain, i .. " shares the new look")
        assertTrue(plain ~= objects[i], i .. " leaves the shadowed look")
    end
    assertEqual(plain.shadowX, 0, "the new look's shadow is off")
    assertEqual(plain.shadowY, 0, "the new look's shadow is off")
    assertEqual(#made, 2, "one object per look")
    NS.Selector.Pick("obsidian")
    assertTrue(strings[1]:GetFontObject() == objects[1], "a look worn before keeps its object")
    assertEqual(#made, 2, "a repeat draw makes no object")
    NS.Selector.Pick("ka0s")
    assertEqual(tex, NS.Skin.BarStyle().texture, "and the bar follows back")
end)

test("hud: BarGloss shows under a skin with gloss and only there", function()
    local NS, mock = opened()
    local bar = NS.Hud.surface.bar
    local function gloss()
        for _, region in ipairs({ bar:GetRegions() }) do
            local p = mock.__paint(region)
            if p.gradient then return region end
        end
    end
    local g = gloss()
    assertTrue(g == nil or not g:IsShown(), "no gloss under Ka0s Default")
    NS.Selector.Pick("glass")
    g = gloss()
    assertTrue(g ~= nil and g:IsShown(), "Glass shines the bar")
    NS.Selector.Pick("ka0s")
    assertTrue(not g:IsShown(), "and a change away hides it")
end)

test("overlays: S.Mark tints its marks and the MarkText line is written again", function()
    local NS, mock = opened()
    local body = NS.Showroom.Section("overlays")
    assertTrue(NS.Showroom.used.Mark == true and NS.Showroom.used.MarkText == true, "both shown")
    assertTrue(mock.__paint(body.mark).texture ~= nil, "the Ka0s icon is on the sample")
    local Skin = lib(mock)
    assertEqual(mock.__paint(body.markGood).vertex[1], Skin:ResolveSkin("ka0s")["sem.good"][1], "sem.good")
    local stale = body.markLine:GetText()
    NS.Selector.Pick("obsidian")
    local t = Skin:ResolveSkin("obsidian")
    assertEqual(mock.__paint(body.mark).vertex[1], t["icon.tint"][1], "follows a change")
    local line = body.markLine:GetText()
    assertEqual(line, NS.Skin.MarkText(NS.Icon("info"), 14) .. " in a line", "written in Obsidian's tint")
    assertTrue(line ~= stale, "not the line Ka0s Default wrote")
    local c = { body.markLine:GetTextColor() }
    assertEqual(table.concat({ c[1], c[2], c[3] }, ","),
        table.concat({ t["text.body"][1], t["text.body"][2], t["text.body"][3] }, ","), "the line in text.body")
end)

-- ST-82 (Ka0sAddonsCommonTasks docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS, design 3.4, R5 D-9): one
-- Overlays row shows the hot state, so LibKa0s#82 and #84 are smoked in one window: a mark at rest and
-- hot, a mark at text.heading beside a heading and hot, and a striped row, a hovered row and a striped
-- row under the pointer. Red under: an Overlays section with no hot row, or a mark tinted by name.
local function rgb(c) return c and ("%.4f,%.4f,%.4f"):format(c[1], c[2], c[3]) or "nil" end

--- The colors of the shown washes on a row, sorted, for a set compare.
local function washes(mock, row)
    local out = {}
    for _, region in ipairs({ row:GetRegions() }) do
        local p = mock.__paint(region)
        if p.color and p.shown ~= false then out[#out + 1] = rgb(p.color) end
    end
    table.sort(out)
    return table.concat(out, " | ")
end

local function set(...)
    local out = { ... }
    for i, c in ipairs(out) do out[i] = rgb(c) end
    table.sort(out)
    return table.concat(out, " | ")
end

test("overlays: the hot row shows rest, hot, heading and the row washes, in every skin", function()
    local NS, mock = opened()
    local hot = NS.Showroom.Section("overlays").hot
    assertTrue(type(hot) == "table", "the hot row is built")
    local Skin = lib(mock)
    local n = 0
    for _, def in ipairs(Skin:Skins()) do
        NS.Selector.Pick(def.key)
        local t, what = Skin:ResolveSkin(def.key), def.key .. ": "
        assertEqual(rgb(mock.__paint(hot.rest).vertex), rgb(t["icon.tint"]), what .. "the rest mark")
        assertEqual(rgb(mock.__paint(hot.hot).vertex), rgb(t["icon.hot"]), what .. "the hot mark")
        assertEqual(rgb(mock.__paint(hot.headRest).vertex), rgb(t["text.heading"]), what .. "the heading mark")
        assertEqual(rgb(mock.__paint(hot.headHot).vertex), rgb(t["icon.hot"]), what .. "the hot mark by it")
        assertEqual(rgb(mock.__paint(hot.heading).textColor), rgb(t["text.heading"]), what .. "the heading")
        assertTrue(mock.__paint(hot.rest).texture ~= nil, what .. "the Ka0s icon on the sample")
        assertEqual(washes(mock, hot.stripe), set(t["list.stripe"]), what .. "the striped row")
        assertEqual(washes(mock, hot.hover), set(t["list.hover"]), what .. "the hovered row")
        assertEqual(washes(mock, hot.both), set(t["list.stripe"], t["list.hover"]), what .. "stripe + hover")
        n = n + 1
    end
    assertEqual(n, 9, "every shipped skin")
end)

test("hud: each skin's line draws in the worn skin's HudTextColor, its face its own skin's (SD-SK-ST.2)", function()
    -- red under: the lines before SD-SK-ST.2, which set a face and never a color.
    local NS, mock = opened()
    fakeLSM(mock)
    local S = NS.Skin
    for _, worn in ipairs({ "obsidian", "azeroth" }) do
        NS.Selector.Pick(worn)
        local want = ("%.3f %.3f %.3f"):format(S.HudTextColor())
        for _, key in ipairs(NS.Hud.order) do
            local r, g, b = NS.Hud.lines[key]:GetTextColor()
            assertEqual(("%.3f %.3f %.3f"):format(r, g, b), want, worn .. ": " .. key .. "'s line in HudTextColor")
            assertEqual(NS.Hud.lines[key].faceKey, lib(mock):ResolveSkin(key)["hud.font"], key .. " keeps its own face")
        end
    end
end)
