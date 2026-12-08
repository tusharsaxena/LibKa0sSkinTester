# 01 — Current state: Ka0s Skin Tester (LibKa0sSkinTester)

Audit run 2026-12-08, the repository's **first** standards audit (no earlier `docs/audits/` bundle), so
this run assigns the deviation-ID prefix **`SKT-`**. `ST-` was not used because the repo's own plan ids
already spell `ST-01`, `ST-03` and `ST-HB` (`docs/smoke-tests.md`, `docs/ARCHITECTURE.md`), and a
collision would make the audit ids ambiguous.

## What was audited, against what

| Item | Value |
|---|---|
| Repository | `/mnt/d/Profile/Users/Tushar/Documents/GIT/LibKa0sSkinTester`, branch `feat/2026-12-08-collection-sweep`, HEAD `3984ec7` (clean tree) |
| Repo kind | **Addon** (`dev-copilot-profile`: `profile=wow kind=addon reason=toc:## Interface`; it has `LibKa0sSkinTester.toc`; `standards/ADDONS.md` lists it in the addon table). The whole addon rule set applies. |
| Standard | **Ka0s WoW Addon Standard v2.127.0 (2026-12-07)** |
| Standard source | **Sibling checkout** `../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`. All three checks passed: `git status --porcelain` printed nothing; `rev-parse HEAD` equals `ls-remote origin refs/heads/master` (`969d90b…`). No network copy was fetched, so the `diff -rq` check had nothing to compare against. |
| Playbook | `AUDIT.md` from the same checkout |
| Roster row | `Ka0s Skin Tester`, Clients **`Retail · Forever`**, launcher entries **`Enabled · Show window (the skin showroom)`**, skin picker preview **`window (the skin showroom)`**, Sim mode checkbox **`none`** |
| Vendored LibKa0s | **v1.124.1** (root `CLAUDE.md` provenance line). Latest LibKa0s tag on the sibling: v1.128.0. Being behind the newest tag is a scheduling question, not a compliance finding. |
| Test kit | revision 68 (`tests/_kit/framework.lua`, `Kit.VERSION = 68`) |

**How the standard was read, stated so the next auditor knows the coverage.** `AUDIT.md` was read in full,
and so was `documentation.md`. The other sections were read where a playbook check binds them: the
relevant parts of `slash-commands` (§2, §7), `launcher` (§1 to §5), `line-endings` (§5 canonical body),
`localization-§7`, `clients-§4`, `skinning` (§3, §6, §9), `frame-layering-§5`, `options-ui-§1` and
`architecture-§1`. The mechanical checks in `AUDIT.md` step 4 were all run, and their commands and output
are in `03_EVIDENCE.md`. Section text that no step-4 check reaches was not re-read line by line, and this
audit does not claim it was.

## Snapshot, section by section

### Layout (`layout`)
- The skeleton folders are `core/`, `defaults/`, `locales/`, `modules/` and `settings/`, plus `libs/`,
  `media/logos/`, `tests/` and `docs/`. The loose root files are `Bindings.xml`, the TOC and the dot-config files.
- **LOC census** (`git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'`): 85 authored files, 19,531
  lines in total. The largest is `tests/test_libka0s.lua` at 1069. **0 files are over the 1500 cap**, and
  1 sits in the 1000–1500 on-notice band. The over-cap census heading `### Files over the 1500-line cap`
  sits under `## Documented deviations` and reads "Nothing is over the cap today". It agrees with the tree.
  The kit gate `{ name = "test_layout_cap", dir = "tests/_kit/" }` is wired in `tests/run.lua`.
- No authored generator, no `tools/` folder, no tracked `.py` or `.sh` outside `tests/_kit/`.
- `Bindings.xml`: at the root, not in the TOC, not ignored by `.pkgmeta`. It holds one `CLICK` binding with
  `category="BINDING_HEADER_LIBKA0SSKINTESTER"`, no `header` and no Lua.

### TOC (`toc-file`)
- `## Interface: 120105, 16001`, the two-number dual-client shape, with no load-gating line. This matches the `Retail · Forever` row.
- `## Title: Ka0s Skin Tester`, `## IconTexture` is the addon's own `media\logos\libka0sskintester.logo.128.tga`
  (TGA header: type 2, 128×128, 32 bpp). `## X-Standard` is present. `## X-Curse-Project-ID` is absent, with a
  comment in its place saying the addon is unpublished, which is compliant. `## OptionalDeps` includes `EllesmereUI`.
- `libs\LibKa0s\LibKa0s.xml` is listed once, after Ace3. Load-bearing positions are annotated
  (`LOAD-BEARING:`), and some conventional ones are marked. The kit's `test_toc_paths` suite is wired and green.

### Libraries (`library-stack`)
- Ace3, LibSharedMedia, LibDataBroker, LibDBIcon and LibKa0s are vendored. `diff -r` of `libs/LibKa0s` and of
  `tests/_kit` against the LibKa0s **v1.124.1** tag is clean. The only lines are `Only in <tag>/media/icons`
  for icons the addon does not declare, plus `media/sounds/callout`, a pack it does not declare (no sounds line
  means `none`). `CLAUDE.md` carries the provenance line, followed directly by `LibKa0s icons: chevron-down,
  chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high.`. The icons shipped are
  exactly those plus `LICENSE-open-iconic.txt` and `CREDITS.txt`.
- **Shared subsystems are consumed through setup files.** `core/CoreSetup.lua`, `core/DebugLogSetup.lua`,
  `core/LifecycleSetup.lua`, `core/PerfSetup.lua`, `core/LauncherSetup.lua`, `core/MediaSetup.lua`,
  `core/SkinSetup.lua`, `settings/SchemaSetup.lua`, `settings/OptionsSetup.lua` and the `settings/Slash.lua`
  descriptor each do a `LibStub("LibKa0s-<Major>-1.0", true)` lookup with a degradation stub. The Options stub is
  the documented load-completing exception. `tests/test_surface_parity.lua` holds the stubs to the live surfaces.
  No hand-rolled console, widget maker, dispatcher or harness was found.

### Architecture and patterns (`architecture`, `savedvariables`)
- AceAddon object is `NS` itself (`core/LibKa0sSkinTester.lua`), embedding AceConsole, AceEvent and AceTimer.
  No `_G[addonName]` publication.
- AceDB `LibKa0sSkinTesterDB` with defaults from `settings/Schema.lua`/`defaults/Profile.lua`;
  `NS.SCHEMA_VERSION = 2` with a two-step runner in `core/Database.lua` (step 2 retires the deleted Friz face).
- One write seam, `NS.SchemaRuntime.Set`. The only stored write outside it is the showroom position
  (`db.global.windows.<name>`). Its writer, `NS.Windows.Save`, and its clearer, `NS.Windows.Forget`, are named in
  `## Settings Schema`, which makes it compliant named non-setting state.
- No message bus (below the `architecture-§4` threshold). No game-event registration. The AceDB profile
  callbacks are the only subscriptions, and `Skin:OnLooksChanged` listeners are registered on the library's skin
  registry.

### Settings (`options-ui`, `skinning`)
- There are three pages: the landing page (the library's `BuildLandingPage`), **General** and **Profiles**
  (last). General's tabs are **Master controls** (composed, `omit = { visibility, locked }`), **Skin** (the
  library's `AppearanceTab`) and **Keybindings** (the library's, last). The Defaults tooltip ends with
  `KEYBINDS_UNCHANGED`.
- *Reset all settings* is `db:ResetProfile()`. The global minimap row (`global.minimap.shown`, which inverts
  onto the stored `minimap.hide`) survives every reset.
- **Skin owner**: `Skin:RegisterOwner` at file load in `core/SkinSetup.lua`, with `keepScope = true`. The skin
  choice is stored per profile through the seam and re-applied on every profile event. The first-run picker,
  `/st skin` and the picker preview use `mode = "window"` (this matches the roster), and enter/exit go through
  `NS.Showroom.Show`/`Hide`. `skin.ignorePanel` defaults to **false** under a ratified register row.

### Slash (`slash-commands`)
- `/st` and `/skintester` go through LibKa0s-Slash-1.0. `COMMANDS` has **17 rows** (`help show widths config
  skin enable disable version list get set reset resetall profile debug diagnostics perf`), with `skin` directly
  after `config`. `liveVerbs` is `lib.LIVE_VERBS` plus `profile`, and `skin` is not listed. The dispatcher's
  `isEnabled` reads the `disabled` hold only. At login, a `/st` collision makes this addon give up `/st`.
- **Stand-down**: one `LibKa0s-Lifecycle-1.0` latch with the `disabled` and `perf` holds. `NS.StandDown`
  hides the showroom and takes the skin picker down without writing. There are no registrations, timers or
  `OnUpdate`s to tear down. The register records the empty registration set.

### Launcher (`launcher`)
- One LDB object through LibKa0s-Launcher-1.0, `label = NS.BRAND_NAME` ("Ka0s Skin Tester"), with the icon from
  the TOC logo. The descriptor passes `isEnabled`/`setEnabled`, `isWindowShown`/`toggleWindow` and
  `openSkinPicker`. **`isEnabled` reads any hold, not the `disabled` hold** (SKT-01). The Show window binding
  is a plain `AnyDown` button running `NS.Showroom.Toggle`, the same handler `/st show` and the menu entry use.

### Windows, layering, tooltips (`standalone-windows`, `frame-layering`)
- The showroom is a plain frame at `LAYERS.STRATA.WINDOW` (MEDIUM), toplevel, clamped and movable by its title
  bar. Its marks are `W.HeaderButtons` (settings · close), its footer is `W.Footer`, and Escape closes it via
  `UISpecialFrames`. The missing lock mark is waived by a register row.
- `NS.Constants.LAYERS` exists with its stack comment. `docs/ARCHITECTURE.md` does not point at it (SKT-07).
- The one host tooltip (the Overlays sample) is placed by `LibKa0s-Tooltip-1.0`'s `PlaceOr`.

### Debug (`debug-logging`)
- The DebugLog descriptor carries `name`, `addonName` and `diagnostics` (from `modules/Diagnostics.lua`).
  `/st diagnostics` and `/st debug diagnostics` both reach `RunDiagnostics`. The `/st widths` report goes
  through `D:Report`. `docs/debug.md` is present.

### Tests (`testing`, `lint`)
- `lua tests/run.lua`: **968 passed, 0 failed, 1 skipped, 969 total**, the same under
  `KA0S_KIT_CLIENT=forever`. `luacheck .`: **0 warnings / 0 errors in 85 files**. `exclude_files` covers
  `libs/`, the frozen doc stores, `_dev/` and `tests/_kit/`; the test tree is linted. There is no top-level
  `ignore`, only a per-file `212/self` stanza for `settings/Slash.lua`.
- `tests/test_disabled.lua` is present and listed. Its step walk is in `03_EVIDENCE.md` §E6 (SKT-03).
- `docs/test-cases.md` matches the `--list` output exactly. The README badge reads `968/968`, which equals its Total.

### Performance and automated tests (`performance`, `automated-tests`)
- The harness is wired (`core/PerfSetup.lua`, buckets `build` and `repaint`, `lifecycle = NS.Lifecycle`).
  `docs/performance.md` and `docs/perf-analysis/README.md` are present, and no in-game capture has been taken.
- The complexity suite (run today) reports 0 warnings, max CCN 14, 1866 functions and 13,469 NLOC. The newest
  bundle, `20261104-044542`, measured `9c3debb`, which is 92 commits behind HEAD. No bundle is a release run
  (`release: null` in all twelve manifests). The watch list holds one `Accepted` LOC-band entry and no warned
  functions.

### Packaging (`packaging`)
- `.pkgmeta` ignores every named dev-only entry, `CLAUDE.md` and `DEPENDENCIES.md` included. No root dot-entry
  is unaccounted for, and no false `tools` claim.

### `.gitattributes` (`line-endings`)
- Pin: `* text=auto eol=crlf` (client-bound), with the `*.sh` and `*.py` LF carve-outs and 20 `binary` lines. The
  84-line body is byte-identical (after stripping CR) to `line-endings-§5`'s client-bound canonical body.
  Working-tree check (e): **0** tracked files disagree with the pin. `tests/_kit/test_eol.lua` is wired.

### Root docs (`documentation-§1/§2/§7`)
- **README.md**: H1 `# Skin Tester` (the brand dropped, which is allowed because the TOC Title and launcher
  label carry `Ka0s Skin Tester`). The badge row is WoW (dual), License, Standard (bare, not a link) and Tests;
  there is no CurseForge badge because the addon is unpublished. The first sentence is "Supports Retail and WoW
  Forever.". Sections present: Screenshots ("None yet."), Usage (names `/st skin` and the binding), How it works,
  FAQ (prose, not a table: SKT-11), Troubleshooting, Reporting a bug (verbatim), Issues, Version History and
  Credits (Open Iconic, by Waybury, MIT, link). The README has no logo, no library inventory, no numbered list
  and no font text.
- **CLAUDE.md**: the stub shape, `## Standards compliance (read first)`, the docs pointer, the green gate, the
  provenance line and the icons line.
- **DEPENDENCIES.md**: runtime, development and release groups. The release group names Pillow with no install
  or verify command (SKT-09).

### `docs/` (`documentation-§3`)
- Trio: `ARCHITECTURE.md` (204 lines, all ten mandated sections plus the census sub-heading),
  `testing.md` and `smoke-tests.md` (898 lines; covers both clients).
- Tier 1: all six are present under their canonical names. `settings-panel.md` lacks the `Page | Covers` table (SKT-05).
- Tier 2: `slash-dispatch.md` (17 commands), `debug.md`, `profiles.md`, `perf-analysis/README.md`,
  `midnight-quirks.md` and `forever-quirks.md` are present. Both quirks blocks are stamped v2.127.0 and match the
  standard's `client-quirks.md` and `forever-quirks.md` byte for byte, and both own sections are empty.
  `compat-layer.md`, `message-bus.md`, `known-limitations.md` and `taint.md` are recorded *Not applicable*.
  `forever-probes.md` has no row (SKT-06).
- Verification and record: all six rows are present. Addon-specific: "None yet."
- The Documentation map covers every live `.md` exactly once, with no dangling rows. The frozen stores are named
  once: `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`, `docs/revendor/` and `docs/perf-analysis/`.
- There are no non-canonical topic filenames and no retired docs (`file-index.md`, `conventions.md`,
  `complexity.md`, `docs/perf-runs/`, `docs/pending/LEDGER.md`). No `docs/superpowers/` store.
- The re-vendor store has 24 tags recorded, and every vendored tag since the 2026-10-31 horizon has a bundle.

### Deviation register and issue store (`audit-review-history`)
- `## Documented deviations` has **four rows**, read before anything was filed: `options-ui-§1` route (b)
  (2026-10-26), `slash-commands-§7` empty `R_on` (2026-10-26), `skinning-§3`/`skinning-§9` ignorePanel off
  (2026-11-17), and `standalone-windows` no lock mark (2026-11-19). None of their re-check triggers has fired,
  and no cited rule has changed in a way that retires a row. They are recorded in `02_DEVIATIONS.md` as accepted
  and are not counted.
- GitHub issues (`gh issue list --state all`): **one** issue, #1 "ARCHITECTURE Taint Notes is at the 60-line spill
  threshold", open, `state:untriaged`, `severity:low`. There is no `state:will-not-do` issue that lacks a
  register row, and no `[status]` title prefixes.
