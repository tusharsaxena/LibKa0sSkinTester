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
