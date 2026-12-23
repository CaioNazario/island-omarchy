# 17 · Editor de ambientes

Origem: `design/markup.html` bloco `editing` (`envTabs`, `envNameVal`, `envIcons`, `delEnv`, `hasSel`/`noSel`, `catalog`, `setTargetLeft`/`setTargetRight`, `toggleAutoHide`); `design/logic.js` `placeW`, `openEditor`/`closeEditor`, `selPrev`/`selNext`/`selMove`/`selRemove`, `addEnv`, `delEnv`, `laneSh`.

Modo `editor` da ilha (spec 03) para criar, editar e excluir ambientes e escolher os widgets (specs 15 e 16). As regras de mover e inserir widget ficam em `src/core/environments.ts` (`placeWidget` segue `placeW`) e `src/core/environmentEditor.ts` (renomear, ícone, ‹ ›, trocar de pílula, rótulo da seleção, índice do soltar). O estado (pílula-alvo, selecionado, aba) mora no `Bar.qml`; a UI em `EditorPanel.qml` (cabeçalho e rolagem), `EnvironmentsPage.qml` (as linhas abaixo), `EditorSelection.qml`, `EditorCatalog.qml`, `EditorDragArea.qml` e `EditorDragProxy.qml`.

## Abrir e fechar

- Abre pelo clique no botão de ambiente (spec 15) ou na engrenagem da ilha compacta (spec 03), no monitor daquela barra: a ilha cresce para o modo fixo `editor`, no lugar do que estiver aberto.
- Fecha por "Concluir", Esc, clique fora ou novo clique no botão de ambiente, como os outros modos fixos (spec 03). Clique na barra não fecha: é onde se seleciona e arrasta widget.
- Trocar de ambiente com o editor aberto não abre o modo `env`.

## Painel

- 660px (`MAX_ISLAND_WIDTH`), padding 16px, raio 24, com o fundo e a sombra da ilha. No design era um painel solto de 880px sobre fundo escurecido.
- Altura: a da aba aberta + 78px de moldura, até 48px antes do fim da tela (`editorPanelHeight`); daí a aba rola e o cabeçalho fica. Colunas com gap 14px.
- Com a ilha larga as pílulas encolhem, e os widgets que não cabem seguem a regra da spec 16 "Quando não cabe".

## Abas

Cabeçalho do painel (não existe no design): quatro abas, **Ambientes** (as linhas abaixo), **Aparência** (spec 19), **Clima** (cidade em uso, busca e "Limpar"; spec 07) e **Ajustes** (seção "Notificações e OSD": um interruptor que liga e desliga a Island como dona das notificações e do OSD, com "Checking…" enquanto a lista não chega e a mensagem de erro quando o liga/desliga falha; spec 04 "Quem cuida das notificações"), e o **Concluir** à direita (`.btn-primary`, 30px, 12.5px). Aba (`EditorTab`): 30px, padding 0 14px, raio 15, 13px; ativa `accent-900`, anel `accent-700`, texto `accent-100`; inativa `neutral-900`, texto `neutral-300`, hover `neutral-800`. A aba escolhida fica no `Bar.qml` (`editorPage`) e continua a mesma ao reabrir o editor. No design, o título "Ambientes" e o "Concluir" ficavam na linha 1.

## Linha 1: ambientes

- Uma aba por ambiente: 30px, padding 0 12px, raio 15, gap 7px, ícone 14px + nome 12.5px.
  - Ativa: seletor de vidro (spec 19 "Seletor"), texto `accent-100`.
  - Inativa: `neutral-900`, texto `neutral-300`, hover `neutral-800`.
  - Sem o chip `Alt+N` do design (não há atalho numerado, spec 15).
  - Clique troca de ambiente (com animação e modo `env`, spec 15).
- **Novo** (só com menos de 6): 30px, anel `neutral-800`, `ph ph-plus` 13px, `neutral-300`. Cria "Ambiente N" com o ícone `ENV_ICONS[n % 9]`, pílulas vazias, e troca para ele.

## Linha 2: ambiente ativo

- Nome: campo de 34px na largura livre (240px no design), raio 10, `neutral-900`, anel `neutral-800`, `ph ph-pencil-simple` 14px `neutral-400`, 12.5px, placeholder "Nome do ambiente", até 20 caracteres. Grava enquanto digita. Vazio aparece como "Sem nome".
- Ícones, numa linha própria embaixo (ao lado do nome, no design; não cabe em 660px): os 9 de `ENV_ICONS`, 32×32 raio 10. Escolhido: seletor de vidro (spec 19 "Seletor"), `accent-200`. Outros: transparente, `neutral-300`, hover `neutral-900`.
- **Excluir ambiente** à direita: `ph ph-trash` 14px + texto 12px `#ff958d`, hover `neutral-900`. Some no Padrão. Exclui na hora, sem confirmação, e vai para o ambiente anterior.

## Linha 3: seleção

Faixa de 40px (cresce se a dica quebrar em duas linhas), raio 12, `neutral-900`, padding 0 8px 0 12px.

- **Sem seleção**: `ph ph-cursor-click` 15px + "Clique num widget da barra para mover ou remover. Arraste da lista para uma pílula, ou reordene arrastando na própria barra." 12px `neutral-400`.
- **Com seleção**: ícone do widget 16px `accent-300` · nome 12.5px/500 · "Pílula esquerda · 2 de 3" 11.5px `neutral-500` · à direita:
  - ‹ e › 28×28, raio 14: movem uma posição (opacidade .35 no limite).
  - "Mover para a direita"/"Mover para a esquerda" (`ph ph-arrows-left-right` 13px, `neutral-800`, 11.5px): passa o widget para o fim da outra pílula.
  - "Remover" (`ph ph-minus-circle`, `#ff958d`): tira o widget do ambiente e limpa a seleção.

## Linha 4: catálogo

- Cabeçalho: "Widgets" 13px/500 + chip "N em uso" (11px, padding 1 7, raio 9, `neutral-900`). À direita, "Adicionar em" 11.5px `neutral-300` + seletor de duas opções **Esquerda | Direita** (22px, raio 11; escolhida no seletor de vidro (spec 19 "Seletor") com texto `accent-100`, outra `neutral-400`) que define a **pílula-alvo**.
- Grade de 2 colunas (4 no design), gap 6px, um cartão por widget do catálogo (spec 16):
  - Cartão: padding 9px 10px, raio 12, `neutral-900`, hover `neutral-800`.
  - Conteúdo: bloco 30×30 raio 9 `accent-900` com ícone 16px `accent-300` · nome 12.5px/500 e descrição 11px `neutral-500` em até 2 linhas, ambos com reticências; cartões da mesma linha têm a mesma altura · marca 13px.
  - Fora do ambiente: marca `ph ph-plus` `neutral-400`, arrastável. Clique adiciona ao fim da pílula-alvo.
  - Já no ambiente: marca `ph-fill ph-check-circle` `accent-400`, opacidade .45, sem clique nem arraste.
- Abaixo, com algum widget de outro plugin carregado (spec 16 "Widgets de plugins"), o título "Plugins do Omarchy" 13px/500 (4px a mais de espaço acima) e outra grade igual, com os widgets de terceiros do catálogo do omarchy-shell em ordem de nome: ícone `ph-puzzle-piece`, nome `displayName` do manifesto (ou o id) e a descrição dele. Sem nenhum, título e grade somem. Não é do design.
- Na seleção (linha 3) e no arraste, um widget de plugin usa o mesmo nome; com o plugin ausente, o id e "Plugin não carregado".

## Linha 5: auto-ocultar

Ainda não existe: o auto-ocultar (spec 18) não está implementado na barra, e a linha só entra junto com ele. Quando entrar:

- Linha clicável inteira, padding 10px 12px, raio 12, `neutral-900`, hover `neutral-800`: `ph ph-eye-slash` 16px `neutral-300`; "Ocultar barra automaticamente" 12.5px/500 + "A barra some e reaparece quando o ponteiro encosta na borda de cima da tela" 11px `neutral-500`; switch 32×18 (ligado: trilho `accent-800`, anel `accent`, bolinha `accent-200` em 16px; desligado: trilho `neutral-800`, bolinha `neutral-400` em 2px; 200ms).
- A linha "Posição da barra" do design não existe: a barra fica só no topo (spec 00).

## Tema

Fica na aba Aparência (spec 19, seção Tema), não na aba Ambientes. Linha com "Tema" 12.5px/500 e duas opções de 30px (`ChoiceButton`, ativa seletor de vidro (spec 19 "Seletor")): Padrão e Alto contraste. Vale para a barra inteira, não por ambiente; troca na hora (spec 01 "Temas"). Não existe no design, onde o tema é uma opção do protótipo.

Logo abaixo, a linha "Realce" com as mesmas opções de 30px: Roxo e Branco (spec 01 "Realce"). Também vale para a barra inteira e troca na hora. Os rótulos "Tema" e "Realce" têm a mesma largura, então as opções das duas linhas alinham.

## Rodapé

`ph ph-hand-swipe-left` 15px + "Deslize com dois dedos sobre a barra para trocar de ambiente. No teclado: Super+Ctrl+Alt+← / Super+Ctrl+Alt+→." 11.5px `neutral-500`, cortado com reticências se faltar espaço.

À direita, o idioma da interface (não existe no design; spec 13 "Idioma"): "Idioma" 11.5px `neutral-400` e um `SegmentedSwitch` com English · Português, cada idioma no próprio nome. É o mesmo controle do "Adicionar em" do catálogo: trilho `neutral-900` de 26px, raio 13; opção de 22px, raio 11, escolhida `accent-800` com texto `accent-100`. Grava `language` e troca a interface inteira na hora.

## Barra durante a edição

- Widgets: anel 1px `neutral-800` e cursor de arrastar. Clique **seleciona** (não executa a ação do widget). Selecionado: seletor de vidro (spec 19 "Seletor") + anel `accent`.
- Pílula-alvo: anel 1px `accent` com brilho `accent` 22% de 18px. A outra: anel 1px `neutral-700`. Clique no espaço vazio de uma pílula a torna alvo e limpa a seleção.
- Pílula vazia: "Solte widgets aqui" 11.5px `neutral-500`, padding 0 10px.
- A pílula-alvo começa na esquerda a cada abertura.

## Arrastar e soltar

- Do catálogo para uma pílula: solto sobre um widget, entra na posição dele; solto no espaço livre, vai para o fim.
- Da barra para a barra: reordena ou troca de pílula, pelas mesmas regras.
- Mover ou adicionar seleciona o widget movido e torna alvo a pílula de destino.
- Soltar fora de uma pílula cancela.

Em QML, sem o arraste do sistema (o layer-shell não tem onde soltar fora da janela):

- Origem: `EditorDragArea` (um `MouseArea`) em cada widget da barra e em cada cartão livre do catálogo. Toma o clique (o widget não executa a ação dele); passando de 6px, liga o `Drag` do `EditorDragProxy`, um chip `accent-900` com ícone e nome do widget que segue o ponteiro em coordenadas da janela. O widget da barra não se move: a origem pode ser recriada quando o ambiente for gravado.
- Alvo: uma `DropArea` (chave `island-widget`) em cada `WidgetArea`. O índice é o do widget sob o ponteiro, pela caixa de cada slot na área (`dropIndex`); fora de qualquer widget, o fim. Widget cortado por falta de espaço tem caixa vazia e nunca é alvo, mas conta na lista de ids do ambiente.
- A gravação depois de um soltar vai para um `Qt.callLater`: gravar dentro do `onDropped` reconstrói a área e destrói a origem no meio do sinal.

## Critérios de aceite

- [x] Testes de `placeWidget` e de `environmentEditor.ts`: inserir no fim, antes de um widget, reordenar para frente/para trás, trocar de pílula, widget já presente não duplica, ‹ › no limite, índice do soltar no espaço livre.
- [x] Criar, renomear, trocar ícone e excluir ambiente, e adicionar, mover e remover widget gravam no `settings.json` e refletem na barra (visto no `make dev` pelo IPC `dev editorDo`).
- [x] O Padrão não mostra "Excluir ambiente"; com 6 ambientes, "Novo" some.
- [ ] Clicar num widget da barra seleciona; arrastar um widget do catálogo para a pílula direita e reordenar na barra funcionam (o aninhado não simula ponteiro: conferir na sessão).
- [ ] Esc e clique no fundo fecham o editor; clique no fundo não chega à janela embaixo.
- [x] O switch de idioma do rodapé troca os textos da barra, da ilha e do editor na hora (visto no aninhado pelo IPC `dev editorDo language`).
