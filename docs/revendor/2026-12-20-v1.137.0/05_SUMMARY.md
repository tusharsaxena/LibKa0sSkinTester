# 05 Summary

- **Tag:** LibKa0s v1.135.0 -> v1.137.0 (base from the CLAUDE.md provenance line; v1.136.0 never vendored here,
  covered by the range). Kit revision 76 -> 78. 23 files moved a minor, 7 of them new (`01_DELTA.md` 3c).
- **Span bundle:** none needed. **Base correction:** none (Step 0 ok).
- **Delivered free (class A):** the scoped skin repaint (X-3, the showroom's audit rank 3 library half), the
  search box debounce and clear mark on the showroom's specimen, the skin picker's first-open split, the font
  preload stepped from a show, the stated hidden-page refresh contract, the icon browser's search box.
- **Contract changes fixed in the re-vendor commit** (no decision needed):
  - `tests/loader.lua`: the seven new library files in XML order;
  - `tests/run.lua`: the kit suite `test_foreverdb_loads`;
  - `core/DebugLogSetup.lua` stub: `CancelReport`, `OpenTimer`, `TimingNote`, `Timings`, `TimingSection`,
    `WatchLongFrames`; `settings/OptionsSetup.lua` stub: `ViewSwitch`, `ForgetTabs`;
  - `tests/test_disabled.lua`: the registration survey excludes the library's ForeverDB load frame and Stepper
    idle frame by identity, as it does the Skin EllesmereUI frame;
  - `tests/test_showroom.lua`: three skin cases fire the library's show watcher (or `PaintPending` for the
    hidden scroll bar) before reading a hidden frame's paint (Skin minor 20).
- **Icons:** `LibKa0s icons:` line kept unchanged; the prune kept the 14 declared icons (211 other Open Iconic
  TGAs and the phosphor/ and game-icons/ folders removed; 16 entries left with the
  folder's own files) and removed 362 sound files (`sounds none`). README credits unchanged (Open Iconic only).
  No provenance split, no dead stub mirror.
- **Adopted:** none in this step; eight candidates recorded "adopt: PL-R-LibKa0sSkinTester".
- **Deferred:** `W.VirtualList`, the ForeverDB load scheduler ("deferred, out of scope for this run"). No
  GitHub issues filed (non-interactive run).
- **Gate:** `lua tests/run.lua` 1029 passed, 0 failed, 1 skipped (default and `KA0S_KIT_CLIENT=forever`, each
  also with `--jobs auto`, 16 shards); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 89 files;
  `lua tests/perf.lua` exit 0; the 1500-line cap held (`test_layout_cap`).
