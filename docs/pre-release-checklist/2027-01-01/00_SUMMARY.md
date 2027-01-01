# Ka0s Skin Tester (LibKa0sSkinTester): release checklist, 2027-01-01

- Moment: check
- Standard: v2.154.0, read from the sibling checkout, clean and equal to origin/master (e0d5927)
- HEAD: 17e8f53 on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 61 commits since (merges left out)

Verdict: ready. Every blocker is met, does not apply or waits for the bump, and no question in the attempt file is open. The
commit gate, the one row left open earlier today, was run at this HEAD and is green on both clients.

Proposed version: 2.3.0 (minor, set by f0e0ed98e5 "RV-ST: re-vendor LibKa0s v1.148.0 and add Tool window scale" and the new
showroom samples). The owner confirms it.

Next: the owner's yes to 2.3.0, then `/dev-copilot:wow-release` (releasing-§4).

Blockers: 14 passed / 0 blocking / 1 owed / 3 n/a / 0 not evaluated. Warnings raised: 2 (W1, W2).
