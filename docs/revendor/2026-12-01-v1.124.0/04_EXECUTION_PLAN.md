# 04 Execution plan

The M2 items for this addon in Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/` (`plan-data/items.tsv`),
one sequential chain on branch `feat/2026-12-01-revendor-libka0s-v1-124`. An item is done when a commit whose subject
starts `<ID>: ` exists on the branch. Each writes its characterization tests first (asserting what is drawn or
stored), keeps the gate green (`ka0s-bounded lua tests/run.lua` under Retail and `KA0S_KIT_CLIENT=forever`,
`ka0s-bounded luacheck .` at 0/0, the 1500-line cap), regenerates `docs/test-cases.md` and the README badge, and adds
its smoke checks to `docs/smoke-tests.md`.

| Order | Item | Depends on | Effort | What | Smoke |
|---|---|---|---|---|---|
| 1 | RV124A-ST | RV124-ST | S | Clear-win adoptions: `placeTip` through Tooltip minor 2 `PlaceOr` (the host chain and `TIP_GAP` retired, attach-above kept for no library); the Keybindings cases hand `Kit.keybindThroughTab` their mock (kit revision 68) and `T.useBindingMock` with its private-field write is retired. Lands this bundle's 02-04 and the 05 update. | SHOW-65 |
| 2 | ST-FEED | RV124A-ST | M | A "Toast feed row" showroom cell built with `Feed.PreviewRow(...):Paint(spec, frac)`, repainted on a skin change, released on hide, feature-detected; skin-switch facts or HOLD/EXPECT entries in `tests/skin_surfaces.lua`. | owed by the item |
| 3 | ST-HB | ST-FEED | S | A sample `W.HeaderButtons` strip in Library widgets with a badged extra (`SetBadge` / an extra's badge, crop, shown state); the showroom's own title bar unchanged. | owed by the item |

M3's SD124-ST (comprehensive sync-docs) follows the chain.
