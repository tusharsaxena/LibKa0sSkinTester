local addonName, NS = ...
-- modules/Showroom.lua — the skin showroom window: built on first open (the first view's sections at
-- once, the rest one a frame after, THE SECTIONS below), painted through the owner's
-- skin facade, toggled by `/st show`, the launcher's Show window entry and the key binding.
--
-- A plain non-secure frame (standalone-windows): toplevel in the window tier, closed by Escape,
-- dragged by its title bar with the position saved, scaled and faded by the Master controls rows.
-- It folds to its title bar through the library's stock minimize mark and one Fold (MIN-ST; THE FOLD
-- below), the folded state stored in the profile.
-- Every color and font it shows comes from the skin (skinning-§3): nothing here types one.
--
-- THE PAINT WRAPPER. Every sample, and the window's own chrome, is painted through R.Paint, which
-- calls the owner's facade and records the primitive's name in R.used. That record is the showroom's
-- coverage claim (tests/test_showroom_coverage.lua): a sample painted around the wrapper is one the
-- claim cannot see.
--
--   R.Paint(name, target, ...)     the facade's `name`, recorded; answers what it answered. A name
--                                  the facade lacks but the library carries as an owner-bound member
--                                  (LIBRARY_MEMBERS: PaintAce) is called as Skin:name(owner, target, ...)
--   R.AddSection(key, title, fn)   a section, laid out in registration order; fn(body, paint) answers
--                                  its height, where paint(name, ...) is R.Paint
--   R.Caption(parent, text)        a FontString in the skin's muted text: a sample's label
--   R.Section(key)                 a built section's frame (with .title); nil before the first open
--   R.Holder(key)                  a section's holder, built or pending (.loading); nil before the open
--   R.SectionKeys()                the registered keys, in layout order
--   R.Grid(body)                   a wrapping row layout of captioned cells, for a section's build;
--                                  g:Break() starts a new row
--   R.SampleButton(parent, w, h, text, template)   a Button with its label in .text
--   R.OnRedraw(fn, key)            a section's redraw of the values it reads from the skin, run inside
--                                  the one `repaint` bracket on every skin change; owed while section
--                                  `key` is out of view, run as it scrolls in (THE CULL)
--   R.SetCull(on)                  the cull on (default) or off (every section shown and redrawn)

NS.Showroom = NS.Showroom or {}
local R = NS.Showroom
local L = NS.L
local Perf = NS.Perf
local LAYERS = NS.Constants.LAYERS

local WINDOW_NAME = "LibKa0sSkinTesterShowroom"
local WIDTH, HEIGHT = 960, 640
-- Geometry is skin-invariant (skinning-§4), so the title bar's height the skin states is read once.
-- The fallback is Ka0s Default's, for the library-absent window. The footer is W.Footer's
-- (standalone-windows' *The footer*), FOOTER.HEIGHT tall; the bare one with no library matches it.
local TITLE_H = (NS.Skin and NS.Skin.Token("title.height")) or 30
local FOOTER_FALLBACK_H, FOOTER_FALLBACK_PAD = 24, 8   -- W.FOOTER.HEIGHT and PAD at Widgets minor 27
local SECTION_TITLE_H, SECTION_GAP = 24, 16
local SCROLL_STEP = 60
local BAR_W, BAR_GAP, MIN_THUMB = (NS.Skin and NS.Skin.Token("scroll.width")) or 8, 6, 24   -- the scrollbar's width, its gap from the sections, its shortest knob
local BODY_INSET = 6   -- the body's gutter inside the title bar and footer: LootHistory's content inset (R5-WIN)
local SECTIONS_W = WIDTH - 2 * BODY_INSET - BAR_GAP - BAR_W   -- the body's width less the scrollbar's gutter

R.used = R.used or {}
local sections = {}      -- { key, title, build }, in registration order

local frame              -- built on first Show
local redrawPending = false   -- a skin change landed while the window was hidden or stood down
local HELD_KEY = "showroom redraw"   -- the held line's change gate, forgotten once the redraw is done
local redrawShowroom         -- defined beside the listener, below; R.Show runs a pending one
local closing = false        -- R.Hide is hiding the window; an OnHide without it is Escape's
local failed = {}            -- { key, err } of each section whose build raised, for the report
local escListed = false  -- UISpecialFrames is written once, at the first show, not at load

--- The facade every sample paints through, read at call time so a profile switch is followed.
local function S() return NS.Skin end

local function profile()
    local db = NS.addon and NS.addon.db
    return db and db.profile
end

-- ── THE FOLD (MIN-ST) ────────────────────────────────────────────────────────────────────────
--
-- The M6 minimize rollout (Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md;
-- standalone-windows' *The minimize mark*, v2.132.0): the title bar carries LibKa0s-Widgets-1.0's
-- stock minimize mark (HeaderButtons' `spec.minimize`, WidgetsHeader minor 5), inward of settings, and
-- one `W.Fold` folds the window to its title bar: the body (the swatch selector, the sections and the
-- scrollbar) and the footer hide, and the frame takes the bar's height. There is no resize grip: the
-- showroom is a fixed 960 x 640, so an expand gives that height back.
--
-- THE STATE IS THE PROFILE'S, like a Lock: `minimized`, a skip-render schema row written through the
-- schema runtime's one seam, so it follows a /reload, a profile switch and a reset, and `/st set
-- minimized` reaches it. A profile from before it has no key and reads expanded (`== true`).
--
-- A FOLD NEVER MOVES OR SAVES THE WINDOW. db.global.windows is written by a drag alone. The saved
-- anchor may be CENTER, and a height change on a centered frame moves its title bar, so before every
-- lay-out the window is pinned by the top-left its EXPANDED shape has (it is given its full height
-- first): the bar stays where the player put it, folded or not, and nothing is saved. A drag while
-- folded saves that top-left too, so the expanded window's bar comes back where the folded one was
-- dropped.
--
-- THE MARK IS NOT ATTACHED TO THE FOLD (Multi Meters' lesson, modules/Window_Placement.lua there):
-- the fold is laid on every Master scale or opacity change and every profile event, so the mark
-- reads the state through `minimize.get` and its face turns in onFold, only when the state changed.
--
-- No secure children: the showroom folds in combat. A Widgets without `Fold` (older than
-- WidgetsHeader 5) builds the window with no mark and no fold, as before.

local function folded()
    local p = profile()
    return p ~= nil and p.minimized == true
end

--- `v` as a usable coordinate: a finite number, else nil.
local function coord(v)
    if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then return nil end
    return v
end

--- Pin the window by its top-left where it is, so a height change keeps the title bar put. Anchors
--- nothing where the frame cannot say where it is.
local function pinTopLeft(f)
    local l = coord(f.GetLeft and f:GetLeft())
    local t = coord(f.GetTop and f:GetTop())
    if not (l and t) then return end
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l, t)
end

--- The folded height: the title bar with the same edge above and below it, measured off the bar
--- where the frame can say (the skin's Header puts the bar on its band), else the bar's own height.
local function foldedHeight(f)
    local bar = f.titleBar
    local ft = coord(f.GetTop and f:GetTop())
    local bt = bar and coord(bar.GetTop and bar:GetTop())
    local bb = bar and coord(bar.GetBottom and bar:GetBottom())
    if ft and bt and bb and bt > bb and ft >= bt then return (bt - bb) + 2 * (ft - bt) end
    return TITLE_H
end

--- Lay the fold out from the profile. Folded, the full height and the top-left pin come first, so
--- the bar sits where the expanded window's does; an expand keeps whatever pin the fold left, so the
--- bar stays put. A no-op with no fold.
local function layFold(f)
    local fold = f and f.fold
    if not fold then return end
    if fold:IsFolded() then
        f:SetHeight(HEIGHT)
        pinTopLeft(f)
    end
    fold:Apply()
end

--- Whether the window needs laying: the profile stores it folded, or the last lay-out folded it.
--- An expanded window that never folded is left alone, so a scale, opacity or show pass on it costs
--- nothing (tests/perf.lua's applyScale, applyAlpha and showroomToggle).
local function owesLay(f)
    return f.fold ~= nil and (folded() or f.laidFolded == true)
end

--- The fold's lay-out tail: the mark's face and tip turn only when the state changed.
local function onFold(f, down, changed)
    f.laidFolded = down
    local mark = f.minimizeButton
    if changed and mark and type(mark.SetMinimized) == "function" then mark:SetMinimized(down) end
end

--- The mark's click: write the state through the seam; the row's onChange lays it out.
local function toggleFold()
    local runtime = NS.SchemaRuntime
    if runtime and runtime.Set then runtime.Set("minimized", not folded()) end
end

--- The window's fold, or nil where Widgets has no `Fold`.
local function buildFold(f)
    local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
    if not (W and type(W.Fold) == "function") then return nil end
    return W.Fold(f, {
        header = function() return foldedHeight(f) end,
        body   = { f.body, f.footer },
        get    = function() return folded() end,
        onFold = onFold,
    })
end

-- The drag ends with the client's user-placed flag cleared: db.global.windows is the one store of
-- the window's place, so the client's layout cache never restores it on its own. Folded, the place
-- is saved by the top-left (THE FOLD above), which a height does not move.
local function onDragStop(self)
    self:StopMovingOrSizing()
    if type(self.SetUserPlaced) == "function" then pcall(self.SetUserPlaced, self, false) end
    if folded() then pinTopLeft(self) end
    NS.Windows.Save(WINDOW_NAME, self)
end

local function anchorDefault(f)
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
end

-- The library members a sample paints through that the facade does not carry: each takes the owner
-- first (Skin:PaintAce(owner, widget)), so the wrapper binds it.
local LIBRARY_MEMBERS = { PaintAce = true }

function R.Paint(name, target, ...)
    R.used[name] = true
    local fn = S()[name]
    if type(fn) == "function" then return fn(target, ...) end
    local Skin = LIBRARY_MEMBERS[name] and LibStub and LibStub("LibKa0s-Skin-1.0", true)
    if Skin and type(Skin[name]) == "function" then return Skin[name](Skin, addonName, target, ...) end
end

local function paint(name, ...) return R.Paint(name, ...) end

function R.AddSection(key, title, buildFn)
    sections[#sections + 1] = { key = key, title = title, build = buildFn }
end

--- Says once that this client lacks something a sample is drawn from, and what is shown instead
--- (debug-logging-§8's dependencies): held until logging is turned on, like any state line.
local missingSaid = {}
function R.NoteMissing(what, instead)
    if missingSaid[what] then return end
    missingSaid[what] = true
    NS.DebugAtEnable("Showroom", "%s is not in this client: %s", what, instead)
end

function R.Caption(parent, text)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetText(text)
    R.Paint("Text", fs, "muted")
    return fs
end

local CELL_GAP, CELL_MIN_W, CAPTION_H = 14, 150, 18

--- A section's samples, left to right, wrapping at the body's width. g:Add(w, h, caption) answers a
--- fresh cell frame of that size with the caption under it; g:Height() is what a build answers.
--- body.cells[caption] is that cell: the surfaces tests/skin_surfaces.lua declares come from it.
function R.Grid(body)
    local g = { x = 0, y = 0, rowH = 0, width = body:GetWidth() or SECTIONS_W }
    body.cells = {}
    function g:Add(w, h, caption)
        local span = math.max(w, CELL_MIN_W)
        if self.x > 0 and self.x + span > self.width then
            self.x, self.y, self.rowH = 0, self.y + self.rowH + CELL_GAP, 0
        end
        local cell = CreateFrame("Frame", nil, body)
        cell:SetSize(w, h)
        cell:SetPoint("TOPLEFT", body, "TOPLEFT", self.x, -self.y)
        body.cells[caption] = cell
        local cap = R.Caption(body, caption)
        cap:SetPoint("TOPLEFT", cell, "BOTTOMLEFT", 0, -4)
        self.x = self.x + span + CELL_GAP
        self.rowH = math.max(self.rowH, h + CAPTION_H)
        return cell
    end
    function g:Break()
        if self.x > 0 then self.x, self.y, self.rowH = 0, self.y + self.rowH + CELL_GAP, 0 end
    end
    function g:Height() return self.y + self.rowH end
    return g
end

function R.SampleButton(parent, w, h, text, template)
    local btn = CreateFrame("Button", nil, parent, template or "BackdropTemplate")
    btn:SetSize(w, h)
    local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetPoint("CENTER", btn, "CENTER", 0, 0)
    fs:SetText(text)
    btn.text = fs
    if btn.SetFontString then btn:SetFontString(fs) end
    return btn
end

--- The skin the showroom wears, by its label, for the footer.
local function wornLabel()
    local Skin = LibStub and LibStub("LibKa0s-Skin-1.0", true)
    if not Skin then return "?" end
    local source, key = Skin:GetChoice(addonName)
    if source == "eui" then return "EllesmereUI" end
    for _, def in ipairs(Skin:Skins()) do
        if def.key == key then return def.label or key end
    end
    return key
end

local function refreshFooter()
    if frame then frame.footer:SetLeft(L["Wearing %s"]:format(wornLabel())) end
end

local function widgets() return LibStub and LibStub("LibKa0s-Widgets-1.0", true) end

-- The window's footer (AD-89-ST, LibKa0s#89): the library's W.Footer, across the window's bottom edge
-- with no fill, a hairline in the skin's `divider` and a muted left line, painted for this owner. With
-- no library widgets, a bare frame of the same height with the same left line and setter, and no
-- hairline, so the body lays out the same.
local function buildFooter(f)
    local W = widgets()
    if W and type(W.Footer) == "function" then return W.Footer(f, { owner = addonName }) end
    local foot = CreateFrame("Frame", nil, f)
    foot:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, 0)
    foot:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, 0)
    foot:SetHeight(FOOTER_FALLBACK_H)
    foot.left = foot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    foot.left:SetPoint("LEFT", foot, "LEFT", FOOTER_FALLBACK_PAD, 0)
    foot.left:SetWordWrap(false)
    foot.left:SetJustifyH("LEFT")
    R.Paint("Text", foot.left, "muted")
    foot.SetLeft = function(self, text) self.left:SetText(type(text) == "string" and text or "") end
    return foot
end

local cull   -- THE CULL, below the sections; syncBar runs it on every scroll
local runOwed -- a section's owed redraws, run as it scrolls into view (beside the redraws, below)

-- The scrollbar follows the scroll frame (ST-03): its range and knob match the sections' overflow,
-- and it shows only while they overflow. `syncing` keeps the bar's own OnValueChanged from scrolling
-- back while the bar is being set. Every pass also culls the sections to the view (THE CULL).
local function syncBar()
    if not frame then return end
    local scroll, bar = frame.scroll, frame.scrollBar
    local range = tonumber(scroll:GetVerticalScrollRange()) or 0
    local y = tonumber(scroll:GetVerticalScroll()) or 0
    frame.syncing = true
    bar:SetMinMaxValues(0, math.max(0, range))
    bar:SetValue(math.max(0, math.min(range, y)))
    frame.syncing = false
    local track, view = tonumber(bar:GetHeight()) or 0, tonumber(scroll:GetHeight()) or 0
    if range > 0 and track > 0 and view > 0 then
        frame.thumb:SetHeight(math.max(MIN_THUMB, track * view / (view + range)))
    end
    bar:SetShown(range > 0)
    cull()
end

-- Mouse-wheel scrolling over the sections or the bar, clamped to the scroll range.
local function onWheel(_, delta)
    local scroll = frame.scroll
    local range = tonumber(scroll:GetVerticalScrollRange()) or 0
    local y = (tonumber(scroll:GetVerticalScroll()) or 0) - delta * SCROLL_STEP
    scroll:SetVerticalScroll(math.max(0, math.min(range, y)))
    syncBar()
end

-- A drag of the knob, or a click on the corridor, scrolls the sections.
local function onBarValue(_, value)
    if not frame or frame.syncing then return end
    frame.scroll:SetVerticalScroll(value)
end

-- The scrollbar at the body's right edge, beside the sections: a corridor and one knob, painted by
-- the facade's ScrollBar (the debug console's shape). Hidden until syncBar finds an overflow.
local function buildScrollBar(f, body)
    local bar = CreateFrame("Slider", nil, body)
    bar:SetOrientation("VERTICAL")
    bar:SetWidth(BAR_W)
    bar:SetPoint("TOPRIGHT", f.scroll, "TOPRIGHT", BAR_GAP + BAR_W, 0)
    bar:SetPoint("BOTTOMRIGHT", f.scroll, "BOTTOMRIGHT", BAR_GAP + BAR_W, 0)
    bar:SetMinMaxValues(0, 0)
    bar:SetValueStep(1)
    bar:SetValue(0)
    bar:EnableMouseWheel(true)
    bar:SetScript("OnMouseWheel", onWheel)
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints()
    local thumb = bar:CreateTexture(nil, "ARTWORK")
    thumb:SetSize(BAR_W, 36)
    bar:SetThumbTexture(thumb)
    bar:SetScript("OnValueChanged", onBarValue)
    bar:Hide()
    f.scrollBar, f.track, f.thumb = bar, track, thumb
end

-- ── THE SECTIONS, FIRST VIEW FIRST (PL-R-LibKa0sSkinTester, F1) ─────────────────────────────
--
-- The perf run's audit (Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md,
-- SkinTester rank 1): building all twelve sections in the open's frame was some 340 frames, about
-- 25-60 ms in the client against the owner's 50 ms first-open budget (performance-§13). Now every
-- section gets its holder and its title at once, but only the sections the first view shows build
-- in the open's frame. Each other holder shows the library's loading state (W.LoadingState) at a
-- placeholder height, and LibKa0s-Stepper-1.0 builds them one a frame after the open, in order,
-- re-laying the stack as each lands. The stepper runs in combat too (the showroom is plain frames)
-- and is canceled at the stand-down and on every close, Escape included; the next open starts it again
-- from where it stopped. Where it
-- cannot arm (no Stepper, or a client with no C_Timer.NewTimer, as this repo's mock) the rest
-- builds at once, as before.

local PLACEHOLDER_H = 40     -- a pending section's height: its loading line under its title
local pending = {}           -- the section records still to build, in registration order
local builder                -- the Stepper; false where none can be made

--- The sections' viewport height, by the fixed window's arithmetic (the title bar, the footer, the
--- gutters, the selector and its gap). Not the scroll frame's GetHeight: on the first build the
--- client has not laid the frame out yet, and the answer would hang on that, where the window's
--- size is fixed (960 x 640) and this is exact for it.
local function viewHeight(f)
    local foot = tonumber(f.footer and f.footer:GetHeight()) or FOOTER_FALLBACK_H
    local sel = tonumber(f.selector and f.selector:GetHeight()) or 0
    return HEIGHT - TITLE_H - foot - 2 * BODY_INSET - sel - 12
end

--- Lay the stack out: each holder under the last, at its built height or the placeholder's, and the
--- scroll child's height their sum. Run once a holder lands, so the scrollbar follows.
local function layoutSections(content)
    local y = 0
    for _, sec in ipairs(sections) do
        local holder = content.holders[sec.key]
        if holder then
            holder.y = y
            holder:ClearAllPoints()
            holder:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -(y + SECTION_TITLE_H))
            y = y + SECTION_TITLE_H + (holder.h or PLACEHOLDER_H) + SECTION_GAP
        end
    end
    content:SetHeight(math.max(1, y))
end

--- Build one section into its holder. Protected: a section that raises must not leave a half-built
--- window cached for the session. Its holder keeps a caption saying so, and the sections after it
--- build as usual. The window is built once a session, so the error is kept: its line is held until
--- logging is turned on, and the diagnostics report lists it.
local function buildSection(content, sec)
    local holder = content.holders[sec.key]
    local ok, built = pcall(sec.build, holder, paint)
    local h
    if ok then
        h = tonumber(built) or 0
    else
        failed[#failed + 1] = { key = sec.key, err = built }
        NS.DebugAtEnable("Showroom", "section %s failed: %s", sec.key, built)
        local note = R.Caption(holder, L["This section could not be built. /st diagnostics says why."])
        note:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
        h = SECTION_TITLE_H
    end
    if holder.loading then holder.loading:Hide() end
    holder.h = h
    holder:SetHeight(h)
    content.sections[sec.key] = holder
end

--- The next pending section, built, and the stack re-laid. Answers true when none is left (the
--- stepper's step: one section is one step).
local function buildNext()
    local sec = table.remove(pending, 1)
    if sec and frame then
        buildSection(frame.content, sec)
        layoutSections(frame.content)
        cull()
    end
    return #pending == 0
end

--- Every pending section now, in the caller's frame: the fallback where no stepper can arm.
local function drainPending()
    while #pending > 0 do buildNext() end
end

local function stepper()
    if builder ~= nil then return builder or nil end
    local Stepper = LibStub and LibStub("LibKa0s-Stepper-1.0", true)
    if not (Stepper and type(Stepper.New) == "function") then
        builder = false
        return nil
    end
    builder = Stepper:New({
        name      = "showroom sections",
        step      = function() return buildNext() end,
        combat    = "run",
        lifecycle = NS.Lifecycle,
        debug     = function(tag, msg) NS.Debug("Showroom", "%s: %s", tag, msg) end,
        onDone    = function() if frame then syncBar() end end,
    })
    return builder
end

--- Start (or resume) the stepped build of what is pending; builds it all now where no stepper arms.
local function stepPending()
    if #pending == 0 then return end
    local st = stepper()
    if st and (st:IsRunning() or st:Start()) then return end
    drainPending()
end

-- ── THE CULL (PL-R-LibKa0sSkinTester, F3) ────────────────────────────────────────────────────
--
-- The audit's rank 3: a skin change repainted every frame recorded in all twelve sections, most of
-- them scrolled out of view (about 1,600 widget calls and 260 KB a change). LibKa0s-Skin-1.0 minor
-- 20 (v1.137.0, X-3) repaints only frames visible now and paints a hidden one as it next shows. A
-- scroll frame clips but does not hide, so the showroom hides each section holder that lies wholly
-- outside the view (CULL_MARGIN px of slack either side) and shows it as it scrolls in: a skin change
-- then repaints the sections on screen, and each other section paints once, when it comes into view,
-- in the skin worn then. A holder is shown or hidden only when its state changes, so a scroll that
-- moves no section across the edge costs one walk of twelve numbers. Titles stay: they are the
-- scroll child's font strings, painted at once.

local CULL_MARGIN = SECTION_GAP
local cullOn = true   -- R.SetCull(false): every section shown and redrawn, as before the cull

--- Turn the cull on (the default) or off. Off, every section holder shows and every redraw runs on
--- each change: the headless suites that read a section's paint after a skin change use it, since
--- this repo's mock has no scroll model to bring a section into view.
function R.SetCull(on)
    cullOn = on ~= false
    if frame then cull() end
end

cull = function()
    local content = frame and frame.content
    if not (content and content.holders) then return end
    local top = tonumber(frame.scroll:GetVerticalScroll()) or 0
    local bottom = top + viewHeight(frame)
    for _, sec in ipairs(sections) do
        local holder = content.holders[sec.key]
        if holder and holder.y then
            local y0 = holder.y - CULL_MARGIN
            local y1 = holder.y + SECTION_TITLE_H + (holder.h or PLACEHOLDER_H) + CULL_MARGIN
            local inView = (not cullOn) or (y1 > top and y0 < bottom)
            if holder.inView ~= inView then
                holder.inView = inView
                if inView then
                    holder:Show()
                    if holder.redrawOwed then runOwed(sec.key, holder) end
                else
                    holder:Hide()
                end
            end
        end
    end
end

-- The sections, stacked in a scroll child: each a title in the heading role over its body. The
-- first view's sections build now; the rest wait for the stepper (THE SECTIONS above).
local function buildSections(content, width, viewH)
    content.sections, content.holders = {}, {}
    local W = widgets()
    local y = 0
    for _, sec in ipairs(sections) do
        local holder = CreateFrame("Frame", nil, content)
        holder:SetWidth(width)
        local title = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        title:SetPoint("BOTTOMLEFT", holder, "TOPLEFT", 0, 6)
        title:SetText(sec.title)
        R.Paint("Text", title, "heading")
        holder.title = title
        content.holders[sec.key] = holder
        if y == 0 or y < viewH then
            buildSection(content, sec)
        else
            if W and type(W.LoadingState) == "function" then
                holder.loading = W.LoadingState(holder, { owner = addonName, anchor = "TOP" })
                holder.loading:Show()
            end
            holder:SetHeight(PLACEHOLDER_H)
            pending[#pending + 1] = sec
        end
        y = y + SECTION_TITLE_H + (holder.h or PLACEHOLDER_H) + SECTION_GAP
    end
    layoutSections(content)
    cull()
end

-- The title marks (AD-86-ST, LibKa0s#86; standalone-windows' *Title-bar controls*): the library's
-- W.HeaderButtons strip, left to right minimize . settings . close, 6 px from the bar's right corner
-- and 6 px apart. The minimize mark (MIN-ST, WidgetsHeader 5) reads the stored state and its click
-- writes it (THE FOLD above); a Widgets without `Fold` draws none. The close is Core's, built with this addon as owner, and hides the showroom; the settings
-- mark opens this addon's settings through the opener its launcher registered (Core's OpenSettings
-- by this folder). No hideOnSettings: the showroom is MEDIUM, under the settings panel, and the skin
-- rows there are meant to be read beside it. With no library widgets, the close alone, as before.
-- Answers the close and the Header's `right` list (the strip's, outermost first).
local function buildMarks(f, bar)
    local W = widgets()
    if W and type(W.HeaderButtons) == "function" then
        local minimize = type(W.Fold) == "function" and { get = folded, onClick = toggleFold } or nil
        local hb = W.HeaderButtons(bar, { owner = addonName, frame = f, close = function() R.Hide() end,
            minimize = minimize })
        f.headerButtons = hb   -- spec.frame's record, kept explicit for the reader
        f.close, f.settings, f.minimizeButton = hb.close, hb.settings, hb.minimize
        return hb.close, hb.right
    end
    local close = NS.MakeCloseButton(bar, function() R.Hide() end)
    if close then
        close:SetPoint("RIGHT", bar, "RIGHT", -6, 0)
        f.close = close
    end
    return close, { close }
end

--- The Master Opacity value; at 0 or below the window would be invisible yet still take the mouse.
local function opacity()
    local p = profile() or {}
    return tonumber(p.alpha) or 1
end

-- ── THE FADE (FF-2, LibKa0s#98) ──────────────────────────────────────────────────────────────
--
-- standalone-windows' *Fading in and out* (WowAddonStandards v2.133.0): the window fades in on every
-- show and out on every hide through LibKa0s-Widgets-1.0's fader, owned by this addon, so the General
-- page's Window tab (general.fade, fadeIn, fadeOut; core/LibKa0sSkinTester.lua registers them) sets
-- its speed. Its resting alpha is the Master opacity, read live, so a fade-in ends at it and a
-- fade-out puts it back on the hidden frame. Every show and hide goes through the fader (a bare
-- Show during a fade-out would still end in the fader's Hide), and R.IsShown answers the LOGICAL
-- state: false from the start of a fade-out, so a second toggle then reverses it. Escape hides at
-- once (UISpecialFrames); the fader sees that at its next step. Without the library's fader the
-- window shows and hides at once, as before.
local function attachFader(f)
    local W = LibStub and LibStub("LibKa0s-Widgets-1.0", true)
    if not (W and type(W.Fader) == "function") then return nil end
    return W.Fader(f, { owner = addonName, alpha = function() return opacity() end })
end

local function build()
    local t0 = Perf.on and debugprofilestop()
    local f = CreateFrame("Frame", WINDOW_NAME, UIParent, "BackdropTemplate")
    f:SetSize(WIDTH, HEIGHT)
    f:SetFrameStrata(LAYERS.STRATA.WINDOW)
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:Hide()
    f.fader = attachFader(f)
    if not NS.Windows.Restore(WINDOW_NAME, f) then anchorDefault(f) end

    local bar = CreateFrame("Frame", nil, f, "BackdropTemplate")
    bar:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    bar:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
    bar:SetHeight(TITLE_H)
    bar:EnableMouse(true)
    bar:RegisterForDrag("LeftButton")
    bar:SetScript("OnDragStart", function() f:StartMoving() end)
    bar:SetScript("OnDragStop", function() onDragStop(f) end)
    bar.title = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    bar.title:SetPoint("CENTER", bar, "CENTER", 0, 0)
    bar.title:SetText(NS.BRAND_SHORT .. " \194\183 " .. L["Skin showroom"])   -- name, middle dot, view (standalone-windows)
    f.titleBar = bar

    local close, right = buildMarks(f, bar)

    local footer = buildFooter(f)
    f.footer = footer

    -- The body: the swatch selector on top, the sections scrolling below it.
    local body = CreateFrame("Frame", nil, f)
    body:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", BODY_INSET, -BODY_INSET)
    body:SetPoint("BOTTOMRIGHT", footer, "TOPRIGHT", -BODY_INSET, BODY_INSET)
    f.body = body

    f.selector = NS.Selector.Build(body)
    f.selector:SetPoint("TOPLEFT", body, "TOPLEFT", 0, 0)

    local scroll = CreateFrame("ScrollFrame", nil, body)
    scroll:SetPoint("TOPLEFT", f.selector, "BOTTOMLEFT", 0, -12)
    scroll:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", -(BAR_GAP + BAR_W), 0)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", onWheel)
    scroll:SetScript("OnScrollRangeChanged", syncBar)
    scroll:SetScript("OnVerticalScroll", syncBar)
    scroll:SetScript("OnSizeChanged", syncBar)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetWidth(SECTIONS_W)
    scroll:SetScrollChild(content)
    f.scroll, f.content = scroll, content
    buildScrollBar(f, body)
    f.fold = buildFold(f)

    -- noTopBar: the TitleBar paints title.bg itself, so the Shell's band under it would paint it a
    -- second time (a translucent band reading twice as strong). The collection's convention (R4-ST4).
    R.Paint("Shell", f, { noTopBar = true })
    R.Paint("TitleBar", bar, { text = bar.title })
    -- The header on the band (LibKa0s v1.85.0 R5-L3): the bar takes the band's rect and the title and
    -- close sit on its middle at y 0, in every skin, a 2 px edge and EllesmereUI's 25 px bar included.
    -- The anchors above stay as the no-library fallback, where both calls are no-ops.
    f.band = R.Paint("Band", f)
    R.Paint("Header", f, { title = bar.title, right = right, bars = { bar } })
    if close then R.Paint("CloseButton", close) end
    R.Paint("ScrollBar", f.scrollBar, { track = f.track, thumb = f.thumb })
    -- Cached only once the chrome is up: a raise above leaves `frame` nil, so the next open builds
    -- afresh instead of showing a broken window for the session. The sections below are protected.
    frame = f
    buildSections(content, SECTIONS_W, viewHeight(f))
    refreshFooter()
    R.ApplyWindowSettings()
    -- Escape hides the frame itself, past R.Hide, so a build still under way stops here too. Asked of
    -- the window's own state: hiding the whole interface fires OnHide on an open showroom, and nothing
    -- would start its build again.
    f:HookScript("OnHide", function(self)
        if self:IsShown() then return end
        if builder then builder:Cancel() end
        if closing then closing = false else NS.Debug("Showroom", "hidden (Escape)") end
    end)
    if t0 then Perf.Note("build", debugprofilestop() - t0) end
    NS.Debug("Showroom", "built")
    return f
end

--- Applies the Master controls' scale and opacity to a built window; a no-op before the first open.
--- A saved place is re-anchored at the new scale, so the window keeps its screen point.
--- At opacity 0 the window closes rather than sit invisible over 960x640 of the screen, taking every
--- click there (R.Show refuses until the opacity is raised).
function R.ApplyWindowSettings()
    if not frame then return end
    local p = profile() or {}
    frame:SetScale(tonumber(p.scale) or 1)
    NS.Windows.Restore(WINDOW_NAME, frame)   -- the saved screen point, at the new scale
    -- The fader's resting alpha (THE FADE): a shown window takes it at once and a fade-in under way
    -- ends at it. A bare SetAlpha would be overwritten at the next fade.
    if frame.fader then frame.fader:SetRestingAlpha(opacity()) else frame:SetAlpha(opacity()) end
    if opacity() <= 0 then return R.Hide() end
    if frame:IsShown() and owesLay(frame) then layFold(frame) end   -- a hidden one is laid at its show
end

--- Lay the fold out from the stored state (the `minimized` row's onChange); a no-op before the first
--- open and while hidden, since R.Show lays it.
function R.ApplyFold()
    if frame and frame:IsShown() then layFold(frame) end
end

--- Whether the profile stores the showroom folded.
function R.IsFolded() return folded() end

--- Reset position: forgets the saved anchor and centers the window.
function R.ResetPosition()
    NS.Windows.Forget(WINDOW_NAME)
    if frame then
        anchorDefault(frame)
        if frame:IsShown() and owesLay(frame) then layFold(frame) end
    end
    NS.Debug("Showroom", "position reset")
end

--- The showroom window itself, the window group its body tooltips open beside; nil before the first open.
function R.Frame()
    return frame
end

--- The swatch selector of the built window; nil before the first open.
function R.Selector()
    return frame and frame.selector
end

--- A built section's holder; nil before the first open and while the section is pending.
function R.Section(key)
    return frame and frame.content.sections[key]
end

--- A section's holder, built or pending (a pending one carries .loading); nil before the first open.
function R.Holder(key)
    return frame and frame.content.holders[key]
end

--- The registered sections' keys, in layout order.
function R.SectionKeys()
    local keys = {}
    for i, sec in ipairs(sections) do keys[i] = sec.key end
    return keys
end

--- Whether the window is open: the fader's LOGICAL state (false while it fades out), THE FADE.
function R.IsShown()
    if frame == nil then return false end
    if frame.fader then return frame.fader:IsShown() == true end
    return frame:IsShown() == true
end

--- Says, in chat and in the trace, why the window does not open; answers whether it does not.
local function refused()
    local refusal, why = NS.StandDownRefusal()
    if not refusal and opacity() <= 0 then
        refusal = NS.L["The skin showroom's opacity is 0: raise Master opacity on General > Master controls to open it."]
        why = "opacity is 0"
    end
    if not refusal then return false end
    NS.Debug("Showroom", "not opened: %s", why)
    NS.Print(refusal)
    return true
end

--- Opens the window, unless the addon is stood down or the opacity is 0, in which case the refusal
--- line says why.
function R.Show()
    if refused() then return end
    local timer
    if not frame then timer = NS.DebugLog and NS.DebugLog.OpenTimer and NS.DebugLog:OpenTimer("showroom", "open") end
    local f = frame or build()
    if timer then
        timer:Mark("build")
        -- Done checks the flag inside, so the text is built only while it will be written.
        timer:Done(NS.State.debug
            and ("%d of %d sections, %d stepped"):format(#sections - #pending, #sections, #pending) or nil)
    end
    stepPending()
    if redrawPending then
        redrawShowroom()
        NS.DebugLog.DebugForget(HELD_KEY)
        NS.Debug("Showroom", "held redraw done")
    end
    if not escListed and type(UISpecialFrames) == "table" then
        escListed = true
        table.insert(UISpecialFrames, WINDOW_NAME)
    end
    closing = false
    -- Through the fader (THE FADE): a fade-in, or the reversal of a fade-out under way.
    if f.fader then f.fader:Show() else f:Show() end
    -- Shown first, so a folded window's top-left pin reads where the expanded one sits.
    if owesLay(f) then layFold(f) end
    syncBar()
    NS.Debug("Showroom", "shown")
end

--- Closes the window. A stepped build still under way is canceled with it (stepped work stops on
--- hide, performance-§13); the next R.Show resumes it from the next pending section. Escape, which
--- hides the frame without coming here, cancels it through the window's OnHide (build, above).
function R.Hide()
    if builder then builder:Cancel() end
    if R.IsShown() then
        closing = true
        if frame.fader then frame.fader:Hide() else frame:Hide() end
        NS.Debug("Showroom", "hidden")
    end
end

--- `/st show`, the launcher's Show window entry (toggleWindow) and the key binding: one handler.
function R.Toggle()
    if R.IsShown() then return R.Hide() end
    R.Show()
end

--- The latch's teardown: the window closes and stays closed until the addon stands up again.
function R.StandDown()
    if builder then builder:Cancel() end
    R.Hide()
end

--- Nothing reopens on stand-up; the window opens only when the player asks.
function R.StandUp() end

--- A read-only view for the diagnostics report: counters, never a build.
function R.Snapshot()
    local used = 0
    for _ in pairs(R.used) do used = used + 1 end
    return { built = frame ~= nil, shown = R.IsShown(), sections = #sections, primitives = used,
        pending = #pending, failed = failed }
end

-- The sections' redraws: the values a section reads from the skin rather than paint the library
-- records. Each section hands its redraw here instead of listening on OnLooksChanged by itself, so
-- the one listener below runs them all inside the `repaint` bracket (performance-§3).
local redraws = {}

--- Registers a section's redraw, run on every skin change after the selector and the footer. With
--- the section's `key`, a change while that section is out of view (THE CULL) only marks it owed,
--- and the redraw runs once as the section scrolls in.
function R.OnRedraw(fn, key)
    redraws[#redraws + 1] = { fn = fn, key = key }
end

runOwed = function(key, holder)
    holder.redrawOwed = nil
    for i = 1, #redraws do
        if redraws[i].key == key then redraws[i].fn() end
    end
end

-- The showroom's redraw of what the skin's values feed: the selector, the footer and every section.
-- The bracket measures the whole skin change as the player sees it: ONE pass, so one Note.
redrawShowroom = function()
    local t0 = Perf.on and debugprofilestop()
    redrawPending = false
    NS.Selector.Refresh(frame.selector)
    refreshFooter()
    local holders = frame.content.holders or {}
    for i = 1, #redraws do
        local r = redraws[i]
        local holder = r.key and holders[r.key]
        if holder and holder.inView == false then holder.redrawOwed = true else r.fn() end
    end
    if t0 then Perf.Note("repaint", debugprofilestop() - t0) end
end

-- A skin change repaints every frame recorded for this owner (the library's Repaint), then fires
-- this. THE ONE-WAY EXCEPTION (slash-commands-§7): the library offers no unregister, so the listener
-- stays registered through a stand-down and gates its own body instead. It redraws only a built,
-- shown window on a standing-up addon; otherwise it marks the redraw pending and R.Show runs it
-- before the window is drawn. Nothing built means nothing to redraw: the first build paints the
-- skin worn. (A stand-down hides the window, so the shown test alone would cover it; the disabled
-- state is named as well so the gate says what it gates on.)
if NS.Skin and NS.Skin.OnLooksChanged then
    NS.Skin.OnLooksChanged(function(source, skin)
        if not frame then return end
        if NS.IsStoodDown() or not frame:IsShown() then
            redrawPending = true
            NS.DebugChanged(HELD_KEY, "Showroom", "look changed to %s:%s: redraw waits for the window",
                source, skin)
            return
        end
        redrawShowroom()
        NS.Debug("Showroom", "redrawn in %s:%s", source, skin)
    end)
end

-- The Show window key binding (launcher-§6). The button's name is permanent: the client stores the
-- player's key against it, so a rename silently unbinds it.
NS.TOGGLE_BUTTON  = "LibKa0sSkinTesterToggleShowroom"
NS.TOGGLE_COMMAND = ("CLICK %s:LeftButton"):format(NS.TOGGLE_BUTTON)
do
    local button = CreateFrame("Button", NS.TOGGLE_BUTTON, UIParent)   -- plain, not secure
    button:RegisterForClicks("AnyDown")                               -- one press, one toggle
    button:SetScript("OnClick", function() R.Toggle() end)
    button:Hide()
    -- The section title in Options -> Keybindings, the brand (launcher-§1).
    BINDING_HEADER_LIBKA0SSKINTESTER = NS.BRAND_NAME
    -- The label's global name holds a space and a colon, so no identifier can spell it.
    rawset(_G, ("BINDING_NAME_%s"):format(NS.TOGGLE_COMMAND), L["Toggle the skin showroom"])
    -- In Bindings.xml order; the General page's Keybindings tab and the suite read it.
    NS.BINDINGS = {
        { command = NS.TOGGLE_COMMAND, tooltip = L["Shows or hides the skin showroom."] },
    }
end

