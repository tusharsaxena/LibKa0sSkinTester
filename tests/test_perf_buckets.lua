-- tests/test_perf_buckets.lua — the two declared perf buckets are reached by real brackets
-- (performance-§3, testing-§8).
--
-- core/PerfSetup.lua declares `build` and `repaint`; modules/Showroom.lua brackets them. A bucket
-- declared and never noted reports an empty row, which reads as "free" rather than "unmeasured".
-- So each case starts a capture through the harness's own flow (`/st perf start`, `/st perf measure
-- a`, a combat frame that opens the window) and reads what the library's bucket table recorded.
--
-- `repaint` is one skin change as the showroom sees it: the selector, the footer AND every section's
-- redraw, all inside the one bracket. A section listening on OnLooksChanged by itself would run
-- outside it, and the bucket would understate the change.

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

--- An enabled addon with a capture recording window A: perf.on is true.
local function recording()
    local NS, _, mock = T.enableSeen()
    NS.addon:OnSlashCommand("perf start")
    NS.addon:OnSlashCommand("perf measure a")
    mock.__inCombat = true
    local sampler = NS.Perf.__sampler()
    sampler:GetScript("OnUpdate")(sampler, 0.016)
    assertTrue(NS.Perf.on == true, "the capture is recording")
    return NS, mock
end

local function calls(NS, key)
    local b = NS.Perf.__buckets()[key]
    return b and b.calls or 0
end

test("perf buckets: with a capture recording, the first Show notes `build` once", function()
    -- red under: the build bracket's Note removed, or keyed to anything but "build".
    local NS = recording()
    NS.Showroom.Show()
    assertEqual(calls(NS, "build"), 1, "the first open is one `build`")
    NS.Showroom.Hide()
    NS.Showroom.Show()
    assertEqual(calls(NS, "build"), 1, "a second open builds nothing")
end)

test("perf buckets: with the window shown, each skin change notes `repaint` once, sections inside",
function()
    -- red under: a section redraw registered on NS.Skin.OnLooksChanged by itself (it would run
    -- outside the bracket, after the Note), or a repaint bracket that notes once per listener.
    local NS = recording()
    NS.Showroom.Show()
    local seen = {}
    NS.Showroom.OnRedraw(function() seen[#seen + 1] = calls(NS, "repaint") end)
    NS.Selector.Pick("ember")
    assertEqual(calls(NS, "repaint"), 1, "one change, one `repaint`")
    assertEqual(#seen, 1, "the section redraw ran once")
    assertEqual(seen[1], 0, "and before the Note, so inside the bracket")
    NS.Selector.Pick("contrast")
    assertEqual(calls(NS, "repaint"), 2, "a second change, a second `repaint`")
end)

test("perf buckets: no showroom section listens on OnLooksChanged around the bracket", function()
    -- The source half of the case above: every section's redraw goes through R.OnRedraw.
    -- red under: any modules/Showroom<Section>.lua calling NS.Skin.OnLooksChanged.
    for _, name in ipairs({ "Controls", "Fonts", "Hud", "Overlays", "Owner", "Textures", "Values",
                            "Widgets" }) do
        local path = "modules/Showroom" .. name .. ".lua"
        local fh = assert(io.open(path, "rb"))
        local src = fh:read("*a")
        fh:close()
        assertTrue(src:find("OnLooksChanged%s*%(") == nil,
            path .. " registers no OnLooksChanged listener of its own")
        assertTrue(src:find("R%.OnRedraw%(") ~= nil, path .. " registers its redraw through R.OnRedraw")
    end
end)

test("perf buckets: with capture off, neither bucket is noted", function()
    -- red under: an unconditional Note (a bracket that skips the `Perf.on and` gate).
    local NS = T.enableSeen()
    assertTrue(NS.Perf.on ~= true, "no capture is running")
    NS.Showroom.Show()
    NS.Selector.Pick("ember")
    assertEqual(calls(NS, "build"), 0, "no `build` noted")
    assertEqual(calls(NS, "repaint"), 0, "no `repaint` noted")
end)
