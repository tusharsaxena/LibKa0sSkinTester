# Data flow

## A skin pick

- The player clicks a card in the showroom's swatch selector, ticks a skin on General -> Skin, applies one in the skin picker,
  or types `/st set skin.skin obsidian`. A card click is `NS.Selector.Pick`: it applies the Ka0s
  skin first and saves it when that was a change or the stored key differs from the pick, so a
  stored key no skin carries is repaired by clicking the default card; the same order the tab uses.
- The tab calls `Skin:SetChoice("LibKa0sSkinTester", source, skin)`: the library resolves the skin,
  repaints every frame recorded for this owner, then fires `OnLooksChanged`.
- The tab writes both halves through `NS.WriteSkinChoice`, which goes through the write seam. Each
  row's `onChange` applies only its own half, so that write is a no-op (core/SkinSetup.lua).
- `modules/Showroom.lua`'s `OnLooksChanged` handler, the showroom's only one, runs inside the
  `repaint` bracket: it moves the selector's selection to the applied skin, so all three routes keep
  it right, refreshes the footer, then runs every section's redraw, each registered through
  `NS.Showroom.OnRedraw(fn, key)` rather than as a listener of its own; a section scrolled out of view
  (its holder hidden, THE CULL) only owes its redraw, run once as it scrolls in, and the library paints
  its frames then too (Skin minor 20). It redraws only a shown window on a
  standing-up addon (slash-commands-§7, the one-way exception: the library offers no unregister);
  a change that lands while the window is hidden or the addon stood down marks the redraw pending,
  and `NS.Showroom.Show` runs it before the window is drawn.
- A stored skin key no registered skin carries applies the client's default skin
  (`NS.DEFAULT_SKIN`: WoW Forever on that client, Ka0s Default on Retail; `NS.ApplySkinChoice`): the
  library keeps any non-empty string.
- A Scope tick (Ignore settings panel, Ignore fonts) runs the same way: the tab calls
  `Skin:SetIgnore`, which repaints this owner live, then writes the pair through
  `NS.WriteSkinChoice`'s third argument; `/st set skin.ignorePanel true` goes through the row's
  `onChange`, `NS.ApplySkinIgnore`, one half at a time.
- A Font or Texture pick on the Skin tab calls `Skin:SetOverride`, which lays the key over the
  owner's tokens (`font.body`, `font.title`, `hud.font`; `bar.texture`), repaints every recorded
  frame and fires `OnLooksChanged` (the showroom's Values, Textures, Faces and widths and HUD faces sections redraw, Addon surfaces repaints its TreeGroup, and Library widgets closes its menu cascade with `W.CloseMenu` and repaints its toast row), then writes
  both halves through `NS.WriteSkinChoice`'s fourth argument; `/st set skin.texture <key>` goes
  through the row's `onChange`, `NS.ApplySkinMedia`. Another addon's copy reaches the same seam
  through `Skin:WriteChoice`.
- The Font outline dropdown calls `Skin:SetOutline` (a repaint and `OnLooksChanged`; the Values
  section's FontFlags line and the Faces and widths section redraw), then writes `media.outline` through `NS.WriteSkinChoice`;
  `/st set skin.outline <mode>` goes through the row's `onChange`, `NS.ApplySkinOutline`. Load and
  every profile event apply the stored mode with the pair, the Scope and the overrides.
- The skin picker splits the two steps: a pick in its list calls `Skin:SetChoice` only, and its
  Font, Texture, Font outline and Scope rows call `Skin:SetOverride`, `Skin:SetOutline` and
  `Skin:SetIgnore` only (previews, repainted live, nothing written). A pick of another look
  previews with the overrides cleared. Apply or the gear then hands what moved to
  `NS.WriteSkinChoice`, and the close control or Escape puts the rows back and calls
  `Skin:SetChoice` back to the pair the profile stores at the close (the spec's `get`,
  `NS.SkinChoice`), so only the unsaved preview is undone. Every close then puts the showroom back as the picker found it (`spec.preview`, window mode: `NS.Showroom.Show` or `Hide`, R6-PV) and runs the spec's `onClose`, which sets `skin.pickerSeen`.
  "Apply to all Ka0s addons" (this addon's or another's) reaches every other owner through
  `Skin:WriteChoice`, as the tab's copy does, and carries the same source, skin, Scope, font,
  texture and Font outline. The one exception is the Scope coming here: this addon registers with
  `keepScope = true` (LibKa0s Skin minor 17, SF1-ST), so another addon's copy or Apply to all brings
  it the source, skin and media and leaves its Ignore boxes as they are.

## Opening the showroom

- `/st show`, the launcher's Show window entry and the key binding all call `NS.Showroom.Toggle`.
- While the addon is stood down, the toggle prints the refusal line and opens nothing.
- At Master opacity 0 the toggle prints a line saying so and opens nothing, and moving the row to 0
  closes an open window (`NS.Showroom.ApplyWindowSettings`): an invisible window would still take the
  mouse over its whole rect (LKST-16).
- On the first open the window is built (the `build` bracket and the console's `OpenTimer`), painted
  through the facade, and its saved position restored. Only the sections in the first view build then;
  the rest show the library's loading state and LibKa0s-Stepper-1.0 builds them one a frame after
  (THE SECTIONS, `modules/Showroom.lua`). Closing the window, Escape included, or a stand-down stops that
  build, and the next open resumes it. Every scroll culls the section holders to the view.
- The window shows and hides through the library's fader (`modules/Showroom.lua`, THE FADE), at the
  Window tab's speed and ending at the Master opacity. `NS.Showroom.IsShown` answers the fader's logical
  state, so a toggle during a fade-out fades the window back in. Escape hides at once.
- Once shown, a profile that stores `minimized` folds the window to its title bar, pinned by its
  top-left so the bar stays put (THE FOLD). The minimize mark and `/st set minimized` write the row
  through the seam, and its `onChange` (`NS.Showroom.ApplyFold`) lays the fold on an open window.

## Login

- File load: the skin owner registers (wearing the client's default skin, since AceDB does not exist yet).
- OnInitialize: AceDB, migrations, the fade settings (`W.RegisterFade`), the profile callbacks, the stored skin, its Scope, its font
  and texture overrides and its Font outline applied (`NS.ApplySkinChoice` with no argument), the chat commands.
- OnEnable: the settings category, the launcher, the `/st` collision check, the latch from the
  stored `enabled`, then the first-run skin picker: when `skin.pickerSeen` is false and the addon is
  enabled, `NS.QueueSkinPicker` queues it on LibKa0s-Stepper-1.0's idle queue (about five seconds
  after PLAYER_ENTERING_WORLD, out of combat), where `NS.MaybeShowSkinPicker` shows it; otherwise it
  settles at once. Nothing is built in the login frame (performance-§13). A profile switch, copy or reset
  takes down a picker that is up or queued first (`NS.StandDownSkinPicker`, nothing written), applies
  the incoming skin, then asks again.
