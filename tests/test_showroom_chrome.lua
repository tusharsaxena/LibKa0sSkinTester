-- tests/test_showroom_chrome.lua — the showroom window's own chrome: the title band and everything on it
-- (the title, the settings and close marks, their tooltips and tints), the body's insets and the footer.
--
-- Split out of tests/test_showroom.lua, which keeps the sections, their samples and the paint wrapper.

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local installPaint = dofile("tests/_kit/mock_paint.lua")
local H = dofile("tests/showroom_helpers.lua")
local painted, opened, lib, window, assertToken =
    H.painted, H.opened, H.lib, H.window, H.assertToken

test("a5: the window's title bar stands at title.height", function()
    local _, mock = opened()
    local f = mock.frames["LibKa0sSkinTesterShowroom"]
    assertEqual(f.titleBar:GetHeight(), mock.LibStub("LibKa0s-Skin-1.0"):ResolveSkin("ka0s")["title.height"])
end)

test("R4-ST4: title.bg is one layer, the bar's, and stays one through a skin switch", function()
    -- red under: a Shell painted without noTopBar, whose band draws title.bg under the TitleBar's own,
    -- so a translucent band (Glass at 0.10) reads about twice as strong. The collection's convention,
    -- as DropWatcher's test_skin_host.lua pins it.
    local NS, mock = painted()
    NS.Showroom.Show()
    local Skin, f = lib(mock), window(mock)
    local function oneLayer(label)
        local rec = Skin.painted[f]
        assertTrue(rec ~= nil, label .. ": the Shell painted the window")
        local top = rec.regions.top   -- never made under noTopBar, or made and hidden
        assertTrue(top == nil or not top:IsShown(), label .. ": no Shell band under the bar")
        local bar = Skin.painted[f.titleBar].regions
        assertTrue(bar.backdrop ~= nil or bar.fill ~= nil, label .. ": the bar's own box")
    end
    oneLayer("Ka0s Default")
    NS.Selector.Pick("glass")
    oneLayer("Glass")
end)

-- R5-L3 (LibKa0s v1.85.0, Ka0sAddonsCommonTasks docs/2026-11-03-SMOKE_ROUND5, feedback item 5): every
-- header child sits on the title band's own frame at y 0, so it is on the band's geometric middle in
-- every skin; a child title bar under noTopBar takes the band's rect. Pinned the way LibKa0s's
-- tests/test_header_band.lua pins it. Frames record SetAllPoints here (the base mock's is a no-op).

local CENTERED = { LEFT = true, CENTER = true, RIGHT = true }

local function bandMock(m)
    installPaint(m)
    local create = m.CreateFrame
    m.CreateFrame = function(...)
        local f = create(...)
        if type(f) == "table" then
            rawset(f, "SetAllPoints", function(self, rel)
                self.__points, self.__allPoints = {}, rel or self.__parent
            end)
            local clear = f.ClearAllPoints
            rawset(f, "ClearAllPoints", function(self)
                self.__allPoints = nil
                return clear(self)
            end)
        end
        return f
    end
end

local function bandOpened()
    local NS, _, mock = T.enableAddon{ mock = bandMock }
    NS.Showroom.Show()
    return NS, mock
end

--- `region` has one or two points, each LEFT, CENTER or RIGHT, on `band` at y 0.
local function assertOnBand(region, band, what)
    local n = region:GetNumPoints()
    assertTrue(n >= 1 and n <= 2, what .. ": anchored")
    for i = 1, n do
        local point, rel, relPoint, _, y = region:GetPoint(i)
        assertTrue(CENTERED[point], ("%s: a %s point, never TOP*"):format(what, tostring(point)))
        assertEqual(relPoint, point, what .. ": to the band's own " .. tostring(point))
        assertTrue(rel == band, what .. ": anchored to the band")
        assertEqual(y, 0, what .. ": y 0, the band's middle")
    end
end

test("R5-RV: the showroom's title bar, title and close sit on S.Band in every skin", function()
    -- red under: the bar at a fixed 0,0 and its title and close anchored to the bar, so a 2 px edge
    -- (WoW Midnight) or EllesmereUI's 25 px bar leaves them off the band's middle.
    local NS, mock = bandOpened()
    local f = window(mock)
    for _, def in ipairs(lib(mock):Skins()) do
        NS.Selector.Pick(def.key)
        local band = NS.Skin.Band(f)
        assertTrue(band ~= nil, def.key .. ": a band frame")
        assertTrue(rawget(f.titleBar, "__allPoints") == band, def.key .. ": the bar takes the band's rect")
        assertOnBand(f.titleBar.title, band, def.key .. ": the title")
        assertOnBand(f.close, band, def.key .. ": the close mark")
        assertEqual(select(1, f.close:GetPoint(1)), "RIGHT", def.key .. ": the close mark on the right")
    end
    assertTrue(NS.Showroom.used.Band and NS.Showroom.used.Header, "both went through NS.Showroom.Paint")
end)

test("R5-WIN: the confirm popup's one band carries its question on its middle, in every skin", function()
    -- red under: the question TOP-anchored at -12 on a popup whose Shell now draws the title band
    -- over a backdrop window's fill (LibKa0s R5-L2), so it sits off the band's middle.
    local NS, mock = bandOpened()
    local pop = NS.Showroom.Section("overlays").confirmPopup
    assertTrue(pop ~= nil, "the popup is kept")
    for _, def in ipairs(lib(mock):Skins()) do
        NS.Selector.Pick(def.key)
        local band = NS.Skin.Band(pop)
        assertTrue(band ~= nil, def.key .. ": a band frame")
        assertOnBand(pop.text, band, def.key .. ": the question")
        -- Since LibKa0s v1.138.0 (SkinPaintTitle minor 1, LibKa0s#140) a CENTER title that fits on a laid
        -- band spans symmetric bounds (LEFT and RIGHT, equal insets) and is justified CENTER; one on a
        -- band with no width yet keeps its one CENTER point.
        local p1, _, _, x1 = pop.text:GetPoint(1)
        if p1 == "CENTER" then
            assertEqual(pop.text:GetNumPoints(), 1, def.key .. ": centered on one point")
        else
            local p2, _, _, x2 = pop.text:GetPoint(2)
            assertEqual(p1 .. p2, "LEFTRIGHT", def.key .. ": spans the band")
            assertEqual(x1, -x2, def.key .. ": symmetric bounds")
            assertEqual(pop.text:GetJustifyH(), "CENTER", def.key .. ": centered")
        end
        local top = lib(mock).painted[pop].regions.top
        assertTrue(top ~= nil and top:IsShown(), def.key .. ": Shell's band is drawn, once (the popup has no bar)")
    end
end)

test("R5-WIN: the showroom's body sits 6 px in from its title bar and footer, as LootHistory's content", function()
    -- red under: the 8 px gutter, 2 px deeper than every other Ka0s window's content inset.
    local _, mock = bandOpened()
    local f = window(mock)
    local p, rel, rp, x, y = f.body:GetPoint(1)
    assertEqual(p .. rp, "TOPLEFTBOTTOMLEFT", "under the bar"); assertTrue(rel == f.titleBar, "the bar")
    assertEqual(x, 6, "6 px in"); assertEqual(y, -6, "6 px down")
    p, rel, rp, x, y = f.body:GetPoint(2)
    assertEqual(p .. rp, "BOTTOMRIGHTTOPRIGHT", "over the footer"); assertTrue(rel == f.footer, "the footer")
    assertEqual(x, -6, "6 px in"); assertEqual(y, 6, "6 px up")
end)

-- SR-ST (smoke round 1, rulings 3 and 4): the showroom is the one window this addon draws itself with a
-- title bar, and its close X is that bar's one control (Core.MakeCloseButton with this addon as owner).
-- Every title-bar control shows a one-line tooltip in the owner's gtip.title, rests in icon.tint and
-- lights close.hot under the pointer, in every skin.

--- The showroom's title-bar controls: every clickable frame on the bar or its band, the close X included.
local function titleControls(NS, f)
    local seen, out = {}, {}
    local function add(c)
        if c and not seen[c] then seen[c] = true; out[#out + 1] = c end
    end
    add(f.close)
    for _, holder in ipairs({ f.titleBar, NS.Skin.Band(f) }) do
        if holder and holder.GetChildren then
            for _, c in ipairs({ holder:GetChildren() }) do
                if type(c) == "table" and c.GetScript and c:GetScript("OnClick") then add(c) end
            end
        end
    end
    return out
end

--- The tooltip `control` shows on hover, as { text, color }; nil when it shows none.
local function titleTip(mock, control)
    local tip, got = mock.GameTooltip, nil
    local saved = rawget(tip, "SetText")
    rawset(tip, "SetText", function(self, text, r, g, b, ...)
        got = { text = text, color = { r, g, b } }
        return saved and saved(self, text, r, g, b, ...) or self
    end)
    local ok, err = pcall(function() control.__fire("OnEnter") end)
    pcall(function() control.__fire("OnLeave") end)
    rawset(tip, "SetText", saved)
    assertTrue(ok, tostring(err))
    return got
end

--- The color `control`'s art is painted: its icon's vertex color, else its glyph's text color.
local function artColor(mock, control)
    local art = rawget(control, "icon") or rawget(control, "glyph")
    assertTrue(art ~= nil, "the control draws art")
    local rec = mock.__paint(art)
    return rec.vertex or rec.textColor
end

test("SR-ST: every showroom title-bar control shows a tooltip in gtip.title, in every skin", function()
    -- red under: LibKa0s before SR-L2 (Core minor 18), whose MakeCloseButton close showed no tooltip.
    local NS, mock = opened()
    local f = window(mock)
    local controls = titleControls(NS, f)
    assertTrue(#controls >= 1 and f.close ~= nil, "the title bar carries its close X")
    for _, def in ipairs(lib(mock):Skins()) do
        NS.Selector.Pick(def.key)
        for i, c in ipairs(controls) do
            local what = ("%s: title-bar control %d"):format(def.key, i)
            local got = titleTip(mock, c)
            assertTrue(got ~= nil and type(got.text) == "string" and got.text ~= "", what .. ": a tooltip")
            assertToken(mock, got.color, "gtip.title", what .. "'s tooltip")
        end
    end
    assertEqual(titleTip(mock, f.close).text, "Close", "the close says Close")
end)

test("SR-ST: the showroom's close X rests in icon.tint and lights close.hot, in Ka0s Default and every skin", function()
    -- red under: LibKa0s before SR-L3, where a skin's own close.rest left the X off the other marks' tint.
    local NS, mock = opened()
    local f = window(mock)
    local keys = { "ka0s" }
    for _, def in ipairs(lib(mock):Skins()) do
        if def.key ~= "ka0s" then keys[#keys + 1] = def.key end
    end
    assertTrue(#keys >= 2, "Ka0s Default and at least one other skin")
    for _, key in ipairs(keys) do
        NS.Selector.Pick(key)
        assertToken(mock, artColor(mock, f.close), "icon.tint", key .. ": the X at rest")
        f.close.__fire("OnEnter")
        assertToken(mock, artColor(mock, f.close), "close.hot", key .. ": the X under the pointer")
        f.close.__fire("OnLeave")
        assertToken(mock, artColor(mock, f.close), "icon.tint", key .. ": the X at rest again")
    end
end)

-- AD-89-ST (LibKa0s#89; standalone-windows' *The footer*, v2.110.0): the showroom's footer is the
-- library's W.Footer, FOOTER.HEIGHT (24 px) tall with no fill, a hairline in the skin's `divider` and
-- the skin worn on its muted left line. The facade's Footer primitive, a band, stays on show as a
-- specimen in the Window chrome section, so the coverage claim still sees it.

test("AD-89-ST: the showroom's footer is W.Footer, FOOTER.HEIGHT tall, the skin worn on its left line", function()
    -- red under: the hand-built 22 px band (a BackdropTemplate frame with its own font string).
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local f = window(mock)
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    assertEqual(W.FOOTER.HEIGHT, 24, "the library's footer is 24 px")
    assertEqual(f.footer:GetHeight(), W.FOOTER.HEIGHT, "the footer is FOOTER.HEIGHT tall")
    assertTrue(f.footer.line ~= nil and f.footer.left ~= nil and f.footer.SetLeft ~= nil, "built by W.Footer")
    assertEqual(f.footer.left:GetText(), "Wearing Ka0s Default", "the left line names the skin worn")
    assertTrue(mock.__paint(f.footer).backdropColor == nil, "no fill: the window shows through")
    assertToken(mock, mock.__paint(f.footer.left).textColor, "text.muted", "the left line")
    NS.Selector.Pick("contrast")
    assertTrue(f.footer.left:GetText():find("High Contrast", 1, true) ~= nil, "a skin change rewrites it")
    assertToken(mock, mock.__paint(f.footer.left).textColor, "text.muted", "the left line under contrast")
end)

test("AD-89-ST: the body ends FOOTER.HEIGHT plus its 6 px gap above the window's bottom edge", function()
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local f = window(mock)
    local p, rel, rp, _, y = f.body:GetPoint(2)
    assertEqual(p .. rp, "BOTTOMRIGHTTOPRIGHT", "over the footer"); assertTrue(rel == f.footer, "the footer")
    assertEqual(y, 6, "6 px up from its top")
    p, rel, rp = f.footer:GetPoint(1)
    assertEqual(p .. rp, "BOTTOMLEFTBOTTOMLEFT", "the footer sits on the window's bottom edge")
    assertTrue(rel == f, "on the window")
end)

test("AD-89-ST: with no library widgets the footer is a bare frame of the same height and line", function()
    -- red under: a footer that indexes LibKa0s-Widgets-1.0 without checking it loaded.
    local NS, _, mock = T.enableAddon{ skip = { "libs/LibKa0s/Widgets.lua" } }
    NS.Showroom.Show()
    local f = window(mock)
    assertEqual(f.footer:GetHeight(), 24, "24 px, the library's figure")
    assertEqual(f.footer.left:GetText(), "Wearing Ka0s Default", "the left line names the skin worn")
end)

test("AD-89-ST: the facade's Footer band is on show as a specimen in the Window chrome section", function()
    -- red under: the band dropped with the hand-built footer, so lib.VOCAB's Footer goes unshown.
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local cell = NS.Showroom.Section("chrome").cells["Footer (the facade's band, a specimen)"]
    assertTrue(cell ~= nil, "the specimen cell")
    assertTrue(NS.Showroom.used.Footer == true, "Footer went through NS.Showroom.Paint")
    assertToken(mock, mock.__paint(cell).backdropColor, "foot.bg", "the specimen's band")
    assertTrue(mock.__paint(window(mock).footer).backdropColor == nil, "and not on the window's footer")
end)

-- AD-86-ST (LibKa0s#86; standalone-windows' *Title-bar controls*, v2.113.0): the showroom's title marks
-- are the library's W.HeaderButtons strip, left to right settings · close (minimize · settings · close
-- from MIN-ST, tests/test_showroom_fold.lua), 18 px marks 6 px from the
-- corner and 6 px apart. Settings opens this addon's settings through the opener its launcher
-- registered; the showroom (MEDIUM) sits under the settings panel, so it stays shown.

test("AD-86-ST: the showroom's marks are W.HeaderButtons', settings beside the close", function()
    -- red under: the hand-placed Core close alone, with no settings mark.
    local _, mock = opened()
    local f = window(mock)
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    local hb = f.headerButtons
    assertTrue(hb ~= nil, "built by W.HeaderButtons")
    assertTrue(hb.close ~= nil and hb.close == f.close, "the strip's close is the window's close")
    assertTrue(hb.settings ~= nil and hb.settings == f.settings, "a settings mark")
    assertEqual(table.concat(hb.order, ","), "minimize,settings,close", "left to right: minimize, settings, close")
    assertEqual(hb.offsets.close, -W.HEADER.PAD, "the close 6 px from the corner")
    assertEqual(hb.offsets.settings, -(W.HEADER.PAD + W.HEADER.SIZE + W.HEADER.GAP), "settings 6 px inward of it")
    assertTrue(hb.optOut == nil, "no opt-out")
end)

test("ST-HB: the showroom's own title strip carries no extras and no badge", function()
    -- Characterization (ST-HB, LibKa0s v1.124.0 re-vendor, WidgetsHeader 3): the owner's ruling leaves
    -- the showroom's title bar alone; the badge sample lives in Library widgets instead. The stock
    -- minimize mark (MIN-ST, the M6 rulings) is no extra: it is HeaderButtons' own spec.minimize.
    local _, mock = opened()
    local hb = window(mock).headerButtons
    assertTrue(next(hb.extras) == nil, "no extras on the title strip")
    assertEqual(table.concat(hb.order, ","), "minimize,settings,close", "minimize, settings, close")
    assertTrue(hb.settings:GetBadge() == nil, "the settings mark is not badged")
    assertTrue(hb.settings.badge == nil, "and draws no badge square")
end)

test("AD-86-ST: the settings mark sits on S.Band's middle with the close, in every skin", function()
    local NS, mock = bandOpened()
    local f = window(mock)
    for _, def in ipairs(lib(mock):Skins()) do
        NS.Selector.Pick(def.key)
        local band = NS.Skin.Band(f)
        assertOnBand(f.settings, band, def.key .. ": the settings mark")
        assertEqual(select(1, f.settings:GetPoint(1)), "RIGHT", def.key .. ": on the right, inward of the close")
    end
end)

test("AD-86-ST: the settings mark opens this addon's settings, and the showroom stays shown", function()
    -- red under: no settings mark on the showroom's title bar.
    local NS, mock = opened()
    local f = window(mock)
    local opens = 0
    local saved = NS.addon.OpenSettings
    NS.addon.OpenSettings = function() opens = opens + 1 end
    local ok, err = pcall(function() f.settings.__fire("OnClick", "LeftButton") end)
    NS.addon.OpenSettings = saved
    assertTrue(ok, tostring(err))
    assertEqual(opens, 1, "the launcher's registered opener ran once")
    assertTrue(f:IsShown(), "the showroom sits under the settings panel, so it is not hidden")
end)

test("AD-86-ST: the settings mark says Open settings, rests in icon.tint and lights text.link, in every skin", function()
    local NS, mock = opened()
    local f = window(mock)
    for _, def in ipairs(lib(mock):Skins()) do
        NS.Selector.Pick(def.key)
        local got = titleTip(mock, f.settings)
        assertEqual(got and got.text, "Open settings", def.key .. ": the tooltip")
        assertToken(mock, got.color, "gtip.title", def.key .. ": the tooltip's color")
        assertToken(mock, artColor(mock, f.settings), "icon.tint", def.key .. ": at rest")
        f.settings.__fire("OnEnter")
        assertToken(mock, artColor(mock, f.settings), "text.link", def.key .. ": under the pointer")
        f.settings.__fire("OnLeave")
        assertToken(mock, artColor(mock, f.settings), "icon.tint", def.key .. ": at rest again")
    end
end)

test("AD-86-ST: with no library widgets the close alone, on the bar's right", function()
    -- red under: a title bar that indexes W.HeaderButtons without checking it loaded.
    local NS, _, mock = T.enableAddon{ skip = { "libs/LibKa0s/Widgets.lua" } }
    NS.Showroom.Show()
    local f = window(mock)
    assertTrue(f.settings == nil, "no settings mark without the library's strip")
    assertTrue(rawget(f, "headerButtons") == nil, "no strip")
    assertTrue(f.close ~= nil, "the fallback close is built")
    local point, rel, relPoint, x = f.close:GetPoint(1)
    assertEqual(point, "RIGHT", "the close sits on the right")
    -- The Header paint re-places the marks on its band (the bar's middle), so rel is that band.
    assertTrue(rel ~= nil, "anchored to a frame, not the screen")
    assertEqual(relPoint, "RIGHT", "on the bar's right edge")
    assertEqual(x, -6, "6 px in from the bar's right")
    assertTrue(f:IsShown(), "shown before the close")
    f.close.__fire("OnClick", "LeftButton")
    assertTrue(not f:IsShown(), "the fallback close hides the showroom")
end)

-- WT-ST (owner, 2026-12-18): a window's title bar reads the addon's name without the brand word.
test("showroom: the title bar reads Skin Tester \194\183 Skin showroom, never the Ka0s brand", function()
    -- red under: an em dash between the name and the view (standalone-windows, Title text; SKT-16).
    local NS, mock = opened()
    assertEqual(window(mock).titleBar.title:GetText(), "Skin Tester \194\183 Skin showroom")
    assertEqual(NS.BRAND_SHORT, "Skin Tester", "the one plain-name constant")
end)
