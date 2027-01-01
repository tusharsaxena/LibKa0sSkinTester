# Skin Tester: debug coverage, fix list, 2026-12-31

Nothing to fix.

All twelve rows of `docs/debug-coverage/2026-12-30/` are built, and none of them is found again. The newest audit
(`docs/audits/2026-12-30`) lists no debug-logging row that is still open: SKT-17 corrected `docs/debug.md`.

## For LibKa0s

- **`DEBUG:missing:LibKa0s/OptionsSkinPickerQueue.lua:advance`** (F11, debug-logging-§8, does not block). A skin picker that
  waits behind another addon's comes up when that one closes, or when combat ends (`libs/LibKa0s/OptionsSkinPickerQueue.lua:141`),
  and nothing tells its addon: the picker's spec has no callback for being shown, and the library writes no line. So the log
  reads `[Skin] picker queued behind another addon's` and never says that it was shown. Proposed: one line through the
  `debug` field of the instance whose picker comes up, for example `[Cfg] skin picker LibKa0sSkinTester shown from the queue`.
  It fires once per queued picker.

Two known ones show here as well, and neither is asked again: the open timer formats its text before the debug check
(`libs/LibKa0s/DebugLogTiming.lua:121`; `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`) and so does the stepper's one line
per finished build (`DEBUG:unsafe:LibKa0s/Stepper.lua:log`). Both are already asked in other addons' checks.

## Side findings

None. The one of 2026-12-30, Escape leaving the build running, is fixed: 10 sections waited at Escape and 10 still waited 40
fake frames later.
