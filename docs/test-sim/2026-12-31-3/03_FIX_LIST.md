# Test and sim re-look, 2026-12-31 (third): 03 Fix list

Nothing to fix.

No answer was waiting for this step, nothing is left for later, and there is no question for the owner.

## Side findings (reported, left alone)

The two of 2026-12-14 stand, since the code they are about has not changed: the picker over a folded showroom shows only
its title bar, and no perf scenario folds it.

## Upstream items

The save box's two-second timer cannot be canceled by the addon that owns the box (`libs/LibKa0s/WidgetsSaveBox.lua:158`).
Found by the `fixes` step; it does nothing visible here.
