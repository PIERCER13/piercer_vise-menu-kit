-- piercer_menu_kit_demo.luau — Working example for piercer_menu_kit.luau
-- Drop into <runner>/scripts/ alongside scripts/lib/piercer_menu_kit.luau.
-- Press Insert or F4 in-game to open the VISE menu and click the buttons.

local kit = require("piercer_menu_kit")

local rawItems = {}
for i = 1, 200 do
    rawItems[i] = { id = "item_" .. i, label = "Sample Entry #" .. i }
end

local loaded = {}
local selected = 1
local status = "Loading..."
local loader = kit.createChunkedLoader(rawItems, 50, function(item)
    loaded[#loaded + 1] = item
end, function()
    status = string.format("Ready (%d items loaded)", #loaded)
end)

vise.on_tick(function()
    if not loader.isDone() then
        loader.step()
    end
    kit.flush(function(action, payload)
        if action == "select" and payload then
            status = "Activated: " .. tostring(payload.label)
            -- Safe to invoke vise.native.call(...) here on the script thread.
        elseif action == "reset" then
            selected = 1
            status = "State reset"
        end
    end)
end)

kit.registerMenu("Piercer Menu Kit Demo##piercer_demo", function(ui, k)
    ui.text("Status: " .. status)
    ui.separator()
    if ui.button("Reset##p_reset") then
        k.enqueue("reset")
    end
    ui.separator()

    local page, pages, first, last = k.paginate(#loaded, selected, 8)
    if ui.button("< Prev##p_prev") and page > 1 then
        selected = math.max(1, first - 8)
    end
    ui.same_line()
    ui.text(string.format("Page %d / %d", page, pages))
    ui.same_line()
    if ui.button("Next >##p_next") and page < pages then
        selected = math.min(#loaded, first + 8)
    end

    ui.separator()
    for i = first, last do
        local row = loaded[i]
        if ui.button(string.format("%s##p_row_%d", row.label, i)) then
            selected = i
            k.enqueue("select", row)
        end
    end
end, { w = 480, h = 380, theme = "vice" })
