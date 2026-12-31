-- tests/test_showroom_samples.lua — samples that show a collection-wide look, each held to the rule or
-- the library call that states it: the figure box beside the text card (skinning-§12, SKT-15).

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
