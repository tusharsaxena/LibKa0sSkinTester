#!/usr/bin/env lua
-- tests/perf.lua — the offline performance runner (performance-§9).
--
--   lua tests/perf.lua [--out <path>] [--label <text>]
--
-- DELIBERATELY OUTSIDE THE GREEN GATE: `lua tests/run.lua` never runs it, and no commit depends on
-- it. It asserts only deterministic quantities (API calls on the addon's own frames and bytes
-- allocated per iteration, each isolated by a full collect either side) and prints timings for
-- orientation only: compare scenarios within a run, never across machines.
--
-- The scenarios are the showroom's paths: opening and closing it, a skin change repainting it (the
-- `repaint` bucket's path, through the library's Skin:SetChoice), and the scale and opacity
-- reapply a slider drag drives. The one-off build is not measured; it happens once per session.
--
-- Then the frame-budget checks (performance-§13, LibKa0s#149), through the kit's
-- tests/_kit/perf_budget.lua: one `budget:` line each, and the run exits 1 on any breach as well as
-- on a failed assertion. Their section, below the ceilings, says what they cover.

local Kit  = dofile("tests/_kit/framework.lua")
local mockf = dofile("tests/wow_mock.lua")

local opts = { out = nil, label = "offline" }
do
    local i = 1
    while arg and arg[i] do
        local a = arg[i]
        if a == "--out" then opts.out = arg[i + 1]; i = i + 2
        elseif a == "--label" then opts.label = arg[i + 1] or opts.label; i = i + 2
        else
            io.stderr:write("unknown argument: " .. tostring(a) .. "\n")
            io.stderr:write("usage: lua tests/perf.lua [--out <path>] [--label <text>]\n")
            os.exit(2)
        end
    end
end

-- ── environment ─────────────────────────────────────────────────────────────────────────────
--
-- The same instance factory every suite uses (tests/loader.lua), driven through the full in-game
-- lifecycle, so what is measured is the addon the client runs rather than a hand-assembled subset.

local loadAddon = dofile("tests/loader.lua")(".", mockf)
local NS, _, mock = loadAddon({})
NS.addon:OnInitialize()
NS.addon:OnEnable()
-- The idle moment (PL-R-LibKa0sSkinTester F2): the first-run picker OnEnable queued shows now, as in
-- the client a few seconds after PLAYER_ENTERING_WORLD, so the scenarios below start where they did.
mock.LibStub("LibKa0s-Stepper-1.0").RunIdle(NS.PICKER_IDLE_KEY)

NS.Showroom.Show()            -- builds the window once, so no scenario measures the one-off build
NS.Showroom.Hide()

-- ── the client's visibility, for the skin-change checks ─────────────────────────────────────
--
-- tests/wow_mock.lua's IsVisible answers a frame's own shown flag. The client answers false under
-- any hidden ancestor, and that is what LibKa0s-Skin-1.0 minor 20's repaint reads. faithfulVisible
-- swaps every frame's IsVisible for the client's rule while on, and puts the mock's back when off.
local visibleSaved = {}
local function clientVisible(self)
    local fr = self
    while fr do
        if not fr.__shown then return false end
        fr = fr.__parent
    end
    return true
end
local function faithfulVisible(m, on)
    if on then
        for _, fr in ipairs(m.frames) do
            if visibleSaved[fr] == nil then
                visibleSaved[fr] = rawget(fr, "IsVisible") or false
                rawset(fr, "IsVisible", clientVisible)
            end
        end
    else
        for fr, orig in pairs(visibleSaved) do rawset(fr, "IsVisible", orig or nil) end
        visibleSaved = {}
    end
end

-- ── the API counting layer ──────────────────────────────────────────────────────────────────
--
-- Counted on the addon's OWN frames and their regions: the calls this addon makes into the client
-- per pass. Installed here rather than in tests/wow_mock.lua so the gated suite keeps measuring the
-- addon, not a counting shim.

local apiCalls = 0
local COUNTED = {
    "SetText", "SetFormattedText", "Show", "Hide", "SetPoint", "ClearAllPoints",
    "SetScale", "SetAlpha", "SetWidth", "SetHeight", "SetSize", "SetTexture",
    "SetVertexColor", "SetTextColor", "SetBackdrop", "SetBackdropColor", "SetBackdropBorderColor",
    "SetFont", "SetFontObject", "SetColorTexture",
}

-- Every wrap is recorded so it can be taken OFF again. The wrapper takes varargs, and a vararg call
-- allocates under Lua 5.1, so a byte figure measured with the shim installed is partly the shim's.
-- Each scenario is therefore measured TWICE: once with the wrappers on, for the API count, and once
-- with them off, for the bytes.
local wraps = {}

local function count(obj)
    if type(obj) ~= "table" or rawget(obj, "__perfCounted") then return end
    rawset(obj, "__perfCounted", true)
    for _, m in ipairs(COUNTED) do
        local orig = rawget(obj, m) or obj[m]
        if type(orig) == "function" then
            local wrapped = function(self, ...)
                apiCalls = apiCalls + 1
                return orig(self, ...)
            end
            rawset(obj, m, wrapped)
            wraps[#wraps + 1] = { obj = obj, method = m, orig = orig, wrapped = wrapped }
        end
    end
end

local function countingEnabled(on)
    for _, w in ipairs(wraps) do rawset(w.obj, w.method, on and w.wrapped or w.orig) end
end

-- Every frame the addon built, and every FontString and texture hanging off one. Walked from the
-- mock's registry rather than from a hand-kept list, so a sample added to the showroom is counted
-- without this file being edited.
local function countEverything()
    for _, f in ipairs(mock.frames) do
        count(f)
        for _, fs in ipairs(f.__fontStrings or {}) do count(fs) end
        for _, tx in ipairs(f.__textures or {}) do count(tx) end
        for _, kid in ipairs(f.__children or {}) do count(kid) end
    end
end
countEverything()

-- ── measurement ─────────────────────────────────────────────────────────────────────────────

local results, failures = {}, {}

local function assert_(cond, msg)
    if not cond then failures[#failures + 1] = msg end
    return cond
end

-- Two passes over the same closure, and the second one is the honest byte figure. Every scenario
-- here alternates between two states, so running it twice changes no conclusion. The collector is
-- stopped across the byte pass: a heavy scenario otherwise triggers collections mid-pass, and what
-- it reports is wherever the sawtooth stopped (skinRepaint read 9 KB to 47 KB across commits).
local function measure(name, iterations, fn)
    countingEnabled(true)
    collectgarbage("collect")
    collectgarbage("collect")
    apiCalls = 0
    for i = 1, iterations do fn(i) end
    local calls = apiCalls

    countingEnabled(false)
    collectgarbage("collect")
    collectgarbage("collect")
    collectgarbage("stop")
    local kbBefore = collectgarbage("count")
    local t0 = os.clock()
    for i = 1, iterations do fn(i) end
    local elapsed = os.clock() - t0
    local kbAfter = collectgarbage("count")
    collectgarbage("restart")
    countingEnabled(true)

    local r = {
        name = name, iterations = iterations,
        totalMs = elapsed * 1000, msPerIter = (elapsed * 1000) / iterations,
        apiCalls = calls, apiPerIter = calls / iterations,
        bytesPerIter = ((kbAfter - kbBefore) * 1024) / iterations,
    }
    results[#results + 1] = r
    return r
end

local N = 2000

-- 1. Opening and closing the built showroom: the toggle a key binding or `/st show` drives.
measure("showroomToggle", N, function()
    NS.Showroom.Toggle()
end)
NS.Showroom.Hide()

-- The mock's own Show and Hide record each call, and that record allocates. So the same flip on the
-- bare frame is measured, unreported, and the toggle's ceiling is charged only what is over it.
local mockFlipBytes
do
    local f = mock.frames["LibKa0sSkinTesterShowroom"]
    collectgarbage("collect")
    collectgarbage("collect")
    collectgarbage("stop")
    local kb = collectgarbage("count")
    for i = 1, N do if i % 2 == 0 then f:Hide() else f:Show() end end
    mockFlipBytes = ((collectgarbage("count") - kb) * 1024) / N
    collectgarbage("restart")
    f:Hide()
end

-- 2. A skin change with the showroom open: the `repaint` bucket's path, driven through the library's
--    Skin:SetChoice so the measured work is the repaint the player waits on. Alternates between two
--    skins so every iteration is a real change.
NS.Showroom.Show()
local SKINS = { "ka0s", "obsidian" }
local repaint = measure("skinRepaint", 500, function(i)
    NS.ApplySkinChoice("ka0s", SKINS[i % 2 + 1])
end)
assert_(repaint.apiPerIter > 0,
    "a skin change made no API call on the showroom: the repaint scenario measured nothing")
NS.ApplySkinChoice("ka0s", "ka0s")

-- 2b. The same change through the selector's click (NS.Selector.Pick, the SV write included), with
--     IsVisible answered the client's way (faithfulVisible above): what the client repaints, the
--     sections in the view (THE CULL, F3). The first pass also makes the library's one show
--     watcher per hidden recorded frame; the byte pass is the second, so it measures the steady
--     state.
faithfulVisible(mock, true)
local pickInView = measure("selectorPickInView", 500, function(i)
    NS.Selector.Pick(SKINS[i % 2 + 1])
end)
faithfulVisible(mock, false)
NS.Selector.Pick("ka0s")
mock.LibStub("LibKa0s-Skin-1.0"):PaintPending("LibKa0sSkinTester")

-- 3. Settings writes, the path a player drags a slider along: scale and opacity, each a reapply.
local p = NS.addon.db.profile
local applyScale = measure("applyScale", N, function(i)
    p.scale = 0.8 + ((i % 40) / 100)
    NS.Showroom.ApplyWindowSettings()
end)
local applyAlpha = measure("applyAlpha", N, function(i)
    p.alpha = 0.6 + ((i % 40) / 100)
    NS.Showroom.ApplyWindowSettings()
end)
for _, r in ipairs({ applyScale, applyAlpha }) do
    assert_(r.apiPerIter <= 2,
        ("%s made %.1f API calls, expected at most 2 (SetScale, SetAlpha)"):format(r.name, r.apiPerIter))
end
NS.Showroom.Hide()

-- ── ceilings ────────────────────────────────────────────────────────────────────────────────
--
-- The toggle and the reapply change no string and build no table, so they must allocate nothing:
-- those ceilings are hard (the toggle's over the mock's own flip, measured above). The repaint is
-- pinned, in bytes and in API calls, at the figure measured on 2026-11-04 with the collector stopped
-- (249622.3 bytes, 1415 calls, R6-AT; the rise from SF-ST-2's figure is listed below). Before that
-- it was pinned at 2026-11-01's (221860.8 bytes, 1360 calls, SF-ST-2: +200 calls and +575 bytes over the 1160 and 221285.9 of SF-FIX, measured at SF-FIX and at SF-ST-2, the Blizzard dropdown painted by the library's own WowStyle1 path in place of the sample's stock list and glyph). It is not derived from this run: a ceiling
-- computed from its own measurement cannot fail, and skinRepaint read that way while it rose from 12
-- to 1083 API calls per change.
--
-- Why that much is justified. The API count tracks the sections: 430 at the first showroom, 544, 614,
-- 756, 826, 1034, then 1083 across the merges, each adding samples, then 1085 at the LibKa0s v1.84.0
-- re-vendor: WidgetsDragHandle minor 10 clears the measurer's text and sets its host's scale on each
-- fit, and the showroom's one strip re-fits after every repaint; then 1092 with the dropdown samples (ST-D1), 1127 at the LibKa0s v1.85.0 re-vendor with its HUD and Mark samples (FS-ST-RV, measured on an export of that commit), and 1153 with cause A5's samples repainted (FS-ST-FIX). Then 1160 and 221285.9 bytes with the Source dropdown (SF-ST-1, 21540ee): measured 1151 calls and 220229.9 bytes at 21540ee^ and 1160 and 221285.9 at it, +9 calls and +1056 bytes, the one widget's sample repainted; the layout move to its own row changes neither. About 87% of the bytes are
-- the library's Skin:Repaint walking every recorded frame; the addon's own OnLooksChanged redraws are
-- about 20 KB. A skin change is one click, not a per-frame path.
--
-- Re-pinned 2026-11-04 (R6-AT) at 1415 calls and 249622.3 bytes, stable over five runs. The re-measure
-- this comment asks for was missed at the round 3 to round 5 re-vendors and samples, so the rise from
-- SF-ST-2's 1360 and 221860.8 was found late, by the round 6 automated-test run (109cad2). Measured on
-- `git archive` exports of each commit and its parent: R3-RV (115020c, the re-cut LibKa0s v1.85.0)
-- 1360 -> 1388 calls, 221861.3 -> 226773.0 bytes; R4-ST1 (49bfafe, the settings panel's Ignore
-- default off, so the panel's frames are skinned) 1388 -> 1397, 227669.3 -> 243072.3; R4-ST3
-- (958358c, a duplicate IconBorder sample removed) 1397 -> 1371, 243077.9 -> 239054.2; R4-ST4
-- (c623473, the Shell painted with noTopBar) 1371 -> 1365, 239048.3 -> 238125.6; R5-RV (8189bff, the
-- round 5 re-cut and the header on the band) 1365 -> 1405, 239757.4 -> 247333.7; R5-WIN (94aae3f,
-- every window on LootHistory's edge, band and header) 1405 -> 1415, 247333.7 -> 249621.7. The small
-- byte moves between those steps (up to about 1600 bytes) are other commits. Round 6
-- (266cdfe, 2dcf085, ddad584, 2b336b3) left it flat. Each step is deliberate skin work, so the figure
-- is accepted, not cut. The API pin is the measured count; the byte ceiling is the measured figure plus
-- about 20 bytes, to the nearest 10, the same headroom as SF-FIX's and SF-ST-2's pins.
--
-- Re-pinned 2026-11-21 (FU-ST-PERF) at 1459 calls and 252244.8 bytes, stable over five runs at FU-RV-ST
-- (dabb47b, LibKa0s v1.109.0). The R6-AT pin went stale at V89A-ST and nothing re-measured it until the
-- repaint stood 44 calls over. Measured at every commit from 9c3debb on, in a scratch worktree: flat at
-- 1415 / 249622.3 to V89-ST (da85eef); V89A-ST (b16435a, the skinned W.ContextMenu cascade sample)
-- 1415 -> 1422, 249621.4 -> 250869.4; QFE-ST1 (c2ca48f, the Sample controls page removed) -> 1418,
-- 250805.4; QFE-ST2 (ff32e0a, Ignore settings panel on by default) -> 1412, 235461.4; RV-ST (21c53b1,
-- LibKa0s v1.105.0) -> 1407, 234677.1; ST-82 (7470b3b, the Overlays hot-state row) -> 1419, 235709.1;
-- SR2-STP (89548c6, Ignore settings panel back to off) -> 1425, 251052.8; AD-89-ST (6aebbc4, the
-- W.Footer footer) -> 1428, 251461.1; AD-86-ST (98547c3, the W.HeaderButtons title marks) -> 1430,
-- 251925.1; AF-RV-ST (ef68f81, LibKa0s v1.107.0) -> 1431, 252245.1; SD-RV-ST (62b5a7e, v1.108.0) ->
-- 1432, 252245.0; SD-SK-ST (d4bb757) -> 1459, 252245.0. That last step is the skin-defaults work and
-- allocates nothing: the Faces and widths lines take text.body and text.heading (2 SetTextColor per
-- skin line) and the per-skin HUD lines take HudTextColor (1 per line), nine skin lines each, 27 calls,
-- confirmed by removing those sets in a scratch copy (1459 -> 1441 -> 1432). 06f8d8a, d9b1ed9, 5eabf16
-- and FU-RV-ST left it flat. Each step is deliberate work, so the figure is accepted, not cut. The API
-- pin is the measured count; the byte ceiling is the measured figure plus about 20 bytes, to the
-- nearest 10, as before.
--
-- Re-pinned 2026-12-01 (ST-FEED) at 1619 calls and 273565.5 bytes, stable over five runs. The FU-ST-PERF
-- pin went stale at the LibKa0s v1.124.0 re-vendor (RV124-ST, d45681a, and RV124A-ST, 7232baf), whose
-- gates did not run this file: with ST-FEED's toast cell left empty (its feature check forced off in a
-- scratch copy) the repaint measures 1473 calls and 253837.1 bytes, +14 and +1592 over the pin, the
-- library's own repaint walk. ST-FEED's toast row (Feed.PreviewRow, Library widgets) adds the rest,
-- +146 calls and +19728 bytes: OnLooksChanged repaints the whole row through FeedRow's Paint, Place and
-- Bar (every part's text, font object, color and anchor, the fill, edge, icon edge, bar and glow), and
-- each Paint takes a fresh snapshot of its descriptor (FeedModel's Snapshot), which a feed would take
-- only on Refresh. A skin change is one click, so the figure is accepted. Pinned as before: the API
-- count measured, the bytes measured plus about 20, to the nearest 10.
--
-- Re-pinned 2026-12-01 (ST-HB) at 1624 calls and 274949.3 bytes, stable over four runs: +5 calls and
-- +1384 bytes over ST-FEED's measured figure, the Library widgets header-mark sample (W.HeaderButtons,
-- WidgetsHeader 3) repainted on the switch: its bar's TitleBar paint and its four shown marks' replay,
-- the two badged ones repainting their square and their art in win.bg. Pinned as before.
--
-- Re-measured 2026-12-08 (LKST-2) at 1624 calls and 274949.3 bytes, the ST-HB figures exactly: the
-- eight section redraws moved from listeners of their own into R.OnRedraw, run by the one bracketed
-- listener in modules/Showroom.lua. The same work in the same order, so the pin stands unchanged.
--
-- Re-pinned 2026-12-08 (LKST-4) at 1624 calls and 264805.3 bytes, stable over three runs: -10144 bytes,
-- the Faces and widths section now reads its width rows from a cache stamped with the LibSharedMedia
-- font set (NS.Fonts.Rows) instead of re-measuring nine skins x three roles on every skin change. The
-- call count is unmoved because the harness has no LibSharedMedia, so F.Width returned before touching
-- the probe; the bytes were the rows' tables, rebuilt per change. Pinned as before.
--
-- KEYED BY KIT PROFILE since 2026-12-08 (LKST-9). The suite runs under both profiles (clients-§6), and
-- this runner went red under KA0S_KIT_CLIENT=forever against a Retail-only pin: the Forever profile
-- measures 1649.5 calls and 264805.6 bytes, stable over three runs at LKST-4 (LibKa0s v1.124.1). The
-- bytes match Retail's; the extra 25.5 calls per switch are the vendored library's repaint under the
-- Forever client globals, by method +9 Hide, +4.5 Show, +4 SetPoint, +3 SetColorTexture,
-- +2 ClearAllPoints, +1 SetWidth, +1 SetHeight (a per-method tally in a scratch copy); no showroom
-- module branches on the client. The Forever API ceiling is that count rounded up; its byte ceiling is
-- Retail's. The LibKa0s re-vendor (LKST-21) moves both profiles' figures: re-measure both then.
--
-- Re-pinned 2026-12-08 (RV-LibKa0sSkinTester + LKST-21, the LibKa0s v1.129.0 re-vendor) at 1629 calls
-- and 266213.0 bytes under Retail and 1654.5 calls and 266212.7 bytes under Forever, the same over
-- repeated runs: +5 calls and +1408 bytes per switch on both profiles. All of it is the Library widgets
-- toast row's repaint through the newer Feed (FeedModel 6 -> 8, FeedRow 5 -> 8, FeedRowFit 2 -> 3,
-- FeedPreview 2 -> 3, across v1.125.0 to v1.129.0: the corner count, the icon's look, the bar's opacity
-- in every color mode and the glow's thickness, inset and sleep): a scratch copy with only the
-- v1.124.1 Feed files put back measures 1624 calls and 264805.0 bytes, LKST-4's figures exactly, while
-- putting back the old WidgetsHeader alone changes nothing. A skin change is one click, so the figure is
-- accepted. Pinned as before: the API count measured (Forever's rounded up), the bytes measured plus
-- about 20, to the nearest 10.
--
-- Re-pinned 2026-12-14 (MIN-ST, the M6 minimize rollout) at 1631 calls and 266676.4 bytes under Retail
-- and 1656.5 calls and 266676.4 bytes under Forever, the same over two runs each: +2 calls and +464 bytes
-- per switch on both profiles, the two new stock minimize marks (the showroom's title strip and the
-- Library widgets header-mark sample) replayed by the skin's Header like every other mark. The RV133-ST
-- re-vendor (LibKa0s v1.133.0, the debug console's fold) measured 1629 / 266212.4 before them, unmoved.
-- The fold itself is laid only for a window that is or was folded, so applyScale, applyAlpha and
-- showroomToggle stay at their figures for an expanded showroom. Pinned as before.
--
-- Re-pinned 2026-12-20 (PL-R-LibKa0sSkinTester, the LibKa0s v1.137.0 re-vendor and the filled SearchBox
-- sample) at 1593 calls and 256709.6 bytes under Retail and 1618.5 calls and 256709.3 bytes under
-- Forever, the same over three runs each: -38 calls and -9967 bytes per switch on both profiles. The
-- re-vendor alone measures 1585 / 255597.3 (Retail) and 1610.5 / 255597.0 (Forever), -46 calls and
-- -11079 bytes: Skin minor 20 repaints only shown frames and marks a hidden one pending until it shows,
-- and the Feed preview row re-snapshots once per paint (X-3 of the run's 01_AUDIT.md). The Controls
-- section's second SearchBox sample, holding text so its clear mark shows, adds +8 calls and +1112
-- bytes, its box and mark repainted. Pinned as before: the API count measured (Forever's rounded up),
-- the bytes measured plus about 20, to the nearest 10.
--
-- Re-pinned 2026-12-20 (PL-R-LibKa0sSkinTester F3, THE CULL) at 1184 calls and 234078.0 bytes under
-- Retail and 1210.5 calls and 234830.0 bytes under Forever: -409 calls and -22626 bytes. Each
-- section's redraw is keyed by its section (R.OnRedraw(fn, key)), and a change while that section is
-- out of view only marks it owed; it runs once as the section scrolls in. The library's own walk is
-- unmoved here because this mock's IsVisible answers a frame's own flag, so the culled holders do
-- not hide their samples from it; selectorPickInView below answers IsVisible the client's way.
-- Pinned as before.
--
-- selectorPickInView is pinned the same way: 827 calls and 168764.8 bytes (Retail), 864 and 169516.8
-- (Forever). Measured before F3 at 1593 / 256704.2 and 1618.5 / 256704.2: the same as skinRepaint,
-- every section repainted.
--
-- Re-pinned 2026-12-22 (IR-RV-LibKa0sSkinTester, the LibKa0s v1.138.0 re-vendor) at 235038.0 bytes
-- (Retail) and 235822.0 (Forever) for skinRepaint, 169724.8 and 170508.8 for selectorPickInView, the
-- same over three runs each: +960 bytes (Retail) and +992 (Forever) per switch, calls unmoved.
-- Bisected in a scratch copy: v1.137.0's SkinPaintExtras.lua (minor 19) put back alone measures
-- 234078.0, the old figure, and leaving SkinPaintTitle.lua out changes nothing. Minor 20 records one
-- more replay argument on every S.Font (its role, LibKa0s#143) and routes S.Header's placed title
-- through a lay that answers the alignment taken. Delivered by the re-vendor, no host change. The
-- ceilings are one constant over both profiles, so they take Forever's figure plus about 20, to the
-- nearest 10.
--
-- Re-pinned 2026-12-31 (the save box samples, LibKa0s v1.151.1) at 1268 calls and 244929.1 bytes (Retail)
-- and 1294.5 and 245713.1 (Forever) for skinRepaint, 911 / 179484.8 and 948 / 180268.8 for
-- selectorPickInView: +84 calls and about +9.8 KB per switch on both. All of it is the Controls
-- section's four new boxes, each repainting its box, its Save button and its state edge; the re-vendor
-- alone measured the old figures exactly. Pinned as before.
--
-- Re-pinned 2026-12-31 (the four samples the owner accepted that day: the figure box, the folded title
-- bars, the addon-block tooltip and the text colors) at 1303 calls and 256049.1 bytes (Retail) and 1329.5
-- and 256833.1 (Forever) for skinRepaint, 926 / 186148.8 and 963 / 186932.8 for selectorPickInView. By
-- sample, skinRepaint on Retail: the figure box +7 calls and +856 bytes, the two folded bars +6 and +3136,
-- the block's hover button +7 and +1248, the text colors' lines and captions +15 and +5880.
--
-- Raise a ceiling only by re-measuring and saying why; a rise IS the finding. A LibKa0s re-vendor or a
-- new sample moves the repaint's figures, so that is the moment to re-measure and re-pin them.
local FOREVER = os.getenv("KA0S_KIT_CLIENT") == "forever"
local REPAINT_MAX_BYTES, REPAINT_MAX_API = 256860, FOREVER and 1330 or 1303
assert_(repaint.apiPerIter <= REPAINT_MAX_API,
    ("skinRepaint made %.1f API calls, over its pinned %d (%s profile)"):format(repaint.apiPerIter,
        REPAINT_MAX_API, FOREVER and "forever" or "retail"))
local PICK_MAX_BYTES, PICK_MAX_API = 186960, FOREVER and 963 or 926
assert_(pickInView.apiPerIter <= PICK_MAX_API,
    ("selectorPickInView made %.1f API calls, over its pinned %d (%s profile)"):format(
        pickInView.apiPerIter, PICK_MAX_API, FOREVER and "forever" or "retail"))
local CEILINGS = {
    showroomToggle = math.floor(mockFlipBytes + 0.5) + 24,
    skinRepaint    = REPAINT_MAX_BYTES,
    selectorPickInView = PICK_MAX_BYTES,
    applyScale     = 24,
    applyAlpha     = 24,
}
for _, r in ipairs(results) do
    local ceiling = CEILINGS[r.name]
    if ceiling then
        assert_(r.bytesPerIter <= ceiling,
            ("%s allocated %.1f bytes/iter, over its %d-byte ceiling"):format(
                r.name, r.bytesPerIter, ceiling))
    end
end

-- ── frame budgets (performance-§13, LibKa0s#149) ────────────────────────────────────────────
--
-- Every check below goes through the kit's tests/_kit/perf_budget.lua and prints one `budget:` line.
-- Wall clock (`ms`, the largest iteration) is held to the owner's budgets times the kit's machine
-- factor: first open 50 ms, a transition or repaint 16 ms, any other frame 16 ms. The deterministic
-- figures are held strictly to BUDGET_CEIL: bytes allocated (gross, the collector stopped), client
-- API calls (the kit's PB.countCalls over the mock's globals), frames created (`#mock.frames`, the
-- mock's registry), AceGUI widgets acquired (`#mock.aceWidgets`), and per report the lines it wrote.
-- The frame-method wraps above are taken off first, so no byte figure here is the shim's.
--
-- WHAT IS COVERED. The showroom, the addon's one window: a re-open of the built window, the open
-- that runs a redraw left pending by a skin change while it was hidden (T2), the fold and unfold
-- (T3), the Master scale and opacity reapply (T4), a wheel scroll (T5), the Chrome section's
-- sample tab click (T6) and the "just saved" save box saving again. The library windows the addon configures, opened through its own seams:
-- the debug console (first open and re-open) and the skin picker (`/st skin`, a re-open). The settings
-- pages, though the library composes both (no host-built list, maker or custom widget): the landing
-- page's first draw, the General page's first draw, re-show and each tab. The report verbs:
-- `/st widths` (T7), `/st diagnostics`, `/st list` and `/st profile list`. The addon has no test or
-- sim mode (by design, docs/test-sim/2026-12-14/), so there is no mode start. Its one stepped job,
-- the showroom's section build, is the B:stepped check `showroomSectionsStepped` below.
--
-- The audit's over-budget rows land with their fixes (01_AUDIT, the runner has no expected-OVER
-- mark). The showroom's first open (rank 1, F1) is `showroomFirstOpen` on a fresh instance, with the
-- sections the first view does not show built by the stepper after it, `showroomSectionsStepped`
-- (one section a step). Measured before F1, the open built every section: 345 frames, 1101 API
-- calls and 11.0 MB (Retail; 350, 1110 and 11.2 MB under Forever), 15.9-22.4 ms offline.
-- The first-run login (rank 2, F2) is `firstRunPickerEnable`, OnEnable on a fresh profile, which
-- now builds no picker and no showroom, and `firstRunIdlePicker`, the idle job that shows both.
-- Measured before F2, OnEnable built both: 92 frames, 226 API calls, 3.3 MB, 6.7 ms (Retail; 95,
-- 225, 3.4 MB, 8.5 ms under Forever).
-- The skin change (rank 3, F3) is `selectorPick`, a card click through NS.Selector.Pick with the
-- SV write, and `scrollRevealAfterPick`, the culled sections painting as they scroll in; both answer
-- IsVisible the client's way. Measured before F3: selectorPick 881 client calls and 261,706 bytes
-- (both profiles), every section repainted; scrollRevealAfterPick 2 calls and 2,104 bytes, nothing
-- left to paint. reopenPendingRedraw moved from 488 calls and 56,047 bytes to 6 and 16,451: the
-- redraws of sections out of view are owed, not run, in the open's frame.
--
-- The first view is the fixed window's arithmetic since F3 (it read the scroll frame's height, which
-- this mock answers 100 and the client 0 before its first layout): two sections build in the open,
-- so showroomFirstOpen measures more than at F1 (114 frames, not 64) and the stepped rest fewer
-- steps (10, not 11).
--
-- THE CEILINGS: measured 2026-12-20 on both kit profiles, the larger of the two, plus about 2%,
-- rounded up (a byte ceiling never below 200, a count ceiling at least the count plus 1 where it is
-- not 0). A count that has to grow moves its row in the same commit, and the commit says why.
--
-- LibKa0s v1.148.0 (RV-ST, 2026-12-28): the Window tab draws a fourth row, Tool window scale
-- (generalTabWindow 220816 -> 262672 bytes, 33 -> 36 calls, 7 -> 8 widgets), `/st list` prints it
-- (reportList 13147 -> 13700, 20 -> 21 lines), showing the console applies the scale
-- (debugConsoleReopen 788 -> 932) and the library's diagnostics report is about 4.4 KB larger
-- (reportDiagnostics 89529 -> 93923, the same 32 lines).
--
-- The save box samples (LibKa0s v1.151.1, 2026-12-31): four more boxes in the first view's Controls
-- section, so showroomFirstOpen (about 3.78 -> 4.55 MB, 250 -> 411 calls, 118 -> 138 frames),
-- firstRunIdlePicker, which opens it too, and selectorPick (178144 -> 187920 bytes, 311 -> 391 calls)
-- grow by them. debugConsoleFirstOpen reads 422983 for 403143: a Lua table that holds every painted
-- frame doubles inside that call instead of before it (four plain edit boxes in their place give the
-- same step, eight do not). saveBoxGreenAgain is new.
--
-- The four samples of 2026-12-31 (the figure box in Panels, two folded title bars and the addon-block
-- tooltip's button in Overlays, the text colors in Values) are below the first view, so they show in the
-- stepped build (showroomSectionsStepped 7.70 -> 8.52 MB, 917 -> 1018 calls, 243 -> 268 frames), in the
-- pick (selectorPick 187920 -> 194584 bytes, 391 -> 429 calls) and in Overlays' paint as it scrolls in
-- (scrollRevealAfterPick 69251 -> 74155 bytes, 96 -> 108 calls).
local BUDGET_CEIL = {
    showroomReopen             = { bytes = 200, api = 0, frames = 0, widgets = 0 },
    reopenPendingRedraw        = { bytes = 16800, api = 7, frames = 0, widgets = 0 },
    foldDown                   = { bytes = 1600, api = 0, frames = 0, widgets = 0 },
    foldUp                     = { bytes = 2300, api = 0, frames = 0, widgets = 0 },
    masterScale                = { bytes = 200, api = 0, frames = 0, widgets = 0 },
    masterAlpha                = { bytes = 200, api = 0, frames = 0, widgets = 0 },
    scrollWheel                = { bytes = 200, api = 0, frames = 0, widgets = 0 },
    saveBoxGreenAgain          = { bytes = 36300, api = 43, frames = 0, widgets = 0 },
    sampleTabClick             = { bytes = 20200, api = 14, frames = 2, widgets = 0 },
    debugConsoleFirstOpen      = { bytes = 431500, api = 58, frames = 18, widgets = 0 },
    debugConsoleReopen         = { bytes = 960, api = 0, frames = 0, widgets = 0 },
    skinPickerReopen           = { bytes = 359700, api = 32, frames = 0, widgets = 6 },
    landingPageFirstOpen       = { bytes = 712500, api = 147, frames = 0, widgets = 25 },
    generalPageFirstOpen       = { bytes = 1133100, api = 78, frames = 9, widgets = 18 },
    generalPageReshow          = { bytes = 1600, api = 10, frames = 0, widgets = 0 },
    generalTabMastercontrols   = { bytes = 545700, api = 53, frames = 0, widgets = 16 },
    generalTabWindow           = { bytes = 268000, api = 37, frames = 0, widgets = 9 },
    generalTabSkin             = { bytes = 1682400, api = 172, frames = 2, widgets = 49 },
    generalTabKeybindings      = { bytes = 369000, api = 58, frames = 2, widgets = 9 },
    reportWidths               = { bytes = 23200, api = 13, frames = 0, widgets = 0, lines = 11 },
    -- PL-R-LibKa0sSkinTester TIMING: +1 line (the timing section), +2 calls and about +10.7 KB, and
    -- the long-frame watch's one frame, made the first time the report turns logging on.
    reportDiagnostics          = { bytes = 95900, api = 45, frames = 1, widgets = 0, lines = 34 },
    reportList                 = { bytes = 14000, api = 22, frames = 0, widgets = 0, lines = 22 },
    reportProfileList          = { bytes = 7000, api = 6, frames = 0, widgets = 0, lines = 5 },
    showroomFirstOpen          = { bytes = 4637100, api = 420, frames = 141, widgets = 4 },
    showroomSectionsStepped    = { bytes = 8689300, api = 1039, frames = 274, widgets = 3, steps = 10 },
    firstRunPickerEnable       = { bytes = 194400, api = 23, frames = 10, widgets = 0 },
    firstRunIdlePicker         = { bytes = 5857300, api = 498, frames = 162, widgets = 9 },
    selectorPick               = { bytes = 198500, api = 438, frames = 0, widgets = 0 },
    scrollRevealAfterPick      = { bytes = 75700, api = 111, frames = 0, widgets = 0 },
}

local PB = dofile("tests/_kit/perf_budget.lua")
local budgetOver
do
    countingEnabled(false)
    mock.fireCTimers()

    local D = NS.DebugLog
    -- Report lines: every line a `D:Report` body writes (`/st widths`, `/st profile list`).
    local reportLines = 0
    do
        local real = D.Report
        D.Report = function(self, cat, title, fn, ...)
            return real(self, cat, title, function(out, ...)
                return fn(function(line, ...) reportLines = reportLines + 1; return out(line, ...) end, ...)
            end, ...)
        end
    end
    -- Chat lines: the schema CLI prints to the Lua global `print`, which the mock records.
    local function chatLines() return #mock.prints end

    local api = PB.countCalls(mock)
    local B = PB.new{ counters = {
        api     = api.count,
        frames  = function() return #mock.frames end,
        widgets = function() return #mock.aceWidgets end,
    } }
    local function spec(name, t)
        t = t or {}
        t.ceilings = BUDGET_CEIL[name]
        return t
    end
    local function slash(line) NS.SlashHandler(line) end
    local R = NS.Showroom
    local f = mock.frames["LibKa0sSkinTesterShowroom"]

    -- ── the showroom ──
    R.Hide()
    B:frame("showroomReopen", function() R.Show() end,
        spec("showroomReopen", { iters = 20, setup = function() R.Hide() end }))

    -- T2: a skin change while hidden leaves the redraw pending; the open runs it before drawing.
    do
        local flip = 0
        B:transition("reopenPendingRedraw", function() R.Show() end, spec("reopenPendingRedraw", {
            iters = 10,
            setup = function()
                R.Hide()
                flip = flip + 1
                NS.ApplySkinChoice("ka0s", SKINS[flip % 2 + 1])
            end,
        }))
        R.Hide()
        NS.ApplySkinChoice("ka0s", "ka0s")
        R.Show()
    end

    -- T3: the minimize mark's write (`minimized` through the schema runtime), each way.
    local S = NS.SchemaRuntime
    B:transition("foldDown", function() S.Set("minimized", true) end,
        spec("foldDown", { iters = 20, setup = function() S.Set("minimized", false) end }))
    B:transition("foldUp", function() S.Set("minimized", false) end,
        spec("foldUp", { iters = 20, setup = function() S.Set("minimized", true) end }))
    S.Set("minimized", false)

    -- T4: the Master scale and opacity rows' reapply, one slider step each.
    do
        local i = 0
        B:frame("masterScale", function()
            i = i + 1
            p.scale = 0.8 + ((i % 40) / 100)
            R.ApplyWindowSettings()
        end, spec("masterScale", { iters = 50 }))
        B:frame("masterAlpha", function()
            i = i + 1
            p.alpha = 0.6 + ((i % 40) / 100)
            R.ApplyWindowSettings()
        end, spec("masterAlpha", { iters = 50 }))
        p.scale, p.alpha = 1, 1
        R.ApplyWindowSettings()
    end

    -- T5: one wheel notch over the sections, down then up.
    do
        local wheel = f.scroll:GetScript("OnMouseWheel")
        local dir = 1
        B:frame("scrollWheel", function() dir = -dir; wheel(f.scroll, dir) end,
            spec("scrollWheel", { iters = 50 }))
    end

    -- The "just saved" save box sample saving again as its two seconds end (THE SAVE BOX,
    -- modules/ShowroomControls.lua): the one thing an open showroom does by itself. The mock answers
    -- HasFocus with the frame, so the client's false is said here.
    do
        local box = R.Section("controls").saveBoxes.justSaved
        rawset(box, "HasFocus", function() return false end)
        box.__fire("OnShow")
        B:frame("saveBoxGreenAgain", function() mock.fireCTimers() end,
            spec("saveBoxGreenAgain", { iters = 20 }))
        rawset(box, "HasFocus", nil)
        mock.fireCTimers()
    end

    -- T6: the Chrome section's sample tabs, a click from the first to the third.
    do
        local tabs = R.Section("chrome").tabs
        local click = function(t) t:GetScript("OnClick")(t, "LeftButton") end
        B:transition("sampleTabClick", function() click(tabs[3]) end,
            spec("sampleTabClick", { iters = 20, setup = function() click(tabs[1]) end }))
        click(tabs[1])
    end
    R.Hide()

    -- ── the showroom's first open, on a fresh instance each iteration (F1) ──
    -- A fresh addon (tests/loader.lua) through OnInitialize and OnEnable on a profile that has seen
    -- the first-run picker, with a C_Timer.NewTimer queue installed so LibKa0s-Stepper-1.0 can arm:
    -- the open builds the first view's sections and the stepper the rest, one a frame. Its own mock
    -- carries its own API counter; the run's counters are swapped for that instance's.
    local cur = {}
    local function fresh(seen)
        if cur.api then cur.api.restore() end
        local NS2, _, m2 = loadAddon({})
        NS2.addon:OnInitialize()
        if seen then NS2.addon.db.profile.skin.pickerSeen = true end
        local queue = {}
        m2.C_Timer.NewTimer = function(_, fn)
            local t = { fn = fn }
            t.Cancel = function() t.off = true end
            queue[#queue + 1] = t
            return t
        end
        cur = { NS = NS2, mock = m2, api = PB.countCalls(m2) }
        cur.frame = function()
            local due = queue
            queue = {}
            for _, t in ipairs(due) do if not t.off then t.fn() end end
        end
        return NS2
    end
    local freshCounters = {
        api     = function() return cur.api and cur.api.count() or 0 end,
        frames  = function() return cur.mock and #cur.mock.frames or 0 end,
        widgets = function() return cur.mock and #cur.mock.aceWidgets or 0 end,
    }
    local function pendingNow() return tonumber(cur.NS.Showroom.Snapshot().pending) or 0 end
    B:open("showroomFirstOpen", function() cur.NS.Showroom.Show() end, spec("showroomFirstOpen", {
        iters = 3, counters = freshCounters,
        setup = function() fresh(true).addon:OnEnable() end,
    }))
    B:stepped("showroomSectionsStepped", function()
        cur.frame()
        return pendingNow() == 0
    end, spec("showroomSectionsStepped", { counters = freshCounters, start = function()
        fresh(true).addon:OnEnable()
        cur.NS.Showroom.Show()
    end }))

    -- ── the first-run login (F2): OnEnable on a fresh profile, then the idle moment ──
    -- OnEnable must leave the picker and the showroom to LibKa0s-Stepper-1.0's idle queue, so the
    -- login frame builds neither; the idle job then shows the picker, whose preview opens the
    -- showroom (its first view; the stepper builds the rest after it).
    B:frame("firstRunPickerEnable", function() cur.NS.addon:OnEnable() end,
        spec("firstRunPickerEnable", { iters = 3, counters = freshCounters,
            setup = function() fresh(false) end }))
    B:open("firstRunIdlePicker", function()
        local St = cur.mock.LibStub("LibKa0s-Stepper-1.0", true)
        if St and cur.NS.PICKER_IDLE_KEY then St.RunIdle(cur.NS.PICKER_IDLE_KEY) end
    end, spec("firstRunIdlePicker", { iters = 3, counters = freshCounters,
        setup = function() fresh(false).addon:OnEnable() end }))
    if cur.api then cur.api.restore() end

    -- ── the skin change (F3): the selector's click path, with the client's visibility ──
    -- The mock's IsVisible answers a frame's own flag; the client's answers false under any hidden
    -- ancestor, and LibKa0s-Skin-1.0 minor 20 repaints only visible frames. These checks answer it
    -- the client's way (faithfulVisible), so the cull's hidden section holders count: a click
    -- through NS.Selector.Pick (the SV write included) repaints the sections in the view, and a
    -- section scrolled into view afterwards paints once (Skin:PaintPending, the work the library's
    -- show watcher does in the client; the mock fires no child's OnShow).
    do
        local Skin = mock.LibStub("LibKa0s-Skin-1.0")
        local scroll = f.scroll
        local realScroll, realRange = scroll.GetVerticalScroll, scroll.GetVerticalScrollRange
        local function scrollTo(y)
            scroll.GetVerticalScroll = function() return y end
            scroll.GetVerticalScrollRange = function() return f.content:GetHeight() end
            scroll:GetScript("OnVerticalScroll")(scroll, y)
        end
        R.Show()
        faithfulVisible(mock, true)
        local flip = 0
        B:transition("selectorPick", function()
            flip = flip + 1
            NS.Selector.Pick(SKINS[flip % 2 + 1])
        end, spec("selectorPick", { iters = 20 }))
        B:frame("scrollRevealAfterPick", function()
            scrollTo(f.content:GetHeight())
            Skin:PaintPending("LibKa0sSkinTester")
        end, spec("scrollRevealAfterPick", { iters = 10, setup = function()
            scrollTo(0)
            flip = flip + 1
            NS.Selector.Pick(SKINS[flip % 2 + 1])
        end }))
        scrollTo(0)
        Skin:PaintPending("LibKa0sSkinTester")
        faithfulVisible(mock, false)
        scroll.GetVerticalScroll, scroll.GetVerticalScrollRange = realScroll, realRange
        NS.Selector.Pick("ka0s")
        R.Hide()
    end

    -- ── the library windows this addon configures ──
    B:open("debugConsoleFirstOpen", function() D:Show() end, spec("debugConsoleFirstOpen"))
    D:Hide()
    B:frame("debugConsoleReopen", function() D:Show() end,
        spec("debugConsoleReopen", { iters = 10, setup = function() D:Hide() end }))
    D:Hide()

    -- `/st skin`: the picker, whose preview opens the (built) showroom; taken down by the addon's
    -- own seam, which marks nothing seen and closes the preview it opened. Its first open is not
    -- here: on this harness's fresh profile OnEnable already showed it (the first-run path, rank 2,
    -- which builds the showroom inside OnEnable; it lands with its fix).
    NS.StandDownSkinPicker()
    B:frame("skinPickerReopen", function() NS.RunSkinVerb() end,
        spec("skinPickerReopen", { iters = 10, setup = function() NS.StandDownSkinPicker() end }))
    NS.StandDownSkinPicker()
    R.Hide()
    mock.fireCTimers()

    -- ── the settings pages ──
    -- Opened the way the client does (tests/test_panel.lua): Show, which fires OnShow, then the next
    -- frame, where the deferred hop builds. Both beats are timed as one, the worse case.
    local function open(panel) panel:Show(); mock.fireCTimers() end
    local function close(panel) panel:Hide(); mock.fireCTimers() end
    local parent = mock.frames["LibKa0sSkinTesterParentPanel"]
    local general = mock.frames["LibKa0sSkinTesterGeneralPanel"]
    B:open("landingPageFirstOpen", function() open(parent) end, spec("landingPageFirstOpen"))
    close(parent)
    B:open("generalPageFirstOpen", function() open(general) end, spec("generalPageFirstOpen"))
    close(general)
    B:repaint("generalPageReshow", function() open(general) end,
        spec("generalPageReshow", { iters = 10, setup = function() close(general) end }))
    do
        -- The strip's buttons live in mock.frames (the library builds them with CreateFrame); a
        -- click rebuilds the strip, so the last match is the live one.
        local function tabButton(label)
            local found
            for _, fr in ipairs(mock.frames) do
                if fr.__kind == "Button" and fr.__text == label then found = fr end
            end
            return found
        end
        local function click(label) tabButton(label).__fire("OnClick") end
        local LABELS = { "Master controls", "Window", "Skin", "Keybindings" }
        for i, label in ipairs(LABELS) do
            local from = LABELS[i == 1 and 2 or 1]
            local name = "generalTab" .. label:gsub("%W", "")
            B:transition(name, function() click(label) end,
                spec(name, { iters = 10, setup = function() click(from) end }))
        end
        click("Master controls")
    end
    close(general)

    -- ── report verbs ──
    -- Each into an emptied console, so every iteration writes the same report.
    B:frame("reportWidths", function() NS.Fonts.PrintWidths() end, spec("reportWidths", {
        iters = 10, setup = function() D:Clear() end,
        counters = { lines = function() return reportLines end } }))
    local diagLines = 0
    B:frame("reportDiagnostics", function()
        diagLines = diagLines + (tonumber(D:RunDiagnostics()) or 0)
    end, spec("reportDiagnostics", { iters = 10, setup = function() D:Clear() end,
        counters = { lines = function() return diagLines end } }))
    B:frame("reportList", function() slash("list") end, spec("reportList", { iters = 10,
        counters = { lines = chatLines } }))
    B:frame("reportProfileList", function() slash("profile list") end, spec("reportProfileList", {
        iters = 10, setup = function() D:Clear() end,
        counters = { lines = function() return reportLines + chatLines() end } }))
    D:Hide()

    api.restore()
    budgetOver = B:finish(true)
end

-- ── report ──────────────────────────────────────────────────────────────────────────────────

print(("Ka0s Skin Tester \226\128\148 offline perf  (v%s, label '%s')"):format(
    tostring(NS.addon.VERSION or "?"), opts.label))
print()
-- Five columns, exactly: tests/_kit/run-automated-tests.sh counts scenarios structurally as the
-- five-field rows under this header, so a sixth column makes every row invisible to it.
print(("%-20s %8s %11s %9s %11s"):format("scenario", "iters", "ms/iter", "api/iter", "bytes/iter"))
for _, r in ipairs(results) do
    print(("%-20s %8d %11.5f %9.1f %11.1f"):format(
        r.name, r.iterations, r.msPerIter, r.apiPerIter, r.bytesPerIter))
end
print()
print("timings are for orientation only \226\128\148 compare scenarios within a run, never across machines")
if #failures > 0 then
    print()
    print(("%d assertion%s FAILED:"):format(#failures, #failures == 1 and "" or "s"))
    for _, f in ipairs(failures) do print("  - " .. f) end
end

-- ── the record ──────────────────────────────────────────────────────────────────────────────

if opts.out then
    local buckets = {}
    for _, r in ipairs(results) do
        buckets[r.name] = { calls = r.iterations, totalMs = r.totalMs, maxMs = r.msPerIter,
                            apiPerIter = r.apiPerIter, bytesPerIter = r.bytesPerIter }
    end
    local fh, err = io.open(opts.out, "w")
    if not fh then
        io.stderr:write("cannot write " .. opts.out .. ": " .. tostring(err) .. "\n")
        os.exit(2)
    end
    fh:write(NS.Perf.EncodeJSON({
        schema = 1, addon = "LibKa0sSkinTester", source = "offline",
        version = tostring(NS.addon.VERSION or "?"), interface = 0, timestamp = os.time(),
        label = opts.label, buckets = buckets, failures = failures,
    }), "\n")
    fh:close()
    print("wrote " .. opts.out)
end

local _ = Kit   -- the kit is loaded for parity with the suite's environment, not called here

os.exit((#failures == 0 and budgetOver == 0) and 0 or 1)
