local addonName, NS = ...
-- modules/Diagnostics.lua — the addon's sections of `/st diagnostics` (debug-logging-§14).
--
-- The library writes everything around these: both markers, its half of the identity header, one
-- pcall per section, the cap and the `truncated` line. This file writes sections only (a buffer,
-- pcall wrapper or marker of its own would be anti-pattern #90).
--
-- READ, NEVER ACT: no hold taken, no window built, no skin changed. The report runs while the addon
-- is stood down and in combat, and leaves both exactly as it found them. `out:add` formats `%s`
-- only, so every argument is a raw value.
--
-- Conventional TOC slot: the DebugLog descriptor reads NS.Diagnostics.Sections at RUN time.

NS.Diagnostics = NS.Diagnostics or {}

local TAG = "Diag"

-- Printed whatever their value: the switches a "the showroom shows nothing" report turns on first.
local ALWAYS = { "enabled", "skin.source", "skin.skin" }

local function stoodDown() return NS.IsStoodDown and NS.IsStoodDown() or false end

local function identity(out)
    local db = NS.addon.db
    local LC = NS.Lifecycle
    out:add(TAG, "schema stored=%s code=%s", db and db.global and db.global.schemaVersion, NS.SCHEMA_VERSION)
    out:add(TAG, "profile=%s", db and db.GetCurrentProfile and db:GetCurrentProfile())
    out:add(TAG, "enabled=%s stoodDown=%s", db and db.profile and db.profile.enabled, stoodDown())
    out:joined(TAG, "holds", LC and LC.Holds and LC:Holds() or {})
    if NS.stTaken then out:add(TAG, "slash: /st taken=yes") end
end

local function settings(out)
    local S = NS.SchemaRuntime
    out:nonDefaults(NS.addon.Settings and NS.addon.Settings.Schema,
        function(row) return S.Get(row.path) end, nil, nil, { always = ALWAYS })
end

-- The skin this addon wears, stored against applied: they differ while a reload is pending, or
-- when the stored key named a skin the library no longer registers.
local function skin(out)
    local lib = LibStub and LibStub("LibKa0s-Skin-1.0", true)
    out:add(TAG, "skin engine=%s", lib and lib.MINOR or "absent")
    if not lib then return end
    local storedSource, storedSkin = NS.SkinChoice()
    local appliedSource, appliedSkin = lib:GetChoice(addonName)
    out:add(TAG, "stored=%s:%s applied=%s:%s", storedSource, storedSkin, appliedSource, appliedSkin)
    out:add(TAG, "owner=%s pendingReload=%s", lib:IsOwner(addonName),
        lib:PendingReload(addonName))
    local why = NS.EUINotPainting()
    if why then out:add(TAG, "EllesmereUI: painting=no, %s", why) end
    local font, texture = NS.SkinMissingMedia()
    if font or texture then
        local gone = {}
        if font then gone[#gone + 1] = "font " .. font end
        if texture then gone[#gone + 1] = "texture " .. texture end
        out:joined(TAG, "not installed:", gone)
    end
    local keys = {}
    for _, def in ipairs(lib:Skins()) do keys[#keys + 1] = def.key end
    out:joined(TAG, "skins", keys)
end

-- What the showroom has built: a read of its own counters, never a build.
local function showroom(out)
    local snap = NS.Showroom and NS.Showroom.Snapshot and NS.Showroom.Snapshot()
    if not snap then
        out:add(TAG, "showroom: not loaded")
        return
    end
    out:add(TAG, "showroom: built=%s shown=%s sections=%s pending=%s primitives=%s",
        snap.built, snap.shown, snap.sections, snap.pending or 0, snap.primitives)
    if #snap.failed > 0 then
        local items = {}
        for i, f in ipairs(snap.failed) do items[i] = f.key .. ": " .. NS.SafeToString(f.err) end
        out:joined(TAG, "failed sections:", items)
    end
end

local function rejected(out)
    out:list(TAG, "rejected events", NS.RejectedEvents or {})
end

--- The sections, in report order.
function NS.Diagnostics.Sections()
    return {
        { "identity", identity },
        { "settings", settings },
        { "skin",     skin },
        { "showroom", showroom },
        -- The timed opens (performance-§13, LibKa0s#149): the showroom's first open, from the debug
        -- console's OpenTimer. The addon has no large load (performance-§14), so no load line.
        { "timing",   function(out) return NS.DebugLog.TimingSection(out) end },
        { "rejected", rejected },
    }
end
