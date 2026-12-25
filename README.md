<div align="center">

# Piercer VISE Menu Kit

**A small Luau helper for clickable ImGui menus and budget-safe loading in VISE (GTA VI).**

`Luau` · `VISE 0.9.x` · `VODKA` · `GTA VI 1.0.2.1` · `MIT`

[Ler em Português](README.pt-BR.md) · [How it works](docs/ARCHITECTURE.md) · [Troubleshooting](docs/TROUBLESHOOTING.md)

</div>

---

If you have tried building a custom Luau menu on **VISE** (running GTA VI 1.0.2.1 on VODKA), you have probably hit at least one of these:

- You drew a menu with `vise.ui.on_hud`, but **mouse clicks don't hit your buttons** (they fall through to the game) and the cursor stays stuck on screen.
- You called `vise.native.call` inside a button click and got `unavailable` because UI callbacks run on the render thread.
- You tried loading a large catalog of emotes, vehicles or scenarios in one loop and VISE killed your script with **`Luau execution budget exceeded (120000 steps)`**.

I built this kit to solve those once and for all across my own scripts and **Framezero** resources, and released it under MIT for the GTA VI modding community.

> **Important:** if you already had an older or broken HUD helper installed, **keep only `piercer_menu_kit.luau` active**. The installer (`install.cmd`) automatically disables legacy/conflicting files (`.disabled`) and ships an optional redirect shim so older scripts transparently run on our fixed version without conflicts.

---

## What's inside

```text
piercer_vise-menu-kit/
├── install.cmd                          # 1-click installer (installs .asi plugin + Luau lib)
├── README.md                            # English docs
├── README.pt-BR.md                      # Portuguese docs
├── plugins/
│   └── piercer-mouse-bridge.asi         # Native C++ VISE plugin (ABI 1.3): real mouse X/Y & clicks in ui.on_hud!
├── src/
│   └── piercer_mouse_bridge.cpp         # Open-source C++ source for the plugin
├── docs/
│   ├── ARCHITECTURE.md                  # Why on_hud can't click natively & how the kit solves it
│   └── TROUBLESHOOTING.md               # Quick fixes (vise.ini, cursor, VODKA F6, .zcd cap)
└── scripts/
    ├── lib/
    │   ├── piercer_menu_kit.luau        # Main library (HUD Mouse + ImGui + ChunkedLoader)
    │   └── fz_menu_kit.luau             # Optional redirect shim for legacy scripts
    └── examples/
        └── piercer_menu_kit_demo.luau   # Working example with pagination & chunked loading
```

---

## Requirements

- **VISE 0.9.x** with `vise-luau.asi` active in your runner (tested on VODKA).
- **For real mouse clicks (`Insert` → `ui.on_menu`):** disable `plugins\vise-menu.asi` (rename it to `vise-menu.asi.disabled`). `install.cmd` detects this automatically and offers to disable it for you. *(In VISE 0.9.x, while `vise-menu.asi` is loaded, `Insert` is yielded to it and the DX12 ImGui overlay for `ui.on_menu` never opens.)*
- If the DX12 overlay does not show up on VODKA, check `frame_gen_compat = off` in `vise.ini` (see [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)).

---

## Installation

### Quick way (Windows)
Double-click **`install.cmd`** and paste your runner folder path (e.g. `C:\...\vodka-win64`). It will:
1. Detect and disable older/conflicting scripts (backed up as `.disabled`).
2. Detect `plugins\vise-menu.asi` and offer to disable it (`.disabled`) so `Insert` opens clickable `ui.on_menu` windows.
3. Install `scripts\lib\piercer_menu_kit.luau`, the optional `fz_menu_kit.luau` redirect shim, and the demo script.
4. Check `frame_gen_compat = off` in `vise.ini`.

### Manual
1. Remove or rename to `.disabled` any older/broken helper in `scripts\` or `scripts\lib\`.
2. Rename `plugins\vise-menu.asi` to `plugins\vise-menu.asi.disabled` if you want clickable mouse support in `ui.on_menu` on `Insert`.
3. Copy `scripts/lib/piercer_menu_kit.luau` into `<runner>/scripts/lib/`.
4. *(Optional)* Copy `scripts/examples/piercer_menu_kit_demo.luau` into `<runner>/scripts/` to test right away.
5. Restart VODKA and press **`Insert`** in-game — your window opens with proper mouse clicks and cursor handling.

---

## Quick example

```luau
local kit = require("piercer_menu_kit")

local status = "Ready"

-- 1) Anything touching the game (natives, animations, etc.) runs in on_tick
vise.on_tick(function()
    kit.flush(function(action, payload)
        if action == "greet" then
            status = "Triggered: " .. tostring(payload)
            -- Safe to call vise.native.call(...) here
        end
    end)
end)

-- 2) Clickable ImGui window inside VISE's Insert / F4 overlay
-- Built-in themes: "piercer" | "framezero" | "vice" (or pass your own color table)
kit.registerMenu("My Script##my_script", function(ui, k)
    ui.text("Status: " .. status)
    ui.separator()
    if ui.button("Run Action##my_btn") then
        k.enqueue("greet", "hello")
    end
end, { w = 480, h = 240, theme = "framezero" })
```

---

## New in v1.1.0: Real mouse clicks in ANY `ui.on_hud` menu (without disabling `vise-menu.asi`)

**VISE 0.9.x** does not expose mouse X/Y coordinates to Luau (`vise.input`). To solve this cleanly at the root, the kit now ships **`plugins/piercer-mouse-bridge.asi`** (a native C++ plugin built on VISE's official ABI 1.3 event bus, full source in `src/piercer_mouse_bridge.cpp`):

```luau
local kit = require("piercer_menu_kit")

-- When your HUD opens (e.g. F3), enable the mouse bridge:
kit.setMouseActive(true)

-- In on_tick: read real cursor coordinates, hover & clicks!
local w, h = vise.ui.viewport_size()
local m = kit.getMouse(w, h)
local clicked, rclicked = kit.consumeClicks()
if clicked and kit.hitBox(m.x, m.y, 100, 100, 220, 40) then
    -- Button clicked right inside ui.on_hud!
end

-- In on_hud: draw the crisp neon cursor over your menu:
kit.drawCursor(vise.ui, w, h)
```

---

## Functions

- **`kit.setMouseActive(on)` / `kit.getMouse(vw?, vh?)` / `kit.consumeClicks()` / `kit.hitBox(...)` / `kit.drawCursor(ui, vw?, vh?)`** — Real mouse hover, clicks, and cursor rendering inside any `ui.on_hud` menu via `piercer-mouse-bridge.asi`, while keeping `vise-menu.asi` active!

- **`kit.registerMenu(title, drawFn, opts?)`** — Registers a styled ImGui window inside `vise.ui.on_menu` with balanced `push_color`/`pop_color`. Built-in themes: `"piercer"`, `"framezero"`, `"vice"`, or a custom color table.
- **`kit.enqueue(action, payload?)`** — Pushes a button click from UI code into the tick queue.
- **`kit.flush(handler)`** — Drains pending actions inside `vise.on_tick`, wrapped in `pcall`.
- **`kit.createChunkedLoader(items, perTick?, onItem, onDone?)`** — Processes large tables in small batches (`80` items/tick by default) to stay under VISE's 120,000-step limit.
- **`kit.paginate(totalItems, selectedIndex, pageSize)`** — Returns `page, pages, first, last` (1-based).
- **`kit.normalizeAscii(s)`** — Fast lowercase + separator cleanup.
- **`kit.shouldLegacyYield()`** — Lets older scripts detect `piercer_menu_kit` and yield automatically.

---

## Things learned testing on VODKA

- **`on_hud` vs `on_menu`:** Keep `ui.on_hud` for visual HUDs or keyboard/controller menus. Whenever you need real mouse clicks and clean cursor release, use `ui.on_menu` (with `plugins\vise-menu.asi` disabled).
- **Avoid `F6` on VODKA:** The VODKA launcher binds `F6` internally, which can leave the cursor loose on screen when closing a HUD. Prefer `F3` (or another free hotkey) for HUD toggles.
- **`hide_cursor = true` in `vise.ini`:** Only hides the OS cursor while a **controller** is active; touching mouse or keyboard restores it.
- **`vise-vfs` add-on cap:** VISE registers at most **1,024 add-on `.zcd` files** per session.

---

## Links

Discord: **[discord.gg/framezerodevelopment](https://discord.gg/framezerodevelopment)** · Store: [framezero.store](https://framezero.store/) · [GitHub](https://github.com/PIERCER13) · [YouTube](https://www.youtube.com/@framezerodevelopment) · [Instagram](https://www.instagram.com/framezerodevelopment) · [TikTok](https://www.tiktok.com/@framezerodevelopment)

## License

**MIT** — Copyright © 2026 **Piercer**. 
