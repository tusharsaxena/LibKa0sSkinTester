Delta: LibKa0s v1.149.0 -> v1.150.0

Step `libka0s` of the pre-release chain, 2026-12-30. The tag is on origin (`git -C ../LibKa0s ls-remote --tags origin v1.150.0`).

## Base

`CLAUDE.md`'s provenance line named v1.149.0, and so did it at the last commit that touched either payload (`79539c6`,
`git log -1 -- libs/LibKa0s tests/_kit`). The newest earlier bundle, `2026-12-29-v1.149.0`, states base v1.148.0, which
is what the line named at `79539c6^`. Every tag this addon vendored since its first bundle has a record, so no span
bundle is owed.

## Payload before the copy

`diff -rq` of the v1.149.0 extract against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the callout
sound packs and the ten Forever files are missing here. Nothing had forked.

## Per-file minors

`git -C ../LibKa0s diff v1.149.0 v1.150.0 -- LibKa0s` touches one file, `ForeverDBCreatures.lua` (5 -> 6). It is pruned
here under `forever: no`, so `libs/LibKa0s/` does not change. Every file in `LibKa0s.xml` keeps its minor.

## Test kit

Revision 83 -> 84 (`Kit.VERSION`, `tests/_kit/framework.lua:20`). `degradation.lua` holds a ForeverDB stub's
`RecipeTaught` to nil; this addon has no such stub. Both payloads were copied whole in the same commit.

## Contract changes under the majors this addon looks up

None. The one major that moved, ForeverDB, is not looked up by any addon file.

## Blockers

None.

## Declarations

- **Icons:** the 14 names kept. No library file this addon loads changed, and `tests/test_mediasetup.lua` holds the line
  to the names the addon and the library draw. That suite reads declared names only, so no case assumes the whole folder.
- **Forever:** `no.` kept. `grep -rnE 'ForeverDB|Recipes|GatherNodes'` outside `libs/` and `tests/_kit/` finds only
  `tests/run.lua` and `tests/test_disabled.lua`, neither of which needs the files. `LibKa0sSkinTester.toc:32` loads
  `LibKa0s.xml` alone.

## Suites that pin what moves

None. `tests/test_harness.lua:23` asks only for a positive kit revision.
