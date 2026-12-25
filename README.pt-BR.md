<div align="center">

# Piercer VISE Menu Kit

**Helper em Luau para menus ImGui clicáveis e carregamento em lotes no VISE (GTA VI).**

`Luau` · `VISE 0.9.x` · `VODKA` · `GTA VI 1.0.2.1` · `MIT`

[Read in English](README.md) · [Como funciona](docs/ARCHITECTURE.md) · [Problemas comuns](docs/TROUBLESHOOTING.md)

</div>

---

Se você já tentou fazer um menu em Luau no **VISE** (rodando GTA VI 1.0.2.1 no VODKA), provavelmente esbarrou em pelo menos um desses problemas:

- Desenhou o menu com `vise.ui.on_hud`, mas **os cliques de mouse não funcionam** (caem direto no jogo) e o cursor fica solto na tela.
- Chamou `vise.native.call` no clique de um botão e recebeu erro de `unavailable` porque a UI roda na thread de render.
- Tentou carregar uma lista grande de emotes, veículos ou cenários e o VISE derrubou o script com **`Luau execution budget exceeded (120000 steps)`**.

Fiz esse kit para resolver isso de uma vez nos meus scripts e nos recursos da **Framezero** — e liberei aberto em MIT pra comunidade do GTA VI usar à vontade.

> **Importante:** se você já tinha alguma versão antiga/problemática de helper de HUD instalada, **deixe apenas o `piercer_menu_kit.luau` ativo**. O instalador (`install.cmd`) desativa automaticamente arquivos antigos (`.disabled`) e inclui um redirecionador opcional para que scripts legados passem a usar a nossa versão corrigida sem conflito.

---

## O que vem na pasta

```text
piercer_vise-menu-kit/
├── install.cmd                          # Instalador 1-clique (instala o plugin .asi + lib Luau)
├── README.md                            # Documentação em inglês
├── README.pt-BR.md                      # Documentação em português
├── plugins/
│   └── piercer-mouse-bridge.asi         # Plugin C++ nativo (ABI 1.3): libera mouse X/Y e cliques em ui.on_hud!
├── src/
│   └── piercer_mouse_bridge.cpp         # Código-fonte aberto do plugin C++
├── docs/
│   ├── ARCHITECTURE.md                  # Por que on_hud não clica nativamente e como o kit resolve
│   └── TROUBLESHOOTING.md               # Soluções rápidas (vise.ini, cursor, F6 no VODKA, limite de .zcd)
└── scripts/
    ├── lib/
    │   ├── piercer_menu_kit.luau        # Biblioteca principal (Mouse HUD + ImGui + ChunkedLoader)
    │   └── fz_menu_kit.luau             # Redirecionador opcional para scripts legados
    └── examples/
        └── piercer_menu_kit_demo.luau   # Exemplo funcional com paginação e carregamento em lotes
```

---

## Requisitos

- **VISE 0.9.x** com `vise-luau.asi` ativo no seu runner (testado no VODKA).
- **Para cliques reais de mouse (`Insert` → `ui.on_menu`):** desative `plugins\vise-menu.asi` (renomeie para `vise-menu.asi.disabled`). O `install.cmd` já detecta e faz isso automaticamente com opção de reverter. *(No VISE 0.9.x, quando `vise-menu.asi` está carregado, o `Insert` é entregue a ele e o overlay DX12 ImGui de `ui.on_menu` fica bloqueado.)*
- Se o overlay DX12 não aparecer no VODKA, confira `frame_gen_compat = off` no `vise.ini` (detalhes em [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)).

---

## Como instalar

### Jeito rápido (Windows)
Dê dois cliques em **`install.cmd`** e cole o caminho da pasta do seu runner (ex.: `C:\...\vodka-win64`). Ele:
1. Detecta e desativa scripts antigos/conflitantes (renomeando para `.disabled` como backup).
2. Detecta `plugins\vise-menu.asi` e oferece desativá-lo (`.disabled`) para liberar o `Insert` clicável de `ui.on_menu`.
3. Instala `scripts\lib\piercer_menu_kit.luau`, o redirecionador opcional `fz_menu_kit.luau` e o exemplo.
4. Verifica `frame_gen_compat = off` no `vise.ini`.

### Manual
1. Remova ou renomeie para `.disabled` qualquer versão antiga/problemática que estiver em `scripts\` ou `scripts\lib\`.
2. Renomeie `plugins\vise-menu.asi` para `plugins\vise-menu.asi.disabled` se quiser abrir `ui.on_menu` com cliques de mouse no `Insert`.
3. Copie `scripts/lib/piercer_menu_kit.luau` para `<runner>/scripts/lib/`.
4. *(Opcional)* Copie `scripts/examples/piercer_menu_kit_demo.luau` para `<runner>/scripts/` pra testar na hora.
5. Reinicie o VODKA e, no jogo, aperte **`Insert`** — a janela abre com cliques de mouse funcionando normalmente.

---

## Exemplo de uso

```luau
local kit = require("piercer_menu_kit")

local status = "Pronto"

-- 1) Tudo que mexe com o jogo (nativas, animações, etc.) roda aqui no on_tick
vise.on_tick(function()
    kit.flush(function(action, payload)
        if action == "acao" then
            status = "Disparado: " .. tostring(payload)
            -- Pode chamar vise.native.call(...) aqui sem problema
        end
    end)
end)

-- 2) A janela clicável abre dentro do menu Insert / F4 do VISE
-- Temas prontos: "piercer" | "framezero" | "vice" (ou sua própria tabela de cores)
kit.registerMenu("Meu Script##meu_script", function(ui, k)
    ui.text("Status: " .. status)
    ui.separator()
    if ui.button("Executar##meu_btn") then
        k.enqueue("acao", "ola")
    end
end, { w = 480, h = 240, theme = "framezero" })
```

---

## Novidade na v1.1.0: Mouse real em qualquer HUD (`ui.on_hud`) sem desativar `vise-menu.asi`

O **VISE 0.9.x** não expõe posição X/Y do mouse em `vise.input`. Para resolver isso na raiz, o kit agora inclui o plugin nativo **`plugins/piercer-mouse-bridge.asi`** (escrito em C++ sobre a ABI 1.3 oficial do VISE, código aberto em `src/piercer_mouse_bridge.cpp`):

```luau
local kit = require("piercer_menu_kit")

-- Ao abrir seu HUD (ex.: F3), ative a ponte de mouse:
kit.setMouseActive(true)

-- No on_tick: leia posição, hover e cliques reais!
local w, h = vise.ui.viewport_size()
local m = kit.getMouse(w, h)
local clicked, rclicked = kit.consumeClicks()
if clicked and kit.hitBox(m.x, m.y, 100, 100, 220, 40) then
    -- Botão clicado no HUD!
end

-- No on_hud: desenhe o cursor neon por cima do seu menu:
kit.drawCursor(vise.ui, w, h)
```

---

## Funções disponíveis

- **`kit.setMouseActive(on)` / `kit.getMouse(vw?, vh?)` / `kit.consumeClicks()` / `kit.hitBox(...)` / `kit.drawCursor(ui, vw?, vh?)`** — Mouse real, hover e cliques em qualquer HUD `ui.on_hud` via `piercer-mouse-bridge.asi`, mantendo o `vise-menu.asi` funcionando normalmente!

- **`kit.registerMenu(title, drawFn, opts?)`** — Registra uma janela ImGui em `vise.ui.on_menu` com `push_color`/`pop_color` balanceados. Temas prontos: `"piercer"`, `"framezero"`, `"vice"` ou tabela customizada.
- **`kit.enqueue(action, payload?)`** — Coloca uma ação na fila a partir de um clique na UI.
- **`kit.flush(handler)`** — Executa as ações pendentes no `vise.on_tick`, protegido com `pcall`.
- **`kit.createChunkedLoader(items, perTick?, onItem, onDone?)`** — Carrega tabelas grandes em lotes (`80` itens/tick por padrão) sem estourar os 120.000 passos do VISE.
- **`kit.paginate(totalItems, selectedIndex, pageSize)`** — Retorna `page, pages, first, last` (base 1).
- **`kit.normalizeAscii(s)`** — Normalização rápida de texto para busca.
- **`kit.shouldLegacyYield()`** — Permite que scripts antigos detectem o `piercer_menu_kit` ativo e se desativem automaticamente.

---

## Coisas que aprendi testando no VODKA

- **`on_hud` vs `on_menu`:** deixe `ui.on_hud` só pra HUD visual ou navegação por teclado/controle. Pra clique de mouse e cursor voltando certo pro jogo, use `ui.on_menu` (com `plugins\vise-menu.asi` desativado).
- **Evite `F6` no VODKA:** o launcher VODKA usa `F6` internamente e isso pode deixar o cursor solto na tela ao fechar um HUD. Use `F3` (ou outra tecla livre) para abrir/fechar HUDs.
- **`hide_cursor = true` no `vise.ini`:** só esconde o cursor enquanto você usa **controle**; encostou no mouse ou teclado, o VISE mostra de volta.
- **Limite do `vise-vfs`:** o VISE registra no máximo **1.024 arquivos `.zcd`** add-on por sessão.

---

## Links

Discord: **[discord.gg/framezerodevelopment](https://discord.gg/framezerodevelopment)** · Loja: [framezero.store](https://framezero.store/) · [GitHub](https://github.com/PIERCER13) · [YouTube](https://www.youtube.com/@framezerodevelopment) · [Instagram](https://www.instagram.com/framezerodevelopment) · [TikTok](https://www.tiktok.com/@framezerodevelopment)

## Licença

**MIT** — Copyright © 2026 **Piercer**. 
