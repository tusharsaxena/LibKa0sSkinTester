# Ka0s Skin Tester: owed before the release, 2027-01-01

## The owner, in game

The load check (B7), last passed 2026-12-25, before the 2.2.0 tag:

- REL-LOAD-1 on Retail (docs/smoke-tests.md:1071): log in, then `/reload`, with no Lua error.
- REL-LOAD-1 on WoW Forever, the same.

Twelve smoke checks new since the tag, all blank (B8), in docs/smoke-tests.md. Each is run, or ruled passed by the owner:

- SLASH-7 (:74): a bare `/st reset`.
- PANEL-27 (:260): Tool window scale names this addon's windows. Both clients.
- STATE-3 (:285): a performance capture refuses the feature verbs.
- DIAG-12 (:330): the middle dot in the showroom's title.
- DIAG-13 (:332): the console explains what the showroom did.
- DIAG-14 (:334): the console explains a skin that is not worn, and the skin picker.
- SHOW-87 (:638): the save box in its four states.
- SHOW-88 (:640): the figure box.
- SHOW-89 (:642): a folded window's mode word.
- SHOW-90 (:644): the block Ka0s addons add to a tooltip.
- SHOW-91 (:646): the text colors.
- SHOW-92 (:648): Escape stops the showroom's unfinished build.

## The owner, a decision

- The version: 2.3.0 is proposed.
- W1: 39 older smoke checks not cleared (01_CHECKLIST.md). Two of the three failed ones, PANEL-5 and PANEL-14, are retired
  and only need a `Result: retired` line.
- W2: 1 open enhancement, #1.

No question in the attempt file is open.

## A command

- B13, docs/common-tasks.md:12: `/dev-copilot:sync-docs`, committed. The recipe *Add a setting* asks for `enUS` keys no
  settings row has.

After it, run this checklist again. Only a document changes, so the battery for 2.3.0 still counts.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`, once this checklist reads ready.

B14 does not apply: the addon is never published on CurseForge.
