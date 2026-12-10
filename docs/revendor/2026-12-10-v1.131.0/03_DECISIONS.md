# 03 Decisions

Pre-decided by the cross-repo run, not interviewed: the lead's adoption rule for Ka0sAddonsCommonTasks
`docs/2026-12-10-V1131_REVENDOR/` (item RV-SKT) is "adopt a candidate when the changelog names this addon as an
adopter, or the change is a MUST or a *what a consumer owes* obligation; otherwise decline and record the decline
with its reason in the bundle; do not file issues". No changelog entry in v1.130.0 to v1.131.0 names
LibKa0sSkinTester. The first pass declined B2 on that ground; review found it is a MUST obligation and it is
adopted (row below). The other obligations that reach it (the kit and minor re-pins, opening every settings page for the
OptionsFlow 4 report) were met in the re-vendor commit and are recorded in `01_DELTA.md`; none needed host code.

| # | Candidate | Decision | Why |
|---|---|---|---|
| B1 | `needs` | decline | No composed group under a feature switch |
| B2 | `O.RefuseInCombat` | **adopt** (review fix, `RV-SKT: review fixes`) | A MUST, not a MAY: options-ui-§2 *A host confirmation is refused in combat too* (LibKa0s v1.130.0, standard v2.129.0) says an addon owes the call from its re-vendor of v1.130.0, which this branch crosses, and an `OnAccept` without it is anti-pattern #132. This addon's one settings-page popup, `LIBKA0SSKINTESTER_RESET_ALL` (`settings/Schema.lua`), is opened from the Master controls *Reset all settings* button and the header Defaults (`settings/Panel.lua` `confirmResetAll`). Both sides now ask `O.RefuseInCombat("defaults", "profile")`: the press before `StaticPopup_Show`, and the top of `OnAccept` when the popup's data is `Settings.RESET_FROM_PAGE`. `/st resetall` shares the popup with no data and keeps the slash verb's own rule (none), per options-ui-§2. The library-absent stub carries `RefuseInCombat` answering false, and the parity case's ignore entry is gone. Tests: three cases in `tests/test_panel.lua` (the accept case red before the fix; the press case already held through the library's control-level refusal) |
| B3 | `O.PageHeader{ layout }` | decline | No page band |
| B4 | `O.Section{ parent }` | decline | No bespoke editor |
| B5 | kit 73 simulator in `Kit.expose` | decline | A MAY; the runner's two lines stay correct |
| C1 | TooltipBlock | decline | Not consumed |
| C2 | Callout | decline | Not consumed |
| C3 | WaypointArrow | decline | Not consumed |
| C4 | Sim | decline | Not consumed (settled at v1.129.0) |

No GitHub issue is filed for any decline (the run's rule).
