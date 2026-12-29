# Schema

`LibKa0sSkinTesterDB` (AceDB, per-profile by default) and `LibKa0sSkinTesterPerfDB` (the perf
capture ring, outside AceDB, written only by the harness).

## Profile

| Path | Type | Default | Row | Notes |
|---|---|---|---|---|
| `enabled` | bool | `true` | Master controls (composed) | The `disabled` hold on the latch |
| `scale` | number | `1` | Master controls (composed) | The showroom's scale, 0.5 to 2 |
| `alpha` | number | `1` | Master controls (composed) | The showroom's opacity; at `0` the showroom closes and will not open (LKST-16) |
| `general.fade` | bool | `true` | Window (composed, `O.FadeRows`) | Fade windows and displays: the showroom and the library's own windows fade in and out (FF-2, LibKa0s#98) |
| `general.fadeIn` | number | `0.2` | Window (composed) | Fade-in duration in seconds, 0 to 1 in 0.05 steps; `0` shows at once |
| `general.fadeOut` | number | `0.2` | Window (composed) | Fade-out duration in seconds, 0 to 1 in 0.05 steps; `0` hides at once |
| `general.toolScale` | number | `1` | Window (composed) | Tool window scale, 0.5 to 2 in 0.05 steps: the size of the library's own windows (debug console, copy, perf panel, skin picker), resized at once when it changes; the showroom keeps `scale` (RV-ST, LibKa0s#167) |
| `minimized` | bool | `false` | none (skip-render) | The showroom folded to its title bar (MIN-ST), stored like a Lock and set by the minimize mark on its title bar or `/st set minimized`; a profile from before it has no key and opens expanded. A fold never writes the window's place or size |
| `skin.source` | string | `ka0s` | Skin | `ka0s` or `eui` |
| `skin.skin` | string | `NS.DEFAULT_SKIN`: `forever` on WoW Forever, `ka0s` on Retail (LibKa0s v1.94.0, skinning-§2) | Skin | Any registered Ka0s skin key; an unregistered one applies the client's default |
| `skin.font` | string | `""` | Skin (Font and texture) | A LibSharedMedia font key over the skin's own (`Skin:SetOverride`); `""` is the skin's own. No `values`: the keys are whatever media packs registered |
| `skin.texture` | string | `""` | Skin (Font and texture) | A LibSharedMedia statusbar key for every bar of data; `""` is the skin's own |
| `skin.outline` | string | `hud` | Skin (Font and texture) | The Font outline (`Skin:SetOutline`, LibKa0s v1.82.0; the default since v1.83.0): `hud` text only, `all` text, or `off`; Ignore fonts wins |
| `skin.ignorePanel` | bool | `false` | Skin (Scope) | Leave this addon's settings pages and the showroom's "(Scope: panel)" samples the client's (`Skin:SetIgnore`); off by default in this addon, a documented deviation from skinning-§3 (SR2-STP, retiring QFE-ST2's on). A stored value is kept |
| `skin.ignoreFonts` | bool | `false` | Skin (Scope) | Leave every font the client's; the skin still colors text, and a font override has no effect |
| `skin.pickerSeen` | bool | `false` | none (skip-render) | The first-run skin picker was closed on this profile (Apply, the gear, the close control, Escape, or another addon's Apply to all); set by its `onClose` |

Defaults live in `defaults/Profile.lua` (`NS.C`); each row reads its default from there. The four `general.*`
rows are the library's (`O.FadeRows{ base = "general", toolScale = TOOL_SCALE }`, OptionsWindowTab minor 2), spliced in after the
Master controls block; `NS.C.general` carries the same values as literals so a library-absent load stores the
same shape. They were added with defaults, so no migration step. `core/LibKa0sSkinTester.lua` registers the
table with `W.RegisterFade`, which reads it at every show and hide. `minimized` sits in the
Skin tab's group with `skin.pickerSeen`, the other stored state no control draws, so the Master controls block
stays exactly the composed one; its `section` is `general`, so `/st list` shows it beside Scale and Opacity. Every
`skin.*` row is `skipRender`: the library's Skin tab (keyed `Appearance`) draws them, and they stay
schema rows so the defaults resolve, every reset reaches them and `/st get|set` addresses them. The
tab writes them only through `NS.WriteSkinChoice`.

## Session-only

| Path | Owner | Notes |
|---|---|---|
| `state.debugConsole` | the debug console | The console's open state; never in SavedVariables |
| `NS.State.debug` | `core/State.lua` | The logging flag, off at every login |

## Global

| Key | Written by | Notes |
|---|---|---|
| `global.schemaVersion` | `core/Database.lua` | Default `0`; the runner advances it |
| `global.minimap` | LibDBIcon | Its own `hide`; the Minimap button row reads and writes it, and no reset reaches it |
| `global.windows.LibKa0sSkinTesterShowroom` | `NS.Windows.Save` (drag stop), `NS.Windows.Forget` (Reset position) | The window's anchor, its offsets in UIParent units (the frame's offsets times its scale), so a Master scale change keeps the screen point; no row addresses it |

## Migrations

`NS.SCHEMA_VERSION = 2`. Step 1 is the stamp itself. Step 2 (R3-FRIZ) moves a stored pick of
`Ka0s Friz Quadrata TT`, which LibKa0s v1.85.0 deleted, to `Ka0s Ubuntu` in every stored profile, at
any depth; Blizzard's own `Friz Quadrata TT` stays. A new step goes in `NS.MIGRATIONS` and is
idempotent against a fresh default profile.

The Sample controls page's fourteen `sample.*` rows were retired with the page (QFE-ST1, 2026-11-10).
No step removes them: a profile that stored one keeps it, read by nothing and harmless, and step 2
still walks it.
