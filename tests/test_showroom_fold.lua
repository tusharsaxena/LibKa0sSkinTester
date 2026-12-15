-- tests/test_showroom_fold.lua — the showroom's fold to its title bar (MIN-ST).
--
-- The M6 minimize rollout (Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md,
-- standalone-windows' *The minimize mark*, WowAddonStandards v2.132.0): every titled window carries
-- the stock minimize mark and folds through one LibKa0s `Fold`. The characterization cases first pin
-- what the fold must leave alone: the window's fixed 960 x 640, its body and footer shown on open, no
-- resize grip, and its place written only by a drag.

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local NAME = "LibKa0sSkinTesterShowroom"
local function window(mock) return mock.frames[NAME] end

local function opened()
    local NS, _, mock = T.enableSeen()
    NS.Showroom.Show()
    return NS, mock, window(mock)
end

-- ── characterization ────────────────────────────────────────────────────────────────────────

test("fold characterization: the showroom opens at its fixed 960 x 640, body and footer shown", function()
    local _, _, f = opened()
    assertEqual(f:GetWidth(), 960, "the width")
    assertEqual(f:GetHeight(), 640, "the height")
    assertTrue(f.body:IsShown(), "the body shows")
    assertTrue(f.footer:IsShown(), "the footer shows")
end)

test("fold characterization: the showroom has no resize grip (a fixed size)", function()
    local _, _, f = opened()
    assertTrue(rawget(f, "grip") == nil and rawget(f, "resizeGrip") == nil, "no grip on the frame")
end)

test("fold characterization: opening, closing and reopening write no place; only a drag does", function()
    local NS, _, f = opened()
    NS.Showroom.Hide()
    NS.Showroom.Show()
    assertTrue(NS.addon.db.global.windows[NAME] == nil, "nothing saved by an open")
    f.titleBar:GetScript("OnDragStart")()
    f.titleBar:GetScript("OnDragStop")()
    assertTrue(NS.addon.db.global.windows[NAME] ~= nil, "a drag saves the place")
end)

-- ── the mark and the fold (MIN-ST) ──────────────────────────────────────────────────────────

local TITLE_H = 30   -- Ka0s Default's title.height; the mock's bar answers its own height

local function mark(f) return f.headerButtons.minimize end
local function click(f) mark(f).__fire("OnClick", "LeftButton") end
local function stored(NS) return NS.addon.db.profile.minimized end

--- A plain copy of the saved place, for an equality that a later write cannot alias.
local function savedPlace(NS)
    local w = NS.addon.db.global.windows[NAME]
    if not w then return "none" end
    return table.concat({ tostring(w.point), tostring(w.relPoint), tostring(w.x), tostring(w.y) }, ",")
end

test("MIN-ST: the title strip carries the stock minimize mark inward of settings, expanded face", function()
    -- red under: a showroom title strip built with no spec.minimize.
    local _, mock, f = opened()
    local hb, H = f.headerButtons, mock.LibStub("LibKa0s-Widgets-1.0").HEADER
    assertTrue(hb.minimize ~= nil, "the stock mark")
    assertEqual(f.minimizeButton, hb.minimize, "kept on the frame")
    assertEqual(table.concat(hb.order, ","), "minimize,settings,close", "left to right")
    assertEqual(hb.offsets.minimize, -(H.PAD + 2 * (H.SIZE + H.GAP)), "one slot inward of settings")
    assertTrue(not hb.minimize:GetMinimized(), "the minimize face while expanded")
    assertEqual(hb.minimize.__tip, "Minimize window", "its tip says what a click does")
end)

test("MIN-ST: a click folds the window to its title bar and a second expands it", function()
    -- red under: no fold behind the mark, so the body stays and the height never moves.
    local NS, _, f = opened()
    click(f)
    assertEqual(stored(NS), true, "stored folded")
    assertEqual(f:GetHeight(), TITLE_H, "the title bar's height")
    assertTrue(not f.body:IsShown(), "the body hides")
    assertTrue(not f.footer:IsShown(), "the footer hides")
    assertTrue(f:IsShown() and f.titleBar:IsShown(), "the window and its bar stay")
    assertTrue(mark(f):GetMinimized(), "the expand face")
    assertEqual(mark(f).__tip, "Expand window")
    click(f)
    assertEqual(stored(NS), false, "stored expanded")
    assertEqual(f:GetHeight(), 640, "the fixed height back")
    assertEqual(f:GetWidth(), 960, "the width never moved")
    assertTrue(f.body:IsShown() and f.footer:IsShown(), "body and footer back")
    assertTrue(not mark(f):GetMinimized(), "the minimize face")
end)

test("MIN-ST: the folded state is the profile's: kept across a hide, read at the next open, per profile", function()
    -- red under: a fold that keeps its state on the frame alone.
    local NS, mock, f = opened()
    click(f)
    NS.Showroom.Hide()
    NS.Showroom.Show()
    assertEqual(f:GetHeight(), TITLE_H, "reopens folded")
    NS.addon.db:SetProfile("Alt")
    assertTrue(stored(NS) ~= true, "a new profile is not folded")
    assertEqual(f:GetHeight(), 640, "the window follows the profile switch")
    assertTrue(f.body:IsShown(), "body shown")
    NS.addon.db:SetProfile("Default")
    assertEqual(f:GetHeight(), TITLE_H, "and back to the folded profile")
    assertTrue(mark(f):GetMinimized(), "the face follows")
    assertTrue(mock ~= nil)
end)

test("MIN-ST: a profile stored before the fold (no key) opens expanded; a stored true opens folded", function()
    local NS, _, mock = T.enableSeen()
    NS.addon.db.profile.minimized = nil
    NS.Showroom.Show()
    local f = window(mock)
    assertEqual(f:GetHeight(), 640, "no key reads expanded")
    NS.Showroom.Hide()
    NS.addon.db.profile.minimized = true
    NS.Showroom.Show()
    assertEqual(f:GetHeight(), TITLE_H, "a stored true opens folded")
    assertTrue(not f.body:IsShown(), "body hidden")
end)

test("MIN-ST: `/st set minimized` and Reset all settings reach the fold through the schema seam", function()
    local NS, _, f = opened()
    assertTrue(NS.SchemaRuntime.Set("minimized", true), "the row exists")
    assertEqual(f:GetHeight(), TITLE_H, "the row's onChange lays it out")
    NS.addon.db:ResetProfile()
    assertEqual(stored(NS), false, "the default is expanded")
    assertEqual(f:GetHeight(), 640, "a reset expands the window")
end)

test("MIN-ST: a fold never writes the saved place or size", function()
    -- red under: a fold that saves the window, or the folded height, on its way down.
    local NS, mock, f = opened()
    f.titleBar:GetScript("OnDragStart")()
    f:ClearAllPoints()
    f:SetPoint("CENTER", mock.UIParent, "CENTER", 120, -40)
    f.titleBar:GetScript("OnDragStop")()
    local before = savedPlace(NS)
    click(f)
    assertEqual(savedPlace(NS), before, "folding saved nothing")
    click(f)
    assertEqual(savedPlace(NS), before, "expanding saved nothing")
    local w = NS.addon.db.global.windows[NAME]
    assertTrue(w.width == nil and w.height == nil, "no size is ever stored")
    assertEqual(f:GetWidth(), 960); assertEqual(f:GetHeight(), 640)
end)

test("MIN-ST: folding pins the window by its top-left, so the title bar does not move", function()
    -- red under: a fold that shrinks a CENTER-anchored window about its middle.
    local _, _, f = opened()
    click(f)
    local p, _, rp = f:GetPoint(1)
    assertEqual(p .. "/" .. rp, "TOPLEFT/BOTTOMLEFT", "pinned by its top-left")
end)

test("MIN-ST: a drag while folded saves the top-left, which no height moves", function()
    local NS, mock, f = opened()
    click(f)
    f.titleBar:GetScript("OnDragStart")()
    f:ClearAllPoints()
    f:SetPoint("CENTER", mock.UIParent, "CENTER", 10, 10)
    f.titleBar:GetScript("OnDragStop")()
    local w = NS.addon.db.global.windows[NAME]
    assertEqual(w.point .. "/" .. w.relPoint, "TOPLEFT/BOTTOMLEFT", "saved by the top-left")
end)

test("MIN-ST: the fold has no grip to hide and no secure flag; a scale change keeps it folded", function()
    local NS, _, f = opened()
    assertTrue(f.fold ~= nil, "one fold")
    assertTrue(f.fold.spec.grip == nil, "no grip: a fixed size")
    assertTrue(f.fold.spec.secure == nil, "no secure children")
    click(f)
    NS.addon.db.profile.scale = 1.5
    NS.Showroom.ApplyWindowSettings()
    assertEqual(f:GetHeight(), TITLE_H, "still folded after a re-apply")
    assertTrue(not f.body:IsShown())
end)

test("MIN-ST: no secure children, so the showroom folds and expands in combat with no refusal", function()
    local NS, mock, f = opened()
    local said = 0
    -- The mock has no UIErrorsFrame, so one is installed here: without it a refusal would have
    -- nowhere to land and "no refusal line" would hold vacuously (ST-M6REV).
    mock.UIErrorsFrame = { AddMessage = function() said = said + 1 end }
    mock.combat = true
    click(f)
    assertEqual(f:GetHeight(), TITLE_H, "folded in combat")
    click(f)
    assertEqual(f:GetHeight(), 640, "expanded in combat")
    mock.combat = false
    assertEqual(said, 0, "no refusal line")
    assertTrue(NS ~= nil)
end)

test("MIN-ST: a skin change while folded repaints the bar and leaves the window folded", function()
    -- TS-3 (docs/test-sim/2026-12-14/): the one OnLooksChanged listener redraws a shown showroom,
    -- folded or not; the redraw rewrites the footer's words and leaves the fold alone.
    -- red under: a redraw that re-shows the body or footer, or re-lays the window expanded.
    local NS, _, f = opened()
    click(f)
    NS.Selector.Pick("contrast")
    assertEqual(f:GetHeight(), TITLE_H, "still the title bar's height")
    assertEqual(f:GetWidth(), 960, "the width never moved")
    assertTrue(not f.body:IsShown(), "the body stays hidden")
    assertTrue(not f.footer:IsShown(), "the footer stays hidden")
    assertTrue(mark(f):GetMinimized(), "the expand face")
    assertEqual(mark(f).__tip, "Expand window")
    assertEqual(stored(NS), true, "still stored folded")
    assertTrue(f.footer.left:GetText():find("High Contrast", 1, true) ~= nil,
        "the hidden footer already names the new skin")
    click(f)
    assertEqual(f:GetHeight(), 640, "an expand gives the full height back")
    assertTrue(f.body:IsShown() and f.footer:IsShown(), "body and footer back, in the new skin")
end)

--- Screen edges read off the frame's one anchor on the mock's 1920 x 1080 UIParent at scale 1: the
--- mock answers 0 for every edge, which would make any pin read the same. Only the two shapes the
--- showroom anchors by are modeled: CENTER on CENTER and TOPLEFT on BOTTOMLEFT. The title bar sits
--- on the frame's top edge, TITLE_H tall, so the folded height measured off it stays the bar's.
local function edgesFromAnchor(f)
    local function corner()
        local p, _, rp, x, y = f:GetPoint(1)
        if p == "CENTER" and rp == "CENTER" then
            return 960 - f:GetWidth() / 2 + (x or 0), 540 + f:GetHeight() / 2 + (y or 0)
        elseif p == "TOPLEFT" and rp == "BOTTOMLEFT" then
            return x, y
        end
    end
    f.GetLeft = function() return (corner()) end
    f.GetTop  = function() local _, t = corner(); return t end
    f.titleBar.GetTop    = function() return f:GetTop() end
    f.titleBar.GetBottom = function() return f:GetTop() - TITLE_H end
end

test("MIN-ST: Reset position while folded centers the expanded window's place and stays folded", function()
    -- TS-4 (docs/test-sim/2026-12-14/): Reset position forgets the saved place and centers the
    -- window; folded, it is given its full height first and pinned by the top-left a centered
    -- 960 x 640 window has, so an expand opens it centered and nothing is saved.
    -- red under: a reset that drops the fold, centers the folded bar alone (the bar then sits
    -- mid-screen and jumps on expand), or saves the place.
    local NS, mock, f = opened()
    edgesFromAnchor(f)
    click(f)
    f.titleBar:GetScript("OnDragStart")()
    f:ClearAllPoints()
    f:SetPoint("CENTER", mock.UIParent, "CENTER", 200, 100)
    f.titleBar:GetScript("OnDragStop")()
    assertTrue(NS.addon.db.global.windows[NAME] ~= nil, "the drag saved a place")
    NS.Showroom.ResetPosition()
    assertTrue(NS.addon.db.global.windows[NAME] == nil, "the reset forgot it and saved nothing")
    assertEqual(stored(NS), true, "still stored folded")
    assertEqual(f:GetHeight(), TITLE_H, "still the title bar's height")
    assertTrue(not f.body:IsShown() and not f.footer:IsShown(), "body and footer stay hidden")
    assertTrue(mark(f):GetMinimized(), "the expand face")
    local p, _, rp, x, y = f:GetPoint(1)
    assertEqual(p .. "/" .. rp, "TOPLEFT/BOTTOMLEFT", "pinned by its top-left")
    assertEqual(x, (1920 - 960) / 2, "the left edge of a centered 960-wide window")
    assertEqual(y, (1080 + 640) / 2, "the top edge of a centered 640-tall window")
    click(f)
    assertEqual(f:GetHeight(), 640, "an expand opens the full window there")
    assertTrue(NS.addon.db.global.windows[NAME] == nil, "and the expand saved nothing either")
end)

test("MIN-ST: a Widgets without Fold builds the showroom with no mark and no fold, as before", function()
    local NS, _, mock = T.enableSeen()
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    local saved = W.Fold
    W.Fold = nil
    local ok, err = pcall(NS.Showroom.Show)
    W.Fold = saved
    assertTrue(ok, tostring(err))
    local f = window(mock)
    assertTrue(f.headerButtons.minimize == nil, "no mark")
    assertTrue(rawget(f, "fold") == nil, "no fold")
    assertEqual(table.concat(f.headerButtons.order, ","), "settings,close")
    assertEqual(f:GetHeight(), 640)
end)
