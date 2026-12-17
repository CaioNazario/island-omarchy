# Plano · `bar.island` na Island (contrato para painéis de plugin na ilha)

Primeiro consumidor: o plugin **omagit** (widget GitHub), que vive no próprio repositório, `~/work/workspace/omagit`. As specs dele (design, dados, segurança e o lado do omagit no contrato) estão lá em `specs/`, e `specs/05-island.md` aponta para este plano como fonte do contrato. Aqui fica só o que é da Island: o contrato, a implementação e os riscos de compatibilidade.

## Contexto

Hoje um widget de plugin na Island só abre o próprio popout: não existe forma de abrir a ilha. O usuário escolheu um contrato opcional, o **`bar.island`**, em vez de IPC. Um plugin que usa o contrato precisa continuar funcionando sem ele (Island antiga e barra original do Omarchy), caindo no próprio `PopupCard`.

## Como o omagit e a Island conversam

Existe uma API entre os dois, e é só uma: o objeto **`bar.island`**. A Island o coloca no `bar` que todo widget de plugin já recebe dela. Não há IPC, arquivo compartilhado nem import cruzado, e cada repositório continua independente.

| | Island (com `bar.island`) | Barra original do Omarchy (sem `bar.island`) |
|---|---|---|
| Na barra | mapa de 16 semanas + `N PRs`, verde do GitHub | o mesmo, nas cores do tema |
| Clique esquerdo | `bar.island.toggle(...)`: a ilha abre com o painel | `PopupCard` abaixo do widget com o mesmo painel, como o `dev.git` |
| Clique esquerdo de novo | fecha a ilha | fecha o cartão |
| Esc | fecha (a Island trata) | fecha (o `Panel` trata, R5) |
| Clique fora | fecha | fecha (`HyprlandFocusGrab` do `PopupCard`) |
| Clique direito | atualiza agora | atualiza agora |
| Cores do painel | `bar.island.palette` | `Commons.Color.popups` |

O plugin decide em tempo de execução: `bar && bar.island && bar.island.apiVersion >= 1`. A barra do Omarchy não sabe que a Island existe, e o omagit não depende da Island para funcionar.

---

## Frente 1 · Island (`island-omarchy`, branch `dev`), versão 0.12.0

### 1. Core: `src/core/island.ts` (TDD em `island.test.ts`, `FakeScheduler`)
- `'plugin'` entra no `Mode`. Por não ser transitório, `isFixedMode` já o trata como fixo, e foco exclusivo, Esc, clique fora e "evento automático não substitui modo fixo" vêm de graça.
- `SizeContext` ganha `pluginWidth?` e `pluginHeight?`. `getSize('plugin')` devolve:
  - `width = clamp(pluginWidth ?? 440, 240, MAX_ISLAND_WIDTH)`;
  - `height = clamp(pluginHeight ?? 120, 56, PLUGIN_MAX_HEIGHT)`, com o teto `PLUGIN_MAX_HEIGHT = 560`;
  - raio 24.
- Regra pura `pluginTrigger(mode, openOwnerId, ownerId)` → `'open' | 'swap' | 'close'`:
  - mesmo dono com `plugin` aberto: fecha;
  - outro dono: troca o conteúdo sem fechar;
  - senão: abre.
- Testes:
  - os clamps;
  - `isFixedMode('plugin')`;
  - as três saídas do `pluginTrigger`;
  - `openAutomatic` recusado com `plugin` aberto;
  - Esc fecha.

### 2. Host: `plugin/ui/PluginWidgetHost.qml`
- O estado da ilha fica no host, ao lado do `activePopout`: `islandOwner` (Item), `islandComponent` (Component) e `islandWidth`.
- `toggleIsland(owner, component, width)`:
  - o monitor sai de `owner.QsWindow.window.screen.name`, porque o host não guarda tela e é assim que o `FakePluginWidget` já descobre a dele;
  - aplica `pluginTrigger`;
  - fecha o popout aberto (`closePopout()`);
  - emite `islandRequested(screenName)` para o Bar abrir o modo.
- `closeIsland(owner)`: só fecha se `owner` é o dono atual.
- `unregisterInstance(item)`: se `item` é o `islandOwner`, fecha a ilha. Isso cobre a troca de ambiente e o hot-reload.

### 3. Fachada: `plugin/ui/PluginWidgetBar.qml`
`readonly property QtObject island` com:
- `apiVersion: 1`;
- `maxWidth: 660` (de `MAX_ISLAND_WIDTH`) e `maxHeight: 560`;
- `openOwner`;
- `toggle(owner, component, width)`, `open(...)`, `close(owner)`, delegados ao host;
- `palette`: `text` (`Tokens.text`), `muted` (`Tokens.neutral400`), `accent` (`Tokens.accent`), `surface` (`Tokens.islandBg`), `divider` (`Tokens.divider`) e `fontFamily` (`Tokens.fontFamily`).

O plugin detecta a ilha com `bar && bar.island && bar.island.apiVersion >= 1`.

### 4. Bar e ilha
- **`plugin/Bar.qml`:**
  - `onIslandRequested` chama `openFromBar(screen, "plugin")` se o modo não é `plugin`, ou `closeAll()` se o resultado é `close`;
  - no `syncIsland`, sair de `plugin` limpa o dono no host;
  - o `if (fixed) pluginHost.closePopout()` continua valendo;
  - `sizeContext` ganha `pluginWidth: pluginHost.islandWidth` e `pluginHeight: pluginContentHeight` (nova propriedade, medida como o `pomodoroListHeight`).
- **`plugin/ui/Island.qml`:** novo `Layer { layerId: "plugin" }` com um `Loader { sourceComponent: bar.pluginWidgets.islandComponent }`. A altura medida segue o padrão do `card` (:158–167): `onImplicitHeightChanged`/`onCompleted` escrevem `bar.pluginContentHeight`. Conteúdo maior que o teto rola num `Flickable` dentro da camada.

### 5. Fixture e smoke
- **`dev/FakePluginWidget.qml`:** ganha um modo que chama `bar.island.toggle(widget, fakePanel, 440)`, com um retângulo de altura fixa.
- **IPC `pluginWidget(action)` em `dev/shell.qml`:** ganha `island`.
- **`scripts/nested.sh`, após o passo do popout:**
  - `island` dá modo `plugin`, alvo no monitor do widget e foco exclusivo;
  - `island` de novo fecha;
  - abrir, depois `open quick`, troca o modo;
  - abrir, depois trocar de ambiente, fecha (o dono morreu);
  - abrir o popout do plugin com a ilha aberta fecha a ilha (`onPopoutOpened` já faz isso).

### 6. Docs
- **`specs/03-ilha.md`:** linha `plugin` na tabela de modos e tamanhos.
- **`specs/16-widgets.md`:** seção "Painel na ilha (`bar.island`)" com o contrato da v1 e as regras de abrir, trocar e fechar.
- **`CHANGELOG.md`:** entrada em `[Unreleased]`, em inglês.
- **Release 0.12.0:** segue o procedimento do `AGENTS.md`, só quando o usuário pedir.

---

## Mapa de riscos e mitigação

Probabilidade (P) e impacto (I): A = alto, M = médio, B = baixo.

### Contrato e integração na Island

| # | Risco | P/I | Mitigação | Prova |
|---|---|---|---|---|
| R1 | O `bar.island` vira API pública: mudar a v1 quebra plugins de terceiros. | M/A | `apiVersion`, detecção pelo plugin, mudanças só aditivas, contrato escrito na spec 16. Sem `bar.island`, o plugin cai no `PopupCard`. | O omagit roda na Island 0.11.x (sem a API) pelo caminho do cartão. |
| R2 | O `Component` do painel tem o contexto do widget que o criou. Se o widget morre com a ilha aberta (troca de ambiente, hot-reload), as ligações dão `TypeError`. | A/A | O host esvazia `islandComponent` e fecha a ilha antes de o dono ser destruído: o `PluginWidget` avisa no `Loader.onItemChanged` e na destruição. Também esvazia quando o catálogo muda de revisão. | Smoke: abrir a ilha → trocar de ambiente e 5 hot-reloads, sem `ERROR`/`TypeError` no log. |
| R3 | Laço de medida: a altura do conteúdo depende da altura da camada. | M/M | Mede só o `implicitHeight` do conteúdo, sem ligar à altura da camada. Clamp de 56–560 e `Flickable` acima disso. | Teste de clamp no core e captura no `make dev` com conteúdo de 800px. |
| R4 | Código de terceiro dentro da camada da ilha, no mesmo processo e sem sandbox: um erro no painel aparece no log da Island. | M/M | Já é o modelo dos widgets de plugin hoje (spec 16). O `Loader` fica ativo só com o modo aberto, e a spec 16 diz isso. | Smoke com fixture que lança erro: a ilha continua fechando com Esc. |
| R5 | **Esc fecha o painel do omagit nas duas barras.** Na Island, o painel e a Island poderiam disputar a tecla. Na barra do Omarchy, o `PopupCard` não trata o Esc. | M/M | Island: o Esc é sempre dela e fecha o modo `plugin`, como qualquer modo fixo; o painel do plugin não recebe teclado na v1. Omarchy: o `PopupCard` usa `HyprlandFocusGrab`, que manda o teclado ao cartão, e o `Panel` ganha `focus: true` + `Keys.onEscapePressed: root.close()`. | Smoke: Esc fecha o modo `plugin`. Sessão real: Esc fecha o cartão na barra do Omarchy. |
| R6 | Multi-monitor: `owner.QsWindow.window` pode ser nulo logo após criar o widget. | B/M | Sem janela, usa `targetFocusedScreen()`. | Teste manual com 2 monitores. A spec 02 já cobre o alvo. |
| R7 | O hot-reload de qualquer plugin recria o `Bar.qml`: editar o omagit fecha a ilha. | A/B | Comportamento do host, aceito. Fica registrado na spec 16. | — |

### Rollback
- **Island:** a mudança é aditiva, um commit por camada (core, host com fachada, camada, smoke, docs). Reverter tira o `bar.island`, e o omagit cai sozinho no `PopupCard`.

## Ordem

1. Core com TDD, host, fachada, camada, fixture com smoke e docs.
2. O omagit adota o caminho `bar.island` no `BarWidget` (no repositório dele).
3. Release 0.12.0, com o pedido do usuário.

## Verificação

- **Island:**
  - `make test` e `make lint` (qmllint `--max-warnings 0`);
  - `make smoke` com os passos novos da ilha;
  - `make dev` com captura do modo `plugin`.
- **Ponta a ponta:** na sessão real com a Island ativa e o omagit no ambiente, conferir:
  - o clique abre a ilha no monitor do widget e o clique de novo fecha;
  - Esc fecha;
  - abrir outro plugin troca o conteúdo;
  - trocar de ambiente fecha;
  - o clique direito atualiza;
  - a lista abre o PR no navegador.
