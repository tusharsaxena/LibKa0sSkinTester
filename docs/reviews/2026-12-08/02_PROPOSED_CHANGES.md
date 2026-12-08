# Proposed changes: Ka0s Skin Tester, review of 2026-12-08

**Standard resolved:** v2.127.0 (2026-12-07), read from the sibling checkout `../WowAddonStandards` at `969d90b` (clean, equal to `origin/master`). Every change below was checked against it as a constraint on the remedy. This is not a compliance audit.

**Scope:** the 15 findings in `01_FINDINGS.md` (Medium F-001 to F-005, Low F-006 to F-015). No change below targets a path under `libs/` or `tests/_kit/`.

## HLD: themes

### T1. Make the perf evidence say what it claims (F-001, F-005)

**Rationale.** The `repaint` bucket wraps one listener out of nine, and no case shows that either bucket is reached. A first capture taken today would understate the skin-change cost, and nothing would catch it.

**Direction.** The addon's own skin-change work moves into a **single** `OnLooksChanged` listener that runs the section redraws in order. The `repaint` bracket wraps that one listener. Each section module keeps its redraw function and registers it with the showroom (`R.OnRedraw(fn)`) instead of registering directly with the facade. An integration case then turns capture on and asserts both keys get a `Note`.

**Alternatives rejected.**
- A `within` child bucket per section listener. This brackets eight more paths that each run once per click and reads as noise. performance-§3 says "SHOULD bracket the addon's real hot paths and nothing else".
- Wrapping `NS.ApplySkinChoice` instead. That would put the library's `Skin:Repaint` inside the addon's bucket, and `docs/performance.md:16-17` deliberately leaves that "the library's to measure".
- Re-labeling the bucket "selector refresh". That makes the report honest but useless.

**Trade-off.** One registration point gives the sections a fixed redraw order (registration order). Today's order is TOC order, so nothing moves.

### T2. Stop paying for skin changes the showroom cannot show (F-002)

**Rationale.** The font widths are constant for a session's set of registered faces, but they are recomputed on every change. Every redraw also runs while the window is hidden or the addon is stood down.

**Direction.**
- **(a)** Cache `F.Measure()`'s rows. Invalidate the cache when LibSharedMedia registers a font, through the `LibSharedMedia_Registered` callback filtered to `mediatype == "font"` (`F.Invalidate()`), and before `/st widths` (an explicit act always measures fresh).
- **(b)** T1's single listener returns early when the window is not shown, and marks the sections dirty. `R.Show` runs a pending redraw before `f:Show()`.

That removes the redraws from the disabled path too, because the stand-down closes the window. It does so without a second teardown path (anti-pattern #85, slash-commands-§7): the latch's one `StandDown` is unchanged, and the listener is setup that a hidden window simply ignores.

**Alternatives rejected.**
- Unregistering the listeners at stand-down and re-registering at stand-up. That is a second registration lifecycle the latch would have to drive, and the facade's `OnLooksChanged` has no unregister. Gating on `IsShown` gives the same result with no new state.
- Measuring widths once at build only. A media pack registering after the build would leave the ratios wrong for the session.

**Trade-off.** A redraw deferred to `Show` puts one redraw on the open path. That is one click, not a hot path.

### T3. Make the `/st` collision check see Ace-on-Ace and cost less (F-003, F-014)

**Direction.**
- Register `st` with a **function reference** the addon keeps (`NS.SlashHandler`), not a method name, so the handler's identity can be compared.
- In `OnInitialize`, **before** registering, record whether `SlashCmdList.ACECONSOLE_ST` already exists. If it does, an earlier AceConsole addon owns `/st`.
- In `OnEnable`, three cases mean another addon holds `/st`:
  - the pre-registration probe found `ACECONSOLE_ST` taken;
  - `SlashCmdList.ACECONSOLE_ST ~= NS.SlashHandler` (a later AceConsole addon overwrote it);
  - a non-Ace `SLASH_<NAME><n> == "/st"` is found by iterating `SlashCmdList`'s keys (F-014) instead of `pairs(_G)`.
- On a hit, leave `/st` alone, print the existing line, and switch the help and landing rows to `/skintester` (`slash = "/skintester"` passed at `:New` is fixed at file load, so this needs a small `NS.SlashDisplay()` read by `LandingRows`).

**Standards.** slash-commands-§1 keeps AceConsole as the registrar, so a hand-written `SLASH_ST1` is rejected (it has no `AceConsole.commands` entry and cannot be deregistered). The landing-row change must go through the Slash library's own surface. If the library has no way to rename the displayed root after `:New`, the compliant route is an **additive** descriptor field upstream (`displaySlash = function`), not a host fork of `HelpRows`/`LandingRows` (anti-pattern #47). In that case the help-row half is deferred to an upstream request and only the detection half lands here.

**Alternative rejected.** Dropping `/st` for good in favor of `/skintester`. That is a UX regression for every player without a collision.

### T4. Isolate a sample's failure (F-004)

**Direction.** In `buildSections`, call each `sec.build` through `pcall`. When it raises, put a one-line caption in the holder ("<title>: this section failed to build — /st debug for the error"), log it once through `NS.DebugErrorOnce("Showroom", "section '"..key.."'", err)`, and keep going. In `build()`, publish `frame = f` only after the sections are built, so a raise in the window chrome itself leaves `frame` nil and the next `Show` retries.

**Standards.** debug-logging-§8 makes this the one-line-per-distinct-error rule, and `NS.DebugErrorOnce` already exists for it (`core/LibKa0sSkinTester.lua:20-23`). The caption is the addon's own text, routed through `NS.L`.

**Alternative rejected.** One `pcall` around all of `build()`. A single bad sample would still take every later section with it.

### T5. Small UX and correctness repairs (F-007, F-008, F-012, F-015)

- **F-007:** the launcher's `isEnabled` asks the `disabled` hold (`not NS.Lifecycle:IsHeld(NS.HOLD_DISABLED)`), matching the slash dispatcher's `isEnabled`, so the menu agrees with the panel (launcher-§2). Whether the library should then gray *Show window* under the perf hold alone is the library's call. Today the toggle's own refusal prints the perf line, which is right (slash-commands-§7, *Which refusal, by hold*).
- **F-008:** in `ApplyWindowSettings`, at an alpha of 0 the window also stops taking the mouse: `frame:EnableMouse(a > 0)` and `frame:SetPropagateMouseClicks`-free children are not enough, so the host sets `frame:SetAlpha(a)` and, when `a <= 0`, `frame:Hide()` with a one-line notice. **Preferred alternative:** an additive upstream field on `MasterControls` (`notes`/`limits` per row: `alpha = { min = 0.1 }`) so a windowed host can floor its opacity. Pick one with the owner. The host-side hide changes what "opacity 0" means and needs the owner's ruling. It is listed, not decided.
- **F-012:** call `self:SetUserPlaced(false)` in `onDragStop` after `StopMovingOrSizing`, the convention the library's `WidgetsDragPlace` already follows. Save the offsets divided back to unit scale (`x * scale`, `y * scale`) and restore them as `x / scale`, `y / scale` for the scale in effect, so a scale change keeps the window where it was dropped. Restore still runs before `ApplyWindowSettings`, so the restore reads the stored scale explicitly.
- **F-015:** `Selector.Pick` (and `PickSource`) also writes when the **stored** half differs from the key picked, even if the applied choice did not change, so a stale key gets repaired. The "current skin is no change" case stays a no-op when stored equals picked (`tests/test_selector.lua:156-165` keeps passing).

### T6. Tests and the offline runner (F-005, F-006)

- **F-005:** a new suite, `tests/test_perf_buckets.lua`. It turns capture on (through the harness's own `OnCommand("start")` flow, or by setting the instance's gate the way the library's integration doc prescribes, and never by stubbing `NS.Perf`), drives the first `NS.Showroom.Show()` and one `NS.Selector.Pick`, and asserts a `Note` recorded under `build` and under `repaint`. Every negative assertion carries a `-- red under:` comment (testing-§12).
- **F-006:** pin the repaint ceiling **per client profile**: `REPAINT_MAX_API = { retail = 1624, forever = <measured> }`, keyed by the kit's active profile, with the Forever figure re-measured over five runs and its reason written beside it, as the file's own convention requires ("Raise a ceiling only by re-measuring and saying why"). `docs/performance.md`'s Ceiling column states both. Alternative rejected: alternating two skins whose per-client cost is equal. That hides a real per-client difference instead of pinning it.

### T7. Naming and comments (F-010, F-011)

Replace the retyped brand and folder literals with `NS.BRAND_NAME` / `addonName`. Rename `__wgDefaultsScheduled` to `__stDefaultsScheduled`. Correct the five stale comments listed in F-011, and make the locale header say what is routed and what is not.

## Upstream change-set (separate)

| Finding | Owning repo | File | Change | Minor bump | Consumer step |
|---|---|---|---|---|---|
| F-009 | LibKa0s | `LibKa0s/OptionsMedia.lua` | Publish a public, documented `MediaPicker(AceGUI, kind, opts)` (or public aliases of `__MediaWidgetType` / `__createLazyMedia`) for a host that wants the real media picker outside a settings page. Additive | OptionsMedia minor +1 | Re-vendor the whole `libs/LibKa0s/` and `tests/_kit/` into this addon at the release that ships it, as its own commit. Then switch `modules/ShowroomControls.lua:96-102` to the public member |
| (T3, conditional) | LibKa0s | `LibKa0s/Slash.lua` | Only if the Slash instance cannot already display another root after `:New`: an additive `displaySlash` descriptor field (a function read at render time) | Slash minor +1 | Re-vendor, then pass `displaySlash = NS.SlashDisplay` |
| (T5 F-008, alternative) | LibKa0s | `LibKa0s/OptionsComposeMaster.lua` | Only if the owner prefers it to the host-side hide: a per-row limit field on `MasterControls` so a windowed host can floor its opacity | OptionsCompose minor +1 | Re-vendor, then pass the floor |

F-013 is not an upstream change. It is this addon's re-vendor to the sweep's target tag, done by `/dev-copilot:wow-revendor-libka0s` as its own commit.

## LLD: per change

### C-01 (F-001, F-002b): one skin-change listener, bracketed, gated on the window

- **Files:** `modules/Showroom.lua`, `modules/ShowroomControls.lua`, `modules/ShowroomFonts.lua`, `modules/ShowroomHud.lua`, `modules/ShowroomOverlays.lua`, `modules/ShowroomOwner.lua`, `modules/ShowroomTextures.lua`, `modules/ShowroomValues.lua`, `modules/ShowroomWidgets.lua`.
- **Before:** each file ends with `if NS.Skin and NS.Skin.OnLooksChanged then NS.Skin.OnLooksChanged(redraw) end`, and `Showroom.lua:422-430` brackets only its own body.
- **After (sketch):**

```lua
-- modules/Showroom.lua
local redraws = {}            -- in registration (TOC) order
local dirty = false
function R.OnRedraw(fn) redraws[#redraws + 1] = fn end

local function redrawAll()
    if frame then NS.Selector.Refresh(frame.selector) end
    refreshFooter()
    for i = 1, #redraws do redraws[i]() end
end

if NS.Skin and NS.Skin.OnLooksChanged then
    NS.Skin.OnLooksChanged(function()
        if not R.IsShown() then dirty = frame ~= nil; return end
        local t0 = Perf.on and debugprofilestop()
        redrawAll()
        NS.Debug("Showroom", "skin changed")
        if t0 then Perf.Note("repaint", debugprofilestop() - t0) end
    end)
end
-- in R.Show, before f:Show():  if dirty then dirty = false; redrawAll() end
```

  Each section file's last line becomes `R.OnRedraw(redraw)`. ShowroomWidgets keeps its `W.CloseMenu()` inside its redraw. Its `R.IsShown()` check becomes redundant but harmless.
- **Risk:** the deferred redraw changes *when* hidden samples update, not *what* they show. Suites that change the skin with the window closed and then inspect a section (for example `tests/test_showroom_widgets.lua:578` "no row to repaint while hidden") must still see the post-show state. Check each `test_showroom_*` suite that reads a section after a hidden switch. The perf scenario keeps the window open, so its API count should not move. Its byte figure may move slightly. Re-measure, and re-pin only with the reason written beside it.
- **Test count:** +0 here (C-07 adds the cases).

### C-02 (F-002a): cache the width measurement

- **File:** `modules/ShowroomFonts.lua`.
- **After:** `local cache` is filled by `F.Measure()` on first need. `F.Invalidate()` clears it. LSM's `LibSharedMedia_Registered` callback calls `F.Invalidate()` (mediatype `font`), and so does `F.PrintWidths()` before measuring. `redraw()` reads the cache.
- **Risk:** a face that registers late must still invalidate the cache. The LSM callback covers it. `F.Measure()` keeps its current contract (fresh rows) for callers and tests.
- **Expected movement:** skinRepaint bytes/iter down by about 10 KB in the offline runner (scratch measurement: 274949.3 → 264805.0), API count unchanged offline (the probe's in-client calls are invisible to the mock). This is a note for the next release's regeneration, not a task to run the tool now.

### C-03 (F-003, F-014): collision detection that sees AceConsole

- **Files:** `core/LibKa0sSkinTester.lua` (registration), `settings/Slash.lua` (`NS.CheckSlashCollision`, `NS.SlashHandler`).
- **After (sketch):**

```lua
-- settings/Slash.lua
function NS.SlashHandler(input) Sl:OnSlash(input) end
NS.__stTakenAtInit = false           -- set by OnInitialize before it registers

function NS.CheckSlashCollision()
    local list = _G.SlashCmdList
    if type(list) ~= "table" then return false end
    local foreign = NS.__stTakenAtInit or (list.ACECONSOLE_ST ~= nil and list.ACECONSOLE_ST ~= NS.SlashHandler)
    if not foreign then
        for name in pairs(list) do
            if name ~= "ACECONSOLE_ST" then
                for i = 1, 9 do
                    local v = _G["SLASH_" .. name .. i]
                    if v == nil then break end
                    if type(v) == "string" and v:lower() == "/st" then foreign = true break end
                end
            end
            if foreign then break end
        end
    end
    if not foreign then return false end
    if not NS.__stTakenAtInit then Tester:UnregisterChatCommand("st") end   -- never unregister theirs
    NS.Print(L["Another addon already uses /st, so this one answers only to /skintester."])
    return true
end
```

  In `OnInitialize`: `NS.__stTakenAtInit = _G.SlashCmdList and _G.SlashCmdList.ACECONSOLE_ST ~= nil`, and **only when false** `self:RegisterChatCommand("st", NS.SlashHandler)`. `/skintester` is always registered.
- **Risk:** in the earlier-Ace case, `UnregisterChatCommand("st")` would delete the **other** addon's registration, because AceConsole keys by command. Hence the "never unregister theirs" guard and skipping our own registration. The loop bound of 9 matches the client's own `SLASH_<NAME><n>` scan. The `skintester` command uses a method name today, so pass `NS.SlashHandler` there too for symmetry.
- **Tests:** two new cases in `tests/test_slash.lua`. A **later** Ace addon overwrites `ACECONSOLE_ST`: one line, ours yields, and theirs still answers. An **earlier** Ace addon holds `ACECONSOLE_ST`: one line, we never register `st`, and theirs still answers. That is +2 cases.

### C-04 (F-004): section isolation and late publication

- **File:** `modules/Showroom.lua` (`buildSections`, `build`).
- **After:** `local ok, h = pcall(sec.build, holder, paint)`. If `not ok`: caption via `R.Caption(holder, L["%s: this section failed to build. Turn on /st debug for the error."]:format(sec.title))`, `NS.DebugErrorOnce("Showroom", "section '" .. sec.key .. "'", h)`, `h = CAPTION_H`. Move `frame = f` to just before `return f`. Because `buildSections`, `refreshFooter` and `ApplyWindowSettings` read `frame`, they take `f` explicitly, or the assignment moves after `buildSections` with those two calls after it.
- **Risk:** `syncBar`, `refreshFooter` and `R.ApplyWindowSettings` read the upvalue `frame`. Order them after the late assignment. A new locale key goes into `locales/enUS.lua`.
- **Tests:** +1 case in `tests/test_showroom.lua`: a registered test section that raises still yields a shown window whose later sections exist, and one `[Showroom]` debug line. `-- red under:` names removing the `pcall`.

### C-05 (F-007): launcher tick from the `disabled` hold

- **File:** `core/LauncherSetup.lua:57`.
- **Before → after:** `isEnabled = function() return not NS.IsStoodDown() end` → `isEnabled = function() return not (NS.Lifecycle and NS.Lifecycle:IsHeld(NS.HOLD_DISABLED)) end`
- **Risk:** under the perf hold alone *Show window* is no longer grayed by the library, and clicking it prints the toggle's own perf refusal (`tests/test_disabled.lua:247-254` already pins that line for the key). `tests/test_disabled.lua:211-229` (disabled hold) is unchanged.
- **Tests:** +1 case in `tests/test_launcher.lua`: under the perf hold alone, the menu's *Enabled* is ticked.

### C-06 (F-008, F-012, F-015): window and selector repairs

- **F-008:** owner decision first (see T5). If host-side: in `R.ApplyWindowSettings`, `if a <= 0 then frame:Hide() end`, with the Master opacity note telling the player that 0 closes the window. Do not hand-roll a floor on the composed row.
- **F-012:** `onDragStop`: `self:StopMovingOrSizing(); if self.SetUserPlaced then self:SetUserPlaced(false) end; NS.Windows.Save(WINDOW_NAME, self)`. `NS.Windows.PointOf` multiplies x and y by `frame:GetScale()`, and `Restore` divides by the scale the profile stores (passed in), so the saved point is scale-free. An existing saved point is read as-is the first time (no migration: it was saved at scale 1 for a default-scale player).
- **F-015:** in `Selector.Pick`, `local _, storedSkin = NS.SkinChoice(); if changed or storedSkin ~= key then NS.WriteSkinChoice(SOURCE, key) end`. Treat `PickSource` the same way.
- **Tests:** +1 case for each of F-012 (scale change keeps the drop point) and F-015 (a stale stored key is repaired by a click on the default card). That is +2.

### C-07 (F-005): the bucket-reached suite

- **File:** new `tests/test_perf_buckets.lua`, added to the runner's ordered suite list.
- **Cases (3):**
  - with capture on, the first `Show` notes `build`;
  - with capture on and the window shown, a `Selector.Pick` notes `repaint` exactly once per change;
  - with capture off, neither key receives a note. The last case is negative, so it carries `-- red under: a bracket that notes unconditionally`.
- **Count movement:** the suite goes 968 → 968 + 3 (C-07) + 2 (C-03) + 1 (C-04) + 1 (C-05) + 2 (C-06) = **977** passing if everything lands. `docs/test-cases.md` (regenerated with `lua tests/run.lua --list`) and the README `[tests]` badge move **in the same commit as each case**, never later (testing-§5).

### C-08 (F-006): per-profile repaint pin

- **File:** `tests/perf.lua:261`; `docs/performance.md` (Ceiling column).
- **After:** `local profile = os.getenv("KA0S_KIT_CLIENT") == "forever" and "forever" or "retail"`, `REPAINT_MAX_API = ({ retail = 1624, forever = <re-measured> })[profile]`, and the bytes the same way. Write the reason (the two skins' per-client cost on Forever) beside it.
- **Risk:** none at runtime. The scenarios are not test cases, so the badge does not move (testing-§7).

### C-09 (F-010, F-011): literals and comments

- **Files:** `settings/SchemaSetup.lua:39`, `settings/OptionsSetup.lua:103,218,230,342`, `modules/Diagnostics.lua:45,47-48`, `settings/Schema.lua:15,342-344`, `locales/enUS.lua:5`.
- **After:** `local BRAND = NS.BRAND_NAME` (Namespace loads first). `parentTitle = NS.BRAND_NAME`. `lib:GetChoice(addonName)` with `local addonName, NS = ...`. `__stDefaultsScheduled`. The five comments corrected to the current code.
- **Risk:** none. `tests/test_surface_parity.lua` does not read these strings. Check `tests/test_settings.lua` and `tests/test_panel.lua` for a literal `parentTitle` assertion and keep them passing.

### C-10 (F-013): re-vendor

Run `/dev-copilot:wow-revendor-libka0s` to the sweep's target tag as its own commit. It updates the `CLAUDE.md` provenance line, the payload, `tests/_kit/` and the `docs/revendor/` bundle. Re-measure `tests/perf.lua` afterwards. A re-vendor moves the repaint figures, and re-pinning them with the reason is part of that commit (`tests/perf.lua:258-259`).

## Standards conformance (per change)

| Change | Conformance |
|---|---|
| C-01 | Keeps one bracket per real path (performance-§2, performance-§3); no new bucket; no second teardown (slash-commands-§7, anti-pattern #85) |
| C-02 | No library code copied; LSM is the conventional media registry (library-stack) |
| C-03 | AceConsole stays the registrar (slash-commands-§1); no raw `SLASH_ST1`; any display change goes through the Slash library or an additive upstream field, never a host copy of its renderers (anti-pattern #47) |
| C-04 | One debug line per distinct error through the existing gate (debug-logging-§8); new text through `NS.L` (localization-§1) |
| C-05 | The launcher menu agrees with the panel (launcher-§2); refusal wording stays the library's and the dispatcher's (slash-commands-§7) |
| C-06 | Position stays in `db.global.windows` (standalone-windows: "MUST persist window position … in SavedVariables"); no new stored key; no migration needed |
| C-07 | Integration over the addon's own wiring, not a duplicate of library cases (testing-§8); falsifiable negatives (testing-§12); count and badge move in the same change (testing-§5) |
| C-08 | Ceilings stay measured, not derived from the run (performance-§9) |
| C-09 | No behavior change |
| C-10 | Vendored code is re-vendored whole, never edited (library-stack-§5, testing-§11) |

Rejected because the standard forbids it: patching `libs/LibKa0s/OptionsMedia.lua` to rename or alias the private members locally (library-stack-§5), and writing a host-side `HelpRows` override for the collision case (anti-pattern #47).
