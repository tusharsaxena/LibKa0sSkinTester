# 04 Execution plan

One adopted candidate, B1 (LKST-17).

- **Files:** `modules/ShowroomControls.lua` (`acquirePicker`), `tests/test_showroom_dropdowns.lua`.
- **Characterization tests, written first and seen red on the old code:**
  - *the media pickers come from the library's public maker, lazy (LKST-17)*: a spy on `O.CreateMediaPicker`
    asserts two calls (`font`, then `statusbar`), each with `lazy = true` and the sample's own AceGUI, and that the
    seated widget is the maker's `Ka0sMedia_Font`. Red under the old code: 0 calls.
  - *no showroom module reaches the Options library's internal media members*: the finding's grep proof, empty.
- **What proves no regression:** the existing cases still pass unchanged: the pickers are the library's types,
  painted and handed back with the Scope; a client without a picker draws the plain Dropdown and says so; each
  picker reads its real key.
- **Commit boundary:** one commit, `LKST-17: ...`, gated on luacheck 0/0 and the suite under both kit profiles.
