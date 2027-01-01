-- tests/test_showroom_savebox.lua — the Controls section's save boxes (LibKa0s v1.151.0, W.SaveBox;
-- modules/ShowroomControls.lua, THE SAVE BOX): one sample in each of the box's four states, in the skin
-- worn, and the "just saved" one kept green while it is on screen.

local T = _G.SKINTESTER_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local installPaint = dofile("tests/_kit/mock_paint.lua")

--- The recorded color `got` (an { r, g, b, a } table) against this addon's token `name`.
local function assertToken(mock, got, name, what)
    assertTrue(type(got) == "table", what .. ": nothing was painted")
    local r, g, b = mock.LibStub("LibKa0s-Skin-1.0"):Color("LibKa0sSkinTester", name)
    for i, want in ipairs({ r, g, b }) do
        assertTrue(math.abs(got[i] - want) < 1e-6, ("%s: %s is not %s's"):format(what, tostring(got[i]), name))
    end
end

test("save box: the Controls section shows one in each of its four states, wearing the skin", function()
    -- LibKa0s v1.151.1 (WidgetsSaveBox 2). red under: no sample row, a sample in another state, or a
    -- box built with no owner (its edge keeps Ka0s Default's color through a switch).
    local NS, _, mock = T.enableSeen{ mock = function(m) installPaint(m) end }
    NS.Showroom.SetCull(false)
    NS.Showroom.Show()
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    local boxes = NS.Showroom.Section("controls").saveBoxes
    for _, state in ipairs({ "empty", "unsaved", "justSaved", "saved" }) do
        assertTrue(boxes[state] ~= nil, state .. ": a sample")
        assertEqual(W.SaveBoxState(boxes[state]), state, state .. ": in its state")
    end
    for _, def in ipairs(mock.LibStub("LibKa0s-Skin-1.0"):Skins()) do
        NS.Selector.Pick(def.key)
        local function edge(state) return boxes[state].__saveFace.lines[1] end
        assertToken(mock, mock.__paint(edge("unsaved")).vertex, "sem.warn", def.key .. ": the unsaved edge")
        assertToken(mock, mock.__paint(edge("justSaved")).vertex, "sem.good", def.key .. ": the saved edge")
        assertEqual(W.SaveBoxState(boxes.unsaved), "unsaved", def.key .. ": a switch saves nothing")
    end
end)

test("save box: the just saved sample stays green while on screen, and rests out of sight", function()
    -- The library ends the state after its two seconds. red under: no save again (the sample reads
    -- "saved" from then on), one with no IsVisible check (a timer every two seconds in a closed
    -- window), or one with no HasFocus check (the keys taken from a player typing in it).
    local NS, _, mock = T.enableSeen()
    NS.Showroom.Show()
    local W = mock.LibStub("LibKa0s-Widgets-1.0")
    local box = NS.Showroom.Section("controls").saveBoxes.justSaved
    local function state() return W.SaveBoxState(box) end
    -- The mock answers an unknown method with the frame, so both are said here as the client says them.
    local focused, visible = false, true
    rawset(box, "HasFocus", function() return focused end)
    rawset(box, "IsVisible", function() return visible end)
    assertEqual(state(), "justSaved", "green as it is built")
    for _ = 1, 3 do
        mock.fireCTimers()
        assertEqual(state(), "justSaved", "green again as the seconds end")
    end
    assertEqual(box:GetText(), "Prototype", "with the same text")

    focused = true
    mock.fireCTimers()
    assertEqual(state(), "saved", "left alone while the player has the keys in it")
    focused = false
    box.__fire("OnEditFocusLost")
    assertEqual(state(), "justSaved", "and green again once they let go")

    visible = false
    mock.fireCTimers()
    assertEqual(state(), "saved", "out of sight the green runs out")
    assertEqual(mock.fireCTimers(), 0, "and no timer is left running")
    visible = true
    box.__fire("OnShow")
    assertEqual(state(), "justSaved", "back in view it is green again")
end)

test("save box: a library without one leaves a label in each cell and the section whole", function()
    -- red under: an unguarded W.SaveBox call (the whole Controls section fails to build).
    local NS, _, mock = T.enableSeen()
    mock.LibStub("LibKa0s-Widgets-1.0").SaveBox = nil
    NS.Showroom.Show()
    local sec = NS.Showroom.Section("controls")
    assertTrue(next(sec.saveBoxes) == nil, "no box")
    assertTrue(sec.cells["SaveBox (just saved)"] ~= nil, "its cell is still there")
    assertTrue(sec.slider ~= nil, "and the samples after it are built")
end)
