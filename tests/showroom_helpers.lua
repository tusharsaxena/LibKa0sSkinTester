-- tests/showroom_helpers.lua — what the showroom suites share: the instance booted under the kit's paint
-- recorder, and the reads and assertions over it. Loaded with dofile by each suite, so nothing is kept
-- between suites or cases. Not a suite: it holds no case.

local T = _G.SKINTESTER_TEST
local assertTrue = T.assertTrue

local OWNER = "LibKa0sSkinTester"
local installPaint = dofile("tests/_kit/mock_paint.lua")

local H = { OWNER = OWNER }

--- A returning player's addon under the paint recorder, the showroom not yet opened.
function H.painted()
    local NS, env, mock = T.enableSeen{ mock = function(m) installPaint(m) end }
    -- Every section in view: this mock has no scroll model, and these cases read the paint and redraws
    -- of sections below the first view after a skin change (THE CULL, PL-R-LibKa0sSkinTester F3).
    NS.Showroom.SetCull(false)
    return NS, env, mock
end

function H.lib(mock) return mock.LibStub("LibKa0s-Skin-1.0") end
function H.window(mock) return mock.frames["LibKa0sSkinTesterShowroom"] end

--- The same, with the showroom open.
function H.opened()
    local NS, _, mock = H.painted()
    NS.Showroom.Show()
    return NS, mock
end

--- Fires the library's show watcher of every waiting frame now visible, as the client does when a
--- frame (or its hidden parent) comes on screen. Since LibKa0s v1.137.0 (Skin minor 20) a repaint
--- paints only shown frames and marks a hidden one pending, painted by that watcher's OnShow; the
--- kit's Show fires no child's OnShow. Answers how many watchers fired.
function H.revealed(mock)
    local Skin, n = H.lib(mock), 0
    for frame, w in pairs(Skin.__showWatch) do
        if Skin.__pending[frame] and frame:IsVisible() then
            w.__fire("OnShow")   -- this repo's mock (tests/wow_mock.lua) takes the dot form
            n = n + 1
        end
    end
    return n
end

function H.near(a, b)
    return type(a) == "number" and type(b) == "number" and math.abs(a - b) < 1e-6
end

--- The recorded color `got` (a { r, g, b, a } table) against the owner's token `name`.
function H.assertToken(mock, got, name, what)
    assertTrue(type(got) == "table", what .. ": nothing was painted")
    local r, g, b = H.lib(mock):Color(OWNER, name)
    assertTrue(r ~= nil, what .. ": the skin has no " .. name)
    assertTrue(H.near(got[1], r) and H.near(got[2], g) and H.near(got[3], b),
        ("%s: %s,%s,%s is not %s (%s,%s,%s)"):format(what, tostring(got[1]), tostring(got[2]),
            tostring(got[3]), name, r, g, b))
end

--- Records every call of `obj[method]` and still makes it; answers the list of argument lists.
function H.shadowed(obj, method)
    local calls, real = {}, obj[method]
    rawset(obj, method, function(self, ...)
        calls[#calls + 1] = { ... }
        return real(self, ...)
    end)
    return calls
end

--- Every Ka0s skin's key, in the library's order.
function H.skinKeys(mock)
    local keys = {}
    for _, def in ipairs(H.lib(mock):Skins()) do keys[#keys + 1] = def.key end
    return keys
end

return H
