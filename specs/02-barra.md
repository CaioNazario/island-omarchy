# 02 · Barra

Origem: `design/markup.html` container `barRef`, pílula esquerda (`dropLeft`) e direita (`dropRight`); `design/logic.js` objeto `gTop` (medidas da barra no topo) e `laneW`/`laneH`/`lanePad`.

## Layout

- Container no topo de cada monitor: `left: 12px`, `right: 12px`, `top: 2px` (era 0 até o design v3), três filhos em linha com `gap: 6px`, alinhados pelo topo (a ilha cresce para baixo sem mover as laterais).
- **Pílulas laterais**: dividem igualmente o espaço que sobra da ilha (`flex: 1 1 0`); altura 26px, raio 13px, fundo `bg` com o acabamento do v5 (brilho, halo do acento, `SOFT_IN` e `SOFT_OUT`, spec 01 "Superfícies"), padding horizontal 6px. O blur do design é opcional (spec 19 "Blur").
- **Ilha**: largura/altura/raio do modo atual (spec 03), centralizada entre as laterais.

### Pílula esquerda

Botão de ambiente (spec 15) e, com gap 4px, a área de widgets do ambiente ativo **alinhada à direita** (encostada na ilha). Spec 16.

### Pílula direita

Da esquerda para a direita:

1. Área de widgets do ambiente ativo, **alinhada à esquerda** (encostada na ilha), ocupando o espaço livre. Spec 16.
2. Sino (`ph-fill ph-bell` 16px) com ponto de não lido 7×7 `accent` + anel 2px `bg`, em `top: 5px; right: 8px`. Abre `stack`.
3. Wi‑Fi (`ph-bold ph-wifi-high` / `ph-bold ph-wifi-slash` quando desligado). Abre `wifi`. Sem placa Wi‑Fi, some (como o tile e o modo, spec 08).
4. Volume (ícone conforme nível, spec 08). Abre o `mixer`; a rolagem muda o volume (spec 08 "Modo `mixer`").
5. Bateria (desenho com o nível dentro, spec 11). Abre `battery`.
6. Seta `ph ph-caret-down` 12px `neutral-300`. Abre `quick`.

Botões: 30×22, raio 11px, fundo transparente, hover de vidro (spec 19 "Seletor"), gap 2px entre eles.

Clicar num gatilho cujo modo já está aberto fecha a ilha (`openFromBar`).

## Tamanho

`src/core/barZoom.ts`. O tamanho é um zoom de toda a UI da Island num monitor: barra, ilha (compacta e aberta), banner, editor e widgets de plugins. Os componentes continuam medidos no tamanho do design; a `ScreenBar` desenha tudo num item com `scale` igual ao zoom e com `1/zoom` da tela, então o layout (pílulas, ilha centralizada, corte de widgets da spec 16) se refaz no espaço que sobra.

| `barSize` (spec 13) | Zoom | Altura da barra |
|---|---|---|
| `small` | 0.85 | ~22px |
| `medium` | 1 | 26px (o design) |
| `large` | 1.2 | ~31px |
| `auto` (padrão) | pelo monitor, abaixo | |

- **Automático**, por monitor, pelo tamanho lógico (já dividido pela escala do Hyprland): largura < 1600 ou altura < 900 → pequena (notebooks, escala fracionária); largura ≥ 2560 e altura ≥ 1400 → grande (QHD e 4K em escala 1); o resto → média. Cada monitor pode ficar com um zoom diferente.
- **Cabe sempre**: o zoom nunca passa de `min(largura / 1280, altura / 720)`, a área lógica em que o layout do design cabe (a ilha aberta tem até 660px, o editor 880px). Quando corta, arredonda para baixo em passos de 0.05. Um monitor de 1024px fica em 0.8 mesmo com a pequena; um de 1280px fica em 1 mesmo com a grande.
- A faixa reserva `ceil(28 × zoom)` (spec "Espaço reservado"). As regiões de clique e de blur com `item` saem em coordenadas da cena, já com o zoom (quickshell `src/core/region.cpp`, 0.3.2); os raios do blur multiplicam pelo zoom à parte.
- Ícones (`PhIcon`, ícone de notificação) rasterizam em `tamanho × DPR × zoom`, e a camada deles também (`layer.textureSize`): sem isso, o zoom maior que 1 os borraria. Texto escala sem perda (`Text.QtRendering`, o padrão).
- O widget de outro plugin é desenhado na faixa dele, outra janela (spec 16): recebe o mesmo zoom num `scale` próprio, e a faixa tem `ceil(28 × zoom)`. O `barSize` que o widget recebe continua 28, a medida antes do zoom.
- Trocar o tamanho vale na hora, sem recarregar a barra.

## Largura mínima

- O layout pede **1280px lógicos** depois do zoom; o zoom automático garante isso em monitores menores (acima, "Cabe sempre").
- Botão de ambiente e botões fixos da pílula direita nunca somem. Quando os widgets não cabem, a regra de corte é a da spec 16 (primeiro NET → GPU → TEMP do hardware, depois widgets inteiros, do mais longe da ilha para o mais perto).

## Superfícies

Cada monitor tem duas superfícies layer-shell (`plugin/ui/ScreenBar.qml`):

- **Faixa** (`island-strut`, camada `Bottom`): 28px no topo (vezes o zoom, "Tamanho"), transparente, sem entrada (`mask` vazia). Só reserva o espaço.
- **Camada** (`island`, camada `Top`): tela cheia, transparente, `ExclusionMode.Ignore`. Desenha pílulas, ilha e banner. A `mask` é a união dos retângulos das pílulas e da ilha, então o resto da tela recebe cliques normalmente.

Uma superfície só não serve: ancorada nas quatro bordas (para a ilha crescer para baixo), o layer-shell ignora a zona exclusiva.

## Monitores

- Uma barra por monitor (`Variants` sobre `Quickshell.screens`), criada e removida quando monitores entram/saem.
- Existe **um** estado de ilha (`IslandState` no `Bar.qml`). Ao abrir um modo, a ilha do monitor-alvo expande e as outras ficam em `compact`:
  - clique numa barra → monitor daquela barra
  - modos transitórios (notificação, música, volume, brilho) e atalhos → monitor focado no Hyprland (`Hyprland.focusedMonitor`; o primeiro da lista se não houver)

## Tela cheia e lock

- Monitor com janela em tela cheia: a barra daquele monitor some. Não basta a ordem de camadas: o Hyprland 0.56 desenha acima da tela cheia toda camada `Top` recém-mapeada (`m_aboveFullscreen` em `LayerSurface.hpp`) e levanta as do monitor quando uma janela de outro workspace sai da tela cheia. Por isso a Island detecta a tela cheia como a barra do Omarchy (`fullscreenOn` em plugins/bar/BarModel.js): janela no workspace ativo do monitor com o bit 2 de `fullscreen` (o 1 é janela maximizada, que não esconde nada), relendo os toplevels a cada evento `fullscreen` do Hyprland. Regra em `src/core/fullscreen.ts`. Sob tela cheia, a camada `island` esconde o conteúdo, não pega clique nem teclado, e as faixas dos widgets de plugin (spec 16) ficam desmapeadas.
- Tela de bloqueio: o `WlSessionLock` do Omarchy cobre tudo, a barra continua carregada por baixo e nada dela aparece.

## Espaço reservado

A faixa reserva 28px no topo de cada monitor (2px de margem + 26px) no tamanho médio, e `ceil(28 × zoom)` nos outros ("Tamanho"); janela maximizada começa logo abaixo. Com auto-ocultar ligado, não reserva nada (spec 18).

## Clique fora

Com modo fixo, cartão central, `notif` ou banner aberto, um clique fora das três pílulas e do banner fecha o conteúdo aberto e esconde o banner, sem apagar as notificações do histórico. O clique continua chegando à janela embaixo. A máscara da camada cobre somente as superfícies visíveis: a rolagem fora delas chega normalmente às janelas, inclusive com painel fixo aberto. Só o editor de ambientes mantém a máscara de tela inteira e o fundo modal.

Os cliques esquerdo, direito e do meio são observados por binds `non_consuming` + `ignore_mods` em `hypr/island.lua`. Eles publicam `custom>>island-pointer-press`, sem coordenadas e só enquanto há algo da Island que o clique fecha (`OutsideClickSource` liga e desliga `_G.island_watch_clicks` por `hyprctl eval`): o socket de eventos é lido por qualquer programa da sessão. A barra pega o ponto global com `hyprctl cursorpos` e o compara com as superfícies animadas e com zoom (`src/core/barPointer.ts`), apenas no monitor-alvo. Modos fixos e cartão continuam com foco de teclado exclusivo; `notif` e banner não tomam teclado. Os binds fazem parte da instalação, também no harness aninhado.

## Critérios de aceite

- [x] As duas laterais têm sempre a mesma largura e a ilha fica centralizada no monitor.
- [ ] Maximizar uma janela a deixa encostada em y=28 sem sobrepor a barra.
- [ ] Em 1280px lógicos com a ilha em `wifi` (660px) e o ambiente Trabalho, nenhum texto da barra é cortado (widgets somem inteiros, spec 16).
- [ ] Conectar/desconectar um segundo monitor cria/remove a barra dele sem reiniciar o shell.
- [ ] Uma janela em tela cheia esconde a barra só no monitor dela.
- [x] Sob uma janela em tela cheia, uma notificação não traz a faixa de um widget de plugin para cima dela (`make smoke`, com `foot --fullscreen`).
- [x] Testes de `fullscreen`: monitor com tela cheia no workspace ativo, maximizada (1) ignorada, bit 2, workspace inativo, toplevel sem workspace/objeto IPC e listas do Quickshell que não são `Array`.
- [ ] Clique fora de um modo fixo ou notificação fecha a ilha e o clique chega à janela; rolagem fora continua funcionando.
- [x] Testes de `barZoom`: fator de cada tamanho, Automático por monitor, corte para caber em 1280×720 e passo de 0.05.
- [x] Pequena e grande mudam barra, ilha aberta e editor na hora, com ícones nítidos (capturas no aninhado de 1600×900).
- [ ] Com a grande, cliques nas pílulas e na ilha caem no lugar certo, e o arraste do editor solta na pílula certa (o aninhado não simula ponteiro: conferir na sessão).
