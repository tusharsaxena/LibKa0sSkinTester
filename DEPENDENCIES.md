# Dependencies — Ka0s Skin Tester

What you need installed to build, run, test or release this addon. Commands are for
**WSL2 / Ubuntu** (the collection's development environment). How to *verify* the addon once you are
set up is [`docs/testing.md`](docs/testing.md); this file only covers *what to install*.

Every entry says what needs it and how that is known.

## Runtime (in-game) — what a player needs

- **World of Warcraft, Retail or WoW Forever.** One unsuffixed `LibKa0sSkinTester.toc` whose `## Interface:` line
  carries both clients' numbers, `120107, 16001`, Retail's first (toc-file-§3). One codebase serves both clients.
- **Nothing else.** Every library is vendored under `libs/` and committed (library-stack), so no
  separate library addon is installed. `## OptionalDeps:` names the vendored libraries for load
  ordering, not as downloads.
  Ace3: WoWUIDev/Ace3@ac3d1225 (untagged master; LibKa0s#76).
- **Large data: none** (performance-§14). No LoadOnDemand dependency, no `LoadAddOn`, no ForeverDB or
  Questie use and no embedded data file; `media/` holds only the logos, of which the client reads the
  64 KB TOC icon. Evidence: the perf run's audit, Ka0sAddonsCommonTasks
  `docs/2026-12-19-PERF_LOADS_WINDOWS/inputs/audit/LibKa0sSkinTester.md`, *Large loads*.
- **EllesmereUI, optional.** Named in `## OptionalDeps:` so it loads first when present; with it, the
  General -> Skin tab offers EllesmereUI as a skin source (the library's `SkinEUI.lua` checks
  for it). Without it the source is Ka0s skins only.

## Development — the contributor toolchain

| Tool | Version | Needed for | Evidence |
|---|---|---|---|
| `lua5.1` (+ `luac`) | **5.1 exactly** | the headless suite, `lua tests/run.lua` | `tests/_kit/loader.lua` uses `setfenv` |
| `luacheck` | any recent | `ka0s-bounded luacheck .`, the other half of the green gate | `.luacheckrc` at the repo root |
| `lizard` | any recent | the `complexity` suite of `tests/_kit/run-automated-tests.sh`, which runs it over a sanitized shadow and checks function-count parity, because `lizard` alone is blind in Lua (automated-tests-§3) | `lizard --version` |
| `bash`, with `awk` | any recent (both ship with Ubuntu) | `tests/_kit/run-automated-tests.sh`, the four-suite runner | its `#!/usr/bin/env bash` line and its `awk` calls |
| `ka0s-bounded` | the `dev-copilot` plugin's | the memory, time and concurrency bounds on `luacheck` and other long runs, at `~/.claude/dev-copilot/bin/ka0s-bounded` | `CLAUDE.md`'s green gate, testing-§15 |
| `git` | any recent | vendoring, the vendor gate, the git-based suites | library-stack-§7, `tests/test_vendor_sync.lua` |
| POSIX shell | any | the commands in this file and in `docs/testing.md`; `--jobs` fans the suites out through it and `--jobs auto` reads `nproc` | `tests/_kit/framework.lua` (`cpuCount`, the shard driver) |

**Lua 5.1 is a requirement, not a preference.** The harness sandboxes each source file with
`setfenv`, which was removed in 5.2.

```sh
# Lua 5.1 and luacheck
sudo apt-get update
sudo apt-get install -y lua5.1 luarocks
sudo luarocks install luacheck

# lizard — via pipx, NOT pip. Ubuntu 24.04 marks its Python EXTERNALLY-MANAGED (PEP 668),
# so `pip install lizard` fails; pipx installs it into its own venv and puts it on PATH.
sudo apt-get install -y pipx
pipx ensurepath          # then open a new shell, or: source ~/.bashrc
pipx install lizard

# verify — each of these must print a version
lua5.1 -v
luacheck --version
lizard --version
git --version
```

## Release / assets

**One entry: Pillow**, and only for **regenerating** the logo (`media/logos/libka0sskintester.logo.png`
is the source; the two `.tga` files are committed renders, made with the layout-§4 recipe by hand).
**None of this group is required to build, run or test the addon.** It is never published, so there
is no packaging step.

```sh
# Pillow — from the distribution package (Ubuntu's Python is EXTERNALLY-MANAGED, PEP 668)
sudo apt-get install -y python3-pil

# verify — must print a version
python3 -c "import PIL; print(PIL.__version__)"
```

## Am I set up correctly?

```sh
lua tests/run.lua                                     # the suite — must be green, as Retail
KA0S_KIT_CLIENT=forever lua tests/run.lua             # and as WoW Forever
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .     # must be 0 warnings / 0 errors
~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
```
