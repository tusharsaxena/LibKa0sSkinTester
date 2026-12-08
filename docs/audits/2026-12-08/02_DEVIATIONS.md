# 02 — Deviations: Ka0s Skin Tester

Standard **v2.127.0** (2026-12-07). The prefix is **`SKT-`** (this is the first audit, see `01_CURRENT_STATE.md`).
Grades follow `AUDIT.md`: **impact, not rule strength**. Each row names the rule level it fails, so a Low
that fails a MUST still reads as a MUST failure. Evidence for every row is in `03_EVIDENCE.md`, under the
section named in the Evidence column.

## Tally (stated basis)

- **Headline (roots only): 11.** High 0 · Medium 1 · Low 8 · Info 2.
- **Total including `derived from` dependents: 11.** No row is derived. Every finding below has its own
  cause, and none of them follows from one unadopted subsystem.
- **MUST failures (same basis, roots = total): 8.** Medium 1 (SKT-01) · Low 7 (SKT-02, -03, -04, -05,
  -06, -07, -09). The one SHOULD failure is SKT-11 (Low). The two Info rows fail no rule at MUST or SHOULD strength.
- **Recorded deviations (accepted, not counted): 4.** These are the four ratified rows in `docs/ARCHITECTURE.md`
  → `## Documented deviations`, listed at the end of this file.

## Open deviations

| ID | Rule | Level | Grade | Description | Fix direction | Evidence |
|---|---|---|---|---|---|---|
| SKT-01 | `launcher-§1` (status lines are read "through the same accessor the Master-controls row reads"); `slash-commands-§7` *Which refusal, by hold* | MUST | **Medium** | The launcher descriptor's `isEnabled` returns `not NS.IsStoodDown()`, and that is true under **either** hold. During a `/st perf` capture (the `perf` hold alone, `enabled` still true) the minimap tooltip and the right-click menu show *Enabled* unticked and gray *Show window*, while the Master controls checkbox, which reads the stored `enabled`, shows it ticked. The panel and the launcher disagree, and the menu tells the player the addon is off when it is not. The slash dispatcher's `isEnabled` already reads `IsHeld(NS.HOLD_DISABLED)` and is correct. A user can reach this today on any profile by running a perf capture. | Have the launcher read the `disabled` hold, or the stored `enabled` value as the panel does. Add a step-8 case to `tests/test_disabled.lua` for the perf hold alone, asserting the menu shows *Enabled* ticked. | E5.1 |
| SKT-02 | `slash-commands-§7` *What MUST stand down*, the sanctioned one-way exception (widened in v2.127.0) | MUST | Low | Six `NS.Skin.OnLooksChanged(...)` listeners are registered at file load. The Skin registry offers no unregister, which makes them one-way registrations, and the rule now says such a body "MUST gate its own body on the disabled state". None of the six reads the latch. While stood down they still repaint hidden showroom frames (a selector refresh, footer, Ace samples, tree, HUD and fonts redraws). Today they write nothing, print nothing to chat and show nothing (step 6 of the suite pins that), so the cost is wasted repaint work on a hidden window when another Ka0s addon changes the shared look. | Gate each body on `NS.IsStoodDown()`, or route all six through one host helper. Stand-up already repaints (the showroom rebuilds on Show), so nothing more is owed. | E5.2 |
| SKT-03 | `slash-commands-§7` *The conformance test every addon ships*, steps 1, 5 and 7; `testing-§12` | MUST | Low | `tests/test_disabled.lua` is present, listed and green, and steps 2, 3, 4, 6, 8, 9 and 10 are sound. The gaps: **step 1** captures no `T_on`/`F_on` sets (the empty `R_on` is ratified, the other two snapshots are not); **step 5** asserts only the showroom hidden, not every frame in an `F_on` survey (the skin picker is not covered); **step 7** samples the live list and omits `widths`, `resetall`, `profile`, `enable`/`disable` and the `debug diagnostics` form, where the step says "Dispatch **every** entry in `NS.COMMANDS`". The `skin` refusal is pinned, but in `tests/test_skin_verb.lua:95`, not in the conformance file. | Capture `T_on` and `F_on` from the mock in step 1; assert every `F_on` frame hidden in step 5; iterate `NS.COMMANDS` in step 7, asserting the normal answer or the one refusal line per verb. | E6 |
| SKT-04 | `documentation-§3` (Documentation map: each Tier 2 row recorded against its stated trigger) | MUST | Low | Two Conditional rows misstate their trigger. `midnight-quirks.md` reads "Always", which has been wrong since v2.117.0: the trigger is Clients including Retail. `taint.md` reads "*Not applicable* … `## Taint Notes` is well under the spill threshold", but the section runs lines 70–129, exactly 60 lines. That is at the threshold, not "well under", and issue #1 (open, `state:untriaged`) says so. | Re-word the two trigger cells (Clients includes Retail; at 60 lines, spill tracked by #1). Triage #1: spill to `docs/taint.md` or trim. | E4.1 |
| SKT-05 | `documentation-§3` Tier 1, `docs/settings-panel.md` ("**the `Page \| Covers` table**") | MUST | Low | `docs/settings-panel.md` opens with the page → tab → row tree and has no `Page \| Covers` table (one row per page: the landing page, General, Profiles). | Add the three-row table above `## The tree`, derived from the registered pages. | E4.2 |
| SKT-06 | `documentation-§3` Tier 2, `docs/forever-probes.md` (new in v2.127.0) | MUST | Low | The Clients value includes Forever, and the map has no row for `forever-probes.md`, neither present nor *Not applicable*. The rule is one day old, so this is a commencement gap, not neglect. | Add the Conditional row. It is *Not applicable* unless the port carries an unanswered probe. `forever-quirks.md`'s own section is empty, which suggests none. | E4.3 |
| SKT-07 | `frame-layering-§5` ("`docs/ARCHITECTURE.md` points at the table in one line") | MUST | Low | `NS.Constants.LAYERS` exists with its stack comment (`core/Constants.lua:16-28`) and every strata call reads it. `docs/ARCHITECTURE.md` has no line pointing at it, and the only doc mention is `docs/module-map.md:13`. `core/Constants.lua:17` itself claims "docs/ARCHITECTURE.md points here", and that is false. | Add one line to `## Architecture` (or `## Taint Notes`'s frame paragraph) naming `NS.Constants.LAYERS` in `core/Constants.lua`. | E4.4 |
| SKT-08 | `automated-tests-§4`/`§6`; `anti-patterns` #51 | — (release checkpoint) | Info | The newest automated-test bundle, `20261104-044542`, measured `9c3debb`, which is 92 commits behind HEAD. Its figures (1741 functions, 12,430 NLOC) no longer match today's run (1866, 13,469). No bundle is a release run (`release: null` in all twelve), and no release has been cut, so the checkpoint has not come due. Max CCN is 14 then and now, and there are 0 warnings either way. | Produce a release bundle at the first tag (`/dev-copilot:wow-automated-tests`). Nothing is owed before then. | E3.3 |
| SKT-09 | `documentation-§7` (install command and a one-line verification command per tool) | MUST | Low | `DEPENDENCIES.md` § *Release / assets* names Pillow, which is needed only to regenerate the logo, and gives no install command (`pipx`/`apt` on WSL2 Ubuntu) and no verification command. | Add `sudo apt install python3-pil` (or the pipx-safe form) and `python3 -c "import PIL; print(PIL.__version__)"`. | E4.5 |
| SKT-10 | `audit-review-history` (evidence ids resolve) | — | Info | `settings/OptionsSetup.lua:8` points at "this repo's GitHub issues", and `:373` and `settings/Schema.lua:426` cite "issue #10, LIBKA0S-08". This repo's store holds exactly one issue (#1), so `#10` resolves elsewhere (by its id, a LibKa0s plan), and the comments do not say where. | Qualify the comments (`LibKa0s#10` or the plan bundle path) the next time those files are touched. | E5.3 |
| SKT-11 | `documentation-§1` item 7 (`## FAQ` — "a **Question \| Answer** table") | SHOULD | Low | The README FAQ (lines 34–40) is written as bold-question prose paragraphs, not a table. | Convert it to a two-column `Question \| Answer` table. | E4.6 |

No **High** finding. No game-event SavedVariables write, chat line or Lua error is reachable, and the stand-down
writes nothing (the suite pins zero writes, prints and shows across a disable and a skin change).

## Recorded deviations (ratified, accepted, not counted)

Read from `docs/ARCHITECTURE.md` → `## Documented deviations` before anything above was filed. None of their
re-check triggers has fired. No cited rule has changed in a way that retires a row: v2.127.0 widened the
`slash-commands-§7` one-way carve-out, which bears on SKT-02 and not on R2's empty `R_on`.

| Ref | Rule | Decided | Status |
|---|---|---|---|
| R1 | `options-ui-§1`: route (b), not route (a), for `enabled` on a library-absent load | 2026-10-26 | Accepted (`ARCHITECTURE.md:193`) |
| R2 | `slash-commands-§7`: step 1 pins `R_on` empty, and step 6 has nothing to fire | 2026-10-26 | Accepted (`ARCHITECTURE.md:194`) |
| R3 | `skinning-§3`, `skinning-§9`: *Ignore settings panel* defaults off | 2026-11-17 | Accepted (`ARCHITECTURE.md:195`) |
| R4 | `standalone-windows` (*Which marks a window owes*): the showroom carries no lock mark | 2026-11-19 | Accepted (`ARCHITECTURE.md:196`) |

No register row lacks an issue, and no `state:will-not-do` issue lacks a register row. The store holds only #1,
which is not a decline.

## Checked and compliant (not entries)

These areas were checked and found compliant, so they are not entries:

- Layout and the LOC cap
- The TOC
- Vendored LibKa0s and the test kit (both diffs clean against v1.124.1), the provenance line, the icons line and the icon credits
- Stub coverage
- The write seam and named non-setting state
- The slash surface (`skin` placement, `liveVerbs`, the dispatcher's hold read)
- The Show window binding
- The layers table
- The close mark
- Tooltip placement
- The debug descriptor and diagnostics
- Lint and the harness (968/0/1 on both clients)
- The case inventory and the badge
- Complexity (0 warnings)
- Packaging
- `.gitattributes` (canonical body, 0 strays)
- Both quirks blocks (byte-identical to v2.127.0)
- The documentation map's coverage
- The re-vendor store

Applicability conditions checked before grading:

- `architecture-§4`: no bus, and below the threshold.
- `localization-§3`: enUS only, with a single locale file.
- `performance-§12`: the harness is wired, so no exemption.
