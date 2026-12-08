-- tests/test_showroom_dropdowns.lua — the Controls section's dropdown row (ST-D1 of
-- Ka0sAddonsCommonTasks docs/2026-10-31-FINDINGS_REMEDIATION): every dropdown kind the collection
-- draws, each in its cell through the route an addon uses. The library's W.Dropdown; AceGUI's
-- Dropdown and the library's Ka0sMedia_* pickers through PaintAce, following the Scope's panel half;
-- and a Blizzard DropdownButton as PremadeGroupsFilterExtension's panel draws one.
--
-- The kit's AceGUI has no stock Dropdown, so the picker cases name the type themselves, and
-- WowStyle1DropdownTemplate's anatomy (Background, Arrow, Text) is modeled here: the base mock builds
-- none of it.

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local OWNER = "LibKa0sSkinTester"
local TEMPLATE = "WowStyle1DropdownTemplate"
local installPaint = dofile("tests/_kit/mock_paint.lua")

local function modelTemplate(m)
    local create = m.CreateFrame
    m.CreateFrame = function(kind, name, parent, template, ...)
        local f = create(kind, name, parent, template, ...)
        if template == TEMPLATE then
            f.Background, f.Arrow = f:CreateTexture(nil, "BACKGROUND"), f:CreateTexture(nil, "ARTWORK")
            f.Text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            rawset(f, "SetupMenu", function(self, gen) self.__menu = gen end)
        end
        return f
    end
end

--- `opts.prepare(mock)` runs after the addon's load and before the showroom's first open.
local function opened(opts)
    opts = opts or {}
    local NS, _, mock = T.enableSeen{ mock = function(m)
        installPaint(m)
        modelTemplate(m)
        if opts.mock then opts.mock(m) end
    end }
    if opts.prepare then opts.prepare(mock) end
    NS.Showroom.Show()
    return NS, mock, NS.Showroom.Section("controls")
end

local function lib(mock) return mock.LibStub("LibKa0s-Skin-1.0") end

--- The library's pickers registered, as a client with AceGUI's stock Dropdown has them.
local function withPickers(mock)
    local O, Skin = mock.LibStub("LibKa0s-Options-1.0"), lib(mock)
    local names = { font = "Ka0sMedia_Font", statusbar = "Ka0sMedia_Statusbar" }
    O.__MediaWidgetType = function(kind)
        Skin:AliasAceType(names[kind], "Dropdown")
        return names[kind]
    end
end

--- `f` hangs off one anchor on a grid cell of `sec`, so it scrolls with the section.
local function assertInCell(f, name, sec)
    assertEqual(f:GetNumPoints(), 1, name .. " has one anchor")
    local point, cell = f:GetPoint(1)
    assertEqual(point, "TOPLEFT", name .. " anchors by its corner")
    assertTrue(type(cell) == "table", name .. " names what it anchors to")
    local _, holder = cell:GetPoint(1)
    assertTrue(holder == sec, name .. "'s anchor is a cell of the section")
end

local function owned(mock, w)
    local st = lib(mock).__ace[w]
    return st ~= nil and st.owner == OWNER
end

test("controls: the library's dropdown row is drawn, sized, labeled and in its cell", function()
    -- red under: a build that dropped the row, or one that left the button off its cell or empty.
    local _, mock, sec = opened()
    local dd = sec.dropdown
    assertTrue(dd:IsShown(), "shown")
    assertEqual(dd:GetWidth(), 160)
    assertTrue((dd:GetHeight() or 0) > 0, "with a height")
    assertEqual(dd.text:GetText(), "First choice")
    assertEqual(dd:GetPoint(1), "TOPLEFT", "anchored in its cell, which is its parent")
    assertEqual(lib(mock).painted[dd].owner, OWNER)
end)

test("controls: AceGUI's Dropdown is in its cell and follows the Scope's panel half, live", function()
    -- red under: a PaintAce asked once at build, or a widget left parented to UIParent.
    local NS, mock, sec = opened()
    local w = sec.aceDropdown
    assertEqual(w.type, "Dropdown")
    assertInCell(w.frame, "the AceGUI dropdown", sec)
    -- SR2-STP: a new profile skins the panel (a documented deviation), so the cell starts painted.
    assertTrue(owned(mock, w), "painted by default: Ignore settings panel is off")
    NS.ApplySkinIgnore(true, nil)
    assertTrue(not owned(mock, w), "handed back while the panel is ignored")
    NS.ApplySkinIgnore(false, nil)
    assertTrue(owned(mock, w), "painted again once the Scope is cleared")
end)

test("controls: the media pickers are the library's types, painted and handed back like the Dropdown", function()
    -- red under: a sample acquired as a plain Dropdown, or a picker kept out of the repaint.
    local NS, mock, sec = opened{ prepare = withPickers }
    local font, bar = sec.fontPicker, sec.barPicker
    assertEqual(font.type, "Ka0sMedia_Font")
    assertEqual(bar.type, "Ka0sMedia_Statusbar")
    for name, w in pairs({ font = font, bar = bar }) do
        assertInCell(w.frame, name, sec)
        assertTrue(owned(mock, w), name .. " painted by default (SR2-STP)")
    end
    NS.ApplySkinIgnore(true, nil)
    assertTrue(not owned(mock, font) and not owned(mock, bar), "handed back while the panel is ignored")
    NS.ApplySkinIgnore(false, nil)
    assertTrue(owned(mock, font) and owned(mock, bar), "painted again once the Scope is cleared")
end)

test("controls: the media pickers come from the library's public maker, lazy (LKST-17)", function()
    -- LibKa0s v1.129.0 (OptionsMedia minor 5, LIB-LKST-17) publishes O.CreateMediaPicker(kind, opts),
    -- the maker for a host that draws a picker outside a settings row. The sample asks it, lazily and
    -- through its own AceGUI handle, rather than reaching for the internal __createLazyMedia.
    -- red under: the old acquirePicker, which never calls the public maker.
    local calls = {}
    local function spy(mock)
        withPickers(mock)
        local O = mock.LibStub("LibKa0s-Options-1.0")
        local real = O.CreateMediaPicker
        O.CreateMediaPicker = function(kind, opts)
            calls[#calls + 1] = { kind = kind, lazy = opts and opts.lazy, ace = opts and opts.ace }
            return real(kind, opts)
        end
    end
    local _, mock, sec = opened{ prepare = spy }
    assertEqual(#calls, 2, "one call per picker cell")
    assertEqual(calls[1].kind .. "," .. calls[2].kind, "font,statusbar")
    for _, c in ipairs(calls) do
        assertEqual(c.lazy, true, c.kind .. " is asked lazy")
        assertTrue(c.ace == mock.LibStub("AceGUI-3.0"), c.kind .. " is made through the sample's AceGUI")
    end
    assertEqual(sec.fontPicker.type, "Ka0sMedia_Font", "the maker's widget is the one seated")
end)

test("controls: no showroom module reaches the Options library's internal media members", function()
    -- The proof LKST-17 names: grep -n '__createLazyMedia\|__MediaWidgetType' modules/ is empty.
    -- red under: a module that still calls either `__` member.
    local pipe = io.popen("grep -rln '__createLazyMedia\\|__MediaWidgetType' " .. (T.root or ".") .. "/modules")
    local out = pipe and pipe:read("*a") or ""
    if pipe then pipe:close() end
    assertEqual(out, "", "a module names an internal media member")
end)

test("controls: a media picker this client lacks is the plain Dropdown, and says so", function()
    -- red under: a cell left empty where the library has no picker to give.
    local _, _, sec = opened()
    assertEqual(sec.fontPicker.type, "Dropdown", "the kit's AceGUI has no picker")
    assertEqual(sec.fontPicker.list["Ka0s Prototype"], "Plain Dropdown: no picker here")
end)

test("controls: each media picker reads a real key, and no other media kind has a cell", function()
    -- red under: a sample built with no value, which reads blank until the first pick, or a cell for a
    -- second media widget, which the owner ruled out on 2026-11-01.
    local _, _, sec = opened{ prepare = withPickers }
    assertEqual(sec.fontPicker.value, "Ka0s Prototype")
    assertEqual(sec.barPicker.value, "Ka0s Default")
    assertTrue(sec.lsmFont == nil and sec.lsmBar == nil, "Ka0sMedia_* is the only media picker")
end)

test("controls: the Blizzard dropdown drops the template's art and wears the skin", function()
    -- LibKa0s minor 16 (#71): the library fades Background and the whole-button Arrow itself, with no
    -- opts.stock and no glyph of the sample's own; red under the old sample, which drew its own.
    local NS, _, sec = opened()
    local dd = sec.blizzDropdown
    assertInCell(dd, "the Blizzard dropdown", sec)
    assertEqual(dd.Background:GetAlpha(), 0, "the text holder is faded")
    assertEqual(dd.Arrow:GetAlpha(), 0, "the gold button is faded")
    assertTrue(rawget(dd, "arrow") == nil, "the sample draws no glyph of its own")
    NS.Selector.Pick("obsidian")
    assertEqual(dd.Arrow:GetAlpha(), 0, "still faded under Obsidian")
    NS.Selector.Pick("ember")
    assertEqual(dd.Background:GetAlpha(), 0, "still faded under Ember")
    NS.ApplySkinIgnore(true, nil)
    assertEqual(dd.Background:GetAlpha(), 0, "a window's: the panel half of the Scope leaves it skinned")
end)

test("controls: the Blizzard dropdown's menu offers both choices and marks the pick", function()
    local _, _, sec = opened()
    local radios = {}
    sec.blizzDropdown.__menu(nil, { CreateRadio = function(_, text, isOn, set)
        radios[#radios + 1] = { text = text, isOn = isOn, set = set }
    end })
    assertEqual(#radios, 2)
    assertTrue(radios[1].isOn() and not radios[2].isOn(), "the first choice starts picked")
    radios[2].set()
    assertTrue(radios[2].isOn() and not radios[1].isOn(), "a pick moves")
end)

test("controls: a client without the Blizzard template shows a label in its cell", function()
    -- red under: an unguarded CreateFrame, which would take the whole section down.
    local _, _, sec = opened{ mock = function(m)
        local create = m.CreateFrame
        m.CreateFrame = function(kind, ...)
            if kind == "DropdownButton" then error("unknown frame type") end
            return create(kind, ...)
        end
    end }
    assertEqual(sec.blizzDropdown.text:GetText(), "Template not in this client")
end)
