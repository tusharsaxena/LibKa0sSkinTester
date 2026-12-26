# Ka0s Skin Tester (LibKa0sSkinTester): pre-release check, 2026-12-26

- Standard: v2.142.0 (fetched from raw.githubusercontent.com; the sibling checkout is clean at 10ff37b = `git ls-remote origin master`)
- HEAD: 9cf2aab ("Release 2.2.0") on master, pushed (0 ahead, 0 behind origin/master)
- Last release: 2.1.0-release (2026-12-17), 41 commits since
- Run as releasing-§4 step 7 (the re-run after the bump and its merge and push): `/dev-copilot:wow-pre-release-check LibKa0sSkinTester interface=120107 commit`. The `bump` rows evaluate now; B14 is n/a (never published).

Verdict: ready

Proposed version: 2.2.0 (minor, set by ee42e0b "IR-R-LibKa0sSkinTester: icon art cropped 0.08 through the library", which adds the IconText Overlays sample). The owner ruled 2.2.0 for every addon on 2026-12-26 and the bump wrote it (see 03_VERSION.md).

Next: releasing-§4 step 7's push of this record to master, then step 8, the `2.2.0-release` tag on master's head. Both wait for the owner's ask, and so does pushing the tag (step 9).

Blockers: 13 passed / 0 blocking / 0 owed / 3 n/a (B10, B11, B14 not published) / 0 not evaluated. Warnings raised: 2 (W1, W2).
