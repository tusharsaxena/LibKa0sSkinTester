-- tests/prose_waivers.lua — what the kit's US-English gate MUST NOT correct here.
--
-- Read by `tests/_kit/test_prose.lua` (localization-§5). Per FILE and per WORD, never per file
-- alone: a whole-file waiver hides every OTHER British spelling in a file this repository edits.
-- Every file below is waived for one word and for nothing else, so a `colour` that lands in any of
-- them still reddens. This addon's own spelling is `minimize` everywhere it owns the word.

return {
    waived = {
        -- A LIBRARY'S FIELD NAME. LibKa0s-Media-1.0 ships the minimize mark's art as
        -- `libs/LibKa0s/media/icons/minimise.tga` and catalogs it under that key; HeaderButtons'
        -- `spec.minimize` mark draws it (WidgetsHeader minor 5), on the debug console (LibKa0s
        -- v1.133.0, DebugLogWindow minor 6) and on the showroom. CLAUDE.md's `LibKa0s icons:` line
        -- names the key so the prune keeps the file, and the media suite lists it as drawn art; a
        -- respelling would prune the art and the mark would draw only its glyph.
        ["CLAUDE.md"] = { minimis = true },
        ["tests/test_mediasetup.lua"] = { minimis = true },
    },
}
