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
        t.IsCancelled = function() return t.off == true end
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
