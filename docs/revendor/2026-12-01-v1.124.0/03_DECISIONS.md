# 03 Decisions

The run decided every candidate upfront (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`,
*Owner rulings*, asked 2026-12-01), so there was no per-candidate interview. No GitHub issue is filed for any
decline (owner rulings of 2026-11-06 and 2026-12-01). The run's `plan-data/declined.tsv` holds no row for this addon.

| Candidate | Decision | By | Item | Reason |
|---|---|---|---|---|
| tooltipplaceor | **adopted** | lead ("Clear-win adoptions: every candidate both passes rated `adopt`") | RV124A-ST | The host chain in `placeTip` is the copy of place-or-attach-above that LibKa0s#124 promoted into Tooltip minor 2. Verified on v1.124.0: `PlaceOr` with kind `"body"` runs the same `PlaceBeside`, else `PlaceAttached`, else attach-above (2 px), through the lib table, so the existing spies still see it, and it adds `Replace` support. The host chain and its `TIP_GAP` are retired; the attach-above stays only for no `PlaceOr`. |
| kitbindmock | **adopted** | lead (clear win, as above) | RV124A-ST | Verified on kit revision 68: `Kit.keybindThroughTab` takes the mock as its fifth argument. The host's write to the kit's private `__exposedMock` field, which a later kit could rename and so silently break the Keybindings cases, is retired with `T.useBindingMock`. Test-only. |
| feedpreview | **adopted** | owner ("Skin Tester samples: Adopt a Feed preview row") | ST-FEED | The owner wants toast rows judged under every skin without running Loot History. |
| headerbadge | **adopted** | owner ("Skin Tester samples: Adopt ... a badged HeaderButtons strip") | ST-HB | Shows the badge state Character Ledger adopts (HB-CL), under every skin. The showroom's own title bar is left alone. |

Owner rulings of the run that name other addons (the DragHandle place spec, TooltipBlock, icon chooser rows, new
icon settings, header badges in ItemSearch, LootHistory and CharacterLedger, PFE `W.DropRecord` and PanelMaster
`W.SnapNearest`) do not reach this addon. The sync-docs citation ruling applies in M3 (SD124-ST).

No candidate turned out, on re-verification, not to be a real win.
