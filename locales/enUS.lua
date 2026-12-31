local _, NS = ...
-- locales/enUS.lua — NS.L, the canonical English strings; the key IS the English source string.

-- The metatable fallback answers the key itself, so a string with no entry still reads correctly
-- (localization-§2). Routed through NS.L: the slash help, the showroom's chrome, captions and sample
-- labels, the debug console's strings, the Profiles page, the skin picker's eye and the refusals.
-- Not routed, by the English-only decision (docs/ARCHITECTURE.md, Documented deviations): the schema rows' labels and tooltips (settings/Schema.lua), the Master controls'
-- notes (settings/Panel.lua) and some chat lines (the slash dispatcher's unknown-command and version
-- lines, the debug toggle's ON / OFF line); those still pass English literals.
local L = setmetatable({}, {
    __index = function(_, k) return k end,
})
NS.L = L

-- The settings panel
L["Slash Commands"] = "Slash Commands"
L["Profiles"]       = "Profiles"
L["Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."] =
    "Reset this profile to the addon's defaults? Everything you have configured or added in it is discarded \226\128\148 your other profiles are not affected."
L["all settings reset to defaults"] = "all settings reset to defaults"

-- The slash help
L["List available commands"]                 = "List available commands"
L["Show or hide the skin showroom"]          = "Show or hide the skin showroom"
L["Open the Ka0s Skin Tester settings"]      = "Open the Ka0s Skin Tester settings"
-- The reserved `skin` verb's help: LibKa0s's SKIN_PICKER_STRINGS.VERB_HELP, one wording for every host.
L["Choose a skin: open the skin picker"]     = "Choose a skin: open the skin picker"
L["Write each skin's text widths to the debug console"] = "Write each skin's text widths to the debug console"
L["Enable the addon"]                        = "Enable the addon"
L["Disable the addon"]                       = "Disable the addon"
L["Print the addon version"]                 = "Print the addon version"
L["List every setting and its current value"] = "List every setting and its current value"
L["Print a setting's current value — `/st get <path>`"] =
    "Print a setting's current value — `/st get <path>`"
L["Set a setting — `/st set <path> <value>` (try /st list)"] =
    "Set a setting — `/st set <path> <value>` (try /st list)"
L["Reset one setting to its default — `/st reset <path>`"] =
    "Reset one setting to its default — `/st reset <path>`"
L["Reset this profile to defaults"]          = "Reset this profile to defaults"
L["List profiles, or switch to one: profile <name>"] =
    "List profiles, or switch to one: profile <name>"
L["Open/close the debug window — `/st debug on|off` toggles logging"] =
    "Open/close the debug window — `/st debug on|off` toggles logging"
L["Write the diagnostics report to the debug console"] =
    "Write the diagnostics report to the debug console"
L["Measure performance — try `/st perf` for the workflow"] =
    "Measure performance — try `/st perf` for the workflow"

-- The debug console
L["Diagnostic report written to the debug console: %d lines. Use Copy to share it."] =
    "Diagnostic report written to the debug console: %d lines. Use Copy to share it."

-- The showroom window and its key binding
L["Skin showroom"]                      = "Skin showroom"
L["Wearing %s"]                          = "Wearing %s"
L["This section could not be built. /st debug on, then /reload, says why."] =
    "This section could not be built. /st debug on, then /reload, says why."
L["Window chrome"]                      = "Window chrome"
L["Controls"]                           = "Controls"
L["Lists"]                              = "Lists"
L["Text"]                               = "Text"
L["Panels"]                             = "Panels"
L["Overlays"]                           = "Overlays"
L["Addon surfaces"]                     = "Addon surfaces"
L["The General page"]                   = "The General page"
L["Values"]                             = "Values"
L["Textures"]                           = "Textures"
L["Semantic colors (sem.*)"]            = "Semantic colors (sem.*)"
L["Quality tiers (q.*)"]                = "Quality tiers (q.*)"
L["Tooltip colors (gtip.*)"]            = "Tooltip colors (gtip.*)"
L["Text colors (text.*)"]               = "Text colors (text.*)"
L["Art tints (false: the client's art)"] = "Art tints (false: the client's art)"
L["HUD faces"]                          = "HUD faces"
L["Faces and widths"]                   = "Faces and widths"
L["faces and width ratios"]             = "faces and width ratios"
L["The Skin tab's Font outline, this addon's"] = "The Skin tab's Font outline, this addon's"
L["Widths: the skin engine did not load."] = "Widths: the skin engine did not load."
L["Widths of a fixed corpus against Ka0s Default (1.000x is parity):"] =
    "Widths of a fixed corpus against Ka0s Default (1.000x is parity):"
L["Library widgets"]                    = "Library widgets"

-- The skin picker's eye (spec.preview, window mode)
L["Preview: the skin showroom is open. Click to close it."] =
    "Preview: the skin showroom is open. Click to close it."
L["Preview: the skin showroom is closed. Click to open it."] =
    "Preview: the skin showroom is closed. Click to open it."
L["Another addon already uses /st, so this one answers only to /skintester."] =
    "Another addon already uses /st, so this one answers only to /skintester."
L["Toggle the skin showroom"]           = "Toggle the skin showroom"
L["Shows or hides the skin showroom."]  = "Shows or hides the skin showroom."

-- Refusals
L["%s is unavailable: the LibKa0s library did not load."] =
    "%s is unavailable: the LibKa0s library did not load."
L["Not available during a performance capture."] = "Not available during a performance capture."
L["The skin showroom's opacity is 0: raise Master opacity on General > Master controls to open it."] =
    "The skin showroom's opacity is 0: raise Master opacity on General > Master controls to open it."
