# 03 — Evidence: Ka0s Skin Tester

Every `file:line` below was re-read on 2026-12-08 against HEAD `3984ec7`, and the cited text is quoted beside
it. Every count names its command and its scope. Commands ran from the repo root
(`/mnt/d/Profile/Users/Tushar/Documents/GIT/LibKa0sSkinTester`).

## E1. Source of the standard

```
git -C ../WowAddonStandards status --porcelain        -> (empty)
git -C ../WowAddonStandards rev-parse HEAD            -> 969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
git -C ../WowAddonStandards ls-remote origin refs/heads/master -> 969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
standards/STANDARDS.md header                         -> v2.127.0, 2026-12-07
dev-copilot-profile                                   -> profile=wow kind=addon reason=toc:## Interface
```

## E2. Recorded-deviation register and issue store (read first)

- `docs/ARCHITECTURE.md:191-196` holds the register header and four rows: `options-ui-§1` (Decided 2026-10-26),
  `slash-commands-§7` "Step 1 pins `R_on` empty…" (2026-10-26), `skinning-§3`, `skinning-§9` "Ignore settings
  panel defaults to off" (2026-11-17), and `standalone-windows` "…carries no lock mark" (2026-11-19).
- The issue store, read with the following command. Scope: every issue, open and closed, up to 200.

  ```
  gh issue list --state all --limit 200 --json number,title,state,labels
  1  OPEN  ARCHITECTURE Taint Notes is at the 60-line spill threshold  enhancement,state:untriaged,severity:low
  ```

  That is one issue. No `state:will-not-do` issue lacks a register row. `docs/pending/` is absent, and so are
  `[status]` title prefixes.

## E3. Mechanical checks

### E3.1 Harness and lint (bounded runner)

```
~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
  968 passed, 0 failed, 1 skipped, 969 total        exit=0
KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
  968 passed, 0 failed, 1 skipped, 969 total        exit=0
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
  Total: 0 warnings / 0 errors in 85 files
```

- The skip is the kit's diagnostics-contract opt-out case.
- Scope of `luacheck .`: everything except `.luacheckrc`'s `exclude_files`, which are `libs/`, `docs/audits/`,
  `docs/reviews/`, `docs/revendor/`, `_dev/` and `tests/_kit/`.
- `docs/test-cases.md` is byte-equal to `lua tests/run.lua --list`, and its Total of 968 matches the README badge `968/968`.

### E3.2 LOC census (default `layout-§1` denominator)

```
git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -n | tail -3
   899 tests/test_showroom.lua
  1069 tests/test_libka0s.lua
 19531 total
```

85 files, `tests/` included, `libs/` and `tests/_kit/` excluded. 0 files are over 1500, and 1 is in the 1000–1500 band.

### E3.3 Complexity (SKT-08)

```
~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity  pass  — 0 warnings (fun rate 0.00), 13469 NLOC / 1866 funcs, avg NLOC 6.7, avg CCN 2.0 (max 14) …
  record:  newest bundle 20261104-044542 measured 9c3debb, 92 commit(s) behind HEAD
git rev-list --count 9c3debb..HEAD   -> 92
```

- Bundle `20261104-044542/complexity.txt` recorded 12430 NLOC / 1741 funcs, max 14, 0 warnings. Today's run
  measured 13469 / 1866. That is the drift: no function crossed a threshold, and the number of functions grew by
  125.
- `blindFiles` = 0 and `crashedFiles` = 0.
- Every bundle manifest has `"release": null`, so no release run exists.
- The `RESULTS.md` watch list holds one `Accepted` entry (`tests/test_libka0s.lua`, LOC band) and no warned functions.
  With no release runs it is not anti-pattern #53.
- `tests/_kit/run-automated-tests.sh` is mode `100755`. `docs/automated-tests/README.md` and `RESULTS.md` exist,
  and there is no `docs/complexity.md`.

### E3.4 Vendored LibKa0s (the tag named by the provenance line)

```
grep -n 'Bundles \[LibKa0s\]' CLAUDE.md   -> one hit: "Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT)."
grep -n 'Bundles \[LibKa0s\]' README.md   -> none
next non-blank CLAUDE.md line             -> "LibKa0s icons: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, move, reset, settings, volume-high."
git -C ../LibKa0s archive v1.124.1 | tar -x -C <scratch>/lk
diff -r <scratch>/lk/LibKa0s libs/LibKa0s | grep -v '^Only in .*/media/icons'
  Only in <scratch>/lk/LibKa0s/media/sounds: callout          (undeclared pack; no sounds line = none)
diff -r <scratch>/lk/testkit tests/_kit                    -> (empty)
```

- `libs/LibKa0s/media/icons/` holds exactly the twelve declared icons plus `CREDITS.txt` and
  `LICENSE-open-iconic.txt`.
- The README `## Credits` names Open Iconic (Waybury, MIT).
- The README's standard badge is the bare `![Standard](…)` form.

### E3.5 `.gitattributes` and line endings

- `.gitattributes:26` reads `* text=auto eol=crlf`, and `:36-37` read `*.sh text eol=lf` and `*.py text eol=lf`.
  There are 20 `binary` lines.
- With CR stripped, the 84-line body equals `line-endings-§5`'s client-bound canonical body (`diff` is empty).
- Check (e) ran as `AUDIT.md`/the agent prompt gives it, verbatim, over `git ls-files -z` (the whole tracked set,
  no exclusions). It printed **`0`**.

### E3.6 Quirks blocks

```
for each pair: strip CR, extract between '^<!-- BEGIN VENDORED' and '^<!-- END VENDORED -->', diff against the standard
[midnight-quirks vs client-quirks rc=0 lines=0]
[forever-quirks vs forever-quirks rc=0 lines=0]
```

Both stamps read v2.127.0. Both own sections (`## LibKa0sSkinTester-specific quirks`) are empty.

### E3.7 Runtime census (TOC-derived load list)

- The load list comes from the TOC's `.lua` lines minus `libs/`.
- `Register(Unit)?Event|RegisterMessage|RegisterBucketEvent` over it finds only the commented
  `NS.SafeRegisterEvent` wrapper in `core/CoreSetup.lua`, and no call. So no game event, message or bucket is
  registered, which matches the ratified empty `R_on`.
- Callbacks: the AceDB profile callbacks (`core/LibKa0sSkinTester.lua:89-91`) and six `OnLooksChanged`
  listeners (E5.2).
- `SetFrameStrata(` hits are `modules/Showroom.lua:278` `f:SetFrameStrata(LAYERS.STRATA.WINDOW)` and
  `modules/ShowroomOverlays.lua:31` (a LAYERS constant). There is no `SetFrameLevel` and no `Raise()` in `core`,
  `modules` or `settings`.

## E4. Documentation (SKT-04, -05, -06, -07, -09, -11)

### E4.1 Map trigger cells (SKT-04)
- `docs/ARCHITECTURE.md:164` reads `| \`midnight-quirks.md\` | Present | Always: carries the vendored client-quirks catalog (client-quirks-§1), then the addon's own section, which is empty |`
- `docs/ARCHITECTURE.md:169` reads `| \`taint.md\` | Not applicable | \`## Taint Notes\` is well under the spill threshold |`
- The span of `## Taint Notes`, measured with `awk 'NR>=70 && /^## /{print NR": "$0}' docs/ARCHITECTURE.md`:
  `70: ## Taint Notes`, `130: ## Known Limitations`. That is lines 70–129, 60 lines, at the ~60-line spill
  threshold. Issue #1 records the same fact.

### E4.2 settings-panel.md (SKT-05)
- `grep -n '| *Page' docs/settings-panel.md` finds nothing.
- `docs/settings-panel.md:6` reads `## The tree`, and is the first section after the two-line intro.
- The rule, at `documentation.md:282`: "**the `Page \| Covers` table** (one row per settings subcategory page…)".

### E4.3 forever-probes row (SKT-06)
- `grep -n 'forever-probes' docs/ARCHITECTURE.md` finds nothing.
- The rule, at `documentation.md:299`: "the roster's **Clients** value includes **Forever** **and** the addon
  carries at least one **unanswered** WoW Forever probe … An addon that has never carried an unanswered probe
  records the row *Not applicable*."
- The roster's Clients value is `Retail · Forever`.

### E4.4 Layers pointer (SKT-07)
- `grep -rn 'LAYERS' docs/*.md` finds one hit: `docs/module-map.md:13` `| \`core/Constants.lua\` | \`FONT_MONO\` and the layers table, \`NS.Constants.LAYERS\` | Conventional |`.
- `core/Constants.lua:17` reads `-- SetFrameLevel in this addon reads it, and docs/ARCHITECTURE.md points here rather than copying it.`
- The rule, at `frame-layering.md:104`: "`docs/ARCHITECTURE.md` points at the table in one line rather than copying it".

### E4.5 DEPENDENCIES Pillow (SKT-09)
- `DEPENDENCIES.md:56` reads `**One entry: Pillow**, and only for **regenerating** the logo (\`media/logos/libka0sskintester.logo.png\``
- `DEPENDENCIES.md:58` reads `**None of this group is required to build, run or test the addon.** …`
- There is no install line and no `import PIL` verify line in the file.
- The rule, at `documentation.md:801`: "**MUST** give the install commands … **MUST** also give the one-line **verification** command per tool".

### E4.6 README FAQ (SKT-11)
- `README.md:34` reads `## FAQ`.
- `README.md:36` reads `**Can I compare two skins side by side?** No. You see one skin at a time; switching is instant.`
- The rule, at `documentation.md:80`: "`## FAQ` — **SHOULD**; a **Question | Answer** table."

## E5. Code (SKT-01, -02, -10)

### E5.1 Launcher accessor (SKT-01)
- `core/LauncherSetup.lua:57` reads `isEnabled  = function() return not NS.IsStoodDown() end,`
- `core/LifecycleSetup.lua:17-18` reads `function NS.IsStoodDown()` / `return NS.Lifecycle ~= nil and NS.Lifecycle:IsDown() == true`. `IsDown` is true under either hold.
- In contrast, `settings/Slash.lua:132-136` reads `-- The DISABLED hold only (slash-commands-§7, Which refusal, by hold)` … `return not (NS.Lifecycle and NS.Lifecycle:IsHeld(NS.HOLD_DISABLED))`
- The panel's accessor, at `settings/Panel.lua:57`, reads `enabled      = C.enabled,`. That is the stored path, and it stays true under the perf hold.
- The rule, at `launcher.md:32`: "Each state is **read on every show, never cached**, through the same accessor the
  Master-controls row reads, so the tooltip cannot disagree with the panel."
- Test coverage: the `tests/test_disabled.lua` step-8 cases test the launcher under the disabled hold. Its perf-hold
  case (`:231` "the Show window key press refuses by hold") covers the key press, not the menu's *Enabled* state.

### E5.2 One-way OnLooksChanged listeners (SKT-02)
- `modules/Showroom.lua:422-429`: `if NS.Skin and NS.Skin.OnLooksChanged then` / `NS.Skin.OnLooksChanged(function()` … `NS.Selector.Refresh(frame.selector)` / `refreshFooter()`. There is no latch check.
- `modules/ShowroomControls.lua:261-263`: `NS.Skin.OnLooksChanged(function()` / `for _, w in ipairs(aceSamples) do R.Paint("PaintAce", w) end`
- `modules/ShowroomOverlays.lua:241-244`: `NS.Skin.OnLooksChanged(function()` / `if drawMarkLine then drawMarkLine() end` / `if drawFillBar then drawFillBar() end`
- `modules/ShowroomOwner.lua:153-155`: `NS.Skin.OnLooksChanged(function()` / `if tree then R.Paint("PaintAce", tree) end`
- `modules/ShowroomFonts.lua:247`: `if NS.Skin and NS.Skin.OnLooksChanged then NS.Skin.OnLooksChanged(redraw) end`. `redraw` (`:221-222`) gates only on `F.outline`.
- `modules/ShowroomHud.lua:148`: `if NS.Skin and NS.Skin.OnLooksChanged then NS.Skin.OnLooksChanged(redraw) end`. `redraw` (`:125-126`) gates only on `H.worn`.
- The library offers no unregister: `libs/LibKa0s/Skin.lua:711` has `lib:OnLooksChanged` and no matching remove.
- The rule, at `slash-commands.md:214`: "a registration made through one of them **MUST** gate its own body on the
  disabled state and, while stood down, write, print and show nothing".
- Step 6 of the suite already pins zero writes, prints and shows on a skin change while disabled, so the impact is
  only wasted repaint work.

### E5.3 Comment evidence ids (SKT-10)
- `settings/OptionsSetup.lua:8` reads `-- What stayed the host's, and why, is recorded below the descriptor and in this repo's GitHub issues.`
- `settings/OptionsSetup.lua:373` reads `-- the HOST's wins, deliberately (issue #10, LIBKA0S-08): the library's is row-by-row`
- `settings/Schema.lua:426` reads `-- is named for, and DELIBERATELY OVERRIDES, LibKa0s-Options-1.0's RestoreAllDefaults (issue #10,`
- The store holds only #1 (E2).

## E6. Conformance suite walk (SKT-03), `tests/test_disabled.lua` (350 lines, listed in `tests/run.lua`)

| Step | Line | Verdict |
|---|---|---|
| 1 baseline | `:84-91` `test("disabled 1: enabled, the addon holds NO registration, and that is pinned"` … `assertEqual(joined(regNames(mock)), "", …)` | The empty `R_on` is ratified (R2). No `T_on`/`F_on` snapshot is taken. **Partial** |
| 2 write seam | `:95-110` | Goes through `H.Set("enabled", false)` and carries a `red under:` comment. OK |
| 3 empty set | `:95-110` | Read from the mock registry, with `red under:`. OK |
| 4 timers | `:114-124` | OK |
| 5 frames hidden | `:128-142` `test("disabled 5: the showroom is hidden, and every route back to the screen refuses"` | Covers the showroom only, with no `F_on` survey; the skin picker is not asserted. **Partial** |
| 6 fire anyway | `:146-162` | Nothing to fire is ratified (R2). The one-way skin-change callback is fired with zero writes, prints and shows, and the step carries `red under:`. OK |
| 7 slash surface | `:166-207` `test("disabled 7: every reserved verb answers normally, and the bare /st opens the panel"` | Samples `version`, `list`, `get`, `set`, `reset`, `perf`, … and pins the perf line at `:203-204`. Does not iterate `NS.COMMANDS`, and omits `widths`, `resetall`, `profile`, `enable`/`disable` and `debug diagnostics`. The `skin` refusal is asserted in `tests/test_skin_verb.lua:95`, not here. **Partial** |
| 8 launcher | `:211-272` | Left click opens the panel and right click shows the menu with *Enabled* live, under the disabled hold. OK, except the perf-hold menu case (SKT-01) |
| 9 re-enable | `:276-295` | OK |
| 10 latch, both orders | `:299-328` (`:299` and `:311`) | Both orders are tested, with `red under:` on the first. OK |
