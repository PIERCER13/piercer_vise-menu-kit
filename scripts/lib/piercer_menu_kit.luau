-- piercer_menu_kit.luau — Clickable ImGui menu & tick-budget kit for VISE (GTA VI)
-- Author: Piercer | Ecosystem: Framezero (https://framezero.store)
-- License: MIT | Discord: https://discord.gg/framezerodevelopment
--
-- Fixes two practical VISE Luau limits:
--   1. `vise.ui.on_hud` has no mouse hit-testing or cursor capture.
--      `registerMenu` opens a real clickable ImGui window in `vise.ui.on_menu` (Insert / F4)
--      and uses `enqueue` / `flush` so `vise.native.call` always runs safely on `vise.on_tick`.
--   2. Scanning large lists in a single tick hits VISE's 120,000-step budget.
--      `createChunkedLoader` spreads work smoothly across frames.

local M = {}

M.VERSION = "1.1.0"
M.AUTHOR = "Piercer"

-- Built-in themes: Piercer (default), Framezero, and Vice (GTA VI sunset).
M.THEMES = {
    piercer = {
        window_bg    = { 0.05, 0.06, 0.09, 0.96 },
        title_bg     = { 0.08, 0.14, 0.22, 1.00 },
        border       = { 0.18, 0.62, 0.86, 0.90 },
        button       = { 0.10, 0.15, 0.23, 1.00 },
        button_hover = { 0.16, 0.42, 0.64, 1.00 },
        text         = { 0.95, 0.97, 1.00, 1.00 },
    },
    framezero = {
        window_bg    = { 0.06, 0.05, 0.09, 0.96 },
        title_bg     = { 0.13, 0.09, 0.21, 1.00 },
        border       = { 0.35, 0.24, 0.56, 0.90 },
        button       = { 0.16, 0.13, 0.24, 1.00 },
        button_hover = { 0.34, 0.23, 0.54, 1.00 },
        text         = { 0.96, 0.95, 0.99, 1.00 },
    },
    vice = {
        window_bg    = { 0.07, 0.03, 0.12, 0.96 },
        title_bg     = { 0.24, 0.06, 0.28, 1.00 },
        border       = { 0.96, 0.22, 0.58, 0.90 },
        button       = { 0.20, 0.08, 0.28, 1.00 },
        button_hover = { 0.85, 0.20, 0.52, 1.00 },
        text         = { 0.99, 0.96, 0.99, 1.00 },
    },
}

-- Mark this kit as the active primary provider so legacy/older helpers yield automatically.
local STORAGE_KEY = "piercer_menu_kit_active"
if vise and vise.storage and vise.storage.set then
    pcall(vise.storage.set, STORAGE_KEY, M.VERSION)
end

-- Legacy/older scripts can check this to auto-disable themselves when Piercer's kit is present.
function M.isActive(): boolean
    return true
end

function M.shouldLegacyYield(): boolean
    if not (vise and vise.storage and vise.storage.get) then return false end
    local ok, ver = pcall(vise.storage.get, STORAGE_KEY)
    return ok and type(ver) == "string" and ver ~= ""
end

local queue = {}

-- Queue a UI action from `ui.on_menu` (render thread). Never call `vise.native.call` in UI callbacks.
function M.enqueue(action: string, payload: any?)
    queue[#queue + 1] = { action = action, payload = payload }
end

-- Execute queued UI actions safely inside `vise.on_tick` (script thread).
function M.flush(handler: (action: string, payload: any?) -> ())
    if #queue == 0 then return end
    local batch = queue
    queue = {}
    for _, job in ipairs(batch) do
        local ok, err = pcall(handler, job.action, job.payload)
        if not ok and vise and vise.log then
            vise.log("[piercer_menu_kit] action error (" .. tostring(job.action) .. "): " .. tostring(err))
        end
    end
end

-- Register a styled, clickable ImGui window inside VISE's `ui.on_menu` (Insert / F4).
-- opts: { w = 640, h = 480, x = nil, y = nil, theme = "piercer" | "framezero" | "vice" | table }
function M.registerMenu(title: string, drawFn: (ui: any, kit: any) -> (), opts: { [string]: any }?): boolean
    local ui = vise and vise.ui
    if not ui or not ui.on_menu or not ui.window then return false end

    local themeOpt = opts and opts.theme
    local style = if type(themeOpt) == "table" then themeOpt
        elseif type(themeOpt) == "string" and M.THEMES[themeOpt] then M.THEMES[themeOpt]
        else M.THEMES.piercer

    local winOpts: { [string]: any } = {
        w = (opts and opts.w) or 640,
        h = (opts and opts.h) or 480,
    }
    if opts and opts.x ~= nil then winOpts.x = opts.x end
    if opts and opts.y ~= nil then winOpts.y = opts.y end

    ui.on_menu(function()
        local pushed = 0
        for target, c in pairs(style) do
            ui.push_color(target, c[1], c[2], c[3], c[4])
            pushed += 1
        end
        ui.window(title, function()
            drawFn(ui, M)
        end, winOpts)
        ui.pop_color(pushed)
    end)
    return true
end

-- Spread large table processing across ticks to stay under VISE's 120,000-step budget.
function M.createChunkedLoader(items: { any }, perTick: number?, onItem: (item: any, index: number) -> (), onDone: (() -> ())?)
    local idx = 1
    local done = false
    local total = #items
    local stepSize = math.max(1, math.floor(tonumber(perTick) or 80))

    return {
        isDone = function(): boolean return done end,
        progress = function(): number
            if total == 0 or done then return 1 end
            return math.clamp((idx - 1) / total, 0, 1)
        end,
        step = function(): boolean
            if done then return true end
            local last = math.min(total, idx + stepSize - 1)
            for i = idx, last do
                onItem(items[i], i)
            end
            idx = last + 1
            if idx > total then
                done = true
                if onDone then onDone() end
            end
            return done
        end,
    }
end

-- Compute 1-based page bounds for paginated lists.
function M.paginate(totalItems: number, selectedIndex: number, pageSize: number)
    local rows = math.max(1, math.floor(pageSize))
    local pages = math.max(1, math.ceil(totalItems / rows))
    local clamped = math.clamp(selectedIndex, 1, math.max(1, totalItems))
    local page = math.floor((clamped - 1) / rows) + 1
    local first = (page - 1) * rows + 1
    local last = math.min(totalItems, first + rows - 1)
    return page, pages, first, last
end

-- Fast ASCII-friendly normalization.
function M.normalizeAscii(s: string): string
    return (string.lower(tostring(s or "")):gsub("[_%-]", " "))
end

-- ============================================================================
-- Native HUD Mouse Bridge (requires plugins/piercer-mouse-bridge.asi)
-- Gives ANY `ui.on_hud` menu real mouse hover, clicks, and custom cursor
-- without disabling `vise-menu.asi`.
-- ============================================================================
local mouseState = {
    x = 0,
    y = 0,
    w = 1920,
    h = 1080,
    lmb = false,
    click = false,
    rclick = false,
    seen = false,
    active = false,
}

if vise and vise.events and vise.events.on then
    pcall(vise.events.on, "piercer_mouse", function(p)
        if type(p) ~= "table" then return end
        mouseState.x = tonumber(p.x) or mouseState.x
        mouseState.y = tonumber(p.y) or mouseState.y
        mouseState.w = math.max(1, tonumber(p.w) or mouseState.w)
        mouseState.h = math.max(1, tonumber(p.h) or mouseState.h)
        mouseState.lmb = p.lmb == true
        if p.click == true then mouseState.click = true end
        if p.rclick == true then mouseState.rclick = true end
        mouseState.seen = true
    end)
end

function M.setMouseActive(on: boolean)
    if mouseState.active == on then return end
    mouseState.active = on
    if not on then
        mouseState.click = false
        mouseState.rclick = false
    end
    if vise and vise.events and vise.events.emit then
        pcall(vise.events.emit, "piercer_mouse_mode", on)
    end
end

function M.getMouse(vw: number?, vh: number?)
    local tw = vw or mouseState.w
    local th = vh or mouseState.h
    return {
        x = mouseState.x * (tw / mouseState.w),
        y = mouseState.y * (th / mouseState.h),
        lmb = mouseState.lmb,
        click = mouseState.click,
        rclick = mouseState.rclick,
        seen = mouseState.seen,
    }
end

function M.consumeClicks(): (boolean, boolean)
    local c, r = mouseState.click, mouseState.rclick
    mouseState.click = false
    mouseState.rclick = false
    return c, r
end

function M.hitBox(mx: number, my: number, x: number, y: number, w: number, h: number): boolean
    return mx >= x and mx <= (x + w) and my >= y and my <= (y + h)
end

function M.drawCursor(ui: any, vw: number?, vh: number?)
    if not mouseState.seen or not ui then return end
    local m = M.getMouse(vw, vh)
    local cx, cy = m.x, m.y
    ui.draw_rect(cx - 2, cy - 2, 10, 10, 0.06, 0.05, 0.10, 0.9, 5)
    ui.draw_line(cx, cy, cx + 14, cy + 10, 0.70, 0.59, 1.0, 1, 2.2)
    ui.draw_line(cx, cy, cx + 4, cy + 16, 0.70, 0.59, 1.0, 1, 2.2)
    ui.draw_line(cx + 4, cy + 16, cx + 14, cy + 10, 0.96, 0.96, 0.98, 1, 1.6)
    ui.draw_rect(cx - 1, cy - 1, 4, 4, 0.96, 0.96, 0.98, 1, 2)
end

return M
