-- tests/test_showroom_samples.lua — samples that show a collection-wide look, each held to the rule or
-- the library call that states it: the figure box beside the text card (skinning-§12, SKT-15), and a folded window's mode word
-- (TS-1 of docs/test-sim/2026-12-30) and the block a Ka0s addon adds to a game tooltip (TS-2).

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local H = dofile("tests/showroom_helpers.lua")

-- ── the figure box (skinning-§12) ────────────────────────────────────────────────────────────

--- The opened showroom, with every Card call's options on record by its frame.
local function withCards()
    local NS, _, mock = H.painted()
    local cards, real = {}, NS.Skin.Card
    NS.Skin.Card = function(frame, opts) cards[frame] = opts or {}; return real(frame, opts) end
    NS.Showroom.Show()
    NS.Skin.Card = real
    return NS, mock, cards
end

test("SKT-15: the Card sample is a text card, never a figure over its label", function()
    -- red under: the old sample, "1,024" passed as the Card's title over "items seen".
    local NS, _, cards = withCards()
    local card = NS.Showroom.Section("panels").card
    local opts = cards[card]
    assertTrue(opts ~= nil, "painted by S.Card")
    assertEqual(opts.title:GetText(), "A card", "the title slot is still on show")
    assertEqual(opts.text:GetText(), "Its text")
end)

test("SKT-15: the figure box is the skin's own Card, its label over a larger figure", function()
    -- red under: the figure passed as opts.title, a remapped card (opts.tokens), or the figure on top.
    local NS, _, cards = withCards()
    local box = NS.Showroom.Section("panels").figureBox
    local opts = cards[box]
    assertTrue(opts ~= nil, "painted by S.Card")
    assertNil(opts.tokens, "the Card as it is, no slot remapped")
    assertNil(opts.title, "the figure is never the Card's title")
    assertEqual(box.label:GetText(), "Items seen")
    assertEqual(box.figure:GetText(), "1,024")
    local point, rel = box.label:GetPoint(1)
    assertEqual(point, "TOP"); assertEqual(rel, box, "the label first, centered at the top of the box")
    local fp, frel, fto = box.figure:GetPoint(1)
    assertEqual(fp, "TOP"); assertEqual(frel, box.label); assertEqual(fto, "BOTTOM", "the figure under it")
    assertEqual(box.label.__template, "GameFontHighlightSmall", "the label small")
    assertEqual(box.figure.__template, "GameFontNormalLarge", "the figure larger than it")
end)

test("SKT-15: the figure box reads text.muted and text.highlight, in every skin", function()
    local NS, mock = H.opened()
    local box = NS.Showroom.Section("panels").figureBox
    for _, key in ipairs(H.skinKeys(mock)) do
        NS.Selector.Pick(key)
        H.revealed(mock)
        H.assertToken(mock, mock.__paint(box.label).textColor, "text.muted", key .. ": the label")
        H.assertToken(mock, mock.__paint(box.figure).textColor, "text.highlight", key .. ": the figure")
    end
end)

-- ── the folded window's mode word (preview-mode, the library's W.Fold marker) ────────────────

test("TS-1: the folded title bars show TEST MODE and SIM through the library's own fold", function()
    -- red under: a sample that draws its own word (a fold with no marker shows none).
    local NS, mock = H.opened()
    local words = mock.LibStub("LibKa0s-Widgets-1.0").HEADER_STRINGS
    local bars = NS.Showroom.Section("overlays").foldedBars
    for kind, word in pairs({ test = words.MODE_TEST, sim = words.MODE_SIM }) do
        local bar = bars[kind]
        assertTrue(bar.fold:MarkerShown(), kind .. ": the fold shows its word")
        local fs = bar.fold:Marker()
        assertEqual(fs:GetText(), word)
        local point, rel = fs:GetPoint(1)
        assertEqual(point, "LEFT"); assertEqual(rel, bar.title, kind .. ": after the title")
    end
end)

test("TS-1: each word is in the title's font and its strip's color, in every skin", function()
    local NS, mock = H.opened()
    local bars = NS.Showroom.Section("overlays").foldedBars
    for _, key in ipairs(H.skinKeys(mock)) do
        NS.Selector.Pick(key)
        H.revealed(mock)
        for kind, bar in pairs(bars) do
            local fs, what = bar.fold:Marker(), key .. ", " .. kind
            H.assertToken(mock, mock.__paint(fs).textColor, "strip." .. kind, what)
            assertEqual((fs:GetFont()), (bar.title:GetFont()), what .. ": the title's face")
        end
    end
end)

test("TS-1: a library with no fold leaves the section building, without the samples", function()
    local NS = T.enableSeen{ skip = { "libs/LibKa0s/WidgetsHeader.lua" } }
    NS.Showroom.SetCull(false)
    NS.Showroom.Show()
    local section = NS.Showroom.Section("overlays")
    assertNil(section.foldedBars, "no sample")
    assertTrue(section.hot ~= nil, "and the rest of the section is there")
end)

-- ── the block an addon adds to a game tooltip (LibKa0s-TooltipBlock-1.0) ─────────────────────

local TIP = "LibKa0sSkinTesterSampleBlockTip"

--- The hovered sample's tooltip, every line it was given on record: { left, right, color, rcolor }.
--- The client makes the line strings (<name>TextLeft<n>), so they are made here as it would.
local function hoverBlock(NS, mock)
    local lines, real = {}, mock.CreateFrame
    mock.CreateFrame = function(kind, name, parent, template, ...)
        local f = real(kind, name, parent, template, ...)
        if name ~= TIP then return f end
        assertEqual(kind, "GameTooltip", "a tooltip frame of the addon's own")
        assertEqual(template, "GameTooltipTemplate")
        local function made()
            local n = #lines
            for _, side in ipairs({ "TextLeft", "TextRight" }) do
                local key = TIP .. side .. n
                if not mock[key] then mock[key] = f:CreateFontString(key, "ARTWORK", "GameTooltipText") end
            end
        end
        rawset(f, "GetName", function() return TIP end)
        rawset(f, "NumLines", function() return #lines end)
        rawset(f, "ClearLines", function() for i = #lines, 1, -1 do lines[i] = nil end end)
        rawset(f, "AddLine", function(_, text, r, g, b)
            lines[#lines + 1] = { left = text, color = { r, g, b } }
            made()
        end)
        rawset(f, "AddDoubleLine", function(_, left, right, r, g, b, rr, rg, rb)
            lines[#lines + 1] = { left = left, right = right, color = { r, g, b }, rcolor = { rr, rg, rb } }
            made()
        end)
        return f
    end
    local btn = NS.Showroom.Section("overlays").blockTipButton
    btn:GetScript("OnEnter")(btn)
    return mock.frames[TIP], lines, btn
end

local function lineReading(lines, text)
    for i, l in ipairs(lines) do if l.left == text then return l, i end end
end

test("TS-2: the block tooltip draws a separator, its title, a line per role and the key hint", function()
    -- red under: a role left out, or one the library adds later; a color typed here.
    local NS, mock = H.opened()
    local Block = mock.LibStub("LibKa0s-TooltipBlock-1.0")
    local tip, lines = hoverBlock(NS, mock)
    assertTrue(tip ~= nil and tip ~= mock.GameTooltip, "never the game's own tooltip")
    assertTrue(tip:IsShown(), "and it is up")
    local title, at = lineReading(lines, "Sample addon: a block")
    assertTrue(title ~= nil, "the block's title")
    H.assertToken(mock, title.color, Block.HEADER.token, "the title")
    assertEqual(lines[at - 1].left, " ", "under the separator's own line")
    local block = Block.NewBlock{ name = H.OWNER .. ".Sample", owner = H.OWNER }
    assertTrue(block:RuleOf(tip) ~= nil, "which carries the separator")
    for role, spec in pairs(Block.ROLES) do
        if not role:find("^hint") then
            local line = lineReading(lines, "Role: " .. role)
            assertTrue(line ~= nil, role .. " has a line")
            H.assertToken(mock, line.color, spec.token, role .. "'s left")
            H.assertToken(mock, line.rcolor, spec.value, role .. "'s right")
        end
    end
    local hint = lines[#lines]
    assertTrue(hint.left:find("Shift-click", 1, true) ~= nil, "the key hint closes it")
    assertTrue(hint.left:find("|cff", 1, true) ~= nil, "its key in a color of its own")
    H.assertToken(mock, hint.color, Block.ROLES["hint-action"].token, "the hint")
end)

test("TS-2: a hover after a skin change draws the new skin's colors, and leaving hides it", function()
    local NS, mock = H.opened()
    local tip, lines, btn = hoverBlock(NS, mock)
    local n = #lines
    btn:GetScript("OnLeave")(btn)
    assertTrue(not tip:IsShown(), "gone with the pointer")
    NS.Selector.Pick("azeroth")
    btn:GetScript("OnEnter")(btn)
    assertEqual(#lines, n, "written afresh, not twice")
    H.assertToken(mock, lineReading(lines, "Sample addon: a block").color, "gtip.title", "azeroth's title")
end)

test("TS-2: a library with no tooltip block leaves the section building, without the sample", function()
    local NS = T.enableSeen{ skip = { "libs/LibKa0s/TooltipBlock.lua", "libs/LibKa0s/TooltipBlockRoles.lua" } }
    NS.Showroom.SetCull(false)
    NS.Showroom.Show()
    assertNil(NS.Showroom.Section("overlays").blockTipButton, "no sample")
    assertTrue(NS.Showroom.Section("overlays").hot ~= nil, "and the rest of the section is there")
end)
