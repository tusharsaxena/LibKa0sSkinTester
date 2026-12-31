-- tests/test_showroom.lua — the showroom window and its paint wrapper (ST-04).
--
-- Every sample in the showroom is painted through NS.Showroom.Paint, which calls the owner's facade and
-- records the primitive's name in NS.Showroom.used. That record is what the coverage suite reads, so a
-- sample painted around the wrapper is a sample the coverage claim cannot see. The skin assertions run
-- under the kit's paint recorder (tests/_kit/mock_paint.lua), installed before any source loads. The
-- window's own title band and footer have their suite, tests/test_showroom_chrome.lua.

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local H = dofile("tests/showroom_helpers.lua")
local painted, opened, lib, window = H.painted, H.opened, H.lib, H.window
local revealed, near, assertToken, shadowed = H.revealed, H.near, H.assertToken, H.shadowed
local OWNER = H.OWNER

test("showroom: a section build that raises leaves a captioned gap, and the rest of the window builds",
function()
    -- A half-built window cached for the session is worse than a missing sample: every section after
    -- the raising one would be gone until a /reload. Each build is pcall'd and the failure said once.
    -- red under: buildSections calling sec.build unprotected (Show would raise, and the cached
    -- frame would hold no section after the raising one).
    local NS, _, mock = T.enableSeen()
    NS.State.debug = true
    NS.Showroom.AddSection("boom", "Boom", function() error("planted") end)
    NS.Showroom.AddSection("after", "After", function() return 10 end)
    local before = #NS.DebugLog.buffer
    NS.Showroom.Show()
    assertTrue(window(mock):IsShown(), "the window shows")
    assertTrue(NS.Showroom.Section("boom") ~= nil, "the raising section keeps its holder")
    assertTrue(NS.Showroom.Section("after") ~= nil, "a later section is built")
    local said = 0
    for i = before + 1, #NS.DebugLog.buffer do
        local l = NS.DebugLog.buffer[i]
        if l:find("[Showroom]", 1, true) and l:find("section boom", 1, true) then said = said + 1 end
    end
    assertEqual(said, 1, "one [Showroom] debug line names the section")
end)

test("showroom: the window is painted through the wrapper", function()
    local NS = T.enableAddon()
    NS.Showroom.Show()
    for _, name in ipairs({ "Shell", "TitleBar", "CloseButton", "Footer" }) do
        assertTrue(NS.Showroom.used[name] == true, name .. " went through NS.Showroom.Paint")
    end
end)

test("showroom: Paint answers the primitive's answer and records the name once", function()
    local NS = T.enableAddon()
    local seen
    NS.Skin.Probe = function(target, a) seen = { target, a }; return "answered" end
    assertEqual(NS.Showroom.Paint("Probe", "t", 7), "answered")
    assertEqual(seen[1], "t"); assertEqual(seen[2], 7)
    assertTrue(NS.Showroom.used.Probe, "recorded")
    NS.Skin.Probe = nil
end)

test("showroom: sections lay out in registration order, each under its title", function()
    local NS = T.enableSeen()
    local order = {}
    NS.Showroom.AddSection("zz_a", "Alpha", function(body, paint)
        order[#order + 1] = "a"
        paint("Panel", body)
        return 40
    end)
    NS.Showroom.AddSection("zz_b", "Beta", function() order[#order + 1] = "b"; return 10 end)
    NS.Showroom.Show()
    assertEqual(table.concat(order, ","), "a,b", "built once each, in order")
    local a, b = NS.Showroom.Section("zz_a"), NS.Showroom.Section("zz_b")
    assertEqual(a:GetHeight(), 40, "a section is as tall as its build answered")
    assertEqual(a.title:GetText(), "Alpha")
    assertTrue(NS.Showroom.used.Panel, "the build's paint is the wrapper")
    local _, _, _, _, yA = a:GetPoint(1)
    local _, _, _, _, yB = b:GetPoint(1)
    assertTrue(yB < yA, "the later section sits lower")
end)

test("showroom: a caption is muted text", function()
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local fs = NS.Showroom.Caption(window(mock), "Button (primary)")
    assertEqual(fs:GetText(), "Button (primary)")
    assertToken(mock, mock.__paint(fs).textColor, "text.muted", "the caption")
end)

test("showroom: opened after a skin change, it wears the new skin", function()
    local NS, _, mock = painted()
    NS.Selector.Pick("ember")
    NS.Showroom.Show()
    assertToken(mock, mock.__paint(window(mock)).backdropColor, "win.bg", "the shell under ember")
end)

test("showroom: a skin change repaints the open window", function()
    -- red under: samples painted once, outside the library's record (a skin change would leave them).
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local caption = NS.Showroom.Caption(window(mock), "sample")
    NS.Selector.Pick("contrast")
    assertToken(mock, mock.__paint(window(mock)).backdropColor, "win.bg", "the shell under contrast")
    assertToken(mock, mock.__paint(caption).textColor, "text.muted", "a caption under contrast")
    assertTrue(window(mock).footer.left:GetText():find("High Contrast", 1, true) ~= nil,
        "the footer names the skin worn")
end)

test("showroom: a skin change while hidden redraws nothing, and the next open draws the new skin",
function()
    -- The one listener redraws only a shown window; a hidden one is marked dirty and the pending
    -- redraw runs as the window opens, before it is drawn (slash-commands-§7 one-way exception).
    -- red under: R.Show not running the pending redraw (the footer would still name the old skin),
    -- or the listener redrawing a hidden window (the spy would count the hidden change).
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local redrawn = 0
    NS.Showroom.OnRedraw(function() redrawn = redrawn + 1 end)
    NS.Showroom.Hide()
    NS.Selector.Pick("contrast")
    assertEqual(redrawn, 0, "a hidden showroom runs no section redraw")
    NS.Showroom.Show()
    assertTrue(revealed(mock) > 0, "the hidden change left the showroom's frames waiting for the open")
    assertEqual(redrawn, 1, "the open runs the pending redraw once")
    assertTrue(window(mock).footer.left:GetText():find("High Contrast", 1, true) ~= nil,
        "the footer names the skin worn")
    assertToken(mock, mock.__paint(window(mock)).backdropColor, "win.bg", "the shell under contrast")
    NS.Showroom.Hide()
    NS.Showroom.Show()
    assertEqual(redrawn, 1, "a clean reopen redraws nothing")
end)

test("showroom: a skin card's label keeps to one line under any skin's type size", function()
    -- The owner's round-5 showroom notes: High Contrast's larger type wrapped two cards' names onto a
    -- second line, over the swatches. The label never wraps, and a name wider than the card is
    -- scaled down to fit rather than cut.
    local NS = painted()
    NS.Showroom.Show()
    local sel = NS.Showroom.Selector()
    local wide, short = sel.cards.contrast.label, sel.cards.glass.label
    rawset(wide, "GetUnboundedStringWidth", function(self) return 172 * self:GetTextScale() end)
    rawset(short, "GetUnboundedStringWidth", function(self) return 40 * self:GetTextScale() end)
    NS.Selector.Pick("contrast")
    for _, card in ipairs(sel.order) do
        assertEqual(card.label:CanWordWrap(), false, card.key .. "'s label does not wrap")
        assertEqual(card.label:GetMaxLines(), 1, card.key .. "'s label is one line")
    end
    assertEqual(wide:GetTextScale(), 0.5, "a name twice the card's room is drawn at half size")
    assertEqual(short:GetTextScale(), 1, "a name that fits keeps its size")
    rawset(wide, "GetUnboundedStringWidth", function(self) return 60 * self:GetTextScale() end)
    NS.Selector.Pick("ka0s")
    assertEqual(wide:GetTextScale(), 1, "and a skin whose type fits puts the full size back")
end)

-- ST-03: the owner asked for a visible scrollbar, shown only when the sections overflow. The mock's
-- ScrollFrame has no scroll model, so each case gives it one: a range, a position and a setter that
-- fires OnVerticalScroll, as the client does.
local function scrollModel(f, range)
    local m = { range = range, y = 0 }
    rawset(f.scroll, "GetVerticalScrollRange", function() return m.range end)
    rawset(f.scroll, "GetVerticalScroll", function() return m.y end)
    rawset(f.scroll, "SetVerticalScroll", function(self, y) m.y = y; self.__fire("OnVerticalScroll", y) end)
    local bar = f.scrollBar
    rawset(bar, "SetMinMaxValues", function(_, lo, hi) m.lo, m.hi = lo, hi end)
    rawset(bar, "SetValue", function(self, v) m.value = v; self.__fire("OnValueChanged", v) end)
    return m
end

test("showroom scrollbar: hidden while the sections fit, shown once they overflow", function()
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local f = window(mock)
    local m = scrollModel(f, 0)
    f.scroll.__fire("OnScrollRangeChanged")
    assertEqual(f.scrollBar:IsShown(), false, "no overflow, no bar")
    m.range = 900
    f.scroll.__fire("OnScrollRangeChanged")
    assertEqual(f.scrollBar:IsShown(), true, "an overflow shows the bar")
    assertEqual(m.lo, 0); assertEqual(m.hi, 900, "the bar's range is the scroll range")
    m.range = 0
    f.scroll.__fire("OnScrollRangeChanged")
    assertEqual(f.scrollBar:IsShown(), false, "and hides it again when the sections fit")
end)

test("showroom scrollbar: the wheel moves the sections and the knob together", function()
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local f = window(mock)
    local m = scrollModel(f, 900)
    f.scroll.__fire("OnMouseWheel", -1)
    assertEqual(m.y, 60, "one notch down scrolls one step")
    assertEqual(m.value, 60, "and the knob follows")
    f.scrollBar.__fire("OnMouseWheel", -100)
    assertEqual(m.y, 900, "the wheel over the bar scrolls too, clamped to the range")
    f.scroll.__fire("OnMouseWheel", 100)
    assertEqual(m.y, 0, "and clamped at the top")
end)

test("showroom scrollbar: dragging the knob scrolls the sections, and a sync does not scroll back", function()
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local f = window(mock)
    local m = scrollModel(f, 900)
    f.scrollBar.__fire("OnValueChanged", 450)
    assertEqual(m.y, 450, "a drag to the middle scrolls to the middle")
    local writes = 0
    rawset(f.scroll, "SetVerticalScroll", function() writes = writes + 1 end)
    f.scroll.__fire("OnScrollRangeChanged")
    assertEqual(writes, 0, "setting the bar from the scroll frame never writes the scroll back")
end)

test("showroom scrollbar: the corridor and the knob are the skin's", function()
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local f = window(mock)
    assertToken(mock, mock.__paint(f.track).color, "scroll.track", "the corridor")
    NS.Selector.Pick("contrast")
    -- No overflow here, so the bar is hidden and its paint waits for its next show (Skin minor 20);
    -- PaintPending stands in for that show.
    lib(mock):PaintPending(OWNER)
    assertToken(mock, mock.__paint(f.track).color, "scroll.track", "the corridor under contrast")
    assertTrue(mock.__paint(f.thumb).shown ~= false, "the knob is drawn")
end)

-- ── cause A5 of Ka0sAddonsCommonTasks docs/2026-11-01-FULL_SKINNING: every sample tells the truth ──

test("a5: the hover tooltip is a frame of this addon's, in tooltip.* and gtip.*", function()
    local NS, mock = opened()
    local tip = NS.Showroom.sampleTooltip
    assertTrue(tip ~= nil and mock.__paint(tip).frameType ~= "GameTooltip", "never a GameTooltip")
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    local t = Skin:ResolveSkin("obsidian")
    NS.Selector.Pick("obsidian")
    local title, line = shadowed(tip.title, "SetTextColor"), shadowed(tip.line, "SetTextColor")
    NS.Showroom.Section("overlays").tipButton:GetScript("OnEnter")(NS.Showroom.Section("overlays").tipButton)
    -- The tooltip was hidden at the skin change, so its paint waited for this hover's show (Skin
    -- minor 20).
    revealed(mock)
    local bd = { tip:GetBackdropColor() }
    assertEqual(bd[1], t["tooltip.bg"][1], "the frame wears tooltip.bg")
    assertToken(mock, title[#title], "gtip.title", "the title")
    assertToken(mock, line[#line], "gtip.value", "the line")
end)

-- ── AD-92-ST (LibKa0s#92): the sample tooltip opens by the body rule (standalone-windows' *Tooltip
-- placement*). "Hover me" is a control in the showroom's content, so its tooltip is a body element's:
-- beside the window group (the showroom alone), right then left, its top level with the button's
-- top, through LibKa0s-Tooltip-1.0's PlaceBeside. Before it the frame sat on the button's top-right
-- corner, 4 px off (a corner offset, which the rule names as ruled out).

--- Gives `f` a rect in screen units (scale 1), read through the client's geometry methods.
local function placeAt(f, left, bottom, width, height)
    rawset(f, "GetLeft", function() return left end)
    rawset(f, "GetBottom", function() return bottom end)
    rawset(f, "GetRight", function() return left + width end)
    rawset(f, "GetTop", function() return bottom + height end)
    rawset(f, "GetWidth", function() return width end)
    rawset(f, "GetHeight", function() return height end)
    rawset(f, "GetEffectiveScale", function() return 1 end)
end

--- Hovers "Hover me" and answers the sample tooltip, every SetPoint it took on that hover, the button.
local function hoverSample(NS)
    local btn = NS.Showroom.Section("overlays").tipButton
    local tip = NS.Showroom.sampleTooltip
    local points = shadowed(tip, "SetPoint")
    btn:GetScript("OnEnter")(btn)
    return tip, points, btn
end

test("AD-92-ST: the sample tooltip is placed by PlaceBeside, on the button, against the showroom", function()
    -- red under: the corner anchor (BOTTOMLEFT on the button's TOPRIGHT, 4, 4) with no placer call.
    local NS, mock = opened()
    local Tip = mock.LibStub("LibKa0s-Tooltip-1.0")
    local calls, real, shownFirst = {}, Tip.PlaceBeside, nil
    rawset(Tip, "PlaceBeside", function(tip, element, group, o)
        calls[#calls + 1] = { tip = tip, element = element, group = group, opts = o }
        shownFirst = tip:IsShown() == true
        return real(tip, element, group, o)
    end)
    local ok, err = pcall(hoverSample, NS)
    rawset(Tip, "PlaceBeside", real)
    assertTrue(ok, tostring(err))
    assertEqual(#calls, 1, "one PlaceBeside per hover")
    local c = calls[1]
    assertEqual(c.tip, NS.Showroom.sampleTooltip, "the sample's own frame")
    assertEqual(c.element, NS.Showroom.Section("overlays").tipButton, "placed by the hovered button")
    assertEqual(c.group, window(mock), "the window group is the showroom")
    assertTrue(shownFirst, "shown before it is placed, so its size is known")
    assertTrue(type(c.opts) == "table" and c.opts.comparisons == false,
        "no comparison anchor type: it is no item tooltip")
end)

test("AD-92-ST: the sample tooltip opens right of the showroom, top level with the button, 2 px off",
    function()
    local NS, mock = opened()
    local scr = dofile("tests/_kit/mock_screen.lua")(mock, { width = 1920, height = 1080 })
    placeAt(window(mock), 400, 200, 600, 600)
    placeAt(NS.Showroom.Section("overlays").tipButton, 450, 500, 120, 24)
    placeAt(NS.Showroom.sampleTooltip, 0, 0, 170, 48)
    local ok, tip, points = pcall(hoverSample, NS)
    scr.restore()
    assertTrue(ok, tostring(tip))
    local p = points[#points]
    assertTrue(p ~= nil, "the tooltip was placed")
    assertEqual(p[1], "TOPLEFT", "its top-left")
    assertEqual(p[2], mock.UIParent, "one absolute point on UIParent")
    assertEqual(p[3], "BOTTOMLEFT")
    assertEqual(p[4], 1000 + 2, "at the showroom's right edge + TIP_GAP")
    assertEqual(p[5], 524, "its top level with the button's top")
end)

test("AD-92-ST: with no room on the right the sample tooltip opens left of the showroom", function()
    local NS, mock = opened()
    local scr = dofile("tests/_kit/mock_screen.lua")(mock, { width = 1920, height = 1080 })
    placeAt(window(mock), 1300, 200, 600, 600)
    placeAt(NS.Showroom.Section("overlays").tipButton, 1350, 500, 120, 24)
    placeAt(NS.Showroom.sampleTooltip, 0, 0, 170, 48)
    local ok, tip, points = pcall(hoverSample, NS)
    scr.restore()
    assertTrue(ok, tostring(tip))
    local p = points[#points]
    assertTrue(p ~= nil, "the tooltip was placed")
    assertEqual(p[1], "TOPRIGHT", "its top-right")
    assertEqual(p[4], 1300 - 2, "at the showroom's left edge - TIP_GAP")
    assertEqual(p[5], 524, "its top level with the button's top")
end)

test("AD-92-ST: unreadable geometry attaches the sample above the button, never a corner or the cursor",
    function()
    -- red under: the corner anchor kept as the fallback, or any cursor read.
    local NS, mock = opened()
    local Tip = mock.LibStub("LibKa0s-Tooltip-1.0")
    local beside, attached = Tip.PlaceBeside, Tip.PlaceAttached
    rawset(Tip, "PlaceBeside", function() return nil end)
    rawset(Tip, "PlaceAttached", function() return nil end)
    local ok, tip, points, btn = pcall(hoverSample, NS)
    rawset(Tip, "PlaceBeside", beside); rawset(Tip, "PlaceAttached", attached)
    assertTrue(ok, tostring(tip))
    assertEqual(#points, 1, "one point")
    local p = points[1]
    assertEqual(p[1], "BOTTOM"); assertEqual(p[2], btn); assertEqual(p[3], "TOP")
    assertEqual(p[4], 0); assertEqual(p[5], Tip.TIP_GAP, "TIP_GAP above the button")
end)

test("RV124A-ST: the sample tooltip is placed through one PlaceOr call, a body element's, against the showroom",
    function()
    -- red under: the host chain (PlaceBeside, else PlaceAttached, else its own attach-above) kept
    -- in place of LibKa0s-Tooltip-1.0 minor 2's PlaceOr, which runs that same chain in one call.
    local NS, mock = opened()
    local Tip = mock.LibStub("LibKa0s-Tooltip-1.0")
    local calls, real = {}, Tip.PlaceOr
    assertTrue(type(real) == "function", "the vendored Tooltip carries PlaceOr (minor 2)")
    rawset(Tip, "PlaceOr", function(tip, el, kind, group, o)
        calls[#calls + 1] = { tip = tip, el = el, kind = kind, group = group, opts = o }
        return real(tip, el, kind, group, o)
    end)
    local ok, err = pcall(hoverSample, NS)
    rawset(Tip, "PlaceOr", real)
    assertTrue(ok, tostring(err))
    assertEqual(#calls, 1, "one PlaceOr per hover")
    local c = calls[1]
    assertEqual(c.tip, NS.Showroom.sampleTooltip, "the sample's own frame")
    assertEqual(c.el, NS.Showroom.Section("overlays").tipButton, "placed by the hovered button")
    assertEqual(c.kind, "body", "a body element: beside the group, else attached")
    assertEqual(c.group, window(mock), "the window group is the showroom")
    assertTrue(type(c.opts) == "table" and c.opts.comparisons == false, "no comparison anchor type")
end)

test("RV124A-ST: Tip.Replace re-runs the whole place-or-attach chain for the sample tooltip", function()
    -- PlaceOr remembers itself as one call, so a re-place after the tooltip changes size runs
    -- PlaceBeside again (and the fallback after it), never a lone PlaceAttached.
    local NS, mock = opened()
    local Tip = mock.LibStub("LibKa0s-Tooltip-1.0")
    local beside, real = 0, Tip.PlaceBeside
    rawset(Tip, "PlaceBeside", function(...) beside = beside + 1; return real(...) end)
    local ok, err = pcall(function()
        hoverSample(NS)
        Tip.Replace(NS.Showroom.sampleTooltip)
    end)
    rawset(Tip, "PlaceBeside", real)
    assertTrue(ok, tostring(err))
    assertEqual(beside, 2, "the hover, then Replace, each ran PlaceBeside")
end)

test("RV124A-ST: a Tooltip with no PlaceOr still attaches the sample above the button, 2 px off", function()
    -- The degraded path: no library minor 2 to ask, so the host's own attach-above, never a corner.
    local NS, mock = opened()
    local Tip = mock.LibStub("LibKa0s-Tooltip-1.0")
    local real = Tip.PlaceOr
    rawset(Tip, "PlaceOr", nil)
    local ok, tip, points, btn = pcall(hoverSample, NS)
    rawset(Tip, "PlaceOr", real)
    assertTrue(ok, tostring(tip))
    assertEqual(#points, 1, "one point")
    local p = points[1]
    assertEqual(p[1], "BOTTOM"); assertEqual(p[2], btn); assertEqual(p[3], "TOP")
    assertEqual(p[4], 0); assertEqual(p[5], 2, "the standard's 2 px gap above the button")
end)

test("AD-92-ST: no tooltip of this addon follows the cursor or sits on a corner offset", function()
    -- The addon's own code: core/, modules/ and settings/ (libs/ and the kit are the library's).
    local files = {}
    for _, dir in ipairs({ "core", "modules", "settings" }) do
        local p = io.popen('ls "' .. (T.root or ".") .. "/" .. dir .. '"')
        for name in p:lines() do
            if name:match("%.lua$") then files[#files + 1] = dir .. "/" .. name end
        end
        p:close()
    end
    assertTrue(#files > 10, "the addon's sources were listed")
    for _, rel in ipairs(files) do
        local fh = assert(io.open((T.root or ".") .. "/" .. rel, "rb"))
        local src = fh:read("*a"); fh:close()
        for _, bad in ipairs({ "ANCHOR_CURSOR", "GetCursorPosition", '"BOTTOMLEFT", self, "TOPRIGHT"' }) do
            assertTrue(src:find(bad, 1, true) == nil, rel .. " carries " .. bad)
        end
    end
end)

test("a5: the ApplyBarFill sample draws the skin's texture and accent, and follows a change", function()
    local NS, mock = opened()
    local LSM = mock.LibStub:NewLibrary("LibSharedMedia-3.0", 1) or mock.LibStub("LibSharedMedia-3.0")
    LSM.Fetch = function(_, kind, key) return ("Media\\%s\\%s"):format(kind, tostring(key)) end
    local bar = NS.Showroom.Section("overlays").fillBar
    local tex = shadowed(bar, "SetStatusBarTexture")
    NS.Selector.Pick("obsidian")
    assertEqual(#tex >= 1, true, "the bar was given a texture again")
    local want = NS.Skin.BarStyle().texture
    assertEqual(tex[#tex][1], want, "the skin's bar.texture")
    assertTrue(want ~= "Interface\\TargetingFrame\\UI-StatusBar", "not the client's bar")
    local r = bar:GetStatusBarColor()
    assertEqual(r, mock.LibStub("LibKa0s-Skin-1.0"):ResolveSkin("obsidian")["text.accent"][1], "the accent")
end)

test("a5: the fade's label and the icon border follow the skin", function()
    local NS, mock = opened()
    local sec = NS.Showroom.Section("overlays")
    local function edge()   -- the Top edge's height: the first region of the primitive's holder
        return (select(1, sec.framed:GetChildren())):GetRegions():GetHeight()
    end
    -- LibKa0s R3-L3: the outline is 1 px in every skin, whatever its icon.borderSize says.
    assertEqual(edge(), 1, "Ka0s Default's edge")
    NS.Selector.Pick("obsidian")
    local t = mock.LibStub("LibKa0s-Skin-1.0"):ResolveSkin("obsidian")
    local tc = { sec.faded.text:GetTextColor() }
    assertEqual(tc[1], t["text.body"][1], "text.body on the label")
    assertEqual(edge(), 1, "Obsidian's edge")
end)

--- The IconBorder calls the host's samples make: the toast row's (ST-FEED, Feed.PreviewRow) is the
--- library's own HUD icon edge, drawn by FeedRow, not a host sample, so it is left out.
local function hostIconBorders(NS)
    local real, calls = NS.Skin.IconBorder, {}
    NS.Skin.IconBorder = function(frame, opts)
        calls[#calls + 1] = { frame = frame, opts = opts }
        return real(frame, opts)
    end
    NS.Showroom.Show()
    NS.Skin.IconBorder = real
    local toast = NS.Showroom.Section("widgets").toast
    local row = toast and toast:Frame()
    local out = {}
    for _, c in ipairs(calls) do
        if row == nil or rawget(c.frame, "__parent") ~= row then out[#out + 1] = c end
    end
    return out
end

test("a5: every IconBorder sample asks for the skin's own edge", function()
    local NS = painted()
    local asked = hostIconBorders(NS)
    -- R4-ST3: Addon surfaces' duplicate beside the caution callout is gone (round 4, image 22).
    assertEqual(#asked, 2, "Controls' square and Overlays'")
    for _, c in ipairs(asked) do assertTrue(c.opts.fromSkin == true, "fromSkin") end
end)

test("R4-L4: every IconBorder sample sits in a window, so none asks for the HUD's icon.border edge", function()
    -- red under: a sample passing opts.hud = true (LibKa0s R4-L4), which would draw the HUD's black
    -- icon.border under Ka0s Default in place of the window's icon.outline (SHOW-47).
    local NS = painted()
    local asked = hostIconBorders(NS)
    assertEqual(#asked, 2, "Controls' square and Overlays'")
    for i, c in ipairs(asked) do assertTrue(c.opts.hud == nil, "sample " .. i .. " keeps the window outline") end
end)

test("R3-L3: every IconBorder sample names its icon, so the library's 0.08 zoom reaches it", function()
    -- red under: an icon texture only a local held, which S.IconBorder does not search for (LibKa0s
    -- R3-L3 zooms the Texture handed in, opts.icon, else frame.icon / frame.Icon).
    local NS = painted()
    local asked = hostIconBorders(NS)
    assertEqual(#asked, 2, "Controls' square and Overlays'")
    for i, c in ipairs(asked) do
        local icon = rawget(c.frame, "icon")
        assertTrue(type(icon) == "table" and type(icon.SetTexCoord) == "function", "sample " .. i .. " names its icon")
    end
end)

test("R3-FIX: Controls' square keeps S.SquareIcon's 0.08 crop through IconBorder's zoom (0.08 since v1.138.0) and a switch", function()
    -- red under: a zoom that set a looser crop outright (0.07 before v1.138.0), loosening the host's tighter crop (LibKa0s R3-FIX).
    local NS = painted()
    local real, squares = NS.Skin.SquareIcon, {}
    NS.Skin.SquareIcon = function(frame, ...)
        squares[#squares + 1] = frame
        return real(frame, ...)
    end
    NS.Showroom.Show()
    NS.Skin.SquareIcon = real
    local icon = squares[1] and rawget(squares[1], "icon")
    assertTrue(type(icon) == "table", "Controls painted a SquareIcon with an icon")
    local function crop(what)
        local ulx, uly, _, _, _, _, lrx, lry = icon:GetTexCoord()
        assertTrue(near(ulx, 0.08) and near(uly, 0.08) and near(lrx, 0.92) and near(lry, 0.92),
            what .. ": the 0.08 crop stands")
    end
    crop("after the show")
    NS.Selector.Pick("obsidian")
    crop("after a switch to Obsidian")
    NS.Selector.Pick("ka0s")
    crop("after a switch back")
end)

-- ── the icon crop through the library (IR-R-LibKa0sSkinTester, skinning-§11, the owner's R10/R18) ──

test("IR-R icon: both game-icon samples set their art through Core.SetIcon (NS.SetIcon)", function()
    -- red under: a sample that calls icon:SetTexture(ICON) itself, leaving the crop to whichever
    -- primitive happens to follow (anti-patterns #140: game icon art cropped by hand or not at all).
    local NS = painted()
    local real, set = NS.SetIcon, {}
    assertTrue(type(real) == "function", "the Core seam publishes NS.SetIcon")
    NS.SetIcon = function(tex, icon, z)
        set[#set + 1] = icon
        return real(tex, icon, z)
    end
    NS.Showroom.Show()
    NS.SetIcon = real
    assertEqual(#set, 2, "Controls' square and Overlays' framed icon")
    for i, icon in ipairs(set) do
        assertTrue(type(icon) == "string" and icon:lower():find("interface\\icons\\", 1, true) == 1,
            "sample " .. i .. " is game icon art")
    end
end)

test("IR-R icon: Overlays' framed icon is cropped exactly Core's ICON_CROP (0.08), before and after a switch", function()
    -- red under: an IconBorder at the old 0.07 default (LibKa0s before v1.138.0), or a hand constant.
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local crop = mock.LibStub("LibKa0s-Core-1.0").ICON_CROP
    assertTrue(near(crop, 0.08), "Core's ICON_CROP is 0.08")
    local icon = rawget(NS.Showroom.Section("overlays").framed, "icon")
    local function check(what)
        local ulx, uly, _, _, _, _, lrx, lry = icon:GetTexCoord()
        assertTrue(near(ulx, crop) and near(uly, crop) and near(lrx, 1 - crop) and near(lry, 1 - crop),
            what .. ": cropped 0.08 a side")
    end
    check("after the show")
    NS.Selector.Pick("obsidian")
    check("after a switch to Obsidian")
end)

test("IR-R icon: the IconText line draws game icon markup cropped 8..92 on a 100 grid", function()
    -- red under: no IconText sample, or markup cropped by a hand-written 4:60 / 5:59.
    local NS = painted()
    NS.Showroom.Show()
    local line = NS.Showroom.Section("overlays").iconText
    assertTrue(line ~= nil and type(line.GetText) == "function", "Overlays carries an IconText line")
    local text = line:GetText() or ""
    assertTrue(text:find(":0:0:100:100:8:92:8:92|t", 1, true) ~= nil, "W.IconText's 0.08 crop: " .. text)
    assertTrue(text:lower():find("|tinterface\\icons\\", 1, true) ~= nil, "on game icon art")
end)

test("a5: the slider's own track is handed over and a selected nav entry has a fill to tint", function()
    local NS, mock = opened()
    local sec = NS.Showroom.Section("controls")
    assertTrue((mock.__paint(sec.slider.track).alpha or 1) == 0 or mock.__paint(sec.slider.track).shown == false,
        "the host's track is faded under the primitive's")
    local item = NS.Showroom.Section("panels").selectedNav
    assertTrue(mock.__paint(item).color ~= nil, "the selection is a texture with something on it")
    local vr = mock.__paint(item).vertex
    assertEqual(vr[1], mock.LibStub("LibKa0s-Skin-1.0"):ResolveSkin("ka0s")["nav.selBg"][1], "in nav.selBg")
end)

test("a5: the scrollbar stands at scroll.width", function()
    local _, mock = opened()
    assertEqual(window(mock).scrollBar:GetWidth(), mock.LibStub("LibKa0s-Skin-1.0"):ResolveSkin("ka0s")["scroll.width"])
end)

test("a5: every readout line is painted body text", function()
    local NS, mock = opened()
    local V = NS.Values
    local t = mock.LibStub("LibKa0s-Skin-1.0"):ResolveSkin("obsidian")
    NS.Selector.Pick("obsidian")
    for name, fs in pairs({ flags = V.flags, hudSize = V.hudSize, color = V.getters.GlowColor, bar = V.barLine,
                            outline = NS.Fonts.outline, worn = NS.Hud.worn }) do
        local c = { fs:GetTextColor() }
        assertEqual(c[1], t["text.body"][1], name .. " is in text.body")
    end
end)

test("a5: the BarStyle sample's fill is colored from the skin", function()
    local NS, mock = opened()
    local bar = NS.Values.bar
    local calls = shadowed(bar, "SetStatusBarColor")
    NS.Selector.Pick("obsidian")
    assertEqual(calls[#calls][1], mock.LibStub("LibKa0s-Skin-1.0"):ResolveSkin("obsidian")["bar.fill"][1])
end)

test("FB-ST-01: a disabled primary sample looks like the Disabled sample, in every skin", function()
    -- The owner, 2026-11-24 (Outfitter Reborn's New Outfit "Done"): "It should look like this (from
    -- skin tester)", meaning Normal / Primary / Disabled. SkinPaintControls 21 (LibKa0s v1.112.0)
    -- paints a disabled primary as the plain button box with text.disabled; the showroom shows it.
    -- red under: no "Button (primary, disabled)" sample, or a vendored SkinPaintControls older than
    -- 21 (the primary fill kept under the disabled label).
    local NS, _, mock = painted()
    NS.Showroom.Show()
    local sec = NS.Showroom.Section("controls")
    local pd, dis, pri = sec.primaryDisabled, sec.disabledButton, sec.primaryButton
    assertTrue(pd ~= nil and dis ~= nil and pri ~= nil, "the three button samples are kept on the section")
    assertEqual(pd:IsEnabled(), false, "the disabled primary is disabled")
    assertEqual(pd.text:GetText(), "Disabled", "its label")
    for _, def in ipairs(lib(mock):Skins()) do
        NS.Selector.Pick(def.key)
        local what = def.key .. ": the disabled primary"
        assertToken(mock, mock.__paint(pd).backdropColor, "btn.bg", what .. "'s box")
        assertToken(mock, mock.__paint(pd.text).textColor, "text.disabled", what .. "'s label")
        assertToken(mock, mock.__paint(pri).backdropColor, "btnPrimary.bg", def.key .. ": the enabled primary's box")
        local a, b = mock.__paint(pd).backdropColor, mock.__paint(dis).backdropColor
        assertTrue(near(a[1], b[1]) and near(a[2], b[2]) and near(a[3], b[3]), what .. " matches Disabled")
    end
end)

test("PL-R-ST: the SearchBox samples show the hint empty and the clear mark with text", function()
    -- LibKa0s#148 (WidgetsSearchBox minor 1): a window's search box carries an "x" while it holds
    -- text. The showroom shows both states, so the mark is a surface on show under every skin.
    -- red under: one empty SearchBox sample only (the mark never shows), or a box built off the
    -- library (no `clear`).
    local NS = painted()
    NS.Showroom.Show()
    local sec = NS.Showroom.Section("controls")
    local empty, filled = sec.searchBox, sec.searchFilled
    assertTrue(empty ~= nil and filled ~= nil, "both SearchBox samples are kept on the section")
    assertTrue(empty.clear ~= nil and filled.clear ~= nil, "both are the library's box, with a clear mark")
    assertEqual(empty.clear:IsShown(), false, "the empty sample hides its mark")
    assertTrue((filled:GetText() or "") ~= "", "the filled sample holds text")
    -- The client's SetText fires OnTextChanged (userInput false); this repo's mock SetText does not,
    -- so the script is run here the way the client runs it.
    filled:GetScript("OnTextChanged")(filled, false)
    assertEqual(filled.clear:IsShown(), true, "the filled sample shows its mark")
    NS.Selector.Pick("obsidian")
    assertEqual(filled.clear:IsShown(), true, "the mark stays through a skin switch")
    NS.Selector.Pick("ka0s")
end)

test("LKST-16: at opacity 0 the showroom closes and refuses to open, so it is never invisible but mouse-live",
function()
    -- The Master Opacity row goes to 0 (OptionsComposeMaster's alpha min). A shown window at alpha 0
    -- still takes every click over its 960x640 rect, so at alpha <= 0 it closes and Show refuses
    -- with a line; raising the opacity lets it open again.
    -- red under: R.ApplyWindowSettings only calling SetAlpha, and R.Show with no opacity check.
    local NS, _, mock = T.enableSeen()
    NS.Showroom.Show()
    local f = window(mock)
    assertTrue(f:IsShown(), "shown at the default opacity")
    NS.addon.db.profile.alpha = 0
    NS.Showroom.ApplyWindowSettings()
    assertTrue(not f:IsShown(), "opacity 0 closes the open showroom")
    local before = #mock.prints
    NS.Showroom.Show()
    assertTrue(not f:IsShown(), "Show refuses at opacity 0")
    assertEqual(#mock.prints - before, 1, "and says why in one line")
    NS.Showroom.Toggle()
    assertTrue(not f:IsShown(), "so does the toggle")
    NS.addon.db.profile.alpha = 0.5
    NS.Showroom.ApplyWindowSettings()
    assertTrue(not f:IsShown(), "raising the opacity reopens nothing by itself")
    NS.Showroom.Show()
    assertTrue(f:IsShown(), "and the next open shows it")
end)

test("LKST-16: the opacity refusal names the row and the tab that raise it", function()
    -- red under: the line saying "raise Opacity on the General page", a label no row has.
    local NS, _, mock = T.enableSeen()
    local row = NS.addon.Settings.Helpers.FindSchema("alpha")
    NS.addon.db.profile.alpha = 0
    NS.Showroom.Show()
    assertTrue(mock.prints[#mock.prints]:find(
        "raise " .. row.label .. " on General > " .. row.group .. " to open it.", 1, true) ~= nil,
        "the row's own label and tab: " .. mock.prints[#mock.prints])
    assertEqual(row.label .. "/" .. row.group, "Master opacity/Master controls", "as the panel draws them")
end)

-- LKST-20: the drag ends with the client's user-placed flag cleared (db.global.windows is the one
-- store), and the saved offsets are UIParent units, so a Master scale change keeps the screen point.
--- Gives the built window a recording anchor and scale (the base mock's frames keep neither).
local function trackGeometry(f)
    local points, scale = {}, 1
    rawset(f, "ClearAllPoints", function() points = {} end)
    rawset(f, "SetPoint", function(_, ...) points[#points + 1] = { ... } end)
    rawset(f, "GetPoint", function(_, i) return unpack(points[i or 1] or {}) end)
    rawset(f, "SetScale", function(_, v) scale = v end)
    rawset(f, "GetScale", function() return scale end)
end

test("LKST-20: a showroom drag clears the client's user-placed flag", function()
    -- red under: onDragStop calling StopMovingOrSizing and Save with no SetUserPlaced(false).
    local NS, _, mock = T.enableSeen()
    NS.Showroom.Show()
    local f = window(mock)
    f.titleBar:GetScript("OnDragStart")()
    assertTrue(f:IsUserPlaced(), "StartMoving flags the frame")
    f.titleBar:GetScript("OnDragStop")()
    assertTrue(not f:IsUserPlaced(), "the drag stop clears it")
end)

test("LKST-20: a saved place keeps its screen point when the Master scale changes", function()
    -- red under: saving and restoring the raw frame-scale offsets.
    local NS, _, mock = T.enableSeen()
    NS.Showroom.Show()
    local f = window(mock)
    trackGeometry(f)
    NS.addon.db.profile.scale = 0.5
    NS.Showroom.ApplyWindowSettings()
    f.titleBar:GetScript("OnDragStart")()
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", mock.UIParent, "TOPLEFT", 200, -100)   -- (100, -50) on the screen at 0.5
    f.titleBar:GetScript("OnDragStop")()
    local saved = NS.addon.db.global.windows.LibKa0sSkinTesterShowroom
    assertEqual(saved.x, 100, "saved in UIParent units")
    assertEqual(saved.y, -50)
    NS.addon.db.profile.scale = 2
    NS.Showroom.ApplyWindowSettings()
    local p, _, rp, x, y = f:GetPoint(1)
    assertEqual(p .. rp, "TOPLEFTTOPLEFT")
    assertEqual(x * f:GetScale(), 100, "the same screen x at the new scale")
    assertEqual(y * f:GetScale(), -50, "and the same screen y")
end)
