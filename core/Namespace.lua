local _, NS = ...
-- core/Namespace.lua — the constants every later file reads at load: the chat tag, the brand and
-- the one sentence that explains a missing library.

-- The mandatory cyan chat tag (slash-commands-§4). The printer (core/CoreSetup.lua) reads it at
-- call time, so a later change to it is never frozen in.
NS.PREFIX = "|cff00FFFF[ST]|r"

-- The brand (launcher-§1): the launcher's label, the key bindings' category title, the settings
-- category and the diagnostics markers. Plain text, never the TOC title, and never translated.
NS.BRAND_NAME = "Ka0s Skin Tester"

-- The plain name, for every window title bar the addon draws (the showroom, the debug console and
-- the perf panel): a title bar reads the addon's name without the brand word (owner, 2026-12-18;
-- standalone-windows). NS.BRAND_NAME above keeps the brand where the addon sits beside others.
NS.BRAND_SHORT = "Skin Tester"

-- The one cause clause every degraded seam appends its own "so <what> is unavailable" to, so a
-- broken install explains WHY the same way everywhere.
NS.LIBKA0S_MISSING = "The LibKa0s library is missing from this installation of " .. NS.BRAND_NAME ..
    " (expected in libs/LibKa0s)"
