# Problemas comuns (VISE / VODKA)

## 1. A janela do script não aparece no VODKA
Abra o `vise.log` na pasta do runner e procure por:
```text
Frame generation safe mode: VISE did not patch IDXGISwapChain::Present ...
Set frame_gen_compat = off in vise.ini to force the in-process DX12 hook
```
**Como resolver:** abra o `vise.ini`, adicione ou mude para:
```ini
frame_gen_compat = off
```
Feche e abra o VODKA de novo. *(Quando quiser usar Frame Generation / upscaler de volta, volte para `auto`.)*

## 2. Cliquei no meu menu `on_hud` e clicou no jogo por baixo
O `vise.ui.on_hud` não captura clique de mouse.  
**Como resolver:** coloque os botões clicáveis dentro de `kit.registerMenu(...)` (abre com `Insert` ou `F4`), ou controle o `on_hud` só por teclado/controle.

## 3. O cursor do mouse ficou solto na tela depois de fechar o menu
- Aperte **`Insert`** (ou **`F4`**) duas vezes para o `vise-menu` devolver o foco pro jogo.
- Lembre que `hide_cursor = true` no `vise.ini` só esconde o cursor enquanto você joga no **controle**; ao encostar no mouse ou teclado ele volta a aparecer.

## 4. `Luau execution budget exceeded (120000 steps)` no `vise.log`
Algum loop rodou grande demais dentro de um único `on_tick`.  
**Como resolver:** passe a lista pelo `kit.createChunkedLoader(lista, 80, fnItem, fnFim)` e chame `loader.step()` uma vez por tick.

## 5. Só aparecem 1.024 arquivos `.zcd` da pasta `mods/stream/addon/`
É um teto do próprio `vise-vfs` (1.024 add-ons registrados por sessão). Mantenha no máximo 1.024 `.zcd` ativos na pasta, sempre mantendo juntas as partes `__1ofN..__NofN` de clipes longos.

---

Se o seu caso não estiver aqui, manda o `vise.log` lá no **[Discord](https://discord.gg/framezerodevelopment)** que a gente olha junto.
