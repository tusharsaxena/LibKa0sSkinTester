# Ka0s Skin Tester (LibKa0sSkinTester): release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0, read from the sibling checkout, clean and equal to origin/master (e0d5927)
- HEAD: c355d24 on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 57 commits since (merges left out)

Verdict: blocked by B7, B8, B13. No question in the attempt file is open.

Proposed version: 2.3.0 (minor, set by f0e0ed98e5 "RV-ST: re-vendor LibKa0s v1.148.0 and add Tool window scale" and the new
showroom samples). The owner confirms it.

Next: releasing-§4 step 2. The owner runs or rules the 12 smoke checks and the load check in 02_OWED.md. The one documentation
line of B13 is `/dev-copilot:sync-docs`, and needs nothing from the owner.

Blockers: 11 passed / 3 blocking / 1 owed / 3 n/a / 0 not evaluated. Warnings raised: 2 (W1, W2).
