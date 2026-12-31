-- tests/test_showroom_stepped.lua — the showroom's first open builds what the first view shows and
-- steps the rest (PL-R-LibKa0sSkinTester, the perf run's 01_AUDIT F1, rank 1).
--
-- Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS: the first open built all twelve sections
-- at once, about 340 frames, estimated at 25-60 ms in the client against the owner's 50 ms first-open
-- budget. Now the chrome, the selector and the sections that fit the first view build in the open's
-- frame; every other section gets its holder and title with the library's loading state, and
-- LibKa0s-Stepper-1.0 builds one section a frame after it, each within the 5 ms step budget. Where
-- the client has no C_Timer.NewTimer (this repo's mock has none by default) the stepper cannot arm,
-- so everything builds at once, as before.
--
-- The cases install a NewTimer queue on the mock to drive the stepper frame by frame.

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local NAME = "LibKa0sSkinTesterShowroom"

--- A C_Timer.NewTimer queue on `mock`: answers `frame()`, which runs every handle due (one frame)
--- and answers how many ran.
local function withTimers(mock)
    local queue = {}
    mock.C_Timer.NewTimer = function(_, fn)
        local t = { fn = fn }
        t.Cancel = function() t.off = true end
        queue[#queue + 1] = t
        return t
    end
    return function()
        local due = queue
        queue = {}
        local ran = 0
        for _, t in ipairs(due) do
            if not t.off then
                ran = ran + 1
                t.fn()
            end
        end
        return ran
    end, function()
        local live = 0
        for _, t in ipairs(queue) do if not t.off then live = live + 1 end end
        return live
    end
end

local function stepped()
    local NS, _, mock = T.enableSeen()
    local frame, live = withTimers(mock)
    return NS, mock, frame, live
end

local function builtCount(NS)
    local n = 0
    for _, key in ipairs(NS.Showroom.SectionKeys()) do
        if NS.Showroom.Section(key) then n = n + 1 end
    end
    return n
end

test("stepped open: without C_Timer.NewTimer every section builds in the open (the degradation)", function()
    -- red under: nothing; pins the path every other suite in this repo runs on.
    local NS = T.enableSeen()
    NS.Showroom.Show()
    local keys = NS.Showroom.SectionKeys()
    assertTrue(#keys >= 12, "the twelve sections are registered")
    assertEqual(builtCount(NS), #keys, "all built at once")
    assertEqual(NS.Showroom.Snapshot().pending, 0, "nothing pending")
end)

test("stepped open: the first open builds the first view's sections and leaves the rest pending", function()
    -- red under: buildSections building every section in the open's frame.
    local NS = stepped()
    NS.Showroom.Show()
    local keys = NS.Showroom.SectionKeys()
    local built = builtCount(NS)
    assertTrue(built >= 1, "at least the first section is built at once")
    assertTrue(built < #keys, ("only the first view builds at once (%d of %d)"):format(built, #keys))
    assertEqual(NS.Showroom.Snapshot().pending, #keys - built, "the snapshot counts the rest pending")
    assertTrue(NS.Showroom.Section(keys[1]) ~= nil, "the first section is built")
    assertTrue(NS.Showroom.Section(keys[#keys]) == nil, "the last section waits")
end)

test("stepped open: a pending section shows its title and the library's loading state", function()
    local NS = stepped()
    NS.Showroom.Show()
    local keys = NS.Showroom.SectionKeys()
    local holder = NS.Showroom.Holder(keys[#keys])
    assertTrue(holder ~= nil and holder.title ~= nil, "the pending holder and its title exist")
    assertTrue(holder.loading ~= nil and holder.loading:IsShown(), "its loading state shows")
end)

test("stepped open: the stepper builds one section a frame until all are built, then stops", function()
    local NS, _, frame, live = stepped()
    NS.Showroom.Show()
    local keys = NS.Showroom.SectionKeys()
    local last = builtCount(NS)
    local frames = 0
    while builtCount(NS) < #keys do
        frames = frames + 1
        assertTrue(frames <= #keys, "the build finishes within one frame a section")
        frame()
        local now = builtCount(NS)
        assertTrue(now - last <= 1, "no more than one section a frame")
        last = now
    end
    assertEqual(NS.Showroom.Snapshot().pending, 0, "nothing pending")
    assertEqual(live(), 0, "no timer is left armed")
    local holder = NS.Showroom.Holder(keys[#keys])
    assertTrue(not holder.loading:IsShown(), "the landed section's loading state is hidden")
end)

test("stepped open: the content height grows to the built sections' sum as they land", function()
    local NS, mock, frame = stepped()
    NS.Showroom.Show()
    for _ = 1, 20 do frame() end
    local stepH = mock.frames[NAME].content:GetHeight()
    -- The same window built at once, for the reference height.
    local NS2, mock2 = T.enableSeen()
    NS2.Showroom.Show()
    assertEqual(stepH, mock2.frames[NAME].content:GetHeight(), "the same height as the one-frame build")
    assertEqual(builtCount(NS), builtCount(NS2), "the same sections")
end)

test("stepped open: a stand-down cancels the build; the next open goes on from where it stopped", function()
    local NS, _, frame, live = stepped()
    NS.Showroom.Show()
    frame()
    local before = builtCount(NS)
    NS.StandDown()
    assertEqual(live(), 0, "nothing is left armed while stood down")
    frame()
    assertEqual(builtCount(NS), before, "nothing builds while stood down")
    NS.StandUp()
    NS.Showroom.Show()
    for _ = 1, 20 do frame() end
    assertEqual(builtCount(NS), #NS.Showroom.SectionKeys(), "the next open finishes the build")
end)

test("stepped open: the open writes one TIMING line through the debug console's open timer", function()
    local NS = stepped()
    NS.State.debug = true
    local before = #NS.DebugLog.buffer
    NS.Showroom.Show()
    local found
    for i = before + 1, #NS.DebugLog.buffer do
        local line = tostring(NS.DebugLog.buffer[i])
        if line:find("showroom (first)", 1, true) then found = line end
    end
    assertTrue(found ~= nil, "a showroom (first) TIMING line was written")
end)

-- ── THE CULL (PL-R-LibKa0sSkinTester, F3) ────────────────────────────────────────────────────
--
-- The perf run's 01_AUDIT, SkinTester rank 3: a skin change repainted every recorded frame of all
-- twelve sections, most of them scrolled out of view. LibKa0s v1.137.0 (Skin minor 20, X-3) repaints
-- only frames visible now and paints a hidden one when it next shows, so the showroom hides each
-- section holder that lies outside the scroll view and shows it as it scrolls in.

--- Pin the scroll frame's offset and range (this repo's mock has no scroll model).
local function scrollTo(f, y, range)
    f.scroll.GetVerticalScroll = function() return y end
    f.scroll.GetVerticalScrollRange = function() return range end
    f.scroll:GetScript("OnVerticalScroll")(f.scroll, y)
end

test("cull: after the open only the sections in the view are shown; the rest are hidden", function()
    -- red under: no cull (every holder shown, so a skin change repaints all twelve sections).
    local NS, mock = (function() local a, _, c = T.enableSeen(); return a, c end)()
    NS.Showroom.Show()
    local keys = NS.Showroom.SectionKeys()
    assertTrue(NS.Showroom.Holder(keys[1]):IsShown(), "the first section shows")
    assertTrue(not NS.Showroom.Holder(keys[#keys]):IsShown(), "the last section, out of view, is hidden")
    assertTrue(mock.frames[NAME].content:IsShown(), "the scroll child itself stays shown")
end)

test("cull: scrolling to the end shows the last section and hides the first", function()
    local NS, _, mock = T.enableSeen()
    NS.Showroom.Show()
    local f = mock.frames[NAME]
    local keys = NS.Showroom.SectionKeys()
    local h = f.content:GetHeight()
    scrollTo(f, h - 300, h - 300)
    assertTrue(NS.Showroom.Holder(keys[#keys]):IsShown(), "the last section shows at the end")
    assertTrue(not NS.Showroom.Holder(keys[1]):IsShown(), "the first, scrolled out, is hidden")
    scrollTo(f, 0, h - 300)
    assertTrue(NS.Showroom.Holder(keys[1]):IsShown(), "back at the top it shows again")
end)

test("cull: a section holder is shown or hidden only when its state changes", function()
    local NS, _, mock = T.enableSeen()
    NS.Showroom.Show()
    local f = mock.frames[NAME]
    local holder = NS.Showroom.Holder(NS.Showroom.SectionKeys()[1])
    local shows = 0
    local real = holder.Show
    holder.Show = function(self, ...) shows = shows + 1; return real(self, ...) end
    scrollTo(f, 0, 100)
    scrollTo(f, 10, 100)
    holder.Show = real
    assertEqual(shows, 0, "a holder already shown is not shown again")
end)

test("cull: a section's redraw is owed while it is out of view and runs as it scrolls in", function()
    -- red under: R.OnRedraw ignoring its key (every section's redraw on every skin change).
    local NS, _, mock = T.enableSeen()
    local ran = 0
    local keys = NS.Showroom.SectionKeys()
    local last = keys[#keys]
    NS.Showroom.OnRedraw(function() ran = ran + 1 end, last)
    NS.Showroom.Show()
    local f = mock.frames[NAME]
    assertTrue(not NS.Showroom.Holder(last):IsShown(), "the last section is out of view")
    NS.ApplySkinChoice("ka0s", "obsidian")
    assertEqual(ran, 0, "its redraw waits")
    NS.ApplySkinChoice("ka0s", "ka0s")
    assertEqual(ran, 0, "still waiting after a second change")
    local h = f.content:GetHeight()
    scrollTo(f, h - 300, h - 300)
    assertEqual(ran, 1, "one redraw as it comes into view, however many changes it missed")
    NS.ApplySkinChoice("ka0s", "obsidian")
    assertEqual(ran, 2, "in view, it redraws with the change")
end)

test("cull: R.SetCull(false) shows every section; on again culls to the view", function()
    local NS = T.enableSeen()
    NS.Showroom.Show()
    local keys = NS.Showroom.SectionKeys()
    NS.Showroom.SetCull(false)
    for _, key in ipairs(keys) do
        assertTrue(NS.Showroom.Holder(key):IsShown(), key .. " shows with the cull off")
    end
    NS.Showroom.SetCull(true)
    assertTrue(not NS.Showroom.Holder(keys[#keys]):IsShown(), "on again, the last section is culled")
end)

-- ── Review fixes (PL-R-LibKa0sSkinTester review) ─────────────────────────────────────────────

test("stepped open: a hide cancels the build; the next open goes on from where it stopped", function()
    -- red under: R.Hide leaving the stepper armed (the sections build into a closed window).
    local NS, _, frame, live = stepped()
    NS.Showroom.Show()
    frame()
    local before = builtCount(NS)
    assertTrue(before < #NS.Showroom.SectionKeys(), "sections are still pending")
    NS.Showroom.Hide()
    assertEqual(live(), 0, "nothing is left armed while hidden")
    frame()
    assertEqual(builtCount(NS), before, "nothing builds while hidden")
    NS.Showroom.Show()
    for _ = 1, 20 do frame() end
    assertEqual(builtCount(NS), #NS.Showroom.SectionKeys(), "the next open finishes the build")
    assertEqual(NS.Showroom.Snapshot().pending, 0, "nothing pending")
end)

test("stepped open: Escape cancels the build too; the next open goes on from where it stopped", function()
    -- Escape is the client's own Hide on the frame (UISpecialFrames), past R.Hide and the fader.
    -- red under: only R.Hide canceling the stepper (the sections go on building out of sight).
    local NS, mock, frame, live = stepped()
    NS.Showroom.Show()
    frame()
    local before = builtCount(NS)
    assertTrue(before < #NS.Showroom.SectionKeys(), "sections are still pending")
    mock.frames[NAME]:Hide()
    assertEqual(live(), 0, "nothing is left armed")
    frame()
    assertEqual(builtCount(NS), before, "nothing builds while closed")
    NS.Showroom.Show()
    for _ = 1, 20 do frame() end
    assertEqual(builtCount(NS), #NS.Showroom.SectionKeys(), "the next open finishes the build")
end)

test("stepped open: hiding the whole interface does not stop the build of an open showroom", function()
    -- Alt-Z hides UIParent, and the client fires OnHide on every frame under it. Nothing reopens the
    -- showroom when the interface comes back, so a build stopped here would never finish.
    -- red under: an OnHide that cancels without asking whether the window itself was closed.
    local NS, mock, frame = stepped()
    NS.Showroom.Show()
    frame()
    mock.frames[NAME].__fire("OnHide")
    for _ = 1, 20 do frame() end
    assertEqual(builtCount(NS), #NS.Showroom.SectionKeys(), "the build goes on")
end)

test("cull: the shared menu closes at the skin change, never later as Library widgets scrolls in", function()
    -- red under: W.CloseMenu inside the widgets section's keyed redraw, owed while the section is out
    -- of view and run on a later scroll, closing a menu the player opened after the change.
    local NS, _, mock = T.enableSeen()
    NS.Showroom.Show()
    local f = mock.frames[NAME]
    assertTrue(not NS.Showroom.Holder("widgets"):IsShown(), "Library widgets is out of view")
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    local real, closes = W.CloseMenu, 0
    W.CloseMenu = function(...) closes = closes + 1; return real(...) end
    NS.ApplySkinChoice("ka0s", "obsidian")
    local atChange = closes
    local h = f.content:GetHeight()
    scrollTo(f, h - 300, h - 300)
    W.CloseMenu = real
    assertEqual(atChange, 1, "the change closes an open menu (drawn in the old skin) at once")
    assertEqual(closes, 1, "the scroll that brings Library widgets in closes nothing")
end)
