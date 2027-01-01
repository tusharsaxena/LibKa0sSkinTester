# Execution plan

One candidate, one commit.

- **Files:** `modules/ShowroomControls.lua` (four cells on a row of their own, after the search boxes),
  `tests/test_showroom_savebox.lua` (new), `tests/run.lua`, `tests/perf.lua` (one new check, the re-pins),
  `docs/smoke-tests.md` (SHOW-87), `docs/module-map.md`, `docs/performance.md`, `docs/test-cases.md`.
- **How a sample stands in its state:** through the public calls alone. The stored text goes in with `SaveBoxBind`, the
  unsaved text through the box's own `drafts`.
- **Just saved:** the library ends it after two seconds. The sample saves its own text again as they end, only while it
  is visible and the player is not typing in it.
- **What proves it:** each box answers its state from `W.SaveBoxState`; in every skin the unsaved edge is painted
  `sem.warn` and the just saved one `sem.good`; the green comes back after each expiry, and out of sight no timer is
  left; and a library without the box leaves a labeled cell and a whole section.
