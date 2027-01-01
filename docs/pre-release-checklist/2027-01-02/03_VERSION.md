# Ka0s Skin Tester: version proposal, 2027-01-02

Carried from the record of 2027-01-01: nothing but documents changed since.

Base 2.2.0 (2.2.0-release, 2026-12-26). Level: minor. Proposed: 2.3.0. The owner confirms it.

f0e0ed98e5 sets the level: it adds Tool window scale (`general.toolScale`), a setting players can use. 0db79617cf, the sample
of the block in a game tooltip, is minor as well. `proposal.flags` is empty: no stored setting was removed. No slash verb was
removed or renamed, the schema version did not move, and the addon has no public API, so nothing is breaking.

Levels changed after reading the diffs:

- Raised from patch to minor, each a new showroom sample: 0ae43e3406 (save box), 35c68c7c9d (figure box), 23adbd7099 (folded
  windows), dd3b208576 (text colors).
- Lowered from minor to patch: afda368867. It only makes verbs and the first-run picker refuse during a performance capture,
  which is a fix.

The table holds the levels as the helper read them from the commit words.

| Commit | Subject | Level | Reason |
|---|---|---|---|
| 17e8f534ff | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| 9dfc6e86fa | Smoke tests: the open release checks passed, the owner's word 2027-01-01 | none | touches only paths .pkgmeta ignores |
| a7561a1f06 | SKT-DOCS: Say a new setting's label is written in its row | none | touches only paths .pkgmeta ignores |
| 8e77e80e0b | Record release checklist 2027-01-01 | none | touches only paths .pkgmeta ignores |
| c355d24c2d | Record automated tests 20270101-024357 for 2.3.0 | none | touches only paths .pkgmeta ignores |
| e3b4cd1666 | SKT-DOCS: Correct three load-order cells in the module map | none | touches only paths .pkgmeta ignores |
| a557cab027 | SKT-SIM: third test and sim re-look of 2026-12-31, nothing to fix | none | touches only paths .pkgmeta ignores |
| 880719b74b | SKT-22: Count the save box's timer in the disabled-state suite | patch | player files changed, nothing new named |
| 6f62a06e50 | SKT-21: Say in the TOC which lines cannot move, and why | patch | player files changed, nothing new named |
| c92b148cd7 | Pre-release: the owner's answers to the last list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| a2eef872d7 | SKT-SIM: test and sim re-look of 2026-12-31 against v2.154.0 | none | touches only paths .pkgmeta ignores |
| 08a9b08f63 | SKT-DEBUG: debug coverage check of 2026-12-31 against v2.154.0 | none | touches only paths .pkgmeta ignores |
| 3a5f18b917 | SKT-SETTINGS: settings review of 2026-12-31 against v2.154.0 | none | touches only paths .pkgmeta ignores |
| 7289103a7c | SKT-AUDIT: standards audit of 2026-12-31 against v2.154.0 | none | touches only paths .pkgmeta ignores |
| 480666dfab | STD: Refresh the vendored quirks catalogs to standard v2.154.0 | none | touches only paths .pkgmeta ignores |
| 2796932282 | Pre-release: the owner's answers to the second list, 2026-12-31 | none | touches only paths .pkgmeta ignores |
| cf7347b312 | SB-SET: Re-vendor LibKa0s v1.152.0, and take the save box off the settings side | patch | reads as a fix, re-vendor or wording change |
| 4df9e8e46f | SKT-README: mention Tool window scale, and bring the Tests badge to 1130 | patch | player files changed, nothing new named |
| 59f1b4389b | SKT-DOCS: sync docs with the code (second tooltip, sample list, build stop on close, perf gate) | none | touches only paths .pkgmeta ignores |
| 019c963041 | SIM:2026-12-14:TS-8: record why there is no test mode, and re-look at the samples of 2026-12-31 | none | touches only paths .pkgmeta ignores |
| 40e58486c2 | DC-CHK: check the debug coverage again and close the bundle of 2026-12-30 | none | touches only paths .pkgmeta ignores |
| 458ac37c61 | CCN:core/LibKa0sSkinTester.lua:reloadProfile: split out the settings refresh | patch | player files changed, nothing new named |
| c6aac0dc2c | DC-3 + DC-6 + DC-8 + DC-9 + DC-12: say why the chosen skin is not worn, and what the picker did | patch | player files changed, nothing new named |
| 715bcdc24b | DC-1 + DC-2 + DC-4 + DC-5 + DC-7 + DC-10 + DC-11: let the trace explain the showroom | patch | player files changed, nothing new named |
| d5b4d32cd8 | SKT-SETTINGS: settings review of 2026-12-31 against v2.153.1 | none | touches only paths .pkgmeta ignores |
| 0a595692b7 | SKT-SET-2: name the right setting and page in two chat lines | patch | player files changed, nothing new named |
| 58ac76ab32 | SKT-SET-1: record what stays fixed by design in the settings doc | none | touches only paths .pkgmeta ignores |
| 3c49f27f68 | SKT-14: split the two test files over 1000 lines by topic | patch | player files changed, nothing new named |
| 90bdb6d9fc | SKT-20: record that the addon ships in English only | patch | player files changed, nothing new named |
| 74b9d8a09c | SKT-19: stop the perf-analysis README saying the addon was never played | none | touches only paths .pkgmeta ignores |
| fbbc5d3fd2 | SKT-18: name docs/pre-release-checklist/ in the documentation map | none | touches only paths .pkgmeta ignores |
| 81537f35f8 | SKT-17: bring docs/debug.md up to the report and its verbs | none | touches only paths .pkgmeta ignores |
| 17658238f3 | DEAD:core/SkinSetup.lua:NS.SKIN_SOURCE_PATH,NS.SKIN_PATH: remove two exports nothing reads | patch | player files changed, nothing new named |
| a36beba77e | DEAD:core/Database.lua:NS.RetireFonts: remove an export nothing reads | patch | player files changed, nothing new named |
| 396bebb49e | DOCS:docs/smoke-tests.md:Escape stops the showroom build: cancel an unfinished build on Escape | patch | player files changed, nothing new named |
| d38978b51e | SKT-16: join the showroom title with a middle dot | patch | player files changed, nothing new named |
| dd3b208576 | SIM:2026-12-30:TS-3: list every text color in the Values section | patch | player files changed, nothing new named |
| 0db79617cf | SIM:2026-12-26:TS-2: show the block Ka0s addons add to a game tooltip | minor | reads as something new a player can use |
| 23adbd7099 | SIM:2026-12-14:TS-7: show the TEST MODE and SIM words of a folded window | patch | player files changed, nothing new named |
| 35c68c7c9d | SKT-15: show the ruled figure box, and make the Card sample a text card | patch | player files changed, nothing new named |
| afda368867 | SKT-12: refuse the feature verbs and the first-run picker during a performance capture | minor | reads as something new a player can use |
| 0ae43e3406 | Show the save box on Controls, in its empty, unsaved, just saved and saved states | patch | player files changed, nothing new named |
| a0b1c63d51 | Re-vendor LibKa0s v1.151.1: the save box, and unsaved text dropped on a profile change | patch | reads as a fix, re-vendor or wording change |
| 2250f5f203 | Pre-release: the owner's answers of 2026-12-31 | none | touches only paths .pkgmeta ignores |
| bd68f8a434 | Record release checklist 2026-12-31: a heading the docs test allows | none | touches only paths .pkgmeta ignores |
| 601af8491e | Record release checklist 2026-12-31 | none | touches only paths .pkgmeta ignores |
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

Drafted by the chain's version step from the commits since the tag, and checked there for AI-style wording:

- Added a Tool window scale setting to the General page's Window tab. It makes the debug console and the copy, performance and skin picker windows smaller or larger, and leaves the showroom's size alone.<br>- Added showroom samples for the save box, the figure box, folded windows in test and sim mode, the block Ka0s addons add to game tooltips, and the skin's text colors.<br>- Added the default value to the tooltips of the settings on the General page's Master controls and Window tabs.<br>- Fixed `/st skin`, `/st widths` and the first-run skin picker still running during a performance capture.

No perf sentence: `tests/perf.lua` ran in the battery, so all four suites cover this release.
