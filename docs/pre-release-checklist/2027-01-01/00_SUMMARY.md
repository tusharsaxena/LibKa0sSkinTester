# Ka0s Skin Tester (LibKa0sSkinTester): release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0, read from the sibling checkout, clean and equal to origin/master (e0d5927)
- HEAD: 9dfc6e8 on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 60 commits since (merges left out)

Verdict: blocked by B4 alone, not evaluated: this run was told to run no suite, so the commit gate has not been seen to pass at this
HEAD. Nothing is known to be wrong. No question in the attempt file is open.

Proposed version: 2.3.0 (minor, set by f0e0ed98e5 "RV-ST: re-vendor LibKa0s v1.148.0 and add Tool window scale" and the new
showroom samples). The owner confirms it.

Next: run the commit gate at HEAD and this checklist again (02_OWED.md). When the gate is green every blocker is met, and
releasing-§4 goes on with the owner's yes to 2.3.0.

Blockers: 13 passed / 0 blocking / 1 owed / 3 n/a / 1 not evaluated, which blocks. Warnings raised: 2 (W1, W2).
