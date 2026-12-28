local _, NS = ...
-- defaults/Profile.lua — NS.C, the profile's default values (savedvariables-§2).
--
-- The schema (settings/Schema.lua) holds every setting's STRUCTURE and reads its default from
-- here, so a value is written once. LOAD-BEARING: before settings/Schema.lua, which takes NS.C as
-- a file-scope upvalue.

NS.C = {
    enabled = true,          -- master switch
    scale   = 1,             -- the showroom's scale   (0.5 .. 2)
    alpha   = 1,             -- the showroom's opacity (0 .. 1)
    -- The showroom folded to its title bar by its minimize mark (MIN-ST), stored like a Lock. A
    -- profile from before it has no key and opens expanded.
    minimized = false,
    -- The General page's Window tab (FF-2, LibKa0s#98, options-ui-§24): how the showroom and the
    -- library's windows fade in and out. The library's defaults (lib.FadeDefaults()), written here as
    -- literals so a library-absent load stores the same shape. New keys: no schema step.
    general = {
        fade    = true,      -- Fade windows and displays
        fadeIn  = 0.2,       -- Fade-in duration, seconds (0 .. 1; 0 is no fade)
        fadeOut = 0.2,       -- Fade-out duration, seconds (0 .. 1; 0 is no fade)
        toolScale = 1,       -- Tool window scale (0.5 .. 2): the library's own windows (LibKa0s#167)
    },
    skin = {
        source = "ka0s",     -- where the look comes from: Ka0s skins, or EllesmereUI
        skin   = NS.DEFAULT_SKIN or "ka0s", -- the Ka0s skin worn: WoW Forever on Forever, else Ka0s Default
        -- The Scope: OFF here, a documented deviation from skinning-§3 (docs/ARCHITECTURE.md), so
        -- the settings pages and the showroom's "(Scope: panel)" samples wear the skin from the
        -- first run (the owner's answer 4 of smoke round 2, 2026-11-17, SR2-STP, retiring QFE-ST2's
        -- on). No migration: a stored value is kept.
        ignorePanel = false,
        ignoreFonts = false, -- the Scope: leave every font the client's (the skin still colors)
        font    = "",        -- the font override, a LibSharedMedia key; "" is the skin's own
        texture = "",        -- the bar texture override, a LibSharedMedia key; "" is the skin's own
        outline = "hud",     -- the Font outline: "hud" text only, "all" text, or "off" (LibKa0s v1.83.0)
        pickerSeen = false,  -- the first-run skin picker was closed on this profile
    },
}
