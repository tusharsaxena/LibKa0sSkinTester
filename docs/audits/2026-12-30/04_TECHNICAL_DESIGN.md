# 04 — Technical design: Ka0s Skin Tester

Keyed to `02_DEVIATIONS.md`. This audit changes no code.

## SKT-12, SKT-13 — refuse under the perf hold (Medium)

- **`NS.RunSkinVerb`** and **`NS.Fonts.PrintWidths`** start as `R.Show` does:
  `local refusal = NS.StandDownRefusal(); if refusal then NS.Print(refusal); return ... end`. `RunSkinVerb` answers
  `nil, "suspended"`; `PrintWidths` answers an empty list. This covers the launcher entry and the showroom's button,
  which do not pass through the dispatcher.
- **`settings/Slash.lua`** also passes `isPerfHeld = function() return NS.Lifecycle:IsHeld(NS.HOLD_PERF) end`, so the
  dispatcher refuses first and logs its `[Cmd]` line. Both routes print the same words. Correct the comment above
  `isEnabled`, which says the verb's own refusal answers.
- **`NS.MaybeShowSkinPicker`** tests `NS.IsStoodDown()` beside `enabled` and takes the picker down silently. A profile that
  still has not seen the picker is asked at its next login or profile event.
- **Tests.** In `tests/test_disabled.lua` step 7, loop `show`, `widths` and `skin` under the `perf` hold: one line each,
  the perf line, no picker on screen, nothing in the console. Add the launcher entry, and a profile switch for SKT-13.
  Falsify each once. Add one smoke row with a blank Result.
- **Risk.** Low. `/st config` and the Skin tab still answer during a capture.

## SKT-14 — split the two long suites (Low)

Move cases without changing them: `tests/test_showroom.lua` by section group, `tests/test_libka0s.lua` by library module.
Register the new files in `tests/run.lua` and `docs/module-map.md`, and regenerate `docs/test-cases.md`. The case total
must not move. The watch list drops both rows by itself at the next run. If the owner prefers no split, the disposition
points at this ID instead, with an owner.

## SKT-15 — the Card sample (Low)

Retitle the sample as text ("A card" over "Its text"), so the title slot is still shown. Add a second cell, "Figure box",
painted by `S.Card(box)` with no options: the label "Items seen" first, small, `text.muted`; "1,024" under it, larger,
`text.highlight`; both centered. Pin the order and both tokens in a test, and add a smoke row.

## SKT-16 — the title separator (Low)

`modules/Showroom.lua:610` joins with `" \194\183 "`, the middle dot. Update the case at `tests/test_showroom.lua:1129`, the
smoke rows at `docs/smoke-tests.md:314` and `:329`, and regenerate `docs/test-cases.md`. The library's own " — Debug" suffix is
not the addon's.

## SKT-17, SKT-18, SKT-19 — three document fixes (Low)

- `docs/debug.md`: add `timing` and the `pending` count, a line naming `/st widths` as a report that goes to the console
  with one chat pointer, the `Skin` tag, and the addon's own `Cfg` line.
- `docs/ARCHITECTURE.md`: add `docs/pre-release-checklist/` to the directories named under `## Documentation map`.
- `docs/perf-analysis/README.md`: "No capture has been taken yet. A fabricated first capture would be worse than none."

## SKT-20 — English only, recorded (Low)

Add a register row: rule `localization-§1`; what differs, the schema labels and tooltips, the Master controls' notes and some
chat lines are English literals; why, a developer tool shipped in English only; decided, the day of the ruling; re-check
trigger, *the first non-English locale file added to `locales/`*. The alternative is to route every string through `NS.L`,
which is more work for no reader today. The decision is the owner's, so the row waits for the ruling.
