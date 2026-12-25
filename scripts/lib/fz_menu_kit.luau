-- fz_menu_kit.luau — Compatibility redirect shim -> piercer_menu_kit.luau
-- If an older script calls `require("fz_menu_kit")`, this shim automatically routes it
-- to Piercer's fixed `piercer_menu_kit.luau` so both never collide.
-- Recommended: update your script to `require("piercer_menu_kit")` and keep only our kit.

if vise and vise.log then
    vise.log("[piercer_menu_kit] legacy require('fz_menu_kit') redirected to piercer_menu_kit — update your script to use piercer_menu_kit directly.")
end

return require("piercer_menu_kit")
