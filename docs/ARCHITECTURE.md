# Como o kit funciona por baixo dos panos

## 1. Por que `on_hud` não serve para clique de mouse

No VISE, existem dois lugares onde um script Luau pode desenhar na tela:

- **`vise.ui.on_hud`**: roda todo frame por cima do jogo. Ele só entrega funções de desenho (`draw_rect`, `draw_text`, `draw_line`, `draw_image`). Não existe posição do mouse nem captura de cursor ali — então qualquer clique vai direto pro jogo ou pro overlay por baixo.
- **`vise.ui.on_menu`**: roda enquanto o menu do VISE (`Insert` ou `F4`) está aberto. Aqui o ImGui já cuida do foco do mouse, dos cliques nos botões e de devolver o cursor pro jogo quando você fecha.

## 2. Por que usar `enqueue` e `flush`

Os callbacks de UI (`on_menu` e `on_hud`) rodam na **thread de render (DX12)**. Por segurança, o VISE bloqueia `vise.native.call` dentro dessa thread.

O fluxo do kit resolve isso em duas pontas:

```text
Clique no botão (on_menu) ──▶ kit.enqueue("tocar", dados) ──▶ kit.flush(...) no on_tick ──▶ vise.native.call(...)
```

Assim, o clique só registra a intenção e quem executa no jogo é sempre o `vise.on_tick`.

## 3. Evitando o corte de 120.000 passos

O VISE encerra o `on_tick` de qualquer script que ultrapasse **120.000 passos** em um único tick (acontece fácil ao varrer ou normalizar mais de 1.000 itens de uma vez).

O `createChunkedLoader` divide a lista em blocos pequenos (80 itens por tick por padrão). Em poucos frames tudo carrega sem travar o jogo e sem estourar o limite.

---

Ficou com alguma dúvida ou quer sugerir melhorias? Passa lá no **[Discord](https://discord.gg/framezerodevelopment)**.
