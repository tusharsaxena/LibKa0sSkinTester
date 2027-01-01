# Ka0s Skin Tester (LibKa0sSkinTester): release checklist, 2026-12-31

- Moment: check. The chain started on 2026-12-30; this record is named for the local date it was written.
- Standard: v2.153.1, fetched
- HEAD: b777334 on feat/2026-12-30-pre-release
- Last release: 2.2.0-release (2026-12-26), 15 commits since

Verdict: blocked by B4, B7, B8, B13, B15, B16, B17, B18, and by the 31 open questions in the attempt file (five of them block the release by themselves).

Proposed version: 2.3.0 (minor, set by f0e0ed98e5 "RV-ST: re-vendor LibKa0s v1.148.0 and add Tool window scale"). The owner confirms it.

Next: releasing-§4 step 2. The owner answers the open questions and runs the smoke rows in 02_OWED.md; then `/dev-copilot:wow-pre-release LibKa0sSkinTester` again, which builds what was accepted and records the battery.

Blockers: 6 passed / 8 blocking / 1 owed / 3 n/a / 0 not evaluated. Warnings raised: 4 (W1, W2, W6, W7).
