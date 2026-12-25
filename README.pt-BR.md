<div align="center">

# Piercer VISE Menu Kit

**Helper em Luau para menus ImGui clicáveis e carregamento em lotes no VISE (GTA VI).**

[![Licença: MIT](https://img.shields.io/badge/Licen%C3%A7a-MIT-blue.svg)](LICENSE.md)
[![VISE 0.9.x](https://img.shields.io/badge/VISE-0.9.x%20Luau-ff2e93.svg)](#requisitos)
[![Discord](https://img.shields.io/badge/Discord-Comunidade-5865F2.svg)](https://discord.gg/framezerodevelopment)

[Read in English](README.md) · [Como funciona](docs/ARCHITECTURE.md) · [Problemas comuns](docs/TROUBLESHOOTING.md) · [Changelog](CHANGELOG.md)

</div>

---

Se você já tentou fazer um menu em Luau no **VISE** (rodando GTA VI 1.0.2.1 no VODKA), provavelmente esbarrou em pelo menos um desses problemas:

- Desenhou o menu com `vise.ui.on_hud`, mas **os cliques de mouse não funcionam** (ou vazam pro jogo) e o cursor fica solto na tela.
- Chamou `vise.native.call` direto no clique de um botão e recebeu erro de `unavailable` porque a UI roda na thread de render.
- Tentou carregar uma lista grande de emotes, veículos ou cenários e o VISE matou o script com **`Luau execution budget exceeded (120000 steps)`**.

Fiz esse kit para resolver isso de uma vez nos meus próprios scripts e resolvi liberar aberto em MIT pra quem estiver desenvolvendo no VISE também.

> Dúvidas, sugestões ou quer mostrar o que montou com o kit? Cola no nosso **[Discord](https://discord.gg/framezerodevelopment)** — a gente troca ideia sobre modding de GTA VI e posta as atualizações por lá primeiro.

---

## O que vem na pasta

```text
piercer-vise-menu-kit/
├── install.cmd                          # Instalador rápido (Windows)
├── README.md                            # Documentação em inglês
├── README.pt-BR.md                      # Documentação em português
├── CHANGELOG.md                         # Histórico de versões
├── LICENSE.md                           # Licença MIT
├── docs/
│   ├── ARCHITECTURE.md                  # Por que on_hud não clica e como a fila funciona
│   └── TROUBLESHOOTING.md               # Soluções rápidas (vise.ini, cursor, limite de .zcd)
└── scripts/
    ├── lib/
    │   └── piercer_menu_kit.luau        # A biblioteca em si
    └── examples/
        └── piercer_menu_kit_demo.luau   # Exemplo funcional com paginação e carregamento em lotes
```

---

## Requisitos

- **VISE 0.9.x** com `vise-luau.asi` e `vise-menu.asi` ativos no seu runner (testado no VODKA).
- Se o overlay DX12 não aparecer no VODKA, confira `frame_gen_compat = off` no `vise.ini` (detalhes em [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)).

---

## Como instalar

### Jeito rápido (Windows)
Dê dois cliques em **`install.cmd`** e cole o caminho da pasta do seu runner (ex.: `C:\...\vodka-win64`). Ele copia a lib para `scripts\lib\` e pergunta se você quer levar o script de exemplo junto.

### Manual
1. Copie `scripts/lib/piercer_menu_kit.luau` para `<runner>/scripts/lib/`.
2. *(Opcional)* Copie `scripts/examples/piercer_menu_kit_demo.luau` para `<runner>/scripts/` pra testar na hora.
3. No jogo, aperte **`Insert`** ou **`F4`** — a janela já abre com cliques de mouse funcionando normal.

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
kit.registerMenu("Meu Script##meu_script", function(ui, k)
    ui.text("Status: " .. status)
    ui.separator()
    if ui.button("Executar##meu_btn") then
        k.enqueue("acao", "ola")
    end
end, { w = 480, h = 240, theme = "vice" })
```

---

## Funções disponíveis

- **`kit.registerMenu(title, drawFn, opts?)`** — Registra uma janela ImGui em `vise.ui.on_menu` e garante que todo `push_color` seja fechado com `pop_color` no fim do frame. Em `opts` você pode passar `w`, `h`, `x`, `y` e `theme` (`"dark"`, `"vice"` ou sua própria tabela de cores).
- **`kit.enqueue(action, payload?)`** — Coloca uma ação na fila a partir de um clique na UI.
- **`kit.flush(handler)`** — Executa as ações pendentes dentro do `vise.on_tick`, protegido com `pcall` para um erro isolado não derrubar o script inteiro.
- **`kit.createChunkedLoader(items, perTick?, onItem, onDone?)`** — Carrega tabelas grandes aos poucos (padrão `80` itens por tick) sem bater no teto de 120.000 passos do VISE. Retorna `step()`, `isDone()` e `progress()`.
- **`kit.paginate(totalItems, selectedIndex, pageSize)`** — Calcula `page, pages, first, last` (base 1) pra você não precisar refazer conta de página em todo menu.
- **`kit.normalizeAscii(s)`** — Deixa minúsculo e troca `_`/`-` por espaço sem pesar no tick.

---

## Coisas que aprendi testando no VODKA

- **`on_hud` vs `on_menu`:** deixe `ui.on_hud` só pra HUD visual ou menu de teclado/controle. Se precisa de clique de mouse e cursor voltando certo pro jogo, use `ui.on_menu`.
- **`hide_cursor = true` no `vise.ini`:** só esconde o cursor enquanto você usa **controle**. Se mexer no mouse ou teclado, o VISE mostra o cursor de volta.
- **Limite do `vise-vfs`:** o VISE registra até **1.024 arquivos `.zcd`** add-on por sessão. Passou disso, o resto fica de fora silenciosamente.

---

## Comunidade e Suporte

Achou algum bug, quer sugerir uma função nova ou precisa de ajuda pra adaptar seu script pro VISE?

- **Discord:** [discord.gg/framezerodevelopment](https://discord.gg/framezerodevelopment)

---

## Licença

**MIT** — Copyright © 2026 **Piercer**. Pode usar, editar e incluir nos seus projetos mantendo o aviso em [LICENSE.md](LICENSE.md).
