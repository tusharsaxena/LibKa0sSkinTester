# Profiles

AceDB profiles are user-visible: Settings -> AddOns -> Ka0s Skin Tester -> Profiles draws
AceDBOptions' controls (`settings/Profiles.lua`), and `/st profile [name]` lists or switches them.

## What a profile holds

Everything in [`schema.md`](./schema.md)'s Profile table: `enabled`, the showroom's scale and
opacity, the fade settings (`general.fade`, `general.fadeIn`, `general.fadeOut`), the Tool window scale (`general.toolScale`), the skin (`skin.source`, `skin.skin`, its Scope, `skin.ignorePanel` (off by default in this
addon, a documented deviation, SR2-STP) and `skin.ignoreFonts`, its overrides, `skin.font` and `skin.texture`, and its Font outline,
`skin.outline`), `skin.pickerSeen` and whether the showroom is folded to its title bar (`minimized`). So a profile can carry
a skin: switching profiles switches the skin the showroom shows.

## What survives a switch, a copy or a reset

The global keys: the minimap button's state (LibDBIcon's own `hide`), the showroom's window
position, and the schema stamp.

## What happens on a profile event

`core/LibKa0sSkinTester.lua`'s `reloadProfile`, for switch, copy and reset alike: a skin picker up or
queued is taken down with nothing written, migrations run, text typed in a settings box and not saved is
forgotten (`DropSaveDrafts`), open panels refresh, the latch is re-set
from the incoming `enabled`, the incoming skin, its Scope, its overrides and its Font outline are
applied, the showroom's scale and opacity are re-applied and its fold is laid from the incoming
`minimized` (expanded on a new or reset profile), and the skin picker is asked for again.
One debug line per event, written
by the profile-event handler.
