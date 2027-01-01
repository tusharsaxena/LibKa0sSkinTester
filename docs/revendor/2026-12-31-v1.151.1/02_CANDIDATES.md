# Candidates: LibKa0s v1.150.0 -> v1.151.1

Read from the library's `CHANGELOG.md` blocks v1.151.1 (lines 13 to 35) and v1.151.0 (lines 37 to 54), and the
`SaveBox` sections of the two majors' documents.

| Surface | What it is | Here |
|---|---|---|
| `W.SaveBox`, `W.SaveBoxBind`, `W.SaveBoxState`, `W.SaveBoxSubmit` | A one-line box whose text is stored, and which shows whether it is | **Candidate, decided.** The showroom shows everything a Ka0s skin paints, so it needs a sample. Touches `modules/ShowroomControls.lua`. Additive |
| A `dialogControl = "EditBox"` row as a save box, `row.saveBox = false` | The same on a settings row | Not applicable: this addon has no text row |
| `O.SaveBox(widget, opts)` | The same on an AceGUI box a page makes itself | Not applicable: no page here makes one |
| `O.DropSaveDrafts()` | Forgets unsaved text | Owed, not offered: done in the re-vendor's commit (`01_DELTA.md`) |

No major is new in this range.
