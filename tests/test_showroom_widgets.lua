-- tests/test_showroom_widgets.lua — the Library widgets section (ST-01 of Ka0sAddonsCommonTasks
-- docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS): the custom LibKa0s widgets v1.81.0 newly skins (LK-06a..d,
-- LK-08), each owned by this addon and on a window, so neither Scope switch's panel half reaches it:
-- a drag handle whose tooltip takes gtip.title / gtip.value / gtip.footer, an autocomplete, a line
-- chart, a resize grip in icon.grip, a drawer head and a nav entry whose hover art takes
-- list.hoverArt, and three launchers: a copy window, the debug console and the skin picker. V89A-ST
-- (LibKa0s v1.89.0, Widgets 23) adds a W.ContextMenu cascade: the rows it hands the library, what the
-- real menu draws (the arrow, the tick column, stacked levels), its picks and its closes.

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local OWNER = "LibKa0sSkinTester"
local PICKER = "LibKa0sSkinPickerLibKa0sSkinTester"
local installPaint = dofile("tests/_kit/mock_paint.lua")

--- A Button's three art slots as the client keeps them: Set<Slot>Texture(path) lays the path on a
--- texture the button owns and Get<Slot>Texture answers it. The base mock answers its catch-all
--- there, which is no Texture, so the resize grip's art could not be read without this.
local SLOTS = { "Normal", "Highlight", "Pushed" }
local function modelButtonArt(m)
    local create = m.CreateFrame
    m.CreateFrame = function(kind, ...)
        local f = create(kind, ...)
        if kind == "Button" then
            for _, slot in ipairs(SLOTS) do
                local tex
                rawset(f, "Set" .. slot .. "Texture", function(self, path)
                    tex = tex or self:CreateTexture()
                    tex:SetTexture(path)
                end)
                rawset(f, "Get" .. slot .. "Texture", function() return tex end)
            end
        end
        return f
    end
end

--- A FontString made from a template answers that template as its font object until something
--- sets a face, as the client's does. The base mock answers nil, so a face the skin put on could not
--- be handed back, and Ignore fonts would look like it did nothing.
local function modelTemplateFonts(m)
    local create = m.CreateFrame
    m.CreateFrame = function(...)
        local f = create(...)
        local make = rawget(f, "CreateFontString")
        if make then
            rawset(f, "CreateFontString", function(self, name, layer, template)
                local fs = make(self, name, layer, template)
                local get = fs.GetFontObject
                rawset(fs, "GetFontObject", function(s)
                    local obj = get(s)
                    if obj == nil and rawget(s, "__font") == nil then return template end
                    return obj
                end)
                return fs
            end)
        end
        return f
    end
end

local function opened()
    local NS, _, mock = T.enableAddon{ mock = function(m) installPaint(m); modelButtonArt(m); modelTemplateFonts(m) end }
    NS.Showroom.Show()
    -- Every section in view: this mock has no scroll model, and these cases read the paint and redraws
    -- of sections below the first view after a skin change (THE CULL, PL-R-LibKa0sSkinTester F3).
    NS.Showroom.SetCull(false)
    return NS, mock, NS.Showroom.Section("widgets")
end

local function lib(mock) return mock.LibStub("LibKa0s-Skin-1.0") end

local function near(a, b) return type(a) == "number" and type(b) == "number" and math.abs(a - b) < 1e-3 end

local function sameColor(got, want)
    return type(got) == "table" and type(want) == "table"
        and near(got[1], want[1]) and near(got[2], want[2]) and near(got[3], want[3])
end

--- The lines the tooltip drew on a hover of `frame`, each { text, color = { r, g, b } }.
local function hoverLines(mock, frame)
    local tip, seen = mock.GameTooltip, {}
    local saved = { rawget(tip, "SetOwner"), rawget(tip, "SetText"), rawget(tip, "AddLine") }
    local function rec(_, text, r, g, b) seen[#seen + 1] = { text = text, color = { r, g, b } } end
    rawset(tip, "SetOwner", function() end)
    rawset(tip, "SetText", rec)
    rawset(tip, "AddLine", rec)
    local ok, err = pcall(function() frame.__fire("OnEnter") end)
    rawset(tip, "SetOwner", saved[1]); rawset(tip, "SetText", saved[2]); rawset(tip, "AddLine", saved[3])
    assertTrue(ok, tostring(err))
    return seen
end

local function pickerFrame(mock)
    for name, f in pairs(mock.frames) do
        if type(name) == "string" and name:sub(1, #PICKER) == PICKER then return f end
    end
end

test("widgets: the section is built with every sample", function()
    local _, _, sec = opened()
    assertTrue(sec ~= nil and (sec:GetHeight() or 0) > 0, "built, with a height")
    for _, key in ipairs({ "handle", "complete", "chart", "gripBox", "drawer", "nav",
                           "copyButton", "consoleButton", "pickerButton", "cascadeButton" }) do
        assertTrue(sec[key] ~= nil, key .. " is on show")
    end
end)

test("widgets: the drag handle specimen wears the library's default marks, ? and settings, no X", function()
    -- AF-WVR-ST (LibKa0s v1.107.0, WidgetsDragHandle 15): the specimen shows the strip as the library
    -- builds it by default, so it passes no `settings` (the gear is standard) and no onClose (the
    -- specimen is no display to close, and a strip without onClose shows no X).
    -- red under: WidgetsDragHandle 14 (the gear opt-in), or a specimen passing settings = false.
    local _, mock, sec = opened()
    local handle, spec = sec.handle, sec.handleSpec
    assertTrue(spec.settings == nil and spec.onClose == nil, "the default strip: no settings, no onClose")
    assertTrue(handle.help ~= nil, "the ? mark")
    assertTrue(handle.settings ~= nil, "the settings mark, on by default")
    assertTrue(handle.close == nil, "no X without onClose")
    local D = mock.LibStub("LibKa0s-Widgets-1.0").DRAG_HANDLE
    assertEqual(handle:Reserve(), D.RESERVE + D.HELP_HIT + D.CLOSE_GAP, "the reserve holds the ? and the gear")
end)

test("widgets: the drag handle's tooltip draws gtip.title, gtip.value and gtip.footer, per skin", function()
    -- red under: LibKa0s before LK-08 (v1.81.0): fixed gold, white and 0.6 gray in every skin.
    local NS, mock, sec = opened()
    local Skin = lib(mock)
    local function check(skin)
        local seen = hoverLines(mock, sec.handle)
        local t = Skin:ResolveSkin(skin)
        assertTrue(#seen >= 4, skin .. ": a title, a body line, a spacer and a footer")
        assertTrue(sameColor(seen[1].color, t["gtip.title"]), skin .. ": the title is gtip.title")
        assertTrue(sameColor(seen[2].color, t["gtip.value"]), skin .. ": the body is gtip.value")
        assertTrue(sameColor(seen[#seen].color, t["gtip.footer"]), skin .. ": the footer is gtip.footer")
    end
    check("ka0s")
    NS.Selector.Pick("azeroth")
    check("azeroth")
end)

test("widgets: the chart sample fills the area under its first series (#70)", function()
    -- red under: a sample with no series[1].fill, whose line count is the lines and grid alone.
    local _, _, sec = opened()
    local chart = sec.chart
    local filled = chart.__lineUsed
    chart.__data.series[1].fill = nil
    chart:Render(260, 110)
    assertTrue(filled > chart.__lineUsed + 10, "the fill adds a column of lines under the first series")
end)

test("widgets: the drag handle, chart and autocomplete are owned by this addon, off the panel", function()
    local _, _, sec = opened()
    assertEqual(sec.handleSpec.owner, OWNER)
    assertTrue(sec.handleSpec.panel ~= true, "a window's strip, not the settings panel's")
    assertTrue(sec.complete ~= nil, "the autocomplete hooked its box")
    local items = sec.completeProvider("gl")
    assertTrue(#items >= 1 and items[1].text == "Glass", "the provider answers the skins by name")
    assertTrue(sec.chart:GetPlotRect() ~= nil, "the chart drew")
end)

test("widgets: the resize grip is the client's art under Ka0s Default and icon.grip under Obsidian", function()
    -- red under: MakeResizable without opts.owner, or LibKa0s before LK-06b (no icon.grip).
    local NS, mock, sec = opened()
    local grip = sec.gripBox.resizeGrip
    assertTrue(grip ~= nil, "the box has a grip")
    local art = grip:GetNormalTexture()
    assertTrue(mock.__paint(art).desaturated ~= true, "Ka0s Default draws the client's art")
    NS.Selector.Pick("obsidian")
    local want = lib(mock):ResolveSkin("obsidian")["icon.grip"] or lib(mock):Token(OWNER, "icon.grip")
    assertTrue(type(want) == "table", "Obsidian resolves a grip color")
    assertTrue(mock.__paint(art).desaturated == true, "desaturated under Obsidian")
    assertTrue(sameColor(mock.__paint(art).vertex, want), "tinted icon.grip")
end)

--- StartSizing as the client does it: the frame leaves its anchors for a screen position.
local function modelSizing(mock, box)
    rawset(box, "StartSizing", function(self)
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", mock.UIParent, "BOTTOMLEFT", 300, 400)
    end)
end

local function drag(box, w, h)
    local grip = box.resizeGrip
    grip:GetScript("OnMouseDown")(grip, "LeftButton")
    box:SetSize(w, h)
    grip:GetScript("OnMouseUp")(grip, "LeftButton")
end

local function assertOnCell(sec)
    local point, relativeTo, relativePoint, x, y = sec.gripBox:GetPoint(1)
    assertEqual(sec.gripBox:GetNumPoints(), 1, "one anchor")
    assertEqual(point, "TOPLEFT")
    assertTrue(relativeTo == sec.gripCell, "anchored to its cell, so it scrolls with the section")
    assertEqual(relativePoint, "TOPLEFT")
    assertEqual(x, 0)
    assertEqual(y, 0)
end

test("widgets: a dragged resize grip leaves the box on its cell, at its new size", function()
    -- red under: MakeResizable with no onResizeStop: the box stays where StartSizing left it, on the
    -- screen, and stops scrolling (ST-D2).
    local _, mock, sec = opened()
    modelSizing(mock, sec.gripBox)
    drag(sec.gripBox, 300, 120)
    assertOnCell(sec)
    assertEqual(sec.gripBox:GetWidth(), 300, "the drag's width stands while the window stays open")
    assertEqual(sec.gripBox:GetHeight(), 120)
end)

test("widgets: closing the showroom forgets a drag, and ends one under way", function()
    -- red under: no OnHide: the window is only hidden, so the drag's size came back on the next open.
    local NS, mock, sec = opened()
    local box = sec.gripBox
    modelSizing(mock, box)
    drag(box, 300, 120)
    box.__fire("OnHide")
    NS.Showroom.Hide()
    NS.Showroom.Show()
    assertEqual(box:GetWidth(), 160, "the sample's width")
    assertEqual(box:GetHeight(), 60, "the sample's height")
    assertOnCell(sec)
    local grip = box.resizeGrip
    grip:GetScript("OnMouseDown")(grip, "LeftButton")
    box.__fire("OnHide")
    assertOnCell(sec)
end)

test("widgets: the drawer and nav hover art is the client's under Ka0s Default and list.hoverArt under Glass", function()
    -- red under: S.Drawer / S.NavItem without opts.hover (LK-06c).
    local NS, mock, sec = opened()
    for _, key in ipairs({ "drawerHover", "navHover" }) do
        assertTrue(mock.__paint(sec[key]).desaturated ~= true, key .. ": the client's art under Ka0s Default")
    end
    assertTrue(NS.Showroom.used.Drawer and NS.Showroom.used.NavItem, "both through the wrapper")
    NS.Selector.Pick("glass")
    local want = lib(mock):Token(OWNER, "list.hoverArt")
    assertTrue(type(want) == "table", "Glass resolves a hover color")
    for _, key in ipairs({ "drawerHover", "navHover" }) do
        assertTrue(mock.__paint(sec[key]).desaturated == true, key .. ": desaturated under Glass")
        assertTrue(sameColor(mock.__paint(sec[key]).vertex, want), key .. ": tinted list.hoverArt")
    end
    local arrow = lib(mock):Token(OWNER, "icon.arrow")
    assertTrue(sameColor(mock.__paint(sec.drawerChevron).vertex, arrow), "the chevron is icon.arrow")
end)

test("widgets: S.HoverArt's sample is the client's art under Ka0s Default and list.hoverArt under Glass", function()
    -- red under: a sample that skips the primitive, which the coverage suite reads off R.used.
    local NS, mock, sec = opened()
    assertTrue(NS.Showroom.used.HoverArt, "through the wrapper")
    assertTrue(mock.__paint(sec.hoverSampleArt).desaturated ~= true, "the client's art under Ka0s Default")
    NS.Selector.Pick("glass")
    assertTrue(mock.__paint(sec.hoverSampleArt).desaturated == true, "desaturated under Glass")
    assertTrue(sameColor(mock.__paint(sec.hoverSampleArt).vertex, lib(mock):Token(OWNER, "list.hoverArt")),
        "tinted list.hoverArt")
end)

--- A LibSharedMedia stand-in: every font key fetches as a path named after it, so a skin's face
--- resolves in the harness (P.font gives the template back when no path resolves).
local function fakeLSM(mock)
    local LSM = mock.LibStub:NewLibrary("LibSharedMedia-3.0", 1) or mock.LibStub("LibSharedMedia-3.0")
    LSM.Fetch = function(_, kind, key) return ("Fonts\\%s\\%s.ttf"):format(kind, tostring(key)) end
end

--- The tick labels the chart drew and the rows the autocomplete shows for "o".
local function fontedStrings(sec)
    local out = {}
    for i, fs in ipairs(sec.chart.__labelPool) do
        if fs:IsShown() then out[#out + 1] = { "chart label " .. i, fs, "GameFontDisableSmall" } end
    end
    sec.complete.__box:SetText("o")
    sec.complete:Refresh()
    for i, row in ipairs(sec.complete.__rows) do
        if row:IsShown() then out[#out + 1] = { "autocomplete row " .. i, row.label, "GameFontHighlightSmall" } end
    end
    return out
end

local function bodyFace(mock, fs)
    local obj = mock.__paint(fs).fontObject
    local name = type(obj) == "table" and obj.GetName and obj:GetName()
    return type(name) == "string" and name:find("^LibKa0sSkin_LibKa0sSkinTester_body") ~= nil
end

test("widgets: the chart's tick labels and the autocomplete rows are in this addon's body face", function()
    -- red under: LibKa0s before LK-06a (v1.81.0), or W.LineChart / W.Autocomplete without opts.owner.
    local NS, mock, sec = opened()
    fakeLSM(mock)
    NS.Selector.Pick("glass")
    local Skin = lib(mock)
    local seen = fontedStrings(sec)
    local chart, rows = 0, 0
    for _, e in ipairs(seen) do
        if e[1]:find("^chart") then chart = chart + 1 else rows = rows + 1 end
        local rec = Skin.painted[e[2]]
        assertTrue(rec ~= nil and rec.owner == OWNER, e[1] .. ": a font paint owned by this addon")
        assertTrue(rec.calls.Font ~= nil, e[1] .. ": through S.Font")
        assertTrue(bodyFace(mock, e[2]), e[1] .. ": in the skin's body face")
    end
    assertTrue(chart >= 2 and rows >= 1, "tick labels and suggestion rows were drawn")
end)

test("widgets: Ignore fonts gives the chart's tick labels and the autocomplete rows their template face", function()
    -- red under: a face the library cannot hand back (LK-06a's __skinFont give-back).
    local NS, mock, sec = opened()
    fakeLSM(mock)
    NS.Selector.Pick("glass")
    local seen = fontedStrings(sec)
    NS.ApplySkinIgnore(nil, true)
    sec.complete:Refresh()
    for _, e in ipairs(seen) do
        assertEqual(mock.__paint(e[2]).fontObject, e[3], e[1] .. ": its template under Ignore fonts")
    end
    NS.ApplySkinIgnore(nil, false)
    sec.complete:Refresh()
    for _, e in ipairs(seen) do
        assertTrue(bodyFace(mock, e[2]), e[1] .. ": the body face again")
    end
end)

test("widgets: Ignore settings panel leaves the section skinned (a window, decision D-01)", function()
    -- red under: a sample that passes `panel`, or a wrapper that reads the panel half of the Scope.
    local NS, mock, sec = opened()
    fakeLSM(mock)
    NS.ApplySkinIgnore(true, nil)
    NS.Selector.Pick("glass")
    local Skin = lib(mock)
    local hover = Skin:Token(OWNER, "list.hoverArt")
    for _, key in ipairs({ "drawerHover", "navHover" }) do
        assertTrue(mock.__paint(sec[key]).desaturated == true, key .. ": desaturated")
        assertTrue(sameColor(mock.__paint(sec[key]).vertex, hover), key .. ": tinted list.hoverArt")
    end
    local grip = mock.__paint(sec.gripBox.resizeGrip:GetNormalTexture())
    assertTrue(grip.desaturated == true, "the grip is desaturated")
    assertTrue(sameColor(grip.vertex, Skin:Token(OWNER, "icon.grip")), "the grip is tinted icon.grip")
    for _, e in ipairs(fontedStrings(sec)) do
        assertTrue(bodyFace(mock, e[2]), e[1] .. ": still in the body face")
    end
end)

test("widgets: the copy window opens owned by this addon", function()
    local _, _, sec = opened()
    sec.copyButton.__fire("OnClick", "LeftButton")
    local f = sec.copyWindow:GetFrame()
    assertTrue(f ~= nil and f:IsShown(), "the copy window is up")
    assertTrue(f.resizeGrip ~= nil, "with its grip")
end)

test("widgets: the console button opens the debug console", function()
    local NS, _, sec = opened()
    assertFalse(NS.DebugLog:IsShown())
    sec.consoleButton.__fire("OnClick", "LeftButton")
    assertTrue(NS.DebugLog:IsShown(), "the console is up")
end)

test("widgets: the picker button shows the skin picker on a profile that has closed it", function()
    -- The picker's v1.81.0 layout (LK-11): "Choose a skin" over the addon's name on its own line.
    local NS, mock, sec = opened()
    NS.StandDownSkinPicker()
    NS.addon.db.profile.skin.pickerSeen = true
    sec.pickerButton.__fire("OnClick", "LeftButton")
    local f = pickerFrame(mock)
    assertTrue(f ~= nil and f:IsShown(), "the picker is up")
    assertEqual(f.title:GetText(), "Choose a skin")
    assertEqual(f.ownerLabel:GetText(), "Ka0s Skin Tester")
end)

test("widgets: the picker button does nothing in combat", function()
    local NS, mock, sec = opened()
    NS.StandDownSkinPicker()
    NS.addon.db.profile.skin.pickerSeen = true
    mock.combat = true
    sec.pickerButton.__fire("OnClick", "LeftButton")
    local f = pickerFrame(mock)
    assertTrue(f == nil or not f:IsShown(), "no picker mid-combat")
end)

-- ── the cascade sample (V89A-ST; LibKa0s v1.89.0, Widgets 23) ──────────────────────────────────

local CASCADE = { "A plain row", "A disabled row", "Size", "Shown", "Bags", "Bank", "Mail", "Nested" }

--- What the button handed W.ContextMenu on a click: { anchor, rows, opts }, and the real menu opened.
local function openCascade(mock, sec)
    local W, seen = mock.LibStub("LibKa0s-Widgets-1.0"), {}
    local real = W.ContextMenu
    W.ContextMenu = function(anchor, rows, opts)
        seen[#seen + 1] = { anchor = anchor, rows = rows, opts = opts }
        return real(anchor, rows, opts)
    end
    sec.cascadeButton.__fire("OnClick", "LeftButton")
    W.ContextMenu = real
    assertEqual(#seen, 1, "one open per click")
    return seen[1], W
end

local function rowNamed(rows, label)
    for _, row in ipairs(rows) do
        if row.label == label or row.title == label then return row end
    end
end

local function shownRow(menu, label)
    for _, b in ipairs(menu.buttons) do
        if b:IsShown() and b.fs:GetText() == label then return b end
    end
end

local function ticked(b) return b.__tick ~= nil and b.__tick:IsShown() and (b.__tick:GetText() or "") ~= "" end

test("widgets: the cascade sample hands W.ContextMenu a plain, a disabled, a radio submenu, a multi group and a nested submenu", function()
    -- red under: a section with no cascade sample (LibKa0s v1.89.0 brought the rows, V89A-ST).
    local _, mock, sec = opened()
    local call = openCascade(mock, sec)
    assertTrue(call.anchor == sec.cascadeButton, "anchored on the sample's button")
    assertEqual(call.opts.owner, OWNER, "owned by this addon")
    assertTrue(call.opts.panel ~= true, "a window's menu, not the settings panel's")
    local labels = {}
    for _, row in ipairs(call.rows) do
        if not row.divider then labels[#labels + 1] = row.label or row.title end
    end
    assertEqual(table.concat(labels, "|"), table.concat(CASCADE, "|"))
    local plain, off = rowNamed(call.rows, "A plain row"), rowNamed(call.rows, "A disabled row")
    assertTrue(type(plain.onClick) == "function" and not plain.submenu and not plain.radio, "a plain row")
    assertTrue(off.disabled == true, "a disabled row")
    local size = rowNamed(call.rows, "Size")
    assertTrue(type(size.submenu) == "table" and #size.submenu == 3, "Size opens three rows")
    local on = 0
    for _, row in ipairs(size.submenu) do
        assertTrue(row.radio == true, row.label .. ": a radio row")
        assertTrue(type(row.selected) == "function", row.label .. ": selected is a predicate")
        if row.selected(row) then on = on + 1 end
    end
    assertEqual(on, 1, "one radio is selected")
    assertTrue(rowNamed(call.rows, "Shown").title ~= nil, "the multi group has a heading")
    for _, label in ipairs({ "Bags", "Bank", "Mail" }) do
        local row = rowNamed(call.rows, label)
        assertTrue(row.keepOpen == true, label .. ": keepOpen")
        assertTrue(type(row.selected) == "function" and row.radio ~= true, label .. ": a multi-select tick")
    end
    local nested = rowNamed(call.rows, "Nested").submenu
    local deeper = nested and rowNamed(nested, "Deeper")
    assertTrue(deeper ~= nil and type(deeper.submenu) == "table" and #deeper.submenu >= 1,
        "a submenu row inside a submenu: a second depth")
end)

test("widgets: the cascade draws the arrow, the tick column and a child level beside its row, the parent kept", function()
    -- red under: no cascade sample, or LibKa0s before Widgets 23 (one shared frame, no tick column).
    local _, mock, sec = opened()
    local _, W = openCascade(mock, sec)
    local menu = sec.cascadeMenu
    assertTrue(menu ~= nil and menu:IsShown(), "the menu is up")
    local size = shownRow(menu, "Size")
    assertTrue(size.__sub ~= nil and size.__sub:IsShown(), "the submenu row draws its arrow")
    assertTrue(ticked(shownRow(menu, "Bags")), "a selected multi row is ticked")
    assertFalse(ticked(shownRow(menu, "Bank")), "an unselected one is not")
    size:GetScript("OnClick")(size)
    local child = menu.__child
    assertTrue(child ~= nil and child:IsShown() and menu:IsShown(), "the child is up and the parent stays")
    assertTrue(ticked(shownRow(child, "Medium")), "the selected radio is ticked")
    assertFalse(ticked(shownRow(child, "Large")), "another is not")
    local nested = shownRow(menu, "Nested")
    nested:GetScript("OnClick")(nested)
    local deeper = shownRow(menu.__child, "Deeper")
    deeper:GetScript("OnClick")(deeper)
    local third = menu.__child.__child
    assertTrue(third ~= nil and third:IsShown() and menu.__child:IsShown() and menu:IsShown(),
        "three levels stacked")
    W.CloseMenu()
end)

test("widgets: the cascade's picks change only the sample's own state", function()
    -- red under: picks that do nothing, or a multi row that closes the menu.
    local _, mock, sec = opened()
    openCascade(mock, sec)
    local menu, state = sec.cascadeMenu, sec.cascadeState
    local bank = shownRow(menu, "Bank")
    bank:GetScript("OnClick")(bank)
    assertTrue(state.shown.Bank == true, "Bank is on")
    assertTrue(menu:IsShown(), "keepOpen holds the menu")
    assertTrue(ticked(shownRow(menu, "Bank")), "and its tick follows")
    local size = shownRow(menu, "Size")
    size:GetScript("OnClick")(size)
    local large = shownRow(menu.__child, "Large")
    large:GetScript("OnClick")(large)
    assertEqual(state.size, "Large")
    assertFalse(menu:IsShown(), "a radio pick closes every level")
    openCascade(mock, sec)
    local plain = shownRow(sec.cascadeMenu, "A plain row")
    plain:GetScript("OnClick")(plain)
    assertEqual(state.last, "A plain row", "the plain row's pick is recorded")
end)

test("widgets: the cascade closes when the showroom hides and when the skin changes", function()
    -- red under: a menu left floating over the game after Escape (W.CloseMenu's header) or a switch.
    local NS, mock, sec = opened()
    openCascade(mock, sec)
    local menu = sec.cascadeMenu
    shownRow(menu, "Size"):GetScript("OnClick")(shownRow(menu, "Size"))
    local child = menu.__child
    sec.cascadeButton.__fire("OnHide")
    assertFalse(menu:IsShown(), "closed with the showroom")
    assertFalse(child:IsShown(), "every level")
    openCascade(mock, sec)
    assertTrue(sec.cascadeMenu:IsShown(), "open again")
    NS.Selector.Pick("glass")
    assertFalse(sec.cascadeMenu:IsShown(), "closed by a skin change")
end)

-- ST-FEED (Ka0sAddonsCommonTasks docs/2026-12-01-REVENDOR_LIBKA0S_V1_124): the section's captioned
-- cells, the toast row's among them, each a surface tests/skin_surfaces.lua declares on its own.
local WIDGET_CELLS = {
    "Autocomplete (type \"o\")",
    "ContextMenu cascade (arrow, ticks)",
    "CopyWindow (its grip)",
    "DragHandle (hover: gtip.title, gtip.value, gtip.footer)",
    "Drawer, opts.chevron + opts.hover",
    "Feed.PreviewRow (a toast row: HudFont, HudTextColor, BarTexture, GlowColor)",
    "HeaderButtons (badges: icon.tint, sem.good; a turned crop; a hidden mark)",
    "HoverArt (list.hoverArt)",
    "LineChart (tick labels: text.disabled, the body face; the first series filled)",
    "MakeResizable, opts.owner (icon.grip)",
    "NavItem, opts.hover",
    "The debug console (its labels)",
    "The skin picker (its layout)",
}

local function captionsOf(sec)
    local out = {}
    for caption in pairs(sec.cells) do out[#out + 1] = caption end
    table.sort(out)
    return out
end

test("widgets: the section's captioned cells, each one a declared skin surface", function()
    local _, _, sec = opened()
    assertEqual(table.concat(captionsOf(sec), " | "), table.concat(WIDGET_CELLS, " | "))
end)

-- ST-FEED: a toast row as a feed draws it (Feed.PreviewRow, FeedPreview minor 1, LibKa0s v1.124.0),
-- owned by this addon, so the owner can judge toasts under every skin without Loot History.
local TOAST = "Feed.PreviewRow (a toast row: HudFont, HudTextColor, BarTexture, GlowColor)"

test("widgets: the toast row is a library preview row on its own cell, every part drawn", function()
    -- red under: no toast sample, or one drawn by the host instead of Feed.PreviewRow.
    local _, _, sec = opened()
    local cell, row = sec.cells[TOAST], sec.toast
    assertTrue(cell ~= nil, "the cell is captioned")
    assertTrue(row ~= nil and type(row.Paint) == "function", "a preview row handle")
    local frame = row:Frame()
    assertTrue(frame ~= nil and frame:IsShown(), "its frame is up")
    assertEqual(rawget(frame, "__parent"), cell, "parented to the cell, so it scrolls with the section")
    assertTrue((sec.toastHeight or 0) > 0, "Paint answered the row's height")
    local rects = row:Regions()
    assertTrue(rects ~= nil, "painted, so it has rects")
    for _, part in ipairs({ "icon", "badge", "prefix", "title", "count", "sub", "bar" }) do
        assertTrue(rects[part].filled, part .. " is drawn")
    end
    assertTrue(rects.lines[1].left.filled and rects.lines[1].right.filled, "a secondary line, both parts")
end)

test("widgets: the toast row repaints on a skin change", function()
    -- red under: a row painted once at build, which keeps the first skin's fonts and colors.
    local NS, _, sec = opened()
    local row, calls = sec.toast, 0
    local paint = row.Paint
    row.Paint = function(...) calls = calls + 1; return paint(...) end
    NS.Selector.Pick("glass")
    assertTrue(calls >= 1, "repainted under the new skin")
end)

test("widgets: the toast row is released when the showroom hides and taken again when it shows", function()
    -- red under: a row kept painted while nothing shows it.
    local NS, _, sec = opened()
    local cell, first = sec.cells[TOAST], sec.toast
    local frame = first:Frame()
    cell.__fire("OnHide")
    assertTrue(sec.toast == nil, "the sample lets go of its row")
    assertTrue(first:Frame() == nil, "the library released it")
    assertFalse(frame:IsShown(), "and hid it")
    NS.Selector.Pick("glass")   -- no row to repaint while hidden
    cell.__fire("OnShow")
    assertTrue(sec.toast ~= nil and sec.toast ~= first, "a fresh handle")
    assertEqual(sec.toast:Frame(), frame, "over the row the library kept for this cell")
    assertTrue(frame:IsShown() and sec.toast:Regions() ~= nil, "painted again")
    cell.__fire("OnShow")
    assertEqual(sec.toast:Frame(), frame, "a second show takes no second row")
end)

for _, skip in ipairs({ "libs/LibKa0s/FeedPreview.lua", "libs/LibKa0s/Feed.lua" }) do
    test("widgets: without " .. skip .. " the toast cell stays empty and nothing raises", function()
        -- red under: a sample that calls Feed.PreviewRow without checking it exists (a copy before v1.124.0).
        local NS = T.enableAddon{ skip = { skip }, mock = function(m) installPaint(m) end }
        NS.Showroom.Show()
        local sec = NS.Showroom.Section("widgets")
        assertTrue(sec.cells[TOAST] ~= nil, "the cell is still laid out")
        assertTrue(sec.toast == nil, "no row")
        NS.Selector.Pick("glass")
        sec.cells[TOAST].__fire("OnHide")
        sec.cells[TOAST].__fire("OnShow")
        assertTrue(sec.toast == nil, "still none")
    end)
end

-- ST-HB (Ka0sAddonsCommonTasks docs/2026-12-01-REVENDOR_LIBKA0S_V1_124; the owner's ruling "a badged
-- HeaderButtons strip"): a sample W.HeaderButtons strip on a title bar of its own, built through
-- WidgetsHeader 3's extras fields, so the badge, the crop and the shown flag are judged in every skin.
local STRIP = "HeaderButtons (badges: icon.tint, sem.good; a turned crop; a hidden mark)"

local function stripOf(sec) return sec.headerStrip end

test("widgets: the header strip is the library's, with a badged, a token-badged, a cropped and a hidden mark", function()
    -- red under: no header-mark sample in Library widgets.
    local _, mock, sec = opened()
    local hb = stripOf(sec)
    assertTrue(sec.cells[STRIP] ~= nil, "the cell is captioned")
    assertTrue(hb ~= nil, "built by W.HeaderButtons")
    assertEqual(rawget(sec.headerBar, "headerButtons"), hb, "recorded on the sample's bar")
    assertEqual(table.concat(hb.order, ","), "toggle,badged,token,crop,hidden,minimize", "left to right")
    assertTrue(hb.close == nil and hb.settings == nil, "a companion strip: no close, no settings mark")
    local x = hb.extras
    assertTrue(x.toggle:GetBadge() == nil, "the eye mark is not badged")
    assertEqual(x.badged:GetBadge(), "icon.tint", "badge = true: the mark's own icon.tint")
    assertEqual(x.token:GetBadge(), "sem.good", "a token badge")
    assertTrue(x.badged.badge:IsShown() and x.token.badge:IsShown(), "both draw their square")
    assertEqual(x.crop:GetArt(), "chevron-up", "the cropped mark's art")
    assertEqual(table.concat({ x.crop.icon:GetTexCoord() }, ","), "1,1,1,0,0,1,0,0",
        "turned 180 degrees by a reversed crop")
    assertFalse(x.hidden:GetShownState(), "the hidden mark's flag")
    assertFalse(x.hidden:IsShown(), "hidden")
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    local H = W.HEADER
    assertTrue(hb.offsets.hidden == nil, "a hidden mark takes no slot")
    assertEqual(hb.offsets.minimize, -H.PAD, "the minimize mark takes the corner (MIN-ST)")
    assertEqual(hb.offsets.crop, -(H.PAD + H.SIZE + H.GAP), "the crop inward of it")
    assertEqual(hb.offsets.toggle, -(H.PAD + 4 * (H.SIZE + H.GAP)), "five shown marks")
end)

test("widgets: the header strip's badges follow the skin, the art on them in win.bg", function()
    -- red under: WidgetsHeader 2, whose skin repaint put every mark back to icon.tint, unbadged.
    local NS, mock, sec = opened()
    local Skin, x = lib(mock), stripOf(sec).extras
    local function token(name) return { Skin:Color(OWNER, name) } end
    local function color(region) local r = mock.__paint(region); return r.color or r.vertex end
    for _, key in ipairs({ "ka0s", "obsidian", "azeroth" }) do
        NS.Selector.Pick(key)
        assertTrue(sameColor(color(x.badged.badge), token("icon.tint")), key .. ": the badge square in icon.tint")
        assertTrue(sameColor(color(x.token.badge), token("sem.good")), key .. ": the token badge in sem.good")
        assertTrue(sameColor(color(x.badged.icon), token("win.bg")), key .. ": the badged art in win.bg")
        assertTrue(sameColor(color(x.toggle.icon), token("icon.tint")), key .. ": the plain mark in icon.tint")
    end
end)

test("widgets: the eye mark shows and hides the hidden mark, and the strip re-lays", function()
    -- red under: a sample with no way to show its hidden mark, so the re-lay is never seen.
    local _, mock, sec = opened()
    local hb = stripOf(sec)
    local H = mock.LibStub("LibKa0s-Widgets-1.0").HEADER
    hb.extras.toggle.__fire("OnClick", "LeftButton")
    assertTrue(hb.extras.hidden:GetShownState() and hb.extras.hidden:IsShown(), "shown")
    assertEqual(hb.offsets.hidden, -(H.PAD + H.SIZE + H.GAP), "it takes the slot inward of minimize")
    assertEqual(hb.offsets.crop, -(H.PAD + 2 * (H.SIZE + H.GAP)), "the crop moves inward")
    hb.extras.toggle.__fire("OnClick", "LeftButton")
    assertFalse(hb.extras.hidden:IsShown(), "hidden again")
    assertTrue(hb.offsets.hidden == nil, "and out of the slots")
    assertEqual(hb.offsets.crop, -(H.PAD + H.SIZE + H.GAP), "the crop back beside the minimize mark")
end)

test("MIN-ST: the header strip's minimize specimen flips between its two faces, under every skin", function()
    -- red under: a strip with no spec.minimize, so the expand face is never on show.
    local NS, _, sec = opened()
    local m = stripOf(sec).minimize
    assertTrue(m ~= nil, "the stock minimize mark")
    for _, key in ipairs({ "ka0s", "obsidian", "glass" }) do
        NS.Selector.Pick(key)
        assertTrue(not m:GetMinimized(), key .. ": the minimize face first")
        assertEqual(m.__tip, "Minimize window", key .. ": its tip")
        m.__fire("OnClick", "LeftButton")
        assertTrue(m:GetMinimized(), key .. ": a click turns it to expand")
        assertEqual(m.__tip, "Expand window", key .. ": the expand tip")
        assertEqual(m:GetArt(), "expand", key .. ": the expand art")
        m.__fire("OnClick", "LeftButton")
        assertTrue(not m:GetMinimized() and m:GetArt() ~= "expand", key .. ": and back to the minimize art")
    end
end)

test("widgets: under WidgetsHeader 2 the header strip cell stays empty", function()
    -- red under: a sample that builds on a minor-2 copy, which draws every extra shown and unbadged.
    -- enableSeen: a fresh profile's first-run picker would build the showroom at login.
    local NS, _, mock = T.enableSeen{ mock = function(m) installPaint(m) end }
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    local saved = W.MODULES.WidgetsHeader
    W.MODULES.WidgetsHeader = 2
    local ok, err = pcall(NS.Showroom.Show)
    W.MODULES.WidgetsHeader = saved
    assertTrue(ok, tostring(err))
    local sec = NS.Showroom.Section("widgets")
    assertTrue(sec.cells[STRIP] ~= nil, "the cell is still laid out")
    assertTrue(sec.headerStrip == nil, "no strip")
end)

test("widgets: without the library's WidgetsHeader the header strip cell stays empty and nothing raises", function()
    local NS = T.enableAddon{ skip = { "libs/LibKa0s/WidgetsHeader.lua" }, mock = function(m) installPaint(m) end }
    NS.Showroom.Show()
    local sec = NS.Showroom.Section("widgets")
    assertTrue(sec.cells[STRIP] ~= nil, "the cell is still laid out")
    assertTrue(sec.headerStrip == nil, "no strip")
end)
