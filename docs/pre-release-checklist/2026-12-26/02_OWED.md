# Ka0s Skin Tester (LibKa0sSkinTester): owed before the release, 2026-12-26

## The owner, a decision

- Confirm the proposed version 2.2.0 (minor), see 03_VERSION.md (owner go-ahead given for the check's proposals, 2026-12-26).
- W1: 39 older smoke checks not cleared (36 blank, 3 failed: PANEL-5, PANEL-14, SHOW-32), listed in 01_CHECKLIST.md.
- W2: 1 open enhancement, #1 ARCHITECTURE Taint Notes is at the 60-line spill threshold.

## The bump

- B4 (battery), B12 (version everywhere), B15 (test and sim re-look): `/dev-copilot:bump-version 2.2.0`.

B14 is n/a (never published on CurseForge); after the bump is merged and pushed, re-run `/dev-copilot:wow-pre-release-check commit`.
