# In-client smoke tests: Ka0s Skin Tester, review of 2026-12-08

These are the checks only the game client can verify, to run after the changes in `02_PROPOSED_CHANGES.md` land. The headless suites already ran in the review's measurement step and are not repeated here.

## Pre-flight

1. Headless gate first, from the repo root:
   - `lua tests/run.lua`
   - `KA0S_KIT_CLIENT=forever lua tests/run.lua`
   - `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`

   All three must be green, and the pass count must equal `docs/test-cases.md`'s Total and the README badge (expected 977 if every case in `02` lands).
2. Clients: Retail 12.1.5 (`## Interface: 120105`) **and** WoW Forever 1.60.1 (`16001`). Run every section on both unless it says otherwise.
3. `/console scriptErrors 1`, then `/reload`. Keep BugSack/BugGrabber if installed.
4. Start out of combat, on a profile that has closed the skin picker (or close it when it opens).
5. For F-003, have a throwaway third-party addon that registers `st` through AceConsole: `LibStub("AceConsole-3.0"):Embed(t); t:RegisterChatCommand("st", function() print("OTHER") end)`. Run it as `ZZTestSt` (loads after) and as `AATestSt` (loads before).

## Per-change tests

### C-01: one skin-change listener, bracketed, gated on the window

- **Setup:** showroom closed. Debug off.
- **Steps:**
  1. `/st show`, then pick Obsidian on the selector, then Glass.
  2. Close the showroom (Escape). Open General → Skin and pick Ember.
  3. `/st show`.
  4. `/st perf` and follow the guided capture (clean arm, then the suspended arm, no `/reload` between). During the clean arm, with the showroom open, click three different skin cards.
- **Expected:**
  1. Every section repaints at once on each pick.
  2. No Lua error while hidden.
  3. The showroom opens already in Ember: the Values swatches, Textures labels ("Texture: …"), HUD lines, Fonts outline line and toast row all show Ember, and none shows Glass.
  4. The report's `repaint` row shows 3 calls, with a per-call time clearly above zero and comparable to the open-path cost, not a near-zero figure.
- **Pass / Fail:** pass if steps 1, 3 and 4 hold and no error appears. Fail if a section shows the previous skin after the reopen, or if `repaint` reads near zero across three real changes.

### C-02: cached width measurement

- **Setup:** showroom open on Faces and widths.
- **Steps:**
  1. Note the ratio lines.
  2. Switch skins five times.
  3. `/st widths`.
  4. If a font pack is available, load it (or `/reload` with it enabled) and run `/st widths` again.
- **Expected:**
  1-2. The ratio lines are identical across the switches. Only colors and outline change.
  3. The console report matches the lines.
  4. The new faces appear and the ratios reflect them.
- **Pass / Fail:** pass if the ratios are stable across switches and refresh after a new face registers.

### C-03: `/st` collision, both Ace orders

- **Setup:** pre-flight item 5.
- **Steps:**
  1. With `ZZTestSt` enabled, `/reload`, read chat, then type `/st`.
  2. Type `/skintester show`.
  3. Disable `ZZTestSt`, enable `AATestSt`, `/reload`, and repeat steps 1-2.
  4. Disable both, `/reload`, and type `/st show`.
- **Expected:**
  1. At login, exactly one line: "Another addon already uses /st, so this one answers only to /skintester." `/st` prints `OTHER`.
  2. The showroom opens.
  3. The same as steps 1-2.
  4. No collision line, and the showroom opens.
- **Pass / Fail:** pass if both orders give one line and `/st` reaches the other addon. Fail if either order is silent, or if `/st` opens the showroom while the test addon is loaded.

### C-04: section isolation

- **Setup:** this needs a deliberately broken build. In a scratch copy only (never committed), make one section's build raise (e.g. `error("probe")` at the top of `ShowroomLists.lua`'s build).
- **Steps:**
  1. `/st debug on`, then `/st show`.
  2. Close and reopen the showroom.
- **Expected:**
  1. The window opens. "Lists" shows the one-line failure caption. Every section after Lists (Text, Panels, …, Library widgets) is present. The console shows exactly one `[Showroom]` line naming the section.
  2. No second console line, and the same window.
- **Pass / Fail:** pass if later sections render and the error is logged once.

### C-05: launcher tick under the perf hold

- **Steps:**
  1. Start `/st perf` and enter the suspended arm.
  2. Right-click the minimap button.
  3. Click *Show window*.
  4. Finish the capture.
- **Expected:**
  2. *Enabled* is **ticked**.
  3. One chat line, "Not available during a performance capture.", and no window.
  4. After the capture the menu is unchanged and *Show window* works.
- **Pass / Fail:** pass if *Enabled* stays ticked during the capture and the refusal is the perf line.

### C-06: window and selector repairs

- **F-012:**
  1. `/st show` and drag the window to the upper left.
  2. Set Master scale to 1.5 in General.
  3. `/reload` and `/st show`.

  → The window's top-left corner stays where it was dropped (within a few pixels) after the scale change and after the reload. Then click *Reset position*, `/reload` and `/st show` → the window is centered.
- **F-015:**
  1. Log out and edit `LibKa0sSkinTesterDB` so that `profiles["<yours>"].skin.skin = "retired-skin"`.
  2. Log in. `/st get skin.skin` reads `retired-skin`, and the showroom wears the client default.
  3. Click the default's card, then `/st get skin.skin`.

  → It now reads the default's key.
- **F-008 (only if the owner chose the host-side behavior):** set Master opacity to 0% with the showroom open → it closes. `/st show` at 0% → it does not open invisibly (whatever behavior the owner ruled). Click where the window was → the world receives the click.
- **Pass / Fail:** each sub-check as stated.

### C-07 / C-08 / C-09: headless-only

These need no in-client step beyond the pre-flight gate. C-09 changes only literals and comments. Confirm that the Settings → AddOns entry still reads "Ka0s Skin Tester", and that `/st diagnostics` still prints its `skin` section with `stored=` and `applied=` filled.

### C-10: re-vendor (F-013)

Load Ka0s Skin Tester together with Ka0s Loot History (or TradeCraft) after the re-vendor. Open the showroom → Library widgets → the toast row draws as SHOW-66 in `docs/smoke-tests.md` describes, with no Lua error. `/st diagnostics` reports no rejected events.

## Cross-addon (in-client half of the cross-addon pass)

With several roster addons loaded:

1. Type each one's root (for this addon, `/st` and `/skintester`) and confirm it reaches its own addon.
2. Open Settings → AddOns and confirm each addon appears exactly once, and each multi-page addon's pages appear once each.

## Regression suite

- `/reload` is clean. A fresh profile's first login opens the skin picker once, and Apply saves.
- `ADDON_LOADED` → `PLAYER_LOGIN` → `PLAYER_ENTERING_WORLD` produce no Lua error on either client.
- Enter combat with the showroom open (target dummy). Every sample stays drawn, `/st skin` refuses with the library's gray line, and leaving combat produces no error.
- Profile switch, copy and reset from the Profiles page each repaint the showroom to the incoming profile's skin.
- `/st disable`: the showroom closes, and `/st show` and the key binding each print the disabled line. Right-click the minimap button: *Enabled* is live and *Show window* is grayed. `/st enable` turns it back on.
- Open the settings panel and toggle every General row once. Nothing errors.

## Performance spot-check (F-001, F-002)

Run `/st perf` per the standard's two-arm protocol (clean arm first, suspended as the second arm, windows opened on the same combat state, no `/reload` between arms, no change of addon set between arms). Make three skin changes in the clean arm with the showroom open. Record the capture with `/dev-copilot:wow-perf-analysis` as a frozen `docs/perf-analysis/<YYYYMMDD-HHMMSS>/` bundle. Read the `build` and `repaint` **bucket figures**, not the frame-time delta. This is the addon's first committed capture, and it is the evidence C-01 and C-02 claim.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | |
| C-02 | | | |
| C-03 | | | |
| C-04 | | | |
| C-05 | | | |
| C-06 | | | |
| C-07 | | | headless only |
| C-08 | | | headless only |
| C-09 | | | |
| C-10 | | | |
| Cross-addon | | | |
| Regression | | | |
| Perf capture | | | |
