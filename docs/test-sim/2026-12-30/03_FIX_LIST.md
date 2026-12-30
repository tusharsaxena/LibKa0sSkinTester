# Test and sim re-look, 2026-12-30: 03 Fix list

**Nothing to fix.** No P1 and no P2 row, and no row this run could close in test data, scenarios, suites, smoke rows or
docs alone. The four rows below are P3. Three add a sample to the showroom, which changes what the addon draws, so they
are the owner's to rule. The fourth is a decision to record. None blocks the release.

## P3: depth

| ID | Question id | Gap | Fix | Files | Case that pins it (red under) | Smoke owed |
|---|---|---|---|---|---|---|
| TS-1 | `SIM:2026-12-14:TS-7` (listed again as TS-1 on 2026-12-26) | A folded window writes TEST or SIM in its title bar, in the skin's title font and strip color. No sample shows it (F21) | Two small folded title bars in Overlays, built through the library's `W.Fold` with its `marker`, one TEST and one SIM | `modules/ShowroomOverlays.lua` | "the folded-marker samples show TEST and SIM in the title's font, in every skin" (a sample that draws its own word) | one SHOW row |
| TS-2 | `SIM:2026-12-26:TS-2` | The block every Ka0s addon adds to a game tooltip has a separator, a title, role lines, small gaps and, since v1.147.0, a key hint. The showroom has only loose color swatches for it (F22) | A second hover button in Overlays whose tooltip is built by `LibKa0s-TooltipBlock-1.0`: header, one line per role, key hint. It is written on a tooltip frame of the addon's own, never the game's | `modules/ShowroomOverlays.lua` | "the block tooltip draws its header, one line per role and its hint, each from its token" (a typed color) | one SHOW row |
| TS-3 | `SIM:2026-12-30:TS-3` | Seven text colors are on no sample: `text.value`, `text.bodyAlt`, `text.highlight`, `text.subtle`, `text.faint`, `text.strong`, `text.command` (F23). Other Ka0s addons draw five of them today | A "Text colors" group of swatches in Values, built like the tooltip colors group | `modules/ShowroomValues.lua` | "values: the text colors group lists every text.* token in the schema" (one left out, or one added upstream) | one SHOW row |
| TS-4 | `SIM:2026-12-14:TS-8` | The reason there is no test mode is prose in `docs/settings-panel.md`, not a row in `docs/ARCHITECTURE.md`, *Documented deviations* | One row there, under `preview-mode`. Words only | `docs/ARCHITECTURE.md` | none; `tests/test_register.lua` and `tests/test_doc_structure.lua` stay green | none |

New samples also move the frame and byte ceilings of `tests/perf.lua`, `docs/test-cases.md` and the README badge.

## Why these are asked and not built

- **A sample here is the product, not test data behind it.** The showroom is the addon's one feature, so a new sample is a
  new thing on the player's screen. The audit asks for its figure-box sample (`SKT-15`) the same way.
- **TS-1 and TS-2 were passed over once,** on 2026-12-26, with "take them with the next showroom batch". If `SKT-15` is
  accepted, that batch is here.
- **TS-4 is P3, not P1.** The rule wants the player to see the display before real content fills it. This window holds
  nothing but samples, so that already happens; only the written decision is missing.

## Already asked elsewhere

F24, the figure box, is `SKT-15` of `docs/audits/2026-12-30/`. It would also show `text.highlight`.

## Side findings (reported, left alone)

- **Closing the showroom with Escape does not stop its build** (`modules/Showroom.lua:764`: only `R.Hide` cancels it). The
  debug check of the same day found it (`docs/debug-coverage/2026-12-30/03_FIX_LIST.md`). It matters here because SHOW-82
  says the opposite and carries a reported pass. Nobody has asked the owner about it yet.
- The two of 2026-12-14 stand: the picker over a folded showroom shows only its title bar, and no perf scenario folds it.

## Upstream items

None.
