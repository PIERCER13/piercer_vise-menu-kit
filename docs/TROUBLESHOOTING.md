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

## 2. O menu `ui.on_menu` não abre ao apertar `Insert` (ou os cliques não funcionam)
No código-fonte do VISE 0.9.x (`core_dll.cpp` e `dx12_imgui_overlay.cpp`), quando o plugin **`vise-menu.asi`** está ativo em `plugins/`, o VISE desliga o toggle do overlay DX12 ImGui (`enable_insert_toggle = !vise_menu_loaded` e `enable_f2_toggle = false`):
```text
[INFO] DX12 ImGui overlay installed (Insert toggle yielded to vise-menu.asi)
```
Com `overlay.visible()` sempre `false`, o `ImGui_ImplWin32_WndProcHandler` nunca recebe cliques de mouse e nenhum callback `vise.ui.on_menu` é disparado.

**Como resolver:**
- Se você quer **cliques reais de mouse em janelas ImGui Luau (`ui.on_menu`)**, desative temporariamente `plugins\vise-menu.asi` (renomeie para `vise-menu.asi.disabled`) e reinicie o runner — aí o `Insert` abre o overlay DX12 ImGui nativo com mouse 100% clicável.
- Se você precisa manter o `vise-menu.asi` ativo, use o menu em `ui.on_hud` controlado por **teclado/controle** (pois `on_hud` não possui captura de mouse no VISE).

## 3. O cursor do mouse ficou solto na tela depois de fechar o menu
- **Evite `F6` no VODKA:** o próprio launcher VODKA usa `F6` internamente e desbloqueia o cursor do mouse. Troque a tecla de abrir/fechar HUDs para **`F3`** (ou use `Esc` para fechar).
- Se o cursor ficar solto com o `ui.on_menu` aberto, aperte **`Insert`** novamente para o overlay DX12 ImGui devolver o foco ao jogo.
- Lembre que `hide_cursor = true` no `vise.ini` só esconde o cursor enquanto você joga no **controle**; ao encostar no mouse ou teclado ele volta a aparecer.

## 4. `Luau execution budget exceeded (120000 steps)` no `vise.log`
Algum loop rodou grande demais dentro de um único `on_tick`.  
**Como resolver:** passe a lista pelo `kit.createChunkedLoader(lista, 80, fnItem, fnFim)` e chame `loader.step()` uma vez por tick.

## 5. Só aparecem 1.024 arquivos `.zcd` da pasta `mods/stream/addon/`
É um teto do próprio `vise-vfs` (1.024 add-ons registrados por sessão). Mantenha no máximo 1.024 `.zcd` ativos na pasta, sempre mantendo juntas as partes `__1ofN..__NofN` de clipes longos.

---

Se o seu caso não estiver aqui, manda o `vise.log` lá no **[Discord](https://discord.gg/framezerodevelopment)** que a gente olha junto.
