local addonName, NS = ...
-- core/SkinSetup.lua — the LibKa0s-Skin-1.0 seam (skinning-§3): this addon is a skin owner, and the
-- skin it wears is the one the showroom displays.
--
--   NS.Skin                 the owner's facade, Skin:For("LibKa0sSkinTester"): the paint vocabulary
--                           and Token / Color / Resolve / OnLooksChanged. Every sample the showroom
--                           draws is painted through it.
--   NS.SkinChoice()         the stored (source, skin) pair, read through the schema runtime;
--                           "ka0s" and NS.DEFAULT_SKIN before AceDB exists.
--   NS.DEFAULT_SKIN         the client's default skin, Skin:DefaultSkin(): "forever" on WoW Forever,
--                           "ka0s" on Retail and without the library.
--   NS.WriteSkinChoice(s,k,i,m) the write seam: each half through the schema runtime's Set, the one
--                           seam `/st set` and the panel write through (architecture-§5); `i`, the
--                           Scope's `{ panel, fonts }`, writes the two exceptions; `m`, the font and
--                           texture `{ font, texture }` (a key, or false for the skin's own), writes
--                           skin.font and skin.texture, "" for false; its `outline`, when not nil,
--                           writes skin.outline.
--   NS.ApplySkinMedia(f,t)  moves the applied font and texture overrides with Skin:SetOverride, live;
--                           no argument applies the stored pair, a nil half keeps that half, ""
--                           clears it.
--   NS.ApplySkinOutline(m)  moves the applied font outline with Skin:SetOutline, live; no argument
--                           applies the stored skin.outline (LibKa0s v1.82.0, Skin minor 9, D-06).
--   NS.SKIN_OUTLINE_OPTIONS the outline row's values: "all", "hud", "off", the library's order.
--   NS.ApplySkinIgnore(p,f) moves the applied Scope with Skin:SetIgnore, live; no argument applies
--                           the stored pair, a nil half keeps that half.
--   NS.ApplySkinChoice(s,k) moves the applied skin with Skin:SetChoice, which repaints every frame
--                           recorded for this owner and then fires OnLooksChanged. No argument applies
--                           the stored pair, the stored Scope and the stored overrides; a nil half keeps that half. A skin key no registered
--                           skin carries applies the client's default skin: the library keeps any non-empty
--                           string, and a hand-edited or stale profile must not wear a skin nobody
--                           can pick.
--   NS.SKIN_OPTIONS         the skin row's values, every registered skin in the library's order,
--   NS.SKIN_SOURCE_OPTIONS  and the source row's. settings/Schema.lua reads both at load.
--   NS.SkinPaintAceTree(c)  Skin:PaintAceTree with the owner bound, for AceGUI widgets this addon
--                           acquires itself.
--   NS.EUINotPainting()     nil, or why EllesmereUI does not paint while it is the chosen source.
--   NS.SkinMissingMedia()   the chosen font and texture that are not installed, each nil when it is
--                           or when none is chosen. Both are reads, for the trace and the report.
--   NS.SKIN_OWNER_TOKENS    this addon's own tokens (LibKa0s v1.80.0's owner tokens), handed to
--                           RegisterOwner: the showroom's Addon surfaces section paints with them.
--                           Each names its Ka0s Default value and the library role it follows, so
--                           every other skin draws it in its own palette (`skins` overrides one).
--
-- LOAD-BEARING: after core/CoreSetup.lua and before core/LibKa0sSkinTester.lua, whose OnInitialize
-- applies the stored pair, and before settings/Schema.lua, which reads NS.SKIN_OPTIONS at load.
-- RegisterOwner calls `get` once, here, before AceDB exists, and gets Ka0s Default.
--
-- WHY A ROW'S onChange PASSES ONE HALF: the Skin tab, and another addon's "Copy to every Ka0s
-- addon", call Skin:SetChoice first and write the store after, one half at a time. A reaction that
-- re-applied the whole stored pair would apply a half-written pair in between: a second repaint, to
-- a skin nobody picked. Applying only the row's own half makes each write a no-op, while a bare
-- `/st set skin.skin obsidian` still repaints.

local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)

local SOURCE_PATH, SKIN_PATH = "skin.source", "skin.skin"
local PANEL_PATH, FONTS_PATH = "skin.ignorePanel", "skin.ignoreFonts"
local FONT_PATH, TEXTURE_PATH = "skin.font", "skin.texture"
local OUTLINE_PATH = "skin.outline"
local DEFAULT = "ka0s"
-- The client's default skin (LibKa0s v1.94.0, Skin minor 18; skinning-§2): WoW Forever on the Forever
-- client, Ka0s Default on Retail. defaults/Profile.lua stores it, and a profile with no skin reads it.
NS.DEFAULT_SKIN = (Skin and type(Skin.DefaultSkin) == "function") and Skin:DefaultSkin() or DEFAULT

NS.SKIN_SOURCE_OPTIONS = {
    { value = "ka0s", text = "Ka0s skins" },
    { value = "eui",  text = "EllesmereUI" },
}

-- Sample values, not a look this addon had before: the showroom shows how an addon's own color
-- resolves (Ka0s Default answers `default`, a `skins` entry wins in its skin, else the follow token).
NS.SKIN_OWNER_TOKENS = {
    ["st.note"]        = { default = { 0.533, 0.533, 0.533, 1 }, follow = "text.muted",
                           skins = { contrast = { 0.85, 0.85, 0.85, 1 } } },
    ["st.dangerFill"]  = { default = { 0.45, 0.08, 0.08, 0.9 }, follow = "btn.bg" },
    ["st.dangerText"]  = { default = { 1, 1, 1, 1 }, follow = "sem.danger" },
    ["st.cautionFill"] = { default = { 1, 0.5, 0, 0.12 }, follow = "card.bg" },
}

-- The font outline modes (LibKa0s-Skin-1.0 minor 9's OUTLINE_MODES), with the Skin tab's words.
NS.SKIN_OUTLINE_OPTIONS = {
    { value = "all", text = "All text" },
    { value = "hud", text = "HUD text only" },
    { value = "off", text = "Off" },
}

NS.SKIN_OPTIONS = {}
if Skin and type(Skin.Skins) == "function" then
    for _, def in ipairs(Skin:Skins()) do
        NS.SKIN_OPTIONS[#NS.SKIN_OPTIONS + 1] = { value = def.key, text = def.label or def.key }
    end
end
if #NS.SKIN_OPTIONS == 0 then NS.SKIN_OPTIONS[1] = { value = DEFAULT, text = "Ka0s Default" } end

local function runtime() return NS.SchemaRuntime end

function NS.SkinChoice()
    local S = runtime()
    if not (NS.addon and NS.addon.db and S) then return DEFAULT, NS.DEFAULT_SKIN end
    return S.Get(SOURCE_PATH) or DEFAULT, S.Get(SKIN_PATH) or NS.DEFAULT_SKIN
end

function NS.WriteSkinChoice(source, skin, ignore, media)
    local S = runtime()
    if not (NS.addon and NS.addon.db and S) then return end
    if source ~= nil then S.Set(SOURCE_PATH, source) end
    if skin ~= nil then S.Set(SKIN_PATH, skin) end
    if type(ignore) == "table" then
        S.Set(PANEL_PATH, ignore.panel == true)
        S.Set(FONTS_PATH, ignore.fonts == true)
    end
    if type(media) == "table" then
        S.Set(FONT_PATH, type(media.font) == "string" and media.font or "")
        S.Set(TEXTURE_PATH, type(media.texture) == "string" and media.texture or "")
        if media.outline ~= nil then S.Set(OUTLINE_PATH, media.outline) end
    end
end

-- The stored Scope (LibKa0s-Skin-1.0 minor 5), nil-safely: false, false before the store exists.
local function storedIgnore()
    local S = runtime()
    if not (NS.addon and NS.addon.db and S) then return false, false end
    return S.Get(PANEL_PATH) == true, S.Get(FONTS_PATH) == true
end

-- The stored overrides (LibKa0s-Skin-1.0 minor 6), nil-safely: "", "" before the store exists.
local function storedMedia()
    local S = runtime()
    if not (NS.addon and NS.addon.db and S) then return "", "" end
    return S.Get(FONT_PATH) or "", S.Get(TEXTURE_PATH) or ""
end

-- The vocabulary a degraded facade answers, kept in the library's order; tests/test_surface_parity
-- holds it to the live lib.VOCAB, so a primitive added upstream turns this red until it is here.
NS.SKIN_VOCAB = {
    "Shell", "Panel", "Inset", "FadeRegions", "FadeNineSlice", "Button", "WhiteButtonLabel",
    "StateButtonLabel", "EditBox", "Checkbox", "Dropdown", "ScrollBar", "Tab", "SetTabSelection",
    "CloseButton", "PageButton", "SquareIcon", "SortHeaderBar", "Font", "White", "ApplyBarFill",
    "GetAccentColor", "GetPanelColor", "GetFont",
    "TitleBar", "Divider", "Footer", "Card", "Slider", "NavItem", "Drawer", "ListRow", "MenuFrame",
    "Tooltip", "Strip", "Cover", "Text", "ChartStyle", "BarStyle", "IconBorder", "GlowColor",
    "BarTexture", "FontFlags", "HudFontSize", "Mark", "MarkText",
    -- LibKa0s v1.85.0: the HUD's colors, shadow and gloss, and the face a string draws in.
    "HudTextColor", "HudLabelColor", "BarFillColor", "HudShadow", "BarGloss", "HudFont",
    "BarBorder", "HoverArt",
    -- LibKa0s v1.85.0 R5-L3: the title band as a frame (answers nil here) and the header on it (a no-op).
    "Band", "Header",
}

if not Skin then
    -- Degrade, never error. A skin tester without the skin engine has nothing to show, and says
    -- so in the showroom; what it must not do is raise. Every primitive is a no-op and every
    -- token reads nil, rather than a host copy of Ka0s Default that could drift from the library.
    local noop = function() end
    local S = { owner = addonName, apiVersion = 3, FROM_SKIN = "@skin" }
    for _, name in ipairs(NS.SKIN_VOCAB) do S[name] = noop end
    S.Token = function() return nil end
    S.Color = function() return nil end
    S.Resolve = function(_, value) return value end
    S.OnLooksChanged = function(fn) return fn end   -- the skin never changes without the library
    S.IsEnabled = function() return false end
    S.GetStyle = function() return "ka0s:" .. DEFAULT end
    -- The two answers a HUD element draws with (LibKa0s v1.82.0, SkinPaintExtras minor 7), never
    -- nil: a picked flag as stored, and for From skin or nothing stored the library's own answer
    -- while fonts are ignored, "OUTLINE" for HUD text and "" (stock flags) with where == "window";
    -- a stored size above 0 as is, else 12.
    S.FontFlags = function(value, where)
        if type(value) == "string" and value ~= S.FROM_SKIN then return value end
        return where == "window" and "" or "OUTLINE"
    end
    S.HudFontSize = function(size)
        local n = tonumber(size)
        if n and n > 0 then return n end
        return 12
    end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 9): a string a caller concatenates, so never nil. The
    -- same markup in the art's own color, there being no tint to read.
    S.MarkText = function(path, size)
        size = size or 14
        return ("|T%s:%d:%d|t"):format(path, size, size)
    end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 14): the one member that must draw, the Options
    -- document's stub. Both shadow arms are written, so the off arm clears.
    S.HudFont = function(fs, opts)
        opts = type(opts) == "table" and opts or {}
        local face = opts.face
        if type(face) ~= "string" or face == "" then face = _G.STANDARD_TEXT_FONT end
        if type(face) ~= "string" then return nil end
        fs:SetFont(face, S.HudFontSize(opts.size), S.FontFlags(opts.flags))
        local on = opts.shadow and true or false
        fs:SetShadowColor(0, 0, 0, on and 1 or 0)
        fs:SetShadowOffset(on and 1 or 0, on and -1 or 0)
    end
    -- LibKa0s v1.85.0 (SkinPaintExtras minor 16): a bar border's three, as the caller stored them.
    S.BarBorder = function(style, show, size) return style, show, size end
    NS.Skin = S
    NS.SkinAvailable = false
    function NS.ApplySkinChoice() return false, false end
    function NS.ApplySkinIgnore() return false, false end
    function NS.ApplySkinMedia() return false end
    function NS.ApplySkinOutline() return false end
    function NS.SkinPaintAceTree() return 0 end
    function NS.EUINotPainting() return nil end
    function NS.SkinMissingMedia() return nil, nil end
    return
end

NS.Skin = Skin:For(addonName)
NS.SkinAvailable = true
-- keepScope (LibKa0s Skin minor 17, SF1-ST): another addon's Apply to all or Skin-tab copy brings
-- this owner its skin and media but never its Scope, so the documented `ignorePanel = false`
-- (docs/ARCHITECTURE.md, Documented deviations; SR2-STP) survives a copy from an addon that ignores
-- its panel.
Skin:RegisterOwner(addonName, {
    label = NS.BRAND_NAME,
    get   = NS.SkinChoice,
    set   = NS.WriteSkinChoice,
    tokens = NS.SKIN_OWNER_TOKENS,
    keepScope = true,
    -- The library's own lines, such as an EllesmereUI paint that broke. Held until logging is on, since
    -- most come at login.
    log = function(line) NS.DebugAtEnable("Skin", "%s", line) end,
})

-- The one line a reload request earns where no popup of the library's says it (a profile event
-- leaving an EllesmereUI that painted this session).
local RELOAD_LINE = "Reload your interface (/reload) to finish changing the skin."

function NS.SkinPaintAceTree(container)
    if type(Skin.PaintAceTree) ~= "function" then return 0 end
    return Skin:PaintAceTree(addonName, container)
end

local KNOWN = {}
for _, opt in ipairs(NS.SKIN_OPTIONS) do KNOWN[opt.value] = opt.text end

-- ── chosen and not worn (debug-logging-§8, §14) ──────────────────────────────────────────────
--
-- The library keeps a choice it cannot honor and falls back without a word: EllesmereUI that is not
-- there, a font nobody installed, a paint only a reload takes off. The log says so on change, through
-- the console's gates, and the diagnostics report reads the same two functions.

-- Why EllesmereUI does not paint, by the key of the library's condition that fails (GetEUIStatus).
local EUI_WHY = {
    eui    = "EllesmereUI and its Blizzard Skin module are not loaded",
    master = "EllesmereUI's third-party skinning is off",
    own    = "this addon is off in EllesmereUI's Third-Party Addons list",
    facade = "EllesmereUI has not handed over its skin this session",
}

function NS.EUINotPainting()
    if Skin:GetChoice(addonName) ~= "eui" or type(Skin.GetEUIStatus) ~= "function" then return nil end
    -- Asked first: reading the status after EllesmereUI painted can ask for a reload.
    if Skin.euiPainted and Skin.euiPainted[addonName] then return nil end
    local status = Skin:GetEUIStatus(addonName)
    for _, c in ipairs(status.conditions) do
        if not c.ok then return EUI_WHY[c.key] or c.label end
    end
    return status.refused or "EllesmereUI has not painted yet"
end

local function installed(kind, key)
    if key == nil or key:find("\\", 1, true) then return true end   -- none chosen, or a file's path
    local LSM = LibStub("LibSharedMedia-3.0", true)
    return LSM ~= nil and LSM:Fetch(kind, key, true) ~= nil
end

function NS.SkinMissingMedia()
    if type(Skin.GetOverride) ~= "function" then return nil, nil end
    local font, texture = Skin:GetOverride(addonName)
    return not installed("font", font) and font or nil,
        not installed("statusbar", texture) and texture or nil
end

--- One line when `on` turns true or its words change; `on` false re-arms it.
local function traceState(key, on, fmt, ...)
    if on then NS.DebugChanged(key, "Skin", fmt, ...) else NS.DebugLog.DebugForget(key) end
end

--- After a choice was applied. `asked` is the skin key asked for, nil when only the source moved.
local function traceChoice(asked)
    if not NS.State.debug then return end
    if asked ~= nil then
        traceState("skin unknown", not KNOWN[asked], "stored skin '%s' is unknown: %s is worn",
            asked, KNOWN[NS.DEFAULT_SKIN])
    end
    local why = NS.EUINotPainting()
    local _, worn = Skin:GetChoice(addonName)
    traceState("skin eui", why ~= nil, "EllesmereUI chosen, still wearing %s: %s", KNOWN[worn] or worn, why)
    traceState("skin reload", Skin:PendingReload(addonName), "reload needed to finish changing the skin")
end

--- After the font and texture were applied.
local function traceMedia()
    if not NS.State.debug then return end
    local font, texture = NS.SkinMissingMedia()
    traceState("skin font", font ~= nil, "font '%s' is not installed: the skin's own is drawn", font)
    traceState("skin texture", texture ~= nil, "texture '%s' is not installed: the skin's own is drawn", texture)
end

-- The applied Scope: Skin:SetIgnore, live. No argument applies the stored pair; a nil half keeps it.
function NS.ApplySkinIgnore(panel, fonts)
    if type(Skin.SetIgnore) ~= "function" then return false, false end
    if panel == nil and fonts == nil then panel, fonts = storedIgnore() end
    local changed, reload = Skin:SetIgnore(addonName, panel, fonts)
    if reload and NS.Print then NS.Print(RELOAD_LINE) end
    return changed, reload
end

-- The applied overrides: Skin:SetOverride, live. No argument applies the stored pair; a nil half
-- keeps it, and "" (the stored "skin's own") clears it.
function NS.ApplySkinMedia(font, texture)
    if type(Skin.SetOverride) ~= "function" then return false end
    if font == nil and texture == nil then font, texture = storedMedia() end
    if font == "" then font = false end
    if texture == "" then texture = false end
    local changed = Skin:SetOverride(addonName, font, texture)
    traceMedia()
    return changed
end

-- The applied font outline: Skin:SetOutline, live. No argument applies the stored mode; the library
-- reads an unknown mode as "hud".
function NS.ApplySkinOutline(mode)
    if type(Skin.SetOutline) ~= "function" then return false end
    if mode == nil then
        local S = runtime()
        mode = S and S.Get(OUTLINE_PATH) or nil
    end
    return Skin:SetOutline(addonName, mode)
end

-- No argument applies the stored pair, the stored Scope and the stored overrides (load, profile
-- events); a nil half keeps that half and leaves the rest alone (each Skin tab row).
function NS.ApplySkinChoice(source, skin)
    local whole = source == nil and skin == nil
    if whole then source, skin = NS.SkinChoice() end
    local asked = skin
    if skin ~= nil and not KNOWN[skin] then skin = NS.DEFAULT_SKIN end
    local changed, reload = Skin:SetChoice(addonName, source, skin)
    if reload and NS.Print then NS.Print(RELOAD_LINE) end
    traceChoice(asked)
    if whole then
        NS.ApplySkinIgnore()
        NS.ApplySkinMedia()
        NS.ApplySkinOutline()
    end
    return changed, reload
end
