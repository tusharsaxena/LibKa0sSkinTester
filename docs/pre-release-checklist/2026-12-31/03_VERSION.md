# Ka0s Skin Tester: version proposal, 2026-12-31

Base 2.2.0 (2.2.0-release, 2026-12-26). Level: minor. Proposed: 2.3.0. The owner confirms it.

f0e0ed98e5 sets the level: it adds Tool window scale (`general.toolScale`), a setting players can use. No stored setting,
slash verb or API member was removed or renamed, so nothing is breaking. `proposal.flags` is empty. No level was raised
or lowered from the commit words.

| Commit | Subject | Level | Reason |
|---|---|---|---|
| b777334a7c | SKT-README: name the Master opacity setting; one README question saved | patch | player files changed, nothing new named |
| 77713aac8b | SKT-DOCS: sync docs with the code (picker timing, default skin per client, release runs, bash) | none | touches only paths .pkgmeta ignores |
| f522e41afe | SKT-SIM: test and sim re-look of 2026-12-30 against v2.153.1 | none | touches only paths .pkgmeta ignores |
| 8b91c7adb4 | SKT-DEBUG: debug coverage check of 2026-12-30 against v2.153.1 | none | touches only paths .pkgmeta ignores |
| d124905a45 | SKT-SETTINGS: settings review of 2026-12-30 against v2.153.1 | none | touches only paths .pkgmeta ignores |
| ce54342848 | SKT-AUDIT: standards audit of 2026-12-30 against v2.153.1 | none | touches only paths .pkgmeta ignores |
| 8a0a38b347 | Re-vendor LibKa0s v1.150.0 | none | touches only paths .pkgmeta ignores |
| 8f9589067d | Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call | none | touches only paths .pkgmeta ignores |
| 79539c68a0 | R2-ST: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows | patch | reads as a fix, re-vendor or wording change |
| dbb9e94ee5 | Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch | none | touches only paths .pkgmeta ignores |
| f0e0ed98e5 | RV-ST: re-vendor LibKa0s v1.148.0 and add Tool window scale | minor | adds default key(s) toolScale |
| 647c8fdc75 | Link the README's License, Standard and Tests badges (LibKa0s#174) | patch | player files changed, nothing new named |
| ba1f68f16a | Re-vendor LibKa0s v1.145.0: no change in game | patch | reads as a fix, re-vendor or wording change |
| 07f8b31963 | Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game | none | touches only paths .pkgmeta ignores |
| 6d8e8b1bb7 | Re-vendor LibKa0s v1.143.0: no visible change | patch | reads as a fix, re-vendor or wording change |

## Drafted highlights

Drafted by the chain's version step from the 15 commits since the tag, and checked there for AI-style wording:

- Added a Tool window scale setting to the General page's Window tab. It makes the debug console and the copy, performance and skin picker windows smaller or larger, and leaves the showroom's size alone.<br>- Added the default value to the tooltips of the settings on the General page's Master controls and Window tabs.

Two highlights and not three to five, because players would notice only these two changes. If accepted fixes change what
players see, the notes need drafting again.

No perf sentence: the addon ships `tests/perf.lua`, and the perf suite ran in the trial.
