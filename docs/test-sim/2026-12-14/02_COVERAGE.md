# Test and sim re-look, 2026-12-14 — 02 Coverage

Rows are `01_INVENTORY.md` 1.1 (F1 to F14). The addon has no test mode, no unlock preview and no
simulator, so those columns are `n/a` for every row (the reason is in the inventory, groups A to C). The
live showroom is its own specimen, so a state the player reaches by using the window is marked `P` (a
showcase draws it). Marks are those of the command spec: `T`, `U`, `S:`, `P`, `K:`, `M:`, `—`, `n/a`.

## The matrix (the fold)

| # | Feature or state | T | U | S | P (showroom / specimen) | K (both kit profiles) | M Retail | M Forever |
|---|---|---|---|---|---|---|---|---|
| F1 | Minimize mark on the title strip, minimize face | n/a | n/a | n/a | P (the showroom) | K:test_showroom_fold:"the title strip carries the stock minimize mark" | M:SHOW-70, M:SHOW-67 | **—** |
| F2 | Folded: body, scrollbar and footer hidden, bar unmoved | n/a | n/a | n/a | P | K:test_showroom_fold:"a click folds the window", "folding pins the window by its top-left" | M:SHOW-70 | **—** |
| F3 | Expand face and tip | n/a | n/a | n/a | P | K:test_showroom_fold:"a click folds the window" | M:SHOW-70 | **—** |
| F4 | State per profile, across a hide and a `/reload`; keyless profile expanded | n/a | n/a | n/a | P | K:test_showroom_fold:"the folded state is the profile's", "a profile stored before the fold" | M:SHOW-70 | **—** |
| F5 | `/st set minimized` and Reset all settings | n/a | n/a | n/a | P | K:test_showroom_fold:"`/st set minimized` and Reset all settings" | **—** | **—** |
| F6 | A skin change while folded | n/a | n/a | n/a | P | **—** | M:SHOW-70 (Obsidian, Glass, High Contrast) | **—** |
| F7 | Master scale / opacity while folded | n/a | n/a | n/a | P | K:test_showroom_fold:"a scale change keeps it folded" | M:SHOW-70 | **—** |
| F8 | Fold and expand in combat | n/a | n/a | n/a | P | K:test_showroom_fold:"folds and expands in combat with no refusal" | M:SHOW-70 | **—** |
| F9 | A drag while folded saves the top-left | n/a | n/a | n/a | P | K:test_showroom_fold:"a drag while folded saves the top-left" | M:SHOW-70 | **—** |
| F10 | Reset position while folded | n/a | n/a | n/a | P | **—** | **—** | **—** |
| F11 | The skin picker's preview opening a folded showroom | n/a | n/a | n/a | P | **—** | **—** | **—** |
| F12 | A Widgets without `Fold` | n/a | n/a | n/a | n/a (the vendored library always has `Fold`) | K:test_showroom_fold:"a Widgets without Fold" | n/a | n/a |
| F13 | Header-mark specimen's two faces | n/a | n/a | n/a | P (Library widgets, HeaderButtons cell) | K:test_showroom_widgets:"the header strip's minimize specimen flips between its two faces, under every skin" | M:SHOW-71 | **—** |
| F14 | All of the above under every skin | n/a | n/a | n/a | P (swatch cards) | K for F13 only (every skin); F1 to F11 under the default skin only | M:SHOW-70 (three skins), M:SHOW-71 (five skins) | **—** |

The `T`, `U` and `S` columns are `n/a` because the addon has no test mode, no lock and no simulator
(inventory groups A to C). No row has a `T`, `U` or `S` mark.

### Totals

14 rows; each client counted separately for `M`.

| | Retail | Forever |
|---|---|---|
| Drawn by `P` (the showroom or the specimen) | 13 | 13 |
| `K` present | 11 (F1-F5, F7-F9, F12-F14 partly) | 11 (the same cases, run under the Forever profile) |
| `M` present | 10 (F1-F4, F6-F9, F13, F14) | **0** |
| `—` in at least one column that applies | F5, F6, F10, F11 (`K` or `M`) | F1-F11, F13, F14 (`M`) |
| `n/a` | F12 in game | F12 in game |

### Event-driven features with no scenario step

None. The fold is driven by the player's click, `/st set`, a settings write or a profile event; the addon
registers no game event (`slash-commands-§7`, the Documented deviations row) and has no simulator.

## The standards check

Standard v2.132.0, cited and not restated.

| Rule | Where it bites here | Verdict |
|---|---|---|
| `preview-mode`, *Preview / test mode* (the MUST for a positionable display, its Exception) | The showroom is a window the player drags and places, but every element in it is a sample; there is no live data to wait for. The addon states "no test mode, no lock, no simulator" in `docs/settings-panel.md:15-22` and `:96`, and the 2026-12-10 release answer treated the showroom as the preview. That stance is **not a row in `docs/ARCHITECTURE.md` → `## Documented deviations`**, the single home `documentation-§3` names. | Not graded as a breach (the purpose of the rule, seeing and placing the display against realistic content, is met by the showroom itself); the missing register row is **TS-8**, an older-feature item, DEFERRED |
| `preview-mode`, the marker (*A minimized window keeps a marker*, *One marker per mode*) | No test mode, so no marker is owed on the showroom, folded or not. | n/a |
| `preview-mode`, the in-game simulator (MAY) | No simulator. The Master controls draw no Sim mode box (the library draws it only for a host that passes `isSimMode` and `toggleSim`; PANEL-19). | n/a |
| `preview-mode`, *Sample characters* (rules 1 to 6, anti-pattern #128) | No named sample person; `tests/test_sample_names.lua` guards both the literal and the drawn name. The fold draws no name. | Compliant |
| `preview-mode`, *Kept current at every release* | **Coverage:** the fold is a display state the showroom draws when the player uses it; the gaps are in the suites and the smoke sheet (F5, F6, F10, F11, the Forever column), not in data. **Currency:** the fold names no game content. **Fidelity:** the specimen's `spec.minimize` and `btn:SetMinimized` are WidgetsHeader 5 members in the vendored v1.133.0; every control a smoke row drives exists. | Coverage gaps: TS-1 to TS-6 |
| `standalone-windows`, *The minimize mark* (MUST at adoption, v2.132.0) | The showroom is the addon's primary titled window: the stock mark, inward of settings, one `Fold`, the state stored, the title bar never hideable. A fold never moves or saves the window. | Compliant (the K cases in `tests/test_showroom_fold.lua`) |
| `standalone-windows`, *Which marks a window owes* | The lock mark is waived by the Documented deviations row of 2026-11-19; the minimize mark is now present. | Compliant |
| `skinning` (the picker's preview, `spec.preview` mode `"window"`) | The eye opens the showroom through `NS.Showroom.Show()`, which lays a stored fold, so over a folded profile the preview shows the title bar alone. The rule is met (the window opens), but no case or smoke row covers this state. | Gap: TS-1; the behavior question is side finding SF-1 |
| `options-ui-§15` (Master controls: Test mode, Sim mode rows) | No Test mode row and no Sim mode box, as the addon has neither; `tests/test_settings.lua:652` pins it. | Compliant |
| `slash-commands` | `/st set minimized` reaches the fold through the schema seam (K); `docs/slash-dispatch.md` does not name the path. | Doc gap: TS-6 |
| `testing` (a case that cannot fail; characterization first) | The fold cases read the frame's height, the body's and footer's shown state and the mark's face; the combat case's refusal check was made falsifiable in `82d044d`. | Compliant |
| `clients-§6` (both clients smoke-checked) | The smoke sheet's WoW Forever section carries no fold check. | Gap: TS-2 |
