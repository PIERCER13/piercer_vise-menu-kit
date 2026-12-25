<div align="center">

# Piercer VISE Menu Kit

**A small Luau helper for clickable ImGui menus and budget-safe loading in VISE (GTA VI).**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE.md)
[![VISE 0.9.x](https://img.shields.io/badge/VISE-0.9.x%20Luau-ff2e93.svg)](#requirements)
[![Discord](https://img.shields.io/badge/Discord-Community-5865F2.svg)](https://discord.gg/framezerodevelopment)

[Ler em Português](README.pt-BR.md) · [How it works](docs/ARCHITECTURE.md) · [Troubleshooting](docs/TROUBLESHOOTING.md) · [Changelog](CHANGELOG.md)

</div>

---

If you have tried building a custom Luau menu on **VISE** (running GTA VI 1.0.2.1 on VODKA), you have probably run into at least one of these:

- You drew a custom menu with `vise.ui.on_hud`, but **mouse clicks don't hit your buttons** (they pass straight through to the game) and the cursor stays stuck on screen.
- You called `vise.native.call` inside a button click and got `unavailable` because UI callbacks run on the render thread.
- You tried loading a large catalog of emotes, vehicles or scenarios in one loop and VISE killed your script with **`Luau execution budget exceeded (120000 steps)`**.

I put this helper together to fix those in my own scripts and decided to share it under MIT for anyone else building on VISE.

> Questions, feedback, or want to share what you built with it? Join our **[Discord](https://discord.gg/framezerodevelopment)** — we talk GTA VI modding and drop updates there first.

---

## What's inside

```text
piercer-vise-menu-kit/
├── install.cmd                          # Quick Windows installer
├── README.md                            # English docs
├── README.pt-BR.md                      # Portuguese docs
├── CHANGELOG.md                         # Version history
├── LICENSE.md                           # MIT License
├── docs/
│   ├── ARCHITECTURE.md                  # Why on_hud can't click & how the queue works
│   └── TROUBLESHOOTING.md               # Quick fixes (vise.ini, cursor, .zcd cap)
└── scripts/
    ├── lib/
    │   └── piercer_menu_kit.luau        # The library itself
    └── examples/
        └── piercer_menu_kit_demo.luau   # Working example with pagination & chunked loading
```

---

## Requirements

- **VISE 0.9.x** with `vise-luau.asi` and `vise-menu.asi` active in your runner (tested on VODKA).
- If the DX12 overlay does not show up on VODKA, check `frame_gen_compat = off` in `vise.ini` (see [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)).

---

## Installation

### Quick way (Windows)
Double-click **`install.cmd`** and paste your runner folder path (e.g. `C:\...\vodka-win64`). It copies the library into `scripts\lib\` and asks if you want the demo script too.

### Manual
1. Copy `scripts/lib/piercer_menu_kit.luau` into `<runner>/scripts/lib/`.
2. *(Optional)* Copy `scripts/examples/piercer_menu_kit_demo.luau` into `<runner>/scripts/` to test right away.
3. In-game, press **`Insert`** or **`F4`** — your window opens with proper mouse clicks and cursor handling.

---

## Quick example

```luau
local kit = require("piercer_menu_kit")

local status = "Ready"

-- 1) Anything that touches the game (natives, animations, etc.) runs in on_tick
vise.on_tick(function()
    kit.flush(function(action, payload)
        if action == "greet" then
            status = "Triggered: " .. tostring(payload)
            -- Safe to call vise.native.call(...) here
        end
    end)
end)

-- 2) Clickable ImGui window inside VISE's Insert / F4 overlay
kit.registerMenu("My Script##my_script", function(ui, k)
    ui.text("Status: " .. status)
    ui.separator()
    if ui.button("Run Action##my_btn") then
        k.enqueue("greet", "hello")
    end
end, { w = 480, h = 240, theme = "vice" })
```

---

## Functions

- **`kit.registerMenu(title, drawFn, opts?)`** — Registers a styled ImGui window inside `vise.ui.on_menu` and always balances `push_color` / `pop_color`. `opts` accepts `w`, `h`, `x`, `y`, and `theme` (`"dark"`, `"vice"`, or a custom color table).
- **`kit.enqueue(action, payload?)`** — Pushes a button action from UI code into the tick queue.
- **`kit.flush(handler)`** — Drains pending actions inside `vise.on_tick`, wrapped in `pcall` so a single error doesn't kill your whole tick loop.
- **`kit.createChunkedLoader(items, perTick?, onItem, onDone?)`** — Processes big tables in small batches (default `80` items/tick) so you stay under VISE's 120,000-step budget. Returns `step()`, `isDone()`, and `progress()`.
- **`kit.paginate(totalItems, selectedIndex, pageSize)`** — Returns `page, pages, first, last` (1-based) for list views.
- **`kit.normalizeAscii(s)`** — Fast lowercase + separator cleanup without heavy UTF-8 regex passes.

---

## Things learned testing on VODKA

- **`on_hud` vs `on_menu`:** Keep `ui.on_hud` for HUD overlays or keyboard/controller menus. Whenever you need real mouse clicks and clean cursor release, use `ui.on_menu`.
- **`hide_cursor = true` in `vise.ini`:** Only hides the OS cursor while a **controller** is active. Touching the mouse or keyboard immediately restores it.
- **`vise-vfs` add-on cap:** VISE registers at most **1,024 add-on `.zcd` files** per session; anything beyond that is skipped.

---

## Community & Support

Found a bug, want a new helper, or need a hand adapting a script to VISE?

- **Discord:** [discord.gg/framezerodevelopment](https://discord.gg/framezerodevelopment)

---

## License

**MIT** — Copyright © 2026 **Piercer**. Free to use, edit, and ship in your own projects as long as you keep [LICENSE.md](LICENSE.md).
