#!/usr/bin/env lua
-- tests/run.lua
--
-- Headless test runner for Ka0s Skin Tester, on the shared LibKa0s test kit (testing-§1).
-- Everything generic — the case registry, the assertions, the runner, the `--list` inventory
-- renderer, the sandboxed source loader and the TOC reader — comes from tests/_kit/ and is never
-- edited here. What stays is what is genuinely this addon's: the instance factory
-- (tests/loader.lua), the mock extender (tests/wow_mock.lua), the three lifecycle factories below,
-- the surface source tests/test_surface_parity.lua resolves its live half through, and the ordered
-- suite list.
--
-- Run from the repo root:
--   lua tests/run.lua          -- run all suites (non-zero exit on failure)
--   lua tests/run.lua --list   -- print docs/test-cases.md's body; run nothing

local Kit  = dofile("tests/_kit/framework.lua")
local mock = dofile("tests/wow_mock.lua")

local root      = "."
local loadAddon = dofile("tests/loader.lua")(root, mock)

-- Build a fresh addon (fresh env + mock + NS) for a single test. Returns (NS, env, mock) — `env`
-- and `mock` are the same table. Fresh per call so file-local state (the lazily-built
-- showroom, the escape-list flag) never leaks across cases.
local function newAddon(opts)
    return loadAddon(opts)
end

-- Fresh addon that has also run OnInitialize (db built, migrations run).
-- THE SUITE'S BASELINE IS KA0S DEFAULT ON BOTH KIT PROFILES. Under forever the client's default skin
-- is WoW Forever (LibKa0s v1.94.0, Skin minor 18; skinning-§2), and the showroom's cases pin Ka0s
-- Default's values, so a boot whose profile stores no skin of its own wears Ka0s Default by name, as
-- a Forever player who picked it would. `opts.clientDefault` keeps the client's default instead: the
-- cases that pin what a fresh Forever profile wears (tests/test_skin_default.lua) boot with it. The
-- profile here is always fresh (the loader wipes the SavedVariables); a case that seeds one calls
-- OnInitialize itself and never comes through this boot.
local function bootAddon(opts)
    local NS, env, m = newAddon(opts)
    NS.addon:OnInitialize()
    local skin = NS.addon.db and NS.addon.db.profile and NS.addon.db.profile.skin
    if not (opts and opts.clientDefault) and type(skin) == "table" and NS.DEFAULT_SKIN ~= "ka0s" then
        skin.skin = "ka0s"
        if NS.ApplySkinChoice then NS.ApplySkinChoice() end
    end
    return NS, env, m
end

-- Fresh addon that has run the FULL in-game lifecycle: OnInitialize (ADDON_LOADED) then OnEnable
-- (PLAYER_LOGIN). OnEnable is what registers the events and the Settings canvas category, so suites
-- that exercise the panel or the event wiring start here rather than calling Settings.Register by
-- hand — that way the test drives the same entry point the client does.
--
-- Then the idle moment (PL-R-LibKa0sSkinTester F2): OnEnable queues the first-run skin picker on
-- LibKa0s-Stepper-1.0's idle queue rather than showing it in the login frame, and this runs that job
-- the way the client does a few seconds after PLAYER_ENTERING_WORLD. A case about the login frame
-- itself (tests/test_skin_picker.lua's "picker idle" cases) boots and calls OnEnable by hand.
local function idleMoment(NS, m)
    local St = m.LibStub and m.LibStub("LibKa0s-Stepper-1.0", true)
    if St and NS.PICKER_IDLE_KEY then St.RunIdle(NS.PICKER_IDLE_KEY) end
end

local function enableAddon(opts)
    local NS, env, m = bootAddon(opts)
    NS.addon:OnEnable()
    idleMoment(NS, m)
    return NS, env, m
end

-- The full lifecycle for a returning player: the profile has closed the first-run skin picker, so
-- OnEnable shows none. Since R6-PV a first-run picker opens the showroom with it (spec.preview,
-- window mode), so a case about the showroom, the launcher or the panel that expects a closed,
-- unbuilt window at login starts here rather than on a fresh profile.
local function enableSeen(opts)
    local NS, env, m = bootAddon(opts)
    NS.addon.db.profile.skin.pickerSeen = true
    NS.addon:OnEnable()
    idleMoment(NS, m)
    return NS, env, m
end

-- Where Kit.assertSurfaceParity's by-name form looks the LIVE half up (kit 15, vendored by M4-01).
--
-- Registered explicitly, and the explicitness is doing two jobs at once. `Kit.expose` auto-wires a
-- LibStub off the exposed table for a repo whose stubs mirror LIBRARY TABLES; this runner exposes
-- factories rather than a built addon, so nothing is auto-wired and every by-name case in
-- tests/test_surface_parity.lua fails outright with "no surface source is registered" — which is
-- the kit's deliberate bargain, an unresolvable name reddens rather than silently passing. And even
-- if a LibStub were reachable it would be the wrong answer: five of this addon's
-- library-backed stubs mirror an INSTANCE — what `lib:New(descriptor)` returned — and
-- "LibKa0s-Options-1.0" resolves to the four-member library table (LAYOUT, New,
-- PatchAlwaysShowScrollbar, STRINGS), not to the surface settings/Panel.lua calls.
--
-- ONE extra addon load, at runner start, used for nothing but reading member names off. It is not
-- handed to any case and no case mutates it, so the per-case isolation the factories above exist
-- for is untouched — and it is why this file's live half carries no test seams stamped on by a
-- suite that ran earlier.
--
-- Set BEFORE Kit.expose, which is what makes it stick: expose registers a source only when none is
-- registered yet, precisely so a runner like this one keeps its own.
local surfaceNS, surfaceMock = loadAddon()
Kit.setSurfaceSource{
    ["LibKa0s-DebugLog-1.0"] = surfaceNS.DebugLog,
    ["LibKa0s-Slash-1.0"]    = surfaceNS.SlashCommands,
    ["LibKa0s-Options-1.0"]  = surfaceNS.addon.Settings.Helpers,
    -- Two more INSTANCES, for the same reason as the first three: core/LauncherSetup.lua and
    -- core/LifecycleSetup.lua each publish what `lib:New(descriptor)` returned, and their stubs
    -- mirror that instance, not the library table.
    ["LibKa0s-Launcher-1.0"]  = surfaceNS.Launcher,
    ["LibKa0s-Lifecycle-1.0"] = surfaceNS.Lifecycle,
    -- One library table: settings/SchemaSetup.lua's HostSchemaStub stands in
    -- for the LIBRARY (its SplitPath / Read / Write / SameValue / New), so the by-name parity case
    -- compares it against what LibStub answers. The instance-vs-stub pair is the kit's two-table
    -- form and needs no row here (LibKa0s docs/api/Schema/version-2-docs.md, "Pinning it").
    ["LibKa0s-Schema-1.0"]   = surfaceMock.LibStub("LibKa0s-Schema-1.0", true),
}

-- The shared table every suite reaches through `_G.SKINTESTER_TEST`. Kit.expose merges `test` and
-- the kit assertions in beside this repo's own keys, so no suite file changed when the harness
-- moved onto the kit.
--
-- `LibStub` is the surface load's, handed over so Kit.expose records it as
-- `assertLibraryConstant`'s fallback. The surface map above answers INSTANCES, and a lib-level
-- constant such as LibKa0s-Slash-1.0's DISABLED_LINE_FORMAT is not on an instance; without the
-- fallback the by-name read reddens with "carries no member". The source map is already set, so
-- expose leaves it alone.
_G.SKINTESTER_TEST = Kit.expose{
    newAddon    = newAddon,
    bootAddon   = bootAddon,
    enableAddon = enableAddon,
    enableSeen  = enableSeen,
    idleMoment  = idleMoment,
    loadAddon   = loadAddon,
    root        = root,
    LibStub     = surfaceMock.LibStub,
    -- The secret-value simulator (kit revision 38): a case that reads secrets installs the global
    -- `issecretvalue` with this and restores it with the function it returns (WhatGroup WG-01).
    installSecretValue = Kit.installSecretValue,
    isSecret    = Kit.isSecret,
}

-- The diagnostics-dump contract's consumer facts (debug-logging-§14, kit revision 27). The kit case
-- runs its seven cases through THIS addon's own dispatcher, so every case gets a fresh, fully enabled
-- instance from `reset` and the other facts close over whichever instance is current. The stand-down
-- goes through the same write seam the Master controls checkbox and `/st disable` use, so
-- "disabled" here is the real latch, not a flag the dispatcher never reads.
local diagNS
Kit.diagnostics = {
    brand       = "Ka0s Skin Tester",
    dispatch    = function(line) diagNS.addon:OnSlashCommand(line) end,
    console     = function() return diagNS.DebugLog end,
    setDebug    = function(on) diagNS.State.debug = on and true or false end,
    setDisabled = function(off) diagNS.addon.Settings.Helpers.Set("enabled", not off) end,
    reset       = function() diagNS = enableAddon() end,
}

-- The typed-value gate and the skin-switch test (skinning-§1, kit revision 50). The rows name what
-- no kit category takes; a stale one fails. The surfaces are tests/skin_surfaces.lua's, off one
-- opened showroom kept for the suite: the facts need the instance's own library at load, and a
-- surface's frames have to be the ones that library repaints.
Kit.skinValues = {
    rows = {
        { file = "modules/ShowroomPanels.lua", substring = "sel:SetColorTexture(1, 1, 1, 1)",
          why = "the white base S.NavItem tints nav.selected, a blank texture draws no fill",
          -- A kit row category, not the cause id A5 it once borrowed (owner U-6, 2026-11-20).
          category = "white base for tinting" },
        { file = "modules/ShowroomWidgets.lua", substring = "UI-QuestLogTitleHighlight",
          why = "the client's hover art a skin tints through list.hoverArt and never replaces",
          cause = "D9" },
        -- Kit revision 58 reads `return` triples. rgba's fallback answers only a token that is no
        -- color table, and every token it reads (chart.series, bar.bg, sem.*) holds one in every skin.
        { file = "modules/ShowroomTextures.lua", substring = "return 1, 1, 1, 1",
          why = "rgba's fallback for a token that is no color, which no skin's chart.series, bar.bg or sem.* is",
          category = "unreachable default" },
    },
}
Kit.skinSwitch = dofile("tests/skin_surfaces.lua")(enableAddon)

-- Order is load-order-sensitive; keep it stable.
--
-- What holds this list honest is `Kit.assertSuiteInventory` (tests/_kit/framework.lua), which
-- Kit.run calls on `dir` and `suites` BEFORE it loads a single file, in both directions: a name
-- here with no file on disk, and a tests/*.lua on disk with no name here. It is not called from a
-- case anywhere in this repo, and there is no reason to add one — the runner-level call already
-- aborts the run with a non-zero exit, which is strictly earlier and strictly louder than a FAIL
-- line among 545 PASSes. The reason it is worth SAYING is that the pin is invisible: nothing in
-- this file names it, `grep assertSuiteInventory tests/` outside the kit finds nothing, and a
-- reader who concludes the list is unpinned goes and pins it a second time.
--
-- Both directions, seen red (M4-19):
--   delete the "test_util" entry below →
--     `tests/test_util.lua exists but is not declared in the suites list ... it is running zero
--      cases today`
--   rename tests/test_util.lua →
--     `tests/test_util.lua is declared in the suites list (position 6) but is not on disk`
Kit.run{
    dir    = "tests/",
    suites = {
        "test_harness",
        "test_libka0s",
        "test_libka0s_degraded",
        "test_surface_parity",
        "test_mediasetup",
        "test_envsetup",
        "test_util",
        "test_database",
        "test_settings",
        "test_slash",
        "test_selector",
        "test_skin_default",
        "test_showroom",
        "test_showroom_chrome",
        "test_showroom_coverage",
        "test_showroom_savebox",
        "test_showroom_samples",
        "test_showroom_dropdowns",
        "test_showroom_values",
        "test_showroom_textures",
        "test_showroom_owner",
        "test_showroom_fonts",
        "test_showroom_hud",
        "test_showroom_widgets",
        "test_showroom_fold",
        "test_showroom_fade",
        "test_showroom_stepped",
        "test_perf_buckets",
        "test_menu_selected",
        "test_sample_names",
        "test_skin_media",
        "test_skin_outline",
        "test_skin_verb",
        "test_skin_picker",
        "test_skin_picker_preview",
        "test_panel",
        "test_profiles",
        "test_diagnostics",
        "test_launcher",
        "test_launcher_skin_entry",
        "test_keybinds",
        "test_lifecycle",
        "test_debuglog",
        "test_debug_showroom",
        "test_debug_skin",
        "test_library_lines",
        "test_docmap",
        "test_lintconfig",
        "test_doc_structure",
        "test_register",
        "test_disabled",
        "test_vendor_sync",
        -- The kit has shipped one suite of its own since revision 15: the working-tree
        -- line-ending gate, over every path `git ls-files` reports. It lives where the rest
        -- of the kit lives rather than being re-typed into nine repositories, so it is
        -- declared with its own `dir`. Kit.assertSuiteInventory fails the run until it is
        -- declared, so it cannot arrive with a re-vendor and then quietly run nothing.
        { name = "test_eol", dir = "tests/_kit/" },
        -- The US-English prose gate (localization-§5) is the kit's too, since revision 24. It
        -- was declared here as a bare "test_prose", which wired a hand-written copy under
        -- tests/ and left this one loading zero cases; the copy is gone. tests/prose_waivers.lua
        -- waives one word, the library's icon key for the minimize mark, in the files that name it.
        { name = "test_prose", dir = "tests/_kit/" },
        -- The layout-§1 cap gate, new in kit revision 25: every authored .lua file against the
        -- 1500-line cap, held to the census under docs/ARCHITECTURE.md's deviations register.
        -- No Kit.layoutCap opts: the census is in the default hub and nothing here is generated.
        { name = "test_layout_cap", dir = "tests/_kit/" },
        -- The diagnostics-dump contract (debug-logging-§14), new in kit revision 27, runs against
        -- this addon's own dispatcher through Kit.diagnostics, set above.
        { name = "test_diagnostics_contract", dir = "tests/_kit/" },
        -- The sighted complexity shadow (automated-tests-§3), new in kit revision 35: pins the
        -- sanitizer the runner's complexity suite measures through, and the parity check.
        { name = "test_lizard_sighted", dir = "tests/_kit/" },
        -- The typed-value gate and the skin-switch test (skinning-§1), new in kit revision 50: their
        -- facts are Kit.skinValues and Kit.skinSwitch, set above.
        { name = "test_skin_values", dir = "tests/_kit/" },
        { name = "test_skin_switch", dir = "tests/_kit/" },
        { name = "test_client_globals", dir = "tests/_kit/" },
        -- The TOC comment-path gate (toc-file-§5), new in kit revision 68: every path a TOC comment
        -- names must resolve on disk.
        { name = "test_toc_paths", dir = "tests/_kit/" },
        -- The ForeverDB load gate (performance-§14), new in kit revision 77: no addon file calls
        -- LoadAddOn on a ForeverDB package itself; the library's scheduler owns every load.
        { name = "test_foreverdb_loads", dir = "tests/_kit/" },
    },
}
