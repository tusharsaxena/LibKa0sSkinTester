# Review findings: Ka0s Skin Tester (LibKa0sSkinTester), 2026-12-08

**Verdict: minor issues.** Nothing here blocks shipping. Both gates are green on both clients. The five Medium findings are a perf bucket that measures less than it claims, wasted work on every skin change, a collision check with a blind spot, a build path that can cache a half-built window, and a test the standard requires that the suite does not have.

**Resolved scope:** `all`, meaning the whole repository at `3984ec7` on `feat/2026-12-08-collection-sweep` with a clean tree. That covers every authored file (`core/`, `defaults/`, `locales/`, `modules/`, `settings/`, `tests/` except `tests/_kit/`, the TOC, `Bindings.xml`, `.luacheckrc`, `.pkgmeta`, the root docs and `docs/`). `libs/` and `tests/_kit/` are vendored, so they were read only to judge how the addon uses them.

**Standards cross-check:** I read the sibling checkout `../WowAddonStandards` at `969d90b`. Its tree is clean and its HEAD equals `origin/master` (`git ls-remote`). That is standard **v2.127.0 (2026-12-07)**.

## Measurement run

Everything below was measured on 2026-12-08. Output went to a scratch path outside the repo, and nothing under the repo was written except this bundle.

| Suite | Result | Command (repo root unless noted) |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 85 files | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` |
| Headless suite, Retail profile | **pass**: 968 passed, 0 failed, 1 skipped (969) | `ka0s-bounded lua5.1 tests/run.lua` |
| Headless suite, Forever profile | **pass**: 968 passed, 0 failed, 1 skipped (969) | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/run.lua` |
| `--list` inventory, both profiles | **matches**: 1189 lines, the two profiles are identical, and both equal the committed `docs/test-cases.md` after CR-normalization (Total 968, Skipped 1). The README badge `Tests-968%2F968_passing` agrees | `ka0s-bounded lua5.1 tests/run.lua --list > <scratch>`; `diff <(tr -d '\r' < docs/test-cases.md) <(tr -d '\r' < <scratch>)` is empty |
| Offline perf, Retail | **ran, exit 0**: showroomToggle 1.0 api / 64.0 B; skinRepaint 1624.0 api / 274949.3 B (pin 1624 / 274970); applyScale and applyAlpha 2.0 api / 0.0 B | `ka0s-bounded lua5.1 tests/perf.lua` |
| Offline perf, Forever (extra, not named by CLAUDE.md) | **ran, exit 1**: skinRepaint 1649.5 api / 274949.0 B → `skinRepaint made 1649.5 API calls, over its pinned 1624` (F-006) | `KA0S_KIT_CLIENT=forever ka0s-bounded lua5.1 tests/perf.lua` |
| Complexity (sighted, kit rev 68) | **pass**: 0 warnings, 13469 NLOC / 1866 funcs, avg CCN 2.0, max CCN 14. No blind or crashed files reported | `ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` (Retail profile; the addon is `retail+forever`, not `forever`) |
| `make test` | **not applicable**: there is no root `Makefile` | none |
| Vendor sync | **clean**. `libs/LibKa0s/` equals `git -C ../LibKa0s archive v1.124.1 LibKa0s` after CR-normalization, except that the payload is pruned to the 12 icons `CLAUDE.md` declares (215 icons and `media/sounds/callout` absent by design). `tests/_kit/` equals `testkit/` at v1.124.1. The in-suite gate `test_vendor_sync.lua` (3 cases) passes. LibKa0s's newest tag is v1.128.0, so this addon is behind it. That is a re-vendor question, not a finding | `diff -rq --strip-trailing-cr <scratch>/LibKa0s libs/LibKa0s`; same for `testkit` vs `tests/_kit` |
| Cross-addon pass (21 roster addons, from `ADDONS.md`) | Class 1 **clean**. Class 2 **split** (F-013). Class 3 **clean**. Class 4 **clean**. See below | from the siblings directory, per the review brief's four loops |

**Cross-addon detail.** Provenance tags: 19 addons are at v1.124.1, LootHistory is at v1.128.0 and TradeCraft at v1.127.0, so a re-vendor sweep is in progress.

- **Class 1:** 40 roots and 0 duplicates. No raw `SLASH_*` assignment appears in any TOC-loaded file. This addon's roots are `st` and `skintester`.
- **Class 2:** two distinct minor lines, one shared by 19 addons and one by 2. LootHistory and TradeCraft carry `Feed:5 ForeverDB:5 Recipes:1` where this addon carries `Feed:4 ForeverDB:4`. This addon's line matches the per-major minors at v1.124.1 (29 majors in `tests/majors.lua`; 6390 payload files at the tag before icon pruning).
- **Class 3:** the reference is AbsorbTracker (202 files against this addon's 200). The only differences are icon pruning, and there are no edited payload bytes.
- **Class 4:** the Retail slot is uniformly `120105` and the Forever slot uniformly `16001`. This addon's line is `## Interface: 120105, 16001`, which is right for `retail+forever`.

**Committed artifacts that disagree with today's run**

- `docs/automated-tests/RESULTS.md` is **stale**. Its newest row, `20261104-044542`, measured `9c3debb`: 887 cases, 83 lint files, 12430 NLOC, 1741 funcs. The runner reports that bundle as "92 commit(s) behind HEAD". Today's run measured 969 cases, 85 files, 13469 NLOC and 1866 funcs. Max CCN 14 and 0 warnings still agree. A stale record is not non-compliance: it is regenerated at release.
- `docs/performance.md` matches the fresh Retail run (pin 1624 calls / 274970 B). It says nothing about the Forever profile, where the pin fails (F-006).
- `docs/test-cases.md` and the README badge match.

---

## Medium

### F-001 `[perf]` The `repaint` bucket times one of the nine skin-change listeners, not the showroom's repaint

- **Where:** `modules/Showroom.lua:422-429`. `NS.Skin.OnLooksChanged(function() local t0 = Perf.on and debugprofilestop() ... if t0 then Perf.Note("repaint", debugprofilestop() - t0) end end)`
- **Problem:** The bracket wraps only `Showroom.lua`'s own listener, which runs `Selector.Refresh` and `refreshFooter`. Eight other `OnLooksChanged` listeners run after it, outside the bracket: `ShowroomControls.lua:262`, `ShowroomFonts.lua:247`, `ShowroomHud.lua:148`, `ShowroomOverlays.lua:242`, `ShowroomOwner.lua:154`, `ShowroomTextures.lua:141`, `ShowroomValues.lua:290` and `ShowroomWidgets.lua:383`. They hold the addon's real repaint work: the Values, Textures, HUD and Fonts redraws, the `PaintAce` repaints and the toast row's `Paint`. `core/PerfSetup.lua:10-13` says the bucket brackets "repainting them on a skin change, which repaints every sample the window shows", and `tests/perf.lua:165-167` calls `skinRepaint` "the `repaint` bucket's path". The offline scenario times the whole `ApplySkinChoice`, while the in-client bucket times a small part of it.
- **Impact:** An in-client capture's `repaint` row will understate the addon's own skin-change cost by most of its size. `tests/perf.lua:205-206` estimates "the addon's own OnLooksChanged redraws are about 20 KB" per change, and that work lands in no bucket. Anyone comparing the bucket with the offline scenario will compare two different things. This is the "a declared bucket that measures less than it says" form of performance-§3's "a lie in every report".
- **Reachability:** Any developer who runs `/st perf` and reads the `repaint` row. The addon has no captures yet (`docs/perf-analysis/README.md`: "None has been taken yet"), so this bites at the first one.
- **Measured:** No in-client figure exists. Offline, 274949.3 B and 1624 API calls per change cover the whole path (today's Retail run).

### F-002 `[perf]` Every skin change re-measures every skin's font widths and redraws hidden sections, even while the addon is disabled

- **Where:** `modules/ShowroomFonts.lua:221-229`, where `redraw()` runs `for _, row in ipairs(F.Measure()) do byKey[row.key] = row end` and is registered at `:247` `NS.Skin.OnLooksChanged(redraw)`. The same unconditional registration appears at `ShowroomValues.lua:290`, `ShowroomTextures.lua:141` and `ShowroomHud.lua:148`.
- **Problem:** `F.Measure()` (`:103-114`) walks all 9 skins × 3 roles. For each it does an LSM `Fetch`, one probe `SetFont`, three `SetText` and three width reads (`F.Width`, `:76-87`). That is up to 27 `SetFont`, 81 `SetText` and 81 width reads per skin change. The results depend only on the skins' own definitions and on which faces LSM has registered. They do not depend on the skin being worn, so they never change from one skin change to the next. Every redraw listener also runs once the showroom has been built, whether the window is shown or not. They keep running after the stand-down (`NS.StandDown`, `core/LibKa0sSkinTester.lua:138-141`, closes the window but leaves the listeners registered). A skin change from another addon's "Copy to every Ka0s addon" or from a profile switch therefore redraws a hidden window, or the window of a disabled addon.
- **Impact:** This is wasted work on a one-click path. Because the work never shows up in the API count, the offline pin cannot see it. Measured: in the headless mock **0 of 27** roles resolve through LSM (scratch probe: `skins 9 roles measured 0 of 27`), so `skinRepaint`'s 1624 calls contain none of the probe work that happens in-client. Even without it, caching `F.Measure()` in a scratch copy dropped skinRepaint from **274949.3 to 264805.0 bytes/iter (−10.1 KB, −3.7%)** with the API count unchanged at 1624, in one run on one machine. The listeners left running while disabled are the "stopped reacting, still watching" shape (anti-pattern #85), although no write, print or show results from them (`tests/test_disabled.lua` step 6).
- **Reachability:** Any player who has opened the showroom once in a session and then changes skin by any route: the selector, the Skin tab, `/st set skin.skin`, a profile switch, or another Ka0s addon's copy. The in-client probe cost applies on every such change.

### F-003 `[correctness]` `[ux]` The `/st` collision check cannot see a collision with another AceConsole addon, the most likely kind

- **Where:** `settings/Slash.lua:236-251`. `local OWN_ST = "ACECONSOLE_ST"` … `if name and name ~= OWN_ST and list[name] ~= nil then`
- **Problem:** AceConsole builds the dispatch key from the command alone: `local name = "ACECONSOLE_"..command:upper()` (`libs/AceConsole-3.0/AceConsole-3.0.lua:86`). It then writes `SlashCmdList[name]` and `_G["SLASH_"..name.."1"]` unconditionally (`:89-95`). Any other addon that registers `st` through AceConsole writes the **same** `ACECONSOLE_ST` key, and the check skips exactly that key. Whichever addon registers last silently owns `/st`. This addon never says so, and never yields. A second gap: after a detected collision, the help and landing rows still read `/st <verb>` (`docs/slash-dispatch.md`: "The help text still shows `/st`"), so `/skintester help` tells the player to type commands that now reach the other addon.
- **Impact:** The README promises "If another addon already answers to `/st`, the tester tells you once when you log in and leaves `/st` to that addon". With an Ace-based `/st` owner that promise fails in both load orders. Either this addon steals the other's `/st`, or the other steals this addon's, and both are silent.
- **Reachability:** A player running any third-party Ace3 addon that registers `st`. No roster addon does (class 1: `st` is claimed once, by this addon), so this is real but narrow.
- **Coverage:** `tests/test_slash.lua:219-234` covers only a non-Ace foreign `SLASH_OTHER1 = "/st"`. No case covers Ace-on-Ace.

### F-004 `[error-handling]` A section that raises during the first build leaves a half-built window cached for the session

- **Where:** `modules/Showroom.lua:327` `frame = f` runs before `:339` `buildSections(content, SECTIONS_W)`. `:243` `local h = tonumber(sec.build(holder, paint)) or 0` has no isolation. `:384` `local f = frame or build()`
- **Problem:** `frame` is published before the Shell, TitleBar, Header and the fourteen section builds run. If any section's build raises (a library primitive whose signature moved in a re-vendor, or a widget method a client lacks), the error escapes `R.Show`. The sections after the one that raised are never built, and `refreshFooter`/`ApplyWindowSettings` never run. Every later `Show` then finds `frame` already set and shows the partial window without retrying.
- **Impact:** For a tool whose purpose is to show the library's paint across versions and clients, a single sample's failure should cost only that sample. Instead it takes the rest of the window for the whole session, leaving no clue beyond the first Lua error.
- **Reachability:** Today nobody on the measured clients: both kit profiles build the whole showroom green, and the Forever-sensitive constructors are already `pcall`ed (`ShowroomControls.lua:123`, `ShowroomOwner.lua:112`). The path opens on the next re-vendor or client change that breaks one sample.

### F-005 `[tests]` No case shows that either declared perf bucket is reached by a real bracket

- **Where:** The buckets are declared at `core/PerfSetup.lua:41-44` (`{ key = "build" }`, `{ key = "repaint" }`) and bracketed at `modules/Showroom.lua:275/342` and `:424/428`. `grep -n 'Perf.Note\|Perf\.on\|bucket' tests/test_*.lua` returns nothing.
- **Problem:** performance-§3 says: "A bucket that no bracket ever reaches is a lie in every report. The addon's own test suite MUST pin that each declared bucket is actually reached". testing-§8 adds: "every declared bucket is reached by a real bracket, driving each bucket's genuine entry point". The suite has `tests/test_slash.lua:158` for the `perf` verb, but no case turns capture on, drives the first `Show` and a skin change, and asserts a `Note` on each key.
- **Impact:** A deleted bracket, a renamed key, or a listener reordering that moved the `repaint` bracket away from the work would all stay green. F-001 is exactly the kind of drift such a case is there to catch.
- **Reachability:** Only the test inventory. Shipped behavior is unaffected today.

## Low

### F-006 `[tests]` `[perf]` The offline repaint pin is Retail-only, so the runner fails under the Forever profile

- **Where:** `tests/perf.lua:261` `local REPAINT_MAX_BYTES, REPAINT_MAX_API = 274970, 1624`, and `:169-172`, which alternates `ka0s` and `obsidian`.
- **Problem:** Under `KA0S_KIT_CLIENT=forever` the scenario measures **1649.5** calls per change (Retail measures 1624.0), and the runner exits 1. The `.5` means the two alternating skins differ by about 51 calls on that profile. Neither `docs/performance.md` nor `tests/perf.lua` mentions the Forever profile.
- **Impact:** For an addon that serves both clients, the one perf check has never been evaluated on one of them. Any run that inherits `KA0S_KIT_CLIENT=forever` reads it as a regression.
- **Reachability:** A maintainer or tool that runs the offline runner, or a release run, under the Forever kit profile. `CLAUDE.md` names both profiles only for `tests/run.lua`.

### F-007 `[ux]` The launcher's *Enabled* tick reads the latch, so it disagrees with the panel during a perf capture

- **Where:** `core/LauncherSetup.lua:57` `isEnabled  = function() return not NS.IsStoodDown() end,`
- **Problem:** `IsStoodDown()` is true under **either** hold (`core/LifecycleSetup.lua:17-19`). During a capture's suspended arm the minimap menu shows *Enabled* unticked and grays *Show window* with "enable the addon first", while the panel's Enable row (the stored `enabled`) is ticked. Clicking the unticked *Enabled* writes `true` over `true` and changes nothing. The slash dispatcher deliberately asks `IsHeld(NS.HOLD_DISABLED)` instead (`settings/Slash.lua:135-137`).
- **Impact:** launcher-§2 requires that "the menu cannot disagree with the panel or the tooltip". Here it does, and the advice it prints is wrong.
- **Reachability:** A developer who opens the minimap menu while a `/st perf` capture holds the `perf` hold.

### F-008 `[ux]` Master opacity 0 makes the 960×640 showroom invisible but still mouse-live

- **Where:** `modules/Showroom.lua:352` `frame:SetAlpha(tonumber(p.alpha) or 1)`; `:282` `f:EnableMouse(true)`. The composed row's range is `min = 0, max = 1` (`libs/LibKa0s/OptionsComposeMaster.lua:197`).
- **Problem:** At 0% opacity the open window and every sample button keep taking clicks over a 960×640 area at the center of the screen, and nothing shows it is there.
- **Impact:** The player loses clicks into the world with no visible cause until Escape closes the window (it is in `UISpecialFrames`). This is the spirit of frame-layering-§4's "Nothing invisible stays mouse-live", though that rule's letter is about secure children.
- **Reachability:** A player who drags Master opacity to 0% with the showroom open, or opens it afterwards.

### F-009 `[design]` `[upstream]` The showroom depends on `LibKa0s-Options-1.0` private members

- **Where:** `modules/ShowroomControls.lua:97-100`. `local wtype = O and O.__MediaWidgetType and O.__MediaWidgetType(kind)` … `return O.__createLazyMedia(AceGUI, wtype)`
- **Problem:** `__`-prefixed members are the library's internal cross-file surface (`settings/OptionsSetup.lua:86-89` itself says the library "publishes these to talk to itself"), and `Kit.publicMembers` drops them from parity. A rename upstream silently degrades both media-picker samples to "Plain Dropdown: no picker here", with no red case.
- **Impact:** The showroom's two "real picker" samples can stop showing the real picker without anything failing.
- **Reachability:** Any player after a LibKa0s release that renames either member. Nobody today.
- **Owning library:** LibKa0s, `LibKa0s/OptionsMedia.lua` (`lib.__MediaWidgetType`, `lib.__createLazyMedia`, `:492`/`:503` in the vendored copy). The fix is upstream, not a local edit (see `02_PROPOSED_CHANGES.md`).

### F-010 `[naming]` The brand and the folder name are retyped as literals where constants exist

- **Where:**
  - `settings/SchemaSetup.lua:39` `local BRAND = "Ka0s Skin Tester"`
  - `settings/OptionsSetup.lua:230` `parentTitle = "Ka0s Skin Tester",`
  - `modules/Diagnostics.lua:45,47-48` `lib:GetChoice("LibKa0sSkinTester")`, `lib:IsOwner("LibKa0sSkinTester")`, `lib:PendingReload("LibKa0sSkinTester")`
  - `settings/OptionsSetup.lua:342` `panel.__wgDefaultsScheduled`, a WhatGroup-derived key name
- **Problem:** `NS.BRAND_NAME` (`core/Namespace.lua:11`) and the TOC-supplied `addonName` vararg already exist. Retyped copies are what drift when the brand moves.
- **Reachability:** A comment- and naming-level issue with no runtime effect today.

### F-011 `[naming]` Stale and false comments

- **Where:**
  - `settings/Schema.lua:15` `--   * /st reset / Defaults btn  (Helpers.RestoreDefaults via LIBKA0SSKINTESTER_RESET_ALL popup)`. Today `/st reset` takes a path, and reset-all is `/st resetall` → `Helpers.RestoreAllDefaults`.
  - `settings/Schema.lua:342-344` "General visibility is a DROPDOWN … It is the only enum row in this addon". Visibility is omitted (`settings/Panel.lua:55`), and `skin.source`, `skin.skin` and `skin.outline` are enum rows.
  - `settings/OptionsSetup.lua:103` "the schema is bool, number and one enum". There are three enums and two free strings.
  - `settings/OptionsSetup.lua:218` names a `RestoreDefaults` data seam that Schema.lua does not publish.
  - `locales/enUS.lua:5` "Every label, tooltip and chat line the addon authors has an entry below". The schema labels and tooltips, `core/SkinSetup.lua:220` `RELOAD_LINE`, `settings/Slash.lua:172,195-196` and `settings/OptionsSetup.lua:361` are unrouted.
- **Impact:** A reader acting on any of these comments is misled. The locale comment states a coverage claim that is not true (documentation-§5's dead-claim spirit).
- **Reachability:** Comments only, with no runtime effect.

### F-012 `[correctness]` Window position persistence: raw `StartMoving` with no user-placed opt-out, and offsets that ignore later scale changes

- **Where:** `modules/Showroom.lua:292-293`, where the drag runs `f:StartMoving()` / `onDragStop(f)`; `:58-61` `NS.Windows.Save(WINDOW_NAME, self)`; `core/Util.lua:36` `frame:SetPoint(saved.point, UIParent, saved.relPoint, saved.x, saved.y)`
- **Problem:** (a) A named frame moved by `StartMoving` is marked user-placed, so the client's layout cache can persist its position too, beside `db.global.windows`. The library's own drag path opts out explicitly (`libs/LibKa0s/WidgetsDragPlace.lua:271` `pcall(frame.SetUserPlaced, frame, false)`, with "the record" as the one save), and this window does not. (b) The offsets are saved in the frame's own scale units. A later Master scale change moves the restored window, because `ApplyWindowSettings` rescales after `Restore`.
- **Impact:** (a) After *Reset position*, the client may still restore the old spot on a later login. This is **unverified in-client**: whether the layout cache applies to a frame created lazily after login was not checked. (b) The window lands somewhere other than where the player dropped it, within the screen clamp.
- **Reachability:** (b) Any player who drags the showroom and later changes Master scale. (a) Depends on (a)'s unverified client behavior.

### F-013 `[cross-addon]` A mid-sweep minor split means a shared session runs Feed and ForeverDB code this addon was never tested with

- **Where:** Class 2 of the cross-addon pass. LootHistory (v1.128.0) and TradeCraft (v1.127.0) vendor `Feed:5 ForeverDB:5 Recipes:1`, while this addon (v1.124.1, `CLAUDE.md:41`) vendors `Feed:4 ForeverDB:4`.
- **Problem:** LibStub admits the higher minor. `LibKa0sSkinTester` loads before `LootHistory` alphabetically, and the later, higher minor replaces it. In a session with either newer addon, this addon's Library widgets toast sample (`Feed.PreviewRow`, `modules/ShowroomWidgets.lua:337-342`) runs FeedPreview code from a tag its suite never exercised.
- **Impact:** This is latent: the library's minors are meant to be additive. It is still the exact gap the class exists to show.
- **Reachability:** Any player running Ka0s Skin Tester together with Ka0s Loot History or Ka0s TradeCraft. This addon loads first alphabetically, and the later addon's higher minor wins.
- **Repositories involved:** LibKa0sSkinTester, LootHistory, TradeCraft. The remedy is this addon's re-vendor, which the collection sweep is already doing.

### F-014 `[perf]` The collision check walks all of `_G` at login

- **Where:** `settings/Slash.lua:241` `for key, value in pairs(_G) do`
- **Problem:** The loop visits every global in the client (tens of thousands of entries on Retail) to find `SLASH_*` strings. Iterating `SlashCmdList`'s keys and probing `_G["SLASH_"..name..i]` touches only the registered commands.
- **Impact:** A one-off cost during the loading screen, which a player cannot see. **Unverified**: not timed in-client.
- **Reachability:** Every player, once per login, in `OnEnable`.

### F-015 `[correctness]` A stored skin key no skin carries is never repaired by picking the default

- **Where:** `core/SkinSetup.lua:265` `if skin ~= nil and not KNOWN[skin] then skin = NS.DEFAULT_SKIN end`; `modules/Selector.lua:137-142` `local changed = NS.ApplySkinChoice(SOURCE, key)` / `if changed then NS.WriteSkinChoice(SOURCE, key) end`
- **Problem:** A profile that stores a retired or hand-edited key wears the default skin, but keeps the bad key. Clicking the default's card returns `changed == false`, so nothing is written. The stored and applied values stay different for good (the diagnostics' `stored=… applied=…` line shows it).
- **Impact:** Cosmetic. `/st get skin.skin` reports a skin the player is not wearing.
- **Reachability:** Only a player whose profile names a skin the library no longer registers.

---

## Upstream findings (do not land in this repo)

- **F-009**: LibKa0s, `LibKa0s/OptionsMedia.lua`. The library should publish a public, documented pair (or a single `MediaPicker(AceGUI, kind)` member) for a host that wants the real picker. Fix it upstream, bump OptionsMedia's minor, then re-vendor the whole folder here as its own commit. This is **not** a local edit to `libs/`.

## Notes on coverage under the Medium findings

- F-001 and F-005: no case covers the brackets at all, so no existing case is asleep.
- F-002: `tests/test_disabled.lua:146-162` (step 6) shows that a skin change while disabled writes, prints and shows nothing. It does not, and is not meant to, measure the redraw cost. The mock's LSM cannot resolve the faces, so neither the suite nor `tests/perf.lua` can see the probe's work.
- F-003: `tests/test_slash.lua:219-234` covers only the non-Ace case. The Ace-on-Ace collision has no case.
- F-004: no case makes a section raise.
