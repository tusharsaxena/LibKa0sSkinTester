# 04 — Technical design: Ka0s Skin Tester

Keyed to `02_DEVIATIONS.md`. This audit changes no code.

## SKT-21 — say which TOC lines cannot move (Low)

Comments only; no line moves.

- Above `core\EnvSetup.lua`: `# LOAD-BEARING: publishes NS.Version, which core\PerfSetup.lua calls at file load; below it the
  performance report has no version.`
- Split the comment over `# Modules`. `modules\Selector.lua` keeps *Conventional*. Above `modules\Showroom.lua`:
  `# LOAD-BEARING: publishes NS.Showroom, whose AddSection and OnRedraw the twelve section files below call at file scope.`
  The `NS.BINDINGS` sentence moves to this line, because this file publishes it.
- Above `modules\ShowroomChrome.lua`, once for the group: `# LOAD-BEARING: each section file appends itself to the showroom's
  section list as it loads, so these twelve lines are the order the window shows them in.`
- `modules\Diagnostics.lua` gets its own *Conventional* line, so the comment above does not reach it.
- `docs/module-map.md`: the `core/EnvSetup.lua` row reads *Before `core/PerfSetup.lua`, which reads the version at load*.
- **Tests.** None is owed. A case that reads the section keys in their order would make the third comment checkable, and is
  optional.
- **Risk.** None at run time. `tests/_kit/test_toc_paths.lua` checks every path the comments name.

## SKT-22 — let the disabled-state suite see the save box's timer (Low)

- **`tests/test_disabled.lua`.** `timerCount` also counts `mock.timers`, the `C_Timer.After` queue. Step 1 pins `T_on` at the
  one timer the *just saved* sample starts. Step 4 asserts that no more than that one is left after the disable, fires it with
  the window hidden, asserts zero writes, lines and frames, and then asserts that both queues are empty.
- **Falsify it once**: the mock answers `IsVisible` with the frame, so the case answers it from the window's state, as
  `tests/test_showroom_savebox.lua` does by hand. With the `IsVisible` test taken out of `again` (`modules/ShowroomControls.lua`) the box saves again and
  arms a new timer, and the last assertion goes red.
- **`core/LibKa0sSkinTester.lua`.** The stand-down comment says the addon arms no timer of its own, and names the library's
  two-second one, which finds the window hidden and stops.
- **Upstream.** When LibKa0s makes that timer cancelable and cancels it as the box hides, step 4 goes back to a plain zero.
- **Risk.** Low: tests and one comment. The settings page's next-frame calls use the same queue, so take the count after
  they have run.
