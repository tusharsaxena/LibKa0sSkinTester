# 03 Decisions

Pre-decided by the cross-repo run, not interviewed: the lead's adoption rule for Ka0sAddonsCommonTasks
`docs/2026-12-10-V1131_REVENDOR/` (item RV-SKT) is "adopt a candidate when the changelog names this addon as an
adopter, or the change is a MUST or a *what a consumer owes* obligation; otherwise decline and record the decline
with its reason in the bundle; do not file issues". No changelog entry in v1.130.0 to v1.131.0 names
LibKa0sSkinTester. The obligations that reach it (the kit and minor re-pins, opening every settings page for the
OptionsFlow 4 report) were met in the re-vendor commit and are recorded in `01_DELTA.md`; none needed host code.

| # | Candidate | Decision | Why |
|---|---|---|---|
| B1 | `needs` | decline | No composed group under a feature switch |
| B2 | `O.RefuseInCombat` | decline | Not named; *nothing unless it adopts*. The changelog asks other hosts to sweep settings-page StaticPopups: this addon's one, `LIBKA0SSKINTESTER_RESET_ALL` (`settings/Schema.lua:545`), is shown from the library's Master controls button and the panel's Defaults button and its `OnAccept` carries no combat check of its own. Recorded for the owner, not changed by this pass. The parity case ignores the member with this row as its reason |
| B3 | `O.PageHeader{ layout }` | decline | No page band |
| B4 | `O.Section{ parent }` | decline | No bespoke editor |
| B5 | kit 73 simulator in `Kit.expose` | decline | A MAY; the runner's two lines stay correct |
| C1 | TooltipBlock | decline | Not consumed |
| C2 | Callout | decline | Not consumed |
| C3 | WaypointArrow | decline | Not consumed |
| C4 | Sim | decline | Not consumed (settled at v1.129.0) |

No GitHub issue is filed for any decline (the run's rule).
