# Skin Tester: debug coverage, plan, 2026-12-30

Status: closed

## The rulings

The owner answered all twelve on 2026-12-31: yes, as recommended. The answers are in
`docs/pre-release-checklist/attempt.json`, under the `debug` step, with these ids.

What differs from `03_FIX_LIST.md`, each within the row's own question:

- DC-3: the report also names a chosen font or texture that is not installed, on one line and only then.
- DC-4: the report's line reads `failed sections: <key>: <error>`, as proposed, and the held line is written once.
- DC-6: the picker's refusal also names the off switch and a performance capture, a case SKT-12 added after the check.
- DC-10: the same line for the source reads `source eui is already chosen`.

A side commit, 458ac37, brings `reloadProfile` back under complexity 15. The re-vendor of the same run had taken it to 16.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Showroom.lua:R.Show` | yes | yes, 2026-12-31 | `tests/test_debug_showroom.lua` | none, no visible change | 715bcdc |
| DC-2 | `DEBUG:missing:modules/Showroom.lua:R.Show` | yes | yes, 2026-12-31 | `tests/test_debug_showroom.lua` | DIAG-13 | 715bcdc |
| DC-3 | `DEBUG:missing:core/SkinSetup.lua:ApplySkinChoice` | yes | yes, 2026-12-31 | `tests/test_debug_skin.lua` | DIAG-14 | c6aac0d |
| DC-4 | `DEBUG:missing:modules/Showroom.lua:buildSection` | yes | yes, 2026-12-31 | `tests/test_debug_showroom.lua` | none, needs a section that fails | 715bcdc |
| DC-5 | `DEBUG:missing:modules/Showroom.lua:OnLooksChanged` | no | yes, 2026-12-31 | `tests/test_debug_showroom.lua` | DIAG-13 | 715bcdc |
| DC-6 | `DEBUG:missing:settings/Panel.lua:MaybeShowSkinPicker` | no | yes, 2026-12-31 | `tests/test_debug_skin.lua` | DIAG-14 | c6aac0d |
| DC-7 | `DEBUG:missing:modules/Showroom.lua:R.Hide` | no | yes, 2026-12-31 | `tests/test_debug_showroom.lua` | DIAG-13 | 715bcdc |
| DC-8 | `DEBUG:missing:settings/Slash.lua:CheckSlashCollision` | no | yes, 2026-12-31 | `tests/test_debug_skin.lua` | none | c6aac0d |
| DC-9 | `DEBUG:missing:settings/Schema.lua:SchemaRuntime:skin.font` | no | yes, 2026-12-31 | `tests/test_debug_skin.lua` | DIAG-14 | c6aac0d |
| DC-10 | `DEBUG:noise:modules/Selector.lua:Pick` | no | yes, 2026-12-31 | `tests/test_debug_showroom.lua` | DIAG-13 | 715bcdc |
| DC-11 | `DEBUG:missing:modules/ShowroomOwner.lua:stockWindow` | no | yes, 2026-12-31 | `tests/test_debug_showroom.lua` | none, needs a client without the template | 715bcdc |
| DC-12 | `DEBUG:missing:modules/Showroom.lua:onDragStop` | no | yes, 2026-12-31 | words only | none | c6aac0d |

## The counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 102 | 119 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the diagnostics report | 33 | 34 |

The same session, without the steps `docs/debug-coverage/2026-12-31/` adds. The new lines are the refusals (DC-2, DC-8), the
skin not worn (DC-3), a held redraw and its flush (DC-5), the picker (DC-6) and Escape (DC-7); DC-10 takes 3 away. One more line, the
dispatcher's refusal of `/st show` during a capture, came with SKT-12 and not from these rows. The report's one more line
is the library's own list of its files. With logging off, the calls made on the way to a debug call went from 426 to 1.
