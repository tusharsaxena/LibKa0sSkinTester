# Ka0s Skin Tester: owed before the release, 2026-12-31

## The owner, in game

- REL-LOAD-1 on Retail (docs/smoke-tests.md:1024): log in, `/reload`, no Lua error. The last pass, 2026-12-25, is older
  than the 2.2.0 tag (B7).
- REL-LOAD-1 on WoW Forever, the same (B7).
- PANEL-27 (docs/smoke-tests.md:256): Tool window scale names this addon's windows. New since the tag, blank (B8).

Run these after the accepted changes are built, so they cover the build that ships. Those changes may add rows.

## The owner, a decision

Open questions, 31, from docs/pre-release-checklist/attempt.json. The release waits for every one of them.

- `SKT-12` **blocks the release** (settings/Panel.lua:265): Should /st skin, /st widths, the menu's Open skin selector and the first-run picker (dependent SKT-13) refuse during a performance capture, as /st show does? (E1 in 05_EXECUTION_PLAN.md, slash-commands-§7, MUST, Medium) Recommended: Yes: fix it before the release.
- `DEBUG:unsafe:modules/Showroom.lua:R.Show` **blocks the release** (modules/Showroom.lua:746): Should six debug lines stop building their text while logging is off (DC-1)? Recommended: Yes. The cost is tiny, but the rule allows none.
- `DEBUG:missing:modules/Showroom.lua:R.Show` **blocks the release** (modules/Showroom.lua:736): Should the log say why the showroom did not open (DC-2)? Recommended: Yes. It answers "the key does not open the showroom".
- `DEBUG:missing:core/SkinSetup.lua:ApplySkinChoice` **blocks the release** (core/SkinSetup.lua:262): Should the log and the report say when the skin, font or source you chose is not the one worn, and why (DC-3)? Recommended: Yes. Wearing the chosen skin is what this addon is for.
- `DEBUG:missing:modules/Showroom.lua:buildSection` **blocks the release** (modules/Showroom.lua:399): Should the error of a showroom section that failed to build be kept for the log and the report, and the text on the window corrected (DC-4)? Recommended: Yes. The instruction on the window leads nowhere today.
- `SKT-14` (docs/automated-tests/RESULTS.md:144): Should the two test files over 1000 lines be split, now that they have been marked Accepted for three releases? (E2 in 05_EXECUTION_PLAN.md, automated-tests-§4, MUST NOT, Low) Recommended: Yes: moving cases is low risk, and the record says it is owed now.
- `SKT-15` (modules/ShowroomPanels.lua:35): Should the showroom's Card sample stop showing a number above its label, and a proper figure-box sample be added? (E3 in 05_EXECUTION_PLAN.md, skinning-§12, MUST, Low) Recommended: Yes: this window is where the skins are judged, so it should show the look you ruled.
- `SKT-16` (modules/Showroom.lua:610): Should the showroom's title use a middle dot instead of an em dash? (E4 in 05_EXECUTION_PLAN.md, standalone-windows, Title text, MUST, Low) Recommended: Yes: it matches the other addons' window titles.
- `SKT-17` (docs/debug.md:40): Should docs/debug.md be corrected to match the diagnostics report and the report verbs? (E5 in 05_EXECUTION_PLAN.md, debug-logging-§14 and §15, MUST, Low) Recommended: Yes.
- `SKT-18` (docs/ARCHITECTURE.md:169): Should the documentation map name docs/pre-release-checklist/? (E6 in 05_EXECUTION_PLAN.md, documentation-§3, MUST, Low) Recommended: Yes.
- `SKT-19` (docs/perf-analysis/README.md:55): Should the perf-analysis README stop saying the addon has never been played? (E7 in 05_EXECUTION_PLAN.md, documentation-§5, MUST, Low) Recommended: Yes: your passed smoke checks contradict it.
- `SKT-20` (locales/enUS.lua:7): Should Skin Tester be recorded as English only, instead of making its remaining text translatable? (E8 in 05_EXECUTION_PLAN.md, localization-§1 and §3, SHOULD, Low) Recommended: Yes, record it: this is a developer tool with no translations.
- `SETTINGS:gap:modules/Showroom.lua:window-size` (modules/Showroom.lua:41): Keep the showroom window at 960 by 640 and write down why, instead of adding a size setting (D-1)? Recommended: Yes, keep it fixed. Documents only.
- `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` (docs/settings/2026-12-30/03_PROPOSAL.md): Record eight smaller things that stay fixed, such as the mouse-wheel step and which samples the showroom shows, in that Fixed by design table (D-2)? Recommended: Yes, all eight. Name any row you would rather have as a setting.
- `SETTINGS:words:General/Master controls` (modules/Showroom.lua:739): Correct two chat lines that point to a setting by the wrong name or place (D-3)? Recommended: Yes. Wording only.
- `DEBUG:missing:modules/Showroom.lua:OnLooksChanged` (modules/Showroom.lua:845): Should the showroom's "skin changed" line name the skin, and say when the redraw waits for a closed window (DC-5)? Recommended: Yes.
- `DEBUG:missing:settings/Panel.lua:MaybeShowSkinPicker` (settings/Panel.lua:222): Should the log say when the skin picker is shown, held back, queued or taken down (DC-6)? Recommended: Yes. A few lines per session at most.
- `DEBUG:missing:modules/Showroom.lua:R.Hide` (modules/Showroom.lua:764): Should closing the showroom with Escape leave a line, as every other way of closing it does (DC-7)? Recommended: Yes.
- `DEBUG:missing:settings/Slash.lua:CheckSlashCollision` (settings/Slash.lua:246): Should the log and the report say when another addon owns /st, and the log name two refused commands (DC-8)? Recommended: Yes.
- `DEBUG:missing:settings/Schema.lua:SchemaRuntime:skin.font` (settings/Schema.lua:321): Should the log use words when the font or texture goes back to the skin's own (DC-9)? Recommended: Yes.
- `DEBUG:noise:modules/Selector.lua:Pick` (modules/Selector.lua:147): Should the log drop the extra line a card click writes when the skin really changed (DC-10)? Recommended: Yes.
- `DEBUG:missing:modules/ShowroomOwner.lua:stockWindow` (modules/ShowroomOwner.lua:112): Should the log name a Blizzard template or AceGUI when the client lacks it and a sample is drawn without it (DC-11)? Recommended: Yes. It helps most after a client patch.
- `DEBUG:missing:modules/Showroom.lua:onDragStop` (modules/Showroom.lua:176): Should five small things stay out of the log on purpose, with the reasons written in docs/debug.md (DC-12)? Recommended: Yes. Words only; a line for any of them would be noise.
- `SIM:2026-12-14:TS-7` (docs/test-sim/2026-12-30/03_FIX_LIST.md:11): Should the showroom get a sample of a folded window's TEST and SIM title word (TS-1)? Recommended: Yes, together with the figure-box sample (SKT-15), since both add to the showroom. It can also wait for a later release.
- `SIM:2026-12-26:TS-2` (docs/test-sim/2026-12-30/03_FIX_LIST.md:12): Should the showroom get a sample tooltip with the header, line styles and key hint that Ka0s addons add to game tooltips (TS-2)? Recommended: Yes, together with SKT-15. Of the three new samples this is the look players meet most.
- `SIM:2026-12-30:TS-3` (docs/test-sim/2026-12-30/03_FIX_LIST.md:13): Should the Values section show the seven text colors that no sample shows today (TS-3)? Recommended: Yes. It copies the tooltip colors group that is already there.
- `SIM:2026-12-14:TS-8` (docs/test-sim/2026-12-30/03_FIX_LIST.md:14): Should the reason this addon has no test mode be recorded as an accepted deviation (TS-4)? Recommended: Yes. Words only.
- `DOCS:docs/smoke-tests.md:Escape stops the showroom build` (modules/Showroom.lua:764): Should closing the showroom with Escape stop its unfinished build, as smoke check SHOW-82 says and as every other way of closing it does? Recommended: Yes. Build it with the debug line for Escape (DC-7), since both need the same hook on the window's hide.
- `DEAD:core/Database.lua:NS.RetireFonts` (core/Database.lua:25): Should NS.RetireFonts be removed, now that nothing uses it? Recommended: Yes. Players see no difference.
- `DEAD:core/SkinSetup.lua:NS.SKIN_SOURCE_PATH,NS.SKIN_PATH` (core/SkinSetup.lua:61): Should NS.SKIN_SOURCE_PATH and NS.SKIN_PATH be removed, now that nothing reads them? Recommended: Yes. Players see no difference.
- `README:Tool window scale` (README.md:32; settings/Panel.lua:108): Should the README mention the Tool window scale setting, which it leaves out today? Recommended: Yes. It is one sentence, and Usage stays far under its word limit.

Also:

- The version: 2.3.0 is proposed.
- W1: 39 older smoke checks not cleared (01_CHECKLIST.md).
- W2: 1 open enhancement, #1.
- W6 and W7: the Low audit rows and the small debug gaps are all among the questions above.

## A command

- `/dev-copilot:wow-pre-release LibKa0sSkinTester`, after the answers, clears all of these in one run:
  - B17: `/dev-copilot:wow-apply-fixes`, SKT-12 and whatever else is accepted
  - B18: `/dev-copilot:wow-debug-coverage fix`, DC-1 to DC-4 and whatever else is accepted
  - B13: `/dev-copilot:wow-apply-fixes` for the three findings (modules/Showroom.lua:764, core/Database.lua:25,
    core/SkinSetup.lua:61)
  - B16: `/dev-copilot:wow-readme apply` (README.md:32)
  - B4 and B15: `/dev-copilot:wow-automated-tests release=2.3.0 commit`, last

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this checklist reads ready.

B14 does not apply: the addon is never published on CurseForge.
