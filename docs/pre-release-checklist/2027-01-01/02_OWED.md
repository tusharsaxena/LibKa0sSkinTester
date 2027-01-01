# Ka0s Skin Tester: owed before the release, 2027-01-01

## A command

- B4, the commit gate at HEAD, which this run was told not to run. As CLAUDE.md writes it: `lua tests/run.lua`, the same with
  `KA0S_KIT_CLIENT=forever`, both again with `--jobs auto`, and `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .`. Then this
  checklist again, with the gate allowed. The battery for 2.3.0 still counts.

## The owner, a decision

- The version: 2.3.0 is proposed.
- W1, which does not block: 39 older smoke checks are still not cleared, 36 blank and 3 failed (01_CHECKLIST.md has the list). The
  owner's word of 2027-01-01 was recorded on the release checks only. If it covers these too, their Result lines need it. Two of
  the failed ones, PANEL-5 and PANEL-14, are retired and only need a `Result: retired` line; SHOW-32 failed on its last run.
- W2, which does not block: 1 open enhancement, #1.

No question in the attempt file is open, and no smoke check blocks.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this checklist reads ready.

B14 does not apply: the addon is never published on CurseForge.
