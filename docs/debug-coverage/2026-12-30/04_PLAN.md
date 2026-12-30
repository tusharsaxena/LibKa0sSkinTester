# Skin Tester: debug coverage, plan, 2026-12-30

Status: awaiting rulings

## The rulings

None yet. The twelve questions are in `docs/pre-release-checklist/attempt.json`, under the `debug` step, with these ids.

## The ledger

| Row | Id | Blocks | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|---|
| DC-1 | `DEBUG:unsafe:modules/Showroom.lua:R.Show` | yes | | | | |
| DC-2 | `DEBUG:missing:modules/Showroom.lua:R.Show` | yes | | | | |
| DC-3 | `DEBUG:missing:core/SkinSetup.lua:ApplySkinChoice` | yes | | | | |
| DC-4 | `DEBUG:missing:modules/Showroom.lua:buildSection` | yes | | | | |
| DC-5 | `DEBUG:missing:modules/Showroom.lua:OnLooksChanged` | no | | | | |
| DC-6 | `DEBUG:missing:settings/Panel.lua:MaybeShowSkinPicker` | no | | | | |
| DC-7 | `DEBUG:missing:modules/Showroom.lua:R.Hide` | no | | | | |
| DC-8 | `DEBUG:missing:settings/Slash.lua:CheckSlashCollision` | no | | | | |
| DC-9 | `DEBUG:missing:settings/Schema.lua:SchemaRuntime:skin.font` | no | | | | |
| DC-10 | `DEBUG:noise:modules/Selector.lua:Pick` | no | | | | |
| DC-11 | `DEBUG:missing:modules/ShowroomOwner.lua:stockWindow` | no | | | | |
| DC-12 | `DEBUG:missing:modules/Showroom.lua:onDragStop` | no | | | | |

## The counts

| | Before | After |
|---|---|---|
| Lines in a normal session | 102 | |
| Lines in a steady state of 100 passes | 0 | |
| Lines in the diagnostics report | 33 | |
