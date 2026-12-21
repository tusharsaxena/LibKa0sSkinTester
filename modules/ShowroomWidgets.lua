local addonName, NS = ...
-- modules/ShowroomWidgets.lua — the Library widgets section: the custom LibKa0s widgets v1.81.0 newly
-- skins (Ka0sAddonsCommonTasks docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS, LK-06a..d and LK-08, ruling
-- R-5), each owned by this addon. The showroom is a window, so none passes `panel`: each wears the
-- skin whatever Ignore settings panel says (decision D-01), and Ignore fonts gives its strings their
-- template face back.
--
--   a drag handle        its label in the skin's body face; hover it: the tooltip's title, body and
--                        footer in gtip.title, gtip.value and gtip.footer (LK-08)
--   an autocomplete      type in the box: the suggestion rows in menu.text and the body face (LK-06a)
--   a line chart         its tick labels in text.disabled and the body face (LK-06a)
--   a resize grip        Core.MakeResizable with opts.owner: icon.grip, the client's art where a
--                        skin leaves it false (LK-06b); back on its cell after a drag (LibKa0s #72)
--   a drawer head        its chevron in icon.arrow, its label and summary in the body face, and its
--                        hover art in list.hoverArt (LK-06c)
--   a nav entry          its hover art in list.hoverArt (LK-06c)
--   three launchers      a copy window (its grip, LK-06b), the debug console (its title-bar labels,
--                        LK-06b) and the skin picker ("Choose a skin" over the addon's name, LK-11)
--   a menu cascade       a button opening an owned W.ContextMenu (Widgets 23, LibKa0s v1.89.0,
--                        V89A-ST): a plain row, a disabled one, a `submenu` of `radio` rows with one
--                        `selected`, a multi-select group (`selected` predicates, `keepOpen`) and a
--                        submenu inside a submenu, so the arrow, the tick column (`confirm` in
--                        icon.hot) and the stacked levels show. Picks change only the sample's own
--                        state; W.CloseMenu closes it when the showroom hides or the skin changes
--   a toast row          Feed.PreviewRow (FeedPreview 1, LibKa0s v1.124.0, ST-FEED): one row exactly
--                        as a feed draws it, owned by this addon: the fill through S.Shell, the text
--                        through S.HudFont in HudTextColor and HudLabelColor, the bar in BarTexture
--                        and BarFillColor at a still 60%, the glow in GlowColor. Repainted on every
--                        looks change while shown; released when the showroom hides, taken again
--                        when it shows. A library without Feed.PreviewRow leaves the cell empty
--   header marks         a W.HeaderButtons strip on a title bar of its own (WidgetsHeader 3, LibKa0s
--                        v1.123.0, ST-HB): a plain eye mark, a mark badged in its icon.tint, one
--                        badged in sem.good, a chevron turned 180 degrees by a reversed texCoord, and
--                        a mark built hidden (shown = false) that the eye shows and hides, so the
--                        strip re-lays. A companion strip: no settings mark and no close. The badged
--                        art is drawn in win.bg and every square follows a skin switch. From
--                        WidgetsHeader 5 (MIN-ST) the stock minimize mark (spec.minimize) takes the
--                        corner, and a click flips its face (btn:SetMinimized), so both faces show
--                        under every skin; it folds nothing. A library before WidgetsHeader 3 leaves
--                        the cell empty (minor 2 would draw every mark shown and unbadged). The
--                        showroom's own title strip carries no extras; its minimize mark folds it
--                        (modules/Showroom.lua, THE FOLD)
--
-- Built only through the sample's own frames; the tooltip is the client's GameTooltip, as the drag
-- handle draws it in every host.

local R, L = NS.Showroom, NS.L

-- The settings drawer's own art (OptionsDrawer), so the sample shows what a settings page shows.
local CHEVRON = "Interface\\ChatFrame\\ChatFrameExpandArrow"
local HOVER = "Interface\\QuestFrame\\UI-QuestLogTitleHighlight"
local COPY_NAME = "LibKa0sSkinTesterSampleCopy"
local DAY = 86400
local GRIP_W, GRIP_H = 160, 60

local function widgets() return LibStub and LibStub("LibKa0s-Widgets-1.0", true) end
--- The Feed major, only where it carries PreviewRow (v1.124.0 and later).
local function feed()
    local F = LibStub and LibStub("LibKa0s-Feed-1.0", true)
    return F and type(F.PreviewRow) == "function" and F or nil
end
local function core() return LibStub and LibStub("LibKa0s-Core-1.0", true) end
local function Skin() return LibStub and LibStub("LibKa0s-Skin-1.0", true) end

local function boxed(cell, w, h)
    local f = CreateFrame("Frame", nil, cell, "BackdropTemplate")
    f:SetSize(w, h)
    f:SetPoint("TOPLEFT", cell, "TOPLEFT", 0, 0)
    return f
end

local function label(parent, text, template)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
    fs:SetPoint("LEFT", parent, "LEFT", 8, 0)
    fs:SetText(text)
    return fs
end

-- The client's ADD highlight, shown under the pointer: the art list.hoverArt tints.
local function hoverArt(f)
    local tex = f:CreateTexture(nil, "HIGHLIGHT")
    tex:SetAllPoints(f)
    tex:SetTexture(HOVER)
    if tex.SetBlendMode then tex:SetBlendMode("ADD") end
    tex:SetAlpha(0.35)
    return tex
end

local function dragHandle(g, body)
    local cell = g:Add(220, 18, "DragHandle (hover: gtip.title, gtip.value, gtip.footer)")
    local W = widgets()
    if not (W and W.DragHandle) then return end
    local spec = {
        label = "Hover me: a drag handle", moveFrame = cell, owner = addonName,
        tooltip = {
            title = "Drag handle",
            body = { "The body, in gtip.value." },
            footer = { "The footer, in gtip.footer." },
        },
    }
    local handle = W.DragHandle(cell, spec)
    if not handle then return end
    handle:ApplyWidth(220)
    handle:SetPoint("TOPLEFT", cell, "TOPLEFT", 0, 0)
    handle:Show()
    body.handle, body.handleSpec = handle, spec
end

--- The autocomplete's provider: every skin whose label holds the typed text, as a row.
local function skinsMatching(text)
    local out, lib, needle = {}, Skin(), tostring(text or ""):lower()
    for _, def in ipairs(lib and lib:Skins() or {}) do
        local name = def.label or def.key
        if name:lower():find(needle, 1, true) then out[#out + 1] = { text = name, value = def.key } end
    end
    return out
end

local function autocomplete(g, body)
    local cell = g:Add(200, 22, "Autocomplete (type \"o\")")
    local box = CreateFrame("EditBox", nil, cell, "InputBoxTemplate")
    box:SetSize(190, 22)
    box:SetPoint("TOPLEFT", cell, "TOPLEFT", 6, 0)
    box:SetAutoFocus(false)
    R.Paint("EditBox", box)
    local W = widgets()
    body.completeProvider = skinsMatching
    if not (W and W.Autocomplete) then return end
    body.complete = W.Autocomplete(box, {
        owner = addonName, provider = skinsMatching,
        onPick = function(item) box:SetText(item.text) end,
    })
end

local function lineChart(g, body)
    local w, h = 260, 110
    local cell = g:Add(w, h, "LineChart (tick labels: text.disabled, the body face; the first series filled)")
    local W = widgets()
    if not (W and W.LineChart) then return end
    local chart = W.LineChart(cell, { owner = addonName })
    chart:SetSize(w, h)
    chart:SetPoint("TOPLEFT", cell, "TOPLEFT", 0, 0)
    local x0 = 1790000000
    local a, b = {}, {}
    for i = 0, 6 do
        a[#a + 1] = { x = x0 + i * DAY, y = 20 + (i * 7) % 23 }
        b[#b + 1] = { x = x0 + i * DAY, y = 12 + (i * 11) % 17 }
    end
    chart:SetData({ xMin = x0, xMax = x0 + 6 * DAY, integer = true,
        series = { { points = a, colorIndex = 1, fill = true }, { points = b, colorIndex = 2 } } })
    chart:Render(w, h)
    body.chart = chart
end

-- MakeResizable (Core minor 15, #72) puts the box back on its cell when a drag ends. The window is
-- only ever hidden, so nothing else would undo a drag: closing puts the size back, and a close in the
-- middle of a drag ends the drag and seats the box on its cell again.
local function resizeGrip(g, body, paint)
    local cell = g:Add(GRIP_W, GRIP_H, "MakeResizable, opts.owner (icon.grip)")
    local box = boxed(cell, GRIP_W, GRIP_H)
    paint("Panel", box)
    paint("Text", label(box, "Drag the corner"), "body")
    body.gripBox, body.gripCell = box, cell
    local C = core()
    if not (C and C.MakeResizable) then return end
    local function seat()
        box:ClearAllPoints()
        box:SetPoint("TOPLEFT", cell, "TOPLEFT", 0, 0)
    end
    C.MakeResizable(box, { owner = addonName })
    box:HookScript("OnHide", function()
        box:StopMovingOrSizing()
        box:SetUserPlaced(false)
        box:SetSize(GRIP_W, GRIP_H)
        seat()
    end)
end

local function drawerHead(g, body, paint)
    local head = boxed(g:Add(220, 26, "Drawer, opts.chevron + opts.hover"), 220, 26)
    head:EnableMouse(true)
    local name = label(head, "Drawer")
    local summary = head:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    summary:SetPoint("RIGHT", head, "RIGHT", -26, 0)
    summary:SetText("hover me")
    local chevron = head:CreateTexture(nil, "ARTWORK")
    chevron:SetSize(14, 14)
    chevron:SetPoint("RIGHT", head, "RIGHT", -8, 0)
    chevron:SetTexture(CHEVRON)
    local hover = hoverArt(head)
    paint("Drawer", head, { label = name, summary = summary, chevron = chevron, hover = hover })
    body.drawer, body.drawerChevron, body.drawerHover = head, chevron, hover
end

local function navEntry(g, body, paint)
    local item = boxed(g:Add(160, 22, "NavItem, opts.hover"), 160, 22)
    item:EnableMouse(true)
    local hover = hoverArt(item)
    paint("NavItem", item, { label = label(item, "Hover me"), hover = hover })
    body.nav, body.navHover = item, hover
end

-- S.HoverArt on its own (LibKa0s v1.85.0, SkinPaintExtras minor 16), as a host's row draws it.
local function hoverSample(g, body, paint)
    local box = boxed(g:Add(160, 22, "HoverArt (list.hoverArt)"), 160, 22)
    box:EnableMouse(true)
    paint("Text", label(box, "Hover me"), "body")
    local art = hoverArt(box)
    paint("HoverArt", art)
    body.hoverSample, body.hoverSampleArt = box, art
end

local function launcher(g, caption, text, onClick, paint)
    local btn = R.SampleButton(g:Add(160, 24, caption), 160, 24, text)
    btn:SetPoint("TOPLEFT")
    btn:SetScript("OnClick", onClick)
    paint("Button", btn)
    return btn
end

local COPY_TEXT = "A copy window, owned by this addon.\nIts resize grip, bottom right, wears icon.grip."

local function launchers(g, body, paint)
    local W = widgets()
    body.copyWindow = W and W.CopyWindow and W.CopyWindow({ addonName = addonName, name = COPY_NAME,
        title = "Copy window", width = 420, height = 220 })
    body.copyButton = launcher(g, "CopyWindow (its grip)", "Open a copy window", function()
        if body.copyWindow then body.copyWindow:Show(COPY_TEXT) end
    end, paint)
    body.consoleButton = launcher(g, "The debug console (its labels)", "Open the console", function()
        if NS.DebugLog and NS.DebugLog.Show then NS.DebugLog:Show() end
    end, paint)
    body.pickerButton = launcher(g, "The skin picker (its layout)", "Show the picker", function()
        if NS.ShowSkinPicker then NS.ShowSkinPicker() end
    end, paint)
end

-- The cascade sample's rows (Widgets 23). The predicates read `state` on every paint, so a pick shows
-- at once; nothing outside the sample reads or writes it.
local function cascadeRows(state)
    local function pick(value) state.last = value end
    local function size(row) return state.size == row.value end
    local function shown(row) return state.shown[row.value] == true end
    local function setSize(value) state.size = value end
    local function toggle(value) state.shown[value] = not state.shown[value] end
    local function sizeRow(name)
        return { label = name, value = name, radio = true, selected = size, onClick = setSize }
    end
    local function shownRow(name)
        return { label = name, value = name, selected = shown, keepOpen = true, onClick = toggle }
    end
    return {
        { label = "A plain row", value = "A plain row", onClick = pick },
        { label = "A disabled row", disabled = true, tooltip = "A disabled row keeps its tooltip." },
        { label = "Size", submenu = { sizeRow("Small"), sizeRow("Medium"), sizeRow("Large") } },
        { divider = true },
        { title = "Shown" },
        shownRow("Bags"), shownRow("Bank"), shownRow("Mail"),
        { divider = true },
        { label = "Nested", submenu = {
            { label = "Deeper", submenu = {
                { label = "The third level", value = "The third level", onClick = pick },
            } },
        } },
    }
end

local CASCADE_W = 180

local function cascade(g, body, paint)
    local state = { size = "Medium", shown = { Bags = true }, last = nil }
    local rows = cascadeRows(state)
    local btn = R.SampleButton(g:Add(CASCADE_W, 24, "ContextMenu cascade (arrow, ticks)"), CASCADE_W, 24,
        "Open a menu cascade")
    btn:SetPoint("TOPLEFT")
    btn:SetScript("OnClick", function(self)
        local W = widgets()
        if W and W.ContextMenu then body.cascadeMenu = W.ContextMenu(self, rows, { owner = addonName }) end
    end)
    -- The menu is the library's, parented to UIParent: the window's hide never reaches it.
    btn:HookScript("OnHide", function()
        local W = widgets()
        if W and W.CloseMenu then W.CloseMenu() end
    end)
    paint("Button", btn)
    body.cascadeButton, body.cascadeState, body.cascadeRows = btn, state, rows
end

-- The toast sample's row: every part a feed row draws, filled, so each shows under the skin. The
-- library copies the spec on every Paint and never writes this table.
local TOAST_W, TOAST_H = 320, 62
local TOAST_FRAC = 0.6
local TOAST_LAYOUT = { width = TOAST_W }
local TOAST_SPEC = {
    icon = "Interface\\Icons\\INV_Misc_QuestionMark", badge = "639",
    prefix = "Loot", title = "A sample toast", count = "x3",
    lines = { { left = "A secondary line", right = "right part" } },
    sub = "The sub line", highlight = true,
}
local widgetsBody   -- the section's body, for the looks-change repaint

-- The header-mark sample (ST-HB). Every icon is one this addon already declares (CLAUDE.md).
local STRIP_W, STRIP_H = 240, 24   -- 240 from MIN-ST: five marks and the title, with a gap
local STRIP_CAPTION = "HeaderButtons (badges: icon.tint, sem.good; a turned crop; a hidden mark)"

--- The Widgets major, only where its header marks carry a badge, a crop and a shown flag.
local function headerWidgets()
    local W = widgets()
    local minor = W and type(W.MODULES) == "table" and W.MODULES.WidgetsHeader
    if type(minor) ~= "number" or minor < 3 or type(W.HeaderButtons) ~= "function" then return nil end
    return W
end

local function headerStrip(g, body, paint)
    local cell = g:Add(STRIP_W, STRIP_H, STRIP_CAPTION)
    local W = headerWidgets()
    if not W then return end
    local bar = boxed(cell, STRIP_W, STRIP_H)
    local title = label(bar, "Header marks", "GameFontNormal")
    bar.title = title
    paint("TitleBar", bar, { text = title })
    local hb
    local function toggle()
        local hidden = hb.extras.hidden
        hidden:SetShownState(not hidden:GetShownState())
    end
    -- The minimize specimen (MIN-ST, WidgetsHeader 5): a click turns its face and folds nothing.
    local minimize = type(W.Fold) == "function" and {
        get = function() return false end,
        onClick = function(btn) btn:SetMinimized(not btn:GetMinimized()) end,
    } or nil
    hb = W.HeaderButtons(bar, { owner = addonName, companion = true, close = false, minimize = minimize, extras = {
        { key = "toggle", icon = "eye", tip = "Show or hide the hidden mark", onClick = toggle },
        { key = "badged", icon = "copy", badge = true, tip = "Badged in icon.tint" },
        { key = "token", icon = "confirm", badge = "sem.good", tip = "Badged in sem.good" },
        { key = "crop", icon = "chevron-up", texCoord = { 1, 0, 1, 0 }, tip = "Turned by its texCoord" },
        { key = "hidden", icon = "info", shown = false, tip = "Built hidden: shown = false" },
    } })
    body.headerBar, body.headerStrip = bar, hb
end

local function paintToast(body)
    if body.toast then body.toastHeight = body.toast:Paint(TOAST_SPEC, TOAST_FRAC) end
end

local function takeToast(body)
    local F = feed()
    if body.toast or not F then return end
    body.toast = F.PreviewRow(body.toastCell, { owner = addonName, layout = TOAST_LAYOUT })
    paintToast(body)
end

local function releaseToast(body)
    if body.toast then body.toast:Release() end
    body.toast = nil
end

local function toastRow(g, body)
    body.toastCell = g:Add(TOAST_W, TOAST_H,
        "Feed.PreviewRow (a toast row: HudFont, HudTextColor, BarTexture, GlowColor)")
    if not feed() then return end
    takeToast(body)
    body.toastCell:HookScript("OnShow", function() takeToast(body) end)
    body.toastCell:HookScript("OnHide", function() releaseToast(body) end)
end

R.AddSection("widgets", L["Library widgets"], function(body, paint)
    local g = R.Grid(body)
    dragHandle(g, body)
    autocomplete(g, body)
    resizeGrip(g, body, paint)
    g:Break()
    lineChart(g, body)
    drawerHead(g, body, paint)
    navEntry(g, body, paint)
    hoverSample(g, body, paint)
    g:Break()
    launchers(g, body, paint)
    cascade(g, body, paint)
    g:Break()
    toastRow(g, body)
    headerStrip(g, body, paint)
    widgetsBody = body
    return g:Height()
end)

-- An open menu wears the skin it opened in, so a switch closes the sample's cascade: the next open
-- draws the new one. Only while the showroom is up, which is when the sample's menu can be open.
-- Registered with no key, so it runs in the change itself whether or not this section is in view:
-- the menu is the library's one shared menu, and a close owed to a later scroll (THE CULL) would
-- shut a menu the player opened after the change, already drawn in the new skin.
R.OnRedraw(function()
    local W = widgets()
    if R.IsShown() and W and W.CloseMenu then W.CloseMenu() end
end)

-- The toast row registers with no feed, so nothing repaints it but this: it holds a row only while
-- shown. Keyed: owed while the section is out of view, run as it scrolls in.
R.OnRedraw(function()
    if widgetsBody then paintToast(widgetsBody) end
end, "widgets")
