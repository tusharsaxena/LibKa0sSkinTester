local _, NS = ...
-- modules/ShowroomPanels.lua — the Panels section: the surfaces a window is built from (Panel, Inset,
-- Card, as a text card and as a figure box), a rule, a settings drawer open and closed, the test and simulation strips, the combat cover
-- and a nav-rail entry selected and not.

local R, L = NS.Showroom, NS.L

local function boxed(cell, w, h)
    local f = CreateFrame("Frame", nil, cell, "BackdropTemplate")
    f:SetSize(w, h)
    f:SetPoint("TOPLEFT")
    return f
end

-- One figure and the label that names it, in the look the collection's figure boxes share
-- (skinning-§12): the skin's Card as it is, the label first in text.muted, the figure under it, larger,
-- in text.highlight. The figure is never the Card's title, which would paint it gold.
local function figureBox(cell, paint)
    local box = boxed(cell, 140, 60)
    box.label = box:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    box.label:SetPoint("TOP", box, "TOP", 0, -10)
    box.label:SetText("Items seen")
    box.figure = box:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    box.figure:SetPoint("TOP", box.label, "BOTTOM", 0, -6)
    box.figure:SetText("1,024")
    paint("Card", box)
    paint("Text", box.label, "muted")
    paint("Text", box.figure, "text.highlight")
    return box
end

local function label(parent, text, template)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
    fs:SetPoint("LEFT", parent, "LEFT", 8, 0)
    fs:SetText(text)
    return fs
end

R.AddSection("panels", L["Panels"], function(body, paint)
    local g = R.Grid(body)

    paint("Panel", boxed(g:Add(140, 60, "Panel"), 140, 60))
    paint("Inset", boxed(g:Add(140, 60, "Inset"), 140, 60))

    local card = boxed(g:Add(140, 60, "Card"), 140, 60)
    local title = card:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", card, "TOPLEFT", 8, -8)
    title:SetText("A card")
    local text = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    text:SetText("Its text")
    paint("Card", card, { title = title, text = text })
    body.card = card
    body.figureBox = figureBox(g:Add(140, 60, "Figure box"), paint)

    local rule = g:Add(200, 8, "Divider"):CreateTexture(nil, "ARTWORK")
    rule:SetPoint("LEFT")
    rule:SetSize(200, 1)
    paint("Divider", rule)

    for _, open in ipairs({ true, false }) do
        local head = boxed(g:Add(220, 26, open and "Drawer (open, set)" or "Drawer (closed)"), 220, 26)
        local name = label(head, "Drawer")
        local summary = head:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        summary:SetPoint("RIGHT", head, "RIGHT", -8, 0)
        summary:SetText(open and "3 changed" or "defaults")
        paint("Drawer", head, { label = name, summary = summary, open = open, set = open })
    end

    for _, kind in ipairs({ "test", "sim" }) do
        local strip = boxed(g:Add(220, 18, ("Strip (%s)"):format(kind)), 220, 18)
        paint("Text", label(strip, kind == "sim" and "SIM" or "Test mode", "GameFontNormalSmall"), "body")
        paint("Strip", strip, { kind = kind })
    end

    local covered = boxed(g:Add(180, 50, "Cover (text)"), 180, 50)
    paint("Text", label(covered, "Underneath"), "body")
    local dim = covered:CreateTexture(nil, "OVERLAY")
    dim:SetAllPoints(covered)
    local coverText = covered:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    coverText:SetPoint("CENTER")
    coverText:SetText("In combat")
    paint("Cover", dim, { text = coverText })

    for _, selected in ipairs({ true, false }) do
        local item = boxed(g:Add(160, 22, selected and "NavItem (selected)" or "NavItem"), 160, 22)
        local sel = item:CreateTexture(nil, "BACKGROUND")
        sel:SetAllPoints(item)
        sel:SetColorTexture(1, 1, 1, 1)   -- S.NavItem only tints: a blank texture draws no fill
        if not selected then sel:Hide() end
        if selected then body.selectedNav = sel end
        paint("NavItem", item, { label = label(item, "General"), sel = sel, selected = selected })
    end

    return g:Height()
end)
