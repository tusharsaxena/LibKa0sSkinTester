# Skin Tester: debug coverage, fix list, 2026-12-31 (second)

Nothing to fix.

The one code change since `docs/debug-coverage/2026-12-31/` removed a step from the profile switch and added no flow. The
twelve rows of `docs/debug-coverage/2026-12-30/` are still built. The newest audit (`docs/audits/2026-12-31`) lists no
debug-logging row; its SKT-22 is about a library timer, which writes nothing.

## For LibKa0s

Nothing new. Three known ones are still in v1.152.0, and none is asked again:

- `DEBUG:missing:LibKa0s/OptionsSkinPickerQueue.lua:advance`: a picker that waited behind another addon's leaves no line when
  it comes up (`libs/LibKa0s/OptionsSkinPickerQueue.lua:141`). The owner said yes to it on 2026-12-31, for a coming library release.
- `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`: the open timer formats its text before the debug check
  (`libs/LibKa0s/DebugLogTiming.lua:121`). Asked in other addons' checks.
- `DEBUG:unsafe:LibKa0s/Stepper.lua:log`: so does the stepper's one line per finished build. Asked in other addons' checks.

The save box (`libs/LibKa0s/WidgetsSaveBox.lua`) writes no debug line, and its new height rule needs none: it changes how the
box is drawn and nothing a report would ask about.

## Side findings

None.
