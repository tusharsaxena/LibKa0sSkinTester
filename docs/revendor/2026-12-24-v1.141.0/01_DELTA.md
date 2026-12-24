Delta: LibKa0s v1.140.1 -> v1.141.0

Item PRR-LK of Ka0sAddonsCommonTasks `feat/2026-12-24-pre-release-remediation`: a re-vendor only.
v1.141.0 adds `ForeverDB.IsToy` and peels `WorldToMap`/`Spots` into the new `ForeverDBSpots.lua`.
Every changed file is Forever-only, and this addon declares `LibKa0s forever: no.`, so the prune
removes all of it and no shipped byte changes. A non-interactive run under the owner's standing
approval: no interview, no issue filed.

## Step 0: the newest bundle's base

`docs/revendor/2026-12-23-v1.140.1/01_DELTA.md` line 1 states `v1.140.0 -> v1.140.1`, matching the
provenance line before the v1.140.1 re-vendor (`2455212`^ names v1.140.0). Result: `ok`. No base
correction.

## 3a. Claimed version, and the base

    grep -n '[Bb]undles' CLAUDE.md
    -> 42:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.140.1 (MIT).

    git log -3 --oneline -- libs/LibKa0s tests/_kit CLAUDE.md
    -> 2455212 LN-RV2-LibKa0sSkinTester: re-vendor LibKa0s v1.140.1

Before the copy, `diff -rq --strip-trailing-cr` of both payloads against
`git -C ../LibKa0s archive v1.140.1 LibKa0s testkit` showed only extract-side `Only in` lines for
what the declarations prune (undeclared icons, the callout sound pack, the 7 Forever files); the kit
was identical. Base: **v1.140.1**.

    git -C ../LibKa0s log --oneline v1.140.1..v1.141.0
    -> 93ce128f LK-TOY-REC, e26471e9 LK-TOY-REL, efb3c099 LK-TOY-1, df4c0da9 (merge of load-notices)
    diff -rq <v1.140.1 extract>/LibKa0s <v1.141.0 extract>/LibKa0s
    -> ForeverDB.lua differ; Only in new: ForeverDBSpots.lua; LibKa0sForever.xml differ
    diff -rq <v1.140.1 extract>/testkit <v1.141.0 extract>/testkit
    -> (empty)

## 3b. Actual version

The vendored minors before the copy were v1.140.1's. Line and bytes agreed.

## 3c. Per-file minor delta

| File | old (vendored) | new |
|---|---|---|
| `ForeverDB.lua` | not shipped (forever no) | `MINOR = 11` |
| `ForeverDBSpots.lua` | not shipped (new) | `MINOR = 1` (`__spotsMinor`) |

Every file `LibKa0s.xml` loads is byte-identical at both tags. No cross-major skew.

## 3d. Diffs

After the copy and before the prune, `diff -rq --strip-trailing-cr` of both payloads against the
v1.141.0 extract: empty. After the prune, only `Only in <extract>/...` lines for the undeclared icons,
the undeclared sound pack and the 8 files `LibKa0sForever.xml` lists.

## 3e. Consumption

No authored file looks up `LibKa0s-ForeverDB-1.0`; the only addon-side mention is the
`mock.LibStub(..., true)` probe in `tests/test_disabled.lua:44`, which reads nil here because the
major is not shipped. No host stub of the ForeverDB table exists, so the "adds `IsToy`" owed item of
the v1.141.0 changelog does not apply.

## 3f. Kit revision

81 at both tags (`grep -n 'Kit.VERSION' testkit/framework.lua`); the kit is byte-identical and the
payloads move together.

## 3g. Contract delta

Only ForeverDB moved a minor, and this addon does not consume it. No `__Attach*` member is affected.
**Blockers: none.**

## 3h. Unrecorded tags

Every vendored tag since the store's horizon has a bundle. No span bundle.

## 3i. Icon declaration

Kept unchanged: `LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, expand, eye,
info, minimise, move, reset, settings, volume-high.` No icon set added or removed, so the README
credits are unchanged.

## 3j. Whole-catalog tests

None (the suites passed against the pruned folder at v1.140.1 and nothing in the icon folder moved).

## 3k. Forever declaration

`forever: no` (one line, `CLAUDE.md:44`). `grep -rnE 'ForeverDB|Recipes|GatherNodes'` over authored
Lua finds only comments and the nil probe above; no member read, so `no` stands. The TOC carries
`libs\LibKa0s\LibKa0s.xml` and no `LibKa0sForever.xml` line; nothing to change. The tag's
`tools/prune-icons.lua` reads the line and removed: `ForeverDB.lua`, `ForeverDBCreatures.lua`,
`ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `GatherNodes.lua`, `LibKa0sForever.xml`, `Recipes.lua`,
`RecipesForever.lua`.
