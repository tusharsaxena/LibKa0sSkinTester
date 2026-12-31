-- tests/test_debug_skin.lua — what the debug trace and the report say about the skin chosen, the skin
-- picker, the commands and the settings writes (debug-logging-§8, §10, §14), row by row of
-- docs/debug-coverage/2026-12-30/03_FIX_LIST.md: DC-3 (chosen and not worn, with the reason), DC-6 (the
-- picker), DC-8 (/st owned by another addon, two refusals) and DC-9 (an empty font or texture).

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local NO_EUI = "EllesmereUI and its Blizzard Skin module are not loaded"

--- What the console gained while `fn` ran, as "[Tag] message" lines.
local function traced(NS, fn)
    local buf = NS.DebugLog.buffer
    local before, out = #buf, {}
    fn()
    for i = before + 1, #buf do out[#out + 1] = (buf[i]:gsub("^.- | ", "")) end
    return out
end

--- The lines of `tag` among `lines`, joined, so a case can state the whole of them.
local function of(lines, tag)
    local out = {}
    for _, l in ipairs(lines) do if l:find("[" .. tag .. "]", 1, true) == 1 then out[#out + 1] = l end end
    return table.concat(out, "\n")
end

local function skinLines(NS, fn) return of(traced(NS, fn), "Skin") end

local function report(NS) return of(traced(NS, function() NS.addon:OnSlashCommand("diagnostics") end), "Diag") end

local function logging(opts)
    local NS, _, mock = T.enableSeen(opts)
    NS.State.debug = true
    return NS, mock
end

-- ── DC-3: chosen and not worn ────────────────────────────────────────────────────────────────

test("debug: EllesmereUI chosen and not painting names what is missing, once (DC-3)", function()
    -- red under: PickSource's "source eui changed=true" alone, which reads like a success.
    local NS = logging()
    assertEqual(skinLines(NS, function() NS.Selector.PickSource("eui") end),
        "[Skin] EllesmereUI chosen, still wearing Ka0s Default: " .. NO_EUI)
    assertEqual(skinLines(NS, function() for _ = 1, 100 do NS.ApplySkinChoice() end end), "",
        "a hundred more passes add nothing")
    assertEqual(skinLines(NS, function() NS.Selector.PickSource("ka0s") end), "")
    assertTrue(skinLines(NS, function() NS.Selector.PickSource("eui") end) ~= "", "chosen again, said again")
end)

test("debug: the report says why EllesmereUI does not paint, and only under that source (DC-3)", function()
    -- red under: the report's applied=eui:ka0s with nothing beside it.
    local NS = T.enableSeen()
    assertTrue(report(NS):find("EllesmereUI:", 1, true) == nil, "no line under the Ka0s source")
    NS.Selector.PickSource("eui")
    assertTrue(report(NS):find("EllesmereUI: painting=no, " .. NO_EUI, 1, true) ~= nil, report(NS))
end)

test("debug: the report asks for no reload while EllesmereUI has painted (DC-3)", function()
    -- red under: a status read after the paint, which asks for a reload when its gate has closed.
    local NS, _, mock = T.enableSeen()
    NS.Selector.PickSource("eui")
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    Skin.euiPainted.LibKa0sSkinTester = true   -- painted, and its gate closed: no EllesmereUI here
    local lines = report(NS)
    assertTrue(lines:find("EllesmereUI: painting=no", 1, true) == nil, "it painted")
    assertEqual(Skin:PendingReload("LibKa0sSkinTester"), false, "the report asked for nothing")
end)

test("debug: a stored skin no library carries names the skin worn instead (DC-3)", function()
    -- red under: the silent fallback in NS.ApplySkinChoice.
    local NS = logging{ clientDefault = true }
    local stored = NS.addon.db.profile.skin
    local worn = NS.DEFAULT_SKIN == "forever" and "WoW Forever" or "Ka0s Default"
    stored.skin = "gone"
    assertEqual(skinLines(NS, function() for _ = 1, 100 do NS.ApplySkinChoice() end end),
        "[Skin] stored skin 'gone' is unknown: " .. worn .. " is worn")
    assertEqual(skinLines(NS, function() NS.Selector.Pick("obsidian") end), "", "repaired, nothing to say")
end)

test("debug: a font or texture that is not installed is named, in the log and the report (DC-3)", function()
    -- red under: Skin:SetOverride keeping a key LibSharedMedia lacks, which falls back unsaid.
    local NS, mock = logging()
    mock.__libs["LibSharedMedia-3.0"] = {   -- the mock ships none: one that holds a single font
        Fetch = function(_, kind, key) return kind == "font" and key == "Ka0s Ubuntu" and "ubuntu.ttf" or nil end,
    }
    local Set = NS.SchemaRuntime.Set
    assertTrue(report(NS):find("not installed", 1, true) == nil, "nothing to report by default")
    assertEqual(skinLines(NS, function() NS.ApplySkinMedia("Gone Font", nil) end),
        "[Skin] font 'Gone Font' is not installed: the skin's own is drawn")
    assertEqual(skinLines(NS, function() NS.ApplySkinMedia(nil, "Gone Bar") end),
        "[Skin] texture 'Gone Bar' is not installed: the skin's own is drawn")
    assertTrue(report(NS):find("not installed: font Gone Font, texture Gone Bar", 1, true) ~= nil, report(NS))
    assertEqual(skinLines(NS, function() Set("skin.font", "Ka0s Ubuntu") end), "", "a shipped font is no news")
end)

test("debug: a skin change that waits for a reload says so (DC-3)", function()
    -- red under: the chat line alone.
    local NS, mock = logging()
    local Skin = mock.LibStub("LibKa0s-Skin-1.0")
    NS.Selector.PickSource("eui")
    Skin.euiPainted.LibKa0sSkinTester = true
    assertEqual(skinLines(NS, function() NS.Selector.PickSource("ka0s") end),
        "[Skin] reload needed to finish changing the skin")
end)

test("debug: the library's own skin lines reach the log, held until logging is on (DC-3)", function()
    -- red under: RegisterOwner without `log`, where EllesmereUI's broken paint is said nowhere.
    local NS, _, mock = T.enableSeen()
    local owner = mock.LibStub("LibKa0s-Skin-1.0").owners.LibKa0sSkinTester
    owner.log("a line of the library's")
    assertEqual(skinLines(NS, function() NS.addon:OnSlashCommand("debug on") end),
        "[Skin] a line of the library's")
end)

test("debug off: the skin's checks read nothing and build nothing (DC-3)", function()
    -- red under: the checks run before the flag is asked.
    local NS, _, mock = T.enableSeen()
    local Skin, reads = mock.LibStub("LibKa0s-Skin-1.0"), 0
    local real = Skin.GetEUIStatus
    Skin.GetEUIStatus = function(...) reads = reads + 1; return real(...) end
    assertEqual(#traced(NS, function()
        NS.ApplySkinChoice("eui", nil)
        NS.ApplySkinMedia("Gone Font", nil)
    end), 0)
    Skin.GetEUIStatus = real
    assertEqual(reads, 0)
end)

-- ── DC-6: the skin picker ────────────────────────────────────────────────────────────────────

--- An unseen profile, booted and logging, with the library's picker replaced by a recorder that
--- answers `win, why`.
local function unseen(win, why)
    local NS, _, mock = T.bootAddon()
    local H = NS.addon.Settings.Helpers
    H.SkinPicker = function() return win, why end
    H.SkinVerb = function() return win, why end
    H.HideSkinPicker = function() end
    NS.State.debug = true
    return NS, mock
end

test("debug: the picker says it was shown, by which route, and that the addon took it down (DC-6)", function()
    -- red under: a log that opens on [Showroom] built with nothing to say what opened it.
    local NS = unseen({})
    assertEqual(skinLines(NS, function() NS.MaybeShowSkinPicker() end), "[Skin] picker shown (first run)")
    assertEqual(skinLines(NS, function() NS.StandDownSkinPicker() end), "[Skin] picker taken down by the addon")
    assertEqual(skinLines(NS, function() NS.StandDownSkinPicker() end), "", "nothing up, nothing said")
    assertEqual(skinLines(NS, function() NS.RunSkinVerb() end), "[Skin] picker shown (/st skin)")
end)

test("debug: a picker that does not show says why (DC-6)", function()
    -- red under: MaybeShowSkinPicker's silent returns.
    local NS, mock = unseen({})
    mock.combat = true
    assertEqual(skinLines(NS, function() NS.MaybeShowSkinPicker() end), "[Skin] picker not shown: in combat")
    mock.combat = false
    NS.Lifecycle:Hold(NS.HOLD_PERF)
    assertEqual(skinLines(NS, function() NS.MaybeShowSkinPicker() end),
        "[Skin] picker not shown: a performance capture is running")
    assertEqual(skinLines(NS, function() NS.RunSkinVerb() end),
        "[Skin] picker not shown: a performance capture is running")
    NS.Lifecycle:Release(NS.HOLD_PERF)
    NS.addon.db.profile.skin.pickerSeen = true
    assertEqual(#traced(NS, function() NS.MaybeShowSkinPicker() end), 0, "a profile that has seen it writes none")
end)

test("debug: a picker behind another addon's says it is queued, and that it was taken out (DC-6)", function()
    local NS = unseen(nil, "queued")
    assertEqual(skinLines(NS, function() NS.MaybeShowSkinPicker() end),
        "[Skin] picker queued behind another addon's")
    assertEqual(skinLines(NS, function() NS.StandDownSkinPicker() end), "[Skin] picker taken down by the addon")
end)

test("debug: the player's own close is not the addon's (DC-6)", function()
    -- red under: a "taken down" line after a close the [Set] line already tells.
    local NS, _, mock = T.enableAddon()
    NS.State.debug = true
    local up
    for name, f in pairs(mock.frames) do
        if type(name) == "string" and name:find("^LibKa0sSkinPicker") then up = f end
    end
    up.close:GetScript("OnClick")(up.close)
    assertEqual(skinLines(NS, function() NS.StandDownSkinPicker() end), "")
end)

-- ── DC-8: commands ───────────────────────────────────────────────────────────────────────────

test("debug: /st owned by another addon is held for the log and named in the report (DC-8)", function()
    -- red under: the chat line at login alone.
    local NS, _, mock = T.bootAddon()
    mock.SlashCmdList.ACECONSOLE_ST = function() end
    NS.addon:OnEnable()
    local lines = of(traced(NS, function() NS.addon:OnSlashCommand("debug on") end), "Cmd")
    assertEqual(lines, "[Cmd] /st belongs to another addon: answering to /skintester only")
    assertTrue(report(NS):find("slash: /st taken=yes", 1, true) ~= nil)
    local clean = T.enableSeen()
    assertTrue(report(clean):find("slash:", 1, true) == nil, "no line while /st is this addon's")
end)

test("debug: a bare /st reset and a client with no settings page name their refusal (DC-8)", function()
    -- red under: two refusals of the addon's own, in chat only.
    local NS = logging()
    assertEqual(table.concat(traced(NS, function() NS.addon:OnSlashCommand("reset") end), "\n"),
        "[Cmd] refused reset: no path")
    NS.addon.Settings.Helpers.OpenOptionsPanel = nil
    assertEqual(table.concat(traced(NS, function() NS.addon:OpenSettings() end), "\n"),
        "[Cfg] open refused: no settings page")
end)

-- ── DC-9: an empty value ─────────────────────────────────────────────────────────────────────

test("debug: a font or texture set back to the skin's own reads in words (DC-9)", function()
    -- red under: "[Set] skin.font = " and nothing after it.
    local NS = logging()
    local Set = NS.SchemaRuntime.Set
    local function set(path, v) return of(traced(NS, function() Set(path, v) end), "Set") end
    assertEqual(set("skin.font", "Ka0s Ubuntu"), "[Set] skin.font = Ka0s Ubuntu")
    assertEqual(set("skin.font", ""), "[Set] skin.font = (the skin's own)")
    assertEqual(set("skin.texture", ""), "[Set] skin.texture = (the skin's own)")
    assertEqual(set("scale", 1.5), "[Set] scale = 1.5")
end)
