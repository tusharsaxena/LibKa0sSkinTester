# Testing — Ka0s Skin Tester

How to verify the addon out of the game. What to install first is the root
[`DEPENDENCIES.md`](../DEPENDENCIES.md).

## The green gate

Before every commit, from the repo root:

```sh
lua tests/run.lua                                   # every suite green, as Retail
KA0S_KIT_CLIENT=forever lua tests/run.lua           # and as WoW Forever
lua tests/run.lua --jobs auto                       # and sharded, as Retail
KA0S_KIT_CLIENT=forever lua tests/run.lua --jobs auto  # and sharded, as WoW Forever
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .   # 0 warnings / 0 errors
```

The addon serves Retail and WoW Forever, so the suite gates under **both** kit profiles; `KA0S_KIT_CLIENT`
picks the profile and `retail` is the default (clients-§6). The vendored kit bounds the suite itself on load (testing-§15); `luacheck` loads no kit, so it runs
through the bounded runner. No authored `.lua` file may pass 1500 lines (layout-§1;
`tests/_kit/test_layout_cap.lua` enforces it).

### The harness is the shared kit

`tests/_kit/` is LibKa0s's `testkit/`, vendored whole and never edited. `tests/run.lua` holds the
suite list and the kit's wiring; `tests/loader.lua` builds one isolated addon per case from the TOC
plus every file of `libs/LibKa0s/LibKa0s.xml` in XML order; `tests/wow_mock.lua` extends the kit's
base mock. The kit's own suites (`test_eol`, `test_prose`, `test_layout_cap`,
`test_diagnostics_contract`, `test_lizard_sighted`, `test_skin_values`, `test_skin_switch`,
`test_client_globals`, `test_toc_paths`, `test_foreverdb_loads`) are declared by their directory. `tests/prose_waivers.lua` waives one
word for `test_prose`, per file: the library's icon key for the minimize mark, in `CLAUDE.md` and
`tests/test_mediasetup.lua`.

The vendored kit is revision 81 (`Kit.VERSION` in `tests/_kit/framework.lua`), from LibKa0s v1.142.0, the tag `CLAUDE.md` names. Its `mock_base` sets
`LIBKA0S_FADE_MODE = "instant"`, so every window fade completes inside its show or hide call; a case that
watches the ramp sets `W.FadeMode("live")` and steps it with `W.FadeStep(seconds)`, as
`tests/test_showroom_fade.lua` does for the showroom, restoring with an explicit `W.FadeMode(nil)`.
Revision 68 added `test_toc_paths` (toc-file-§5): every `core/`, `modules/` and `settings/` path a TOC
comment names must exist on disk. `test_client_globals` checks the tracked source against both
clients' API sets, so a call of a global one client lacks fails.

### The skin gates (skinning-§1, kit revision 50)

`test_skin_values` reads every typed color and texture in `core/`, `modules/` and `settings/`. A value
the skin has a token for goes through the token; anything else no kit category takes is a row in
`Kit.skinValues.rows` in `tests/run.lua`, with its reason and either a cause id or a kit row category
(`unreachable default`, `white base for tinting`, `not a color`), and a stale row fails.
`test_skin_switch` flips every declared surface to a probe skin and fails one that draws the same. From
kit revision 58 it also asks each setter family a surface draws (texture, color, font, shadow) to move on
its own, every StatusBar's fill to move, and every string whose face moves to have its color set. A
surface may carry `expect` (a family that must move), `hold` (a family a cited ruling keeps fixed) and
`clear = true` (a StatusBar drawn clear).
`tests/skin_surfaces.lua` declares them: the window's chrome, then every captioned sample cell off
`body.cells`, so a new sample is declared with no edit here. A cell left out is in its `LEFT_OUT`, with
the reason. Its `EXPECT` names the surfaces whose texture must move (the bar fills and the shells), and
the per-skin HUD lines hold their font family by the owner's ruling R-4, so only their color is asked.

What the suites test is this addon's wiring: each descriptor, each degradation stub (by loading the
addon with the library absent, never by hand-stubbing), the stand-down, the bindings and the layers.
The library's internals are tested in the LibKa0s repo and not here.

### Suite order and --jobs

`--jobs N` (or `auto`) fans the suites out to N child runs of the same runner, each with
`--shard I/N`. Every shard loads all the suite files but runs only its own contiguous slice of the
suite list in `tests/run.lua`, and `auto` picks N from the machine, so where the slices start moves
from one machine to the next. Every suite therefore stands on its own: it never leans on state an
earlier suite left behind, and never leaves state that breaks a later one. Here that holds by
construction, because each case builds its own addon through the runner's factories (`newAddon`,
`bootAddon`, `enableAddon`, `enableSeen`) and the one runner-start load that answers surface
parity is read, never mutated. No helper beyond those factories is needed.

A green `--jobs auto` run proves little alone, since the slice boundaries depend on N. The
faithful isolation check runs each suite in its own shard, with N the number of entries in the
suite list, for every I from 1 to N and under both clients:

```sh
lua tests/run.lua --shard I/N
KA0S_KIT_CLIENT=forever lua tests/run.lua --shard I/N
```

The shard counts add up to the Total in `docs/test-cases.md`.

## The case inventory (testing-§5)

`docs/test-cases.md` is generated, never written by hand:

```sh
lua tests/run.lua --list > docs/test-cases.md
```

Its Total is the authoritative pass count. Regenerate it, and the README's `[tests]` badge, in the
same change as any case added, removed or renamed.

## The vendor gate

`tests/test_vendor_sync.lua` delegates to the kit's `vendor_sync.lua`: `libs/LibKa0s/` and
`tests/_kit/` must match the LibKa0s tag that root `CLAUDE.md`'s provenance line names, and
`libs/LibKa0s/media/icons/` must hold exactly the icons its `LibKa0s icons:` line declares.

## Lint scope

Everything authored is linted, `tests/` included; only `libs/`, `tests/_kit/` and the frozen record
folders are excluded. A suppression is scoped to one file, with its reason beside it, never a
top-level `ignore` (`tests/test_lintconfig.lua`).

## Automated test records

The consolidated four-suite run: [`automated-tests/README.md`](./automated-tests/README.md).

## In-game smoke tests

The checks only the client can make: [`smoke-tests.md`](./smoke-tests.md).
