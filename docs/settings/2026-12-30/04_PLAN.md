Status: closed
Lenses: coverage, layout, words

# 04 - Plan (2026-12-30)

## Rulings

The owner's answers of 2026-12-31, from `docs/pre-release-checklist/attempt.json`:

- **D-1** (`SETTINGS:gap:modules/Showroom.lua:window-size`): yes, as recommended. The window size stays fixed.
- **D-2** (`SETTINGS:gap:docs/settings-panel.md:fixed-by-design`): yes, as recommended. All eight rows are recorded as fixed.
- **D-3** (`SETTINGS:words:General/Master controls`): yes, as recommended. Both chat lines are corrected.

## Final layout

The panel stays exactly as `03_PROPOSAL.md` shows it: no row is added, moved or renamed, so every count is as it was (the
fullest section 9 rows of 12, the fullest tab 5 sections of 6).

## Claude's calls

- No layout question: nothing is misplaced.
- The eight smaller fixed values are one question, because a yes changes one document and no code. The window size is its own,
  because the rule names a window's size as something a player should normally reach.
- The register names the constant in the file, not a line number, because lines move.
- The two library findings are not asked here. Two other addons' reviews already ask them.

## Ledger

| Decision | Findings | Ruling | Files | Test | Smoke row | Status | Commit |
|---|---|---|---|---|---|---|---|
| D-1 | SC-1 | fixed | `docs/settings-panel.md` | n/a: documents only | n/a: nothing changes in game | done | `SKT-SET-1` |
| D-2 | SC-2 | fixed | `docs/settings-panel.md`, `docs/ARCHITECTURE.md` | n/a: documents only | n/a: nothing changes in game | done | `SKT-SET-1` |
| D-3 | SR-1, SR-2 | fix | `locales/enUS.lua`, `modules/Showroom.lua`, `settings/Slash.lua` | one case each in `tests/test_showroom.lua` and `tests/test_lifecycle.lua` | SHOW-68 (still owed, now quotes the line), SLASH-7 | done | `SKT-SET-2` |
