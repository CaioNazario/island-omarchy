# 19 · Aparência (em andamento)

Origem: as opções de aparência do omadock (MIT, thepathless, @ `16492e5`): página _Appearance_, seção _Blur & Grain_ de _Motion & Effects_, `DockStyleLogic.qml`, `DockSurface.qml` e os shaders `gradient.frag`/`grain.frag`. Nada disto existe no design: o padrão de cada opção é o visual do design (spec 01 "Superfícies"), então quem não mexe não vê diferença.

Decisões (2026-10-28):

- O fundo "Tema" é o do tema da Island (spec 01 "Temas"). A paleta "Tema" do gradiente vem do `colors.toml` do tema do Omarchy (`~/.local/state/omarchy/current/theme/colors.toml`); sem ele, dos tons do realce da Island.
- Os cantos valem para as pílulas e para a ilha, compacta e aberta.
- Os controles ficam no editor de ambientes, na aba Aparência (spec 17).
- Ficam de fora as opções que só fazem sentido numa dock: divisores entre seções, seções separadas, indicadores e itens da dock.

## Cor

`src/core/color.ts`. O core não tem `Qt.color`: lê e escreve hex (`#RGB`, `#RRGGBB` e o `#AARRGGBB` do Qt), com canais de 0 a 1.

- **Contraste**: luminância relativa e razão de contraste da WCAG 2.
- **Claro ou escuro** (`isLight`): luma linear `0.2126 r + 0.7152 g + 0.0722 b` acima de 0.5, a regra do omadock.
- **Tinta sobre um fundo** (`blackOrWhiteOn`): `#141414` ou `#f2f2f2`, o que contrastar mais.
- **Matiz** (`hslOf`): em voltas de 0 a 1, e -1 para cinza, como o `hslHue` do Qt.

## Opções

`src/core/appearance.ts`. Ficam em `settings.json` `appearance` (spec 13). `sanitizeAppearance` devolve a chave ausente, de tipo errado ou fora da lista ao padrão, limita os números à faixa e arredonda ao passo do controle.

| Chave | Tipo e faixa | Padrão |
|---|---|---|
| `background` | bool | `true` |
| `fill` | `solid` \| `gradient` \| `glass` | `solid` |
| `color` | `theme` \| `none` \| `#rrggbb` | `theme` |
| `gradient` | `theme` ou id de paleta (abaixo) | `theme` |
| `gradientStrength` | 0–1, passo 0.01 | 0.6 |
| `opacityFromTheme` | bool | `true` |
| `opacity` | 0–1, passo 0.01 | 1 |
| `border` | bool | `true` |
| `borderWidth` | 1–6 px, passo 0.5 | 1 |
| `borderOpacityAuto` | bool | `true` |
| `borderOpacity` | 0–1, passo 0.01 | 0.05 |
| `shadow` | bool | `true` |
| `shadowStrength` | 0–1, passo 0.01 | 0.5 |
| `shape` | `default` \| `rounded` \| `square` \| `theme` | `default` |
| `cornerRadius` | 2–24 px, passo 1 | 12 |
| `grain` | 0–1, passo 0.01 | 0 |
| `blur` | bool | `false` |

- O padrão reproduz o design: o anel de 1px a 5% (`borderWidth` 1, `borderOpacity` 0.05), a sombra de 0.5 das pílulas (a ilha aberta usa 1.2×, os 0.6 do design) e os raios de `SIZES` (`shape` `default`).
- `color` com alfa (`#AARRGGBB`) volta a `theme`: a opacidade é uma opção à parte.
- Cores sólidas oferecidas, as do omadock, todas escuras: `#000000` `#181825` `#1e1e2e` `#0f172a` `#111827` `#062e24` `#1c1917` `#2c0b16` `#1e102d` `#334155`.

### Presets

| Preset | O que muda do padrão |
|---|---|
| Padrão | nada |
| Vidro | `fill` `glass` (seção "Vidro") |
| Aurora | o Glass clássico do omadock: gradiente Aurora a 0.55 e grão 0.18 |

`matchingPreset` diz qual preset a aparência atual é, ou vazio quando alguma opção foi ajustada à mão.

## Gradiente

`src/core/gradients.ts`. Tema, Aurora e Floresta têm 3 cores, que brilham nos cantos (omadock). As outras têm 5, em faixas que se fundem na ordem, da esquerda para a direita e levemente em arco (`gradient.frag`). As cores delas têm como referência os wallpapers abstratos do Rik Oostenbroek (núcleo quente, magenta e violeta, borda azul); nenhuma imagem dele entra no plugin.

| id | Nome | Cores |
|---|---|---|
| `theme` | Tema | do tema do Omarchy (abaixo) |
| `aurora` | Aurora | `#5dffb0` `#7fc4ff` `#c99cff` |
| `forest` | Floresta | `#2e8b57` `#a3c95a` `#1f6f5c` |
| `coral` | Coral | `#3ebbef` `#f05a09` `#f92e0d` `#fa3694` `#777af4` |
| `flare` | Clarão | `#f4680f` `#fc6684` `#fb64ce` `#bb64ed` `#0e49cb` |
| `neon` | Neon | `#351bc0` `#b13bea` `#e82cce` `#f55a53` `#ec9a4e` |
| `horizon` | Horizonte | `#ea3706` `#f36f09` `#f29318` `#6ba2e6` `#0b7be8` |
| `prism` | Prisma | `#0446c7` `#0392f0` `#71cfc3` `#c6c72a` `#f8a228` |
| `lagoon` | Lagoa | `#031678` `#0672d5` `#6ab4e7` `#74cab2` `#8fa303` |
| `orchid` | Orquídea | `#1d24c5` `#595df3` `#a191f4` `#e2ace1` `#f89c50` |
| `halo` | Halo | `#4958e5` `#ac84ef` `#eba884` `#9ec48d` `#80b6f2` |
| `dune` | Duna | `#5289d0` `#d0a3b7` `#d9925e` `#d97408` `#7d61cc` |

Paleta **Tema**:

1. Lê as linhas `nome = "#rrggbb"` do `colors.toml` do Omarchy. Um arquivo com mais de 256 KiB é ignorado inteiro.
2. Começa pelo `accent` do tema.
3. Percorre `magenta`, `blue`, `cyan`, `red`, `green`, `orange` e `yellow`, nessa ordem, e junta cada cor cujo matiz fique a pelo menos 0.07 de volta (~25°) de todas as já escolhidas, até ter 3.
4. Se faltar, completa com o acento.
5. Sem o arquivo, ou sem `accent` nele: `accent-300`, `accent-500` e `accent-700` da Island.

Um id desconhecido no `settings.json`, inclusive o de uma paleta que saiu (`sunset`, `ocean`, `rose`, `lavender`, `ember`, `citrus`, `mono`), usa a paleta Tema.

Leitura (`OmarchyThemeColors.qml`): `~/.local/state/omarchy/current/theme/colors.toml`, no caminho fixo que o `omarchy-theme-set` usa. Na troca de tema, o `omarchy-theme-set` apaga o diretório do tema e põe o novo no lugar (`rm -rf` + `mv`), o que mataria um watch no `colors.toml`. Por isso a Island vigia o `current/theme.name`, regravado no mesmo arquivo depois do `mv`, e relê as cores quando ele muda.

## Superfície

`src/core/surfaceStyle.ts` calcula o estilo de cada superfície (pílula ou ilha) a partir das opções, do fundo do tema (`lane` ou `island`), da paleta e do blur do sistema. O QML só pinta.

- **Blur** ativo só com `blur` (ou `fill` `glass`), `decoration:blur:enabled` do Hyprland e fundo ligado.
- **Opacidade**: a do tema é 1 sem blur e 0.82 com blur (o `bg` 82% do design). Desligando "do tema", vale `opacity`.
- **Fundo**: cor do tema ou a escolhida, com a opacidade. "Nenhuma" é preto 25% fixo. Fundo desligado: transparente, sem acabamento nem sombra.
- **Acabamento** (brilho e halo do design): só com fundo ligado e cor diferente de "Nenhuma".
- **Borda**: branca, de `borderWidth`. Automática: 0.05 (o anel do design), ou 0.48 quando o fundo quase some (desligado, "Nenhuma" ou opacidade abaixo de 0.25). Manual: `borderOpacity`.
- **Grão**: `grain`; sem fundo, nenhum.
- **Sombra**: `shadowStrength`; na ilha aberta, 1.2× (até 1). Desligada ou sem fundo, 0.
- **Gradiente**: o retângulo de fundo fica transparente e o shader pinta a base (a cor do fundo com a opacidade) e as cores por cima. A força é limitada para os textos continuarem legíveis (`cappedStrength`): a maior força, até a pedida, em que cada tinta atinge o contraste mínimo sobre o fundo médio (o tema misturado à média das 3 cores com 75% da força, como o omadock estima).
  - Em todas as superfícies: `text` a 4.5:1 e os rótulos `neutral-500` (`#9397ab`, widget de hardware e rótulos dos painéis) a 3:1. Fica entre 0.39 (Aurora) e 0.65 (Brasa). Só com o texto, as pílulas aceitariam a Aurora até 0.63, mas os rótulos do hardware sumiam sobre o verde.

  - Paleta de 5 cores (`readableStop`): cada faixa cobre um trecho inteiro, então a força fica a pedida e cada cor desce de luminosidade, com matiz e saturação iguais, até as mesmas tintas lerem sobre ela, com os mesmos 75%.

### Render

O gradiente é o `SurfaceGradient` (o shader), carregado por um `Loader` só quando a superfície tem gradiente, sobre o retângulo de fundo (que fica transparente) e sob o brilho e o halo. A força anima em 300ms.

O grão é o `SurfaceGrain` (`grain.frag`), também num `Loader`, ativo só com grão acima de 0, sobre o fundo e o gradiente e sob o brilho e o halo: pontos cinza estáticos, um por pixel lógico, cada um com alfa aleatório até 0.27 × `grain`, interpolados entre vizinhos.

O fundo, o gradiente, o grão, o brilho e o halo entram sem raio próprio num `RoundClip`, que recorta tudo uma vez só com `roundclip.frag`: a curva suaviza em 1.4 pixel da tela, em qualquer escala de monitor e zoom. O `ClippingRectangle` do Quickshell serrilhava os cantos em escala fracionada, e arredondar também no shader endurecia a borda.

O `Tokens.qml` calcula `pillStyle` e `islandStyle` com `surfaceStyle`. A `SoftSurface` escolhe o seu e pinta o fundo com `fill`, e o brilho e o halo só com `finish`. O 1px de brilho no topo (`inset 0 1px 0`) fica por cima do fundo e só aparece quando ele é opaco.

## Vidro

O Liquid Glass do omadock (MIT, @ `16e4253`), com os valores da dock do usuário. Duas partes:

- **Película**: o fundo com 0.45 de opacidade na barra (a da dock daria 0.23, `0.77 × (0.12 + 0.52 × 0.34)`, mas o texto pequeno sumia sobre wallpaper claro; pelo mesmo motivo os cinzas da barra ficam mais claros no vidro, `Tokens.bar*`) e 0.63 na ilha aberta e no banner (`0.54 + 0.26 × 0.34`, a dos popups dela, porque ali há texto corrido); a troca anima em 300ms. Com "Opacidade do tema" desligada, vale `opacity` nos dois. Cor quase preta (canais abaixo de 0.04) vira `#141822`.
- **Luz** (`GlassLayer`, `liquidglass.frag`): brilho de ~1.3px na borda, mais forte no canto superior esquerdo e com contrarreflexo no inferior direito, parede interna com leve prisma nos cantos e um reflexo que segue o ponteiro. Força 0.9, refração 0.72. A luz de dentro (faixa do topo, parede interna e mancha do ponteiro) fica em 30% da do omadock (`INNER_LIGHT`): nas pílulas baixas ela virava um esfumado branco (pedido do usuário). A linha da borda tem brilho mínimo de 0.5 em toda a volta (`RIM_FLOOR`): na do omadock ela quase some nas pontas da pílula, e o corte do blur aparecia como uma linha reta. O shader não lê o que está atrás: não há distorção do fundo.

A película recua 1px (`Tokens.glassInset`), para baixo da linha de luz, e o blur 2px (`Tokens.blurInset`), para depois dela: o compositor recorta o blur em pixels inteiros, sem suavizar, e sob a linha os degraus viravam riscos nas pontas. O contorno escuro do shader do omadock só vale no vidro claro.

O `hypr/island.lua` põe `xray` na camada `island`: o blur usa só o wallpaper. Sem isso ele puxava para dentro da barra a sombra da janela logo abaixo, um esfumaçado escuro. Em troca, as janelas atrás da ilha aberta não aparecem no vidro. O `ignore_alpha` do omadock (o desenho como máscara do blur) foi testado no lugar da região: serrilha mais e desfoca também a sombra da ilha.

O vidro liga o blur sozinho e dispensa o acabamento do design (brilho e halo) e a borda. Sem o blur do Hyprland, o fundo volta a opaco e só a luz fica.

### Seletor

O destaque de um item selecionado ou sob o ponteiro é o `GlassSelector`, de vidro **em qualquer estilo de fundo**: película de 9% do `text` (destaque neutro) ou 22% do realce (a escolha), com a mesma luz, em fade de 150ms. Usam: botões e widgets da barra, botão de ambiente, `ChoiceButton`, abas do editor e de ambiente, ícones do ambiente, `SegmentedSwitch`, segmentado do Pomodoro, listas de Wi‑Fi e Bluetooth, notificações, controles de música, mês do calendário, dia de hoje e botão Mês/Semana, mixer, `SmallButton` (a engrenagem da ilha entre eles), mudo, ícone de volume, busca de cidade, criar/excluir ambiente e o widget selecionado na edição. Dentro da ilha não há blur próprio: o compositor só borra o que está atrás da janela.

## Banner

O banner de notificação (spec 04) usa o `islandStyle`: cor e opacidade do fundo, gradiente, grão e a forma dos cantos sobre o raio 22 do design. Não tem o brilho, o halo nem a sombra, como no design. O anel é o `neutral-800` do design enquanto a opacidade da borda está em automático; com ela manual, a cor das outras superfícies. A largura é a da borda, e com a borda desligada não há anel. A região de blur dele usa o mesmo raio.

## Blur

Do compositor, pelo protocolo `ext-background-effect-v1` (specs/14-spikes.md, S9):

- Com o blur ativo (`surfaceStyle.blur`), a camada `island` de cada monitor ganha `BackgroundEffect.blurRegion` com um `Region` por superfície: as duas pílulas (raio 13), a ilha (o raio animado da `SoftSurface`, `Island.surfaceRadius`) e o banner quando visível (raio 22). Desligado, a região é `null`.
- A força é a do `decoration:blur:size` do Hyprland. A Island não muda esse valor, que vale para todas as janelas.
- `HyprOptionsSource` lê `decoration:blur:enabled` (`hyprctl getoption … -j`, `parseBoolOption` em `hyprOptions.ts`) ao subir e a cada `configreloaded`. Com ele desligado, o blur não fica ativo e a opacidade do tema volta a 1: um fundo de 82% sem blur deixaria a tela legível por trás.

## Cantos

`src/core/shapes.ts` (`shapedRadius`), por superfície: o raio do design daquela superfície e modo (`pillRadius` 13; na ilha, `displayRadius` de `SIZES`) e a altura dela.

| `shape` | Raio |
|---|---|
| `default` (Padrão) | o do design |
| `rounded` (Arredondado) | `cornerRadius`, entre 2 e meia altura − 4 (numa pílula de 26px, até 9) |
| `square` (Quadrado) | 0 |
| `theme` (Tema) | o `decoration:rounding` do Hyprland, até meia altura; sem o valor, o do design |

`Tokens.radiusFor(design, altura)` aplica a forma escolhida: nas pílulas (`Pill.surfaceRadius`, que também vai para o anel e o brilho do editor) e na ilha, compacta e aberta, sobre o `displayRadius` de cada modo. A animação de raio da ilha continua a mesma (460ms). As regiões de blur usam os mesmos raios.

O `HyprOptionsSource` lê o `decoration:rounding` (`parseIntOption`: inteiro não negativo, ou -1) junto com o blur, ao subir e a cada `configreloaded`, e o `Bar.qml` liga o valor a `Tokens.hyprRounding`.

## Shaders

`plugin/shaders/gradient.frag`, `grain.frag` e `liquidglass.frag`, do omadock (MIT; specs/14-spikes.md, S10), com os `.qsb` commitados ao lado. O `make lint` roda `scripts/shaders-in-sync.sh`, que recompila cada `.frag` com o `qsb` (`--glsl "100 es,120,150" --hlsl 50 --msl 12`) e falha se o binário commitado for diferente. Na CI o `qt6-shadertools` é instalado e `REQUIRE_QSB=1` faz a falta do `qsb` falhar em vez de pular. Depois de editar um `.frag`: `scripts/shaders-in-sync.sh --write`.

## Persistência

O `Service.qml` lê `settings.json` `appearance` com `sanitizeAppearance` a cada mudança do arquivo e entrega o resultado à barra, que o liga ao `Tokens.appearance`. Uma troca pela UI (`setAppearanceOption`, `withAppearanceOption` no core) grava o objeto inteiro já saneado; um valor inválido não muda nada. Aplicar um preset (`applyAppearancePreset`) grava o preset inteiro. O `make smoke` semeia uma aparência com uma opção inválida e confere o que a barra recebe.

## Aba Aparência

### Peças

- **Seção** (`SettingsSection`): cartão `neutral-900`, raio 12, padding 12, rótulo de painel (11px maiúsculo `neutral-500`) e linhas com gap 10px.
- **Linha** (`SettingRow`): rótulo 12.5px/500 e, embaixo, dica opcional 11px `neutral-500`; controle à direita. Variantes:
  - `SwitchRow`: `ToggleSwitch`.
  - `SliderRow`: `IslandSlider` de 150px + valor 12px `neutral-300` (porcentagem ou `px`). O slider vai de 0 a 100, e a linha converte para a faixa da opção.
  - `ChoiceRow`: `ChoiceButton` de 88px.
  - `SliderRow` e `ChoiceRow` com dica põem o controle embaixo, na largura toda (`stacked`): ao lado, a dica ficava espremida na meia coluna. Quatro opções vão em grade 2×2.
- **Cor** (`ColorSwatch`): círculo de 24px, anel `neutral-700` (hover `neutral-400`); escolhida, anel de 2px `accent`.
- **Paleta** (`GradientTile`): faixa 64×30, raio 8, com as cores em passos iguais, e o nome 11px embaixo. Escolhida: anel de 2px e nome `accent`.

### Seções

Aba Aparência do editor (`AppearancePage`), em duas colunas com gap 14px. Uma linha só aparece quando faz sentido, sem ficar desabilitada.

Coluna da esquerda: Tema, Fundo e Sombra. Da direita: Tamanho, Estilo, Forma, Borda e Efeitos.

**Tamanho**

| Linha | Controle | Visível se |
|---|---|---|
| Tamanho da barra — "Aumenta ou reduz a barra, a ilha e os painéis. Automático escolhe pelo tamanho de cada monitor." | Automático · Pequena · Média · Grande, embaixo do rótulo (quatro opções não cabem ao lado dele) | sempre |

Grava `barSize` (spec 13), fora de `appearance`: o preset Padrão não mexe no tamanho. O zoom e a regra do Automático estão na spec 02 "Tamanho".

**Estilo**

| Linha | Controle | Visível se |
|---|---|---|
| Estilo — "Padrão desfaz todos os ajustes. Vidro: transparente, com luz nas bordas. Aurora: gradiente com grão." | Padrão · Vidro · Aurora (os presets); fica marcado o igual à aparência atual (`matchingPreset`), e nenhum depois de um ajuste | sempre |

Escolher um preset grava o preset inteiro (`applyAppearancePreset`).

**Tema**

As linhas Tema (Padrão · Alto contraste) e Realce (Roxo · Branco) da spec 17, que saíram da aba Ambientes. Valem para a barra inteira e gravam `theme` e `accent` (spec 13), fora de `appearance`.

**Fundo**

| Linha | Controle | Visível se |
|---|---|---|
| Fundo — "Desligado, sobram só os ícones e o texto." | switch | sempre |
| Preenchimento — "Uma cor, cores que se misturam, ou vidro que borra o que está atrás." | Sólido · Gradiente · Vidro | fundo ligado |
| Cor — "A do tema, nenhuma ou uma cor fixa." | Tema · Nenhuma, e as 10 cores sólidas embaixo | fundo ligado, sólido ou vidro |
| Paleta — "A Tema vem do acento e das cores do tema do Omarchy." | as 12 paletas (`GradientTile`), Tema primeiro, com as cores que ela tem agora | fundo ligado, gradiente |
| Força — "Quanto as cores cobrem o fundo. Cede o necessário para os textos continuarem legíveis." | slider 0–100% | fundo ligado, gradiente |
| Opacidade do tema — "Opaca, 82% com o blur ligado, ou a película clara do vidro." | switch | fundo ligado e cor diferente de Nenhuma |
| Opacidade | slider 0–100% | idem, com "Opacidade do tema" desligada |

**Forma**

| Linha | Controle | Visível se |
|---|---|---|
| Cantos — "Padrão são os do design; Tema segue o arredondamento das janelas do Hyprland." | Padrão · Arredondado · Quadrado · Tema, numa linha própria embaixo do rótulo | sempre |
| Raio — "Nas pílulas, até 9px: mais que isso já é uma pílula." | slider 2–24 px | Arredondado |

**Sombra**

| Linha | Controle | Visível se |
|---|---|---|
| Sombra — "Embaixo das pílulas e da ilha. Sem fundo, não há sombra." | switch | sempre |
| Força — "Na ilha aberta, 1.2× esta força." | slider 0–100% | sombra ligada |

A `SurfaceShadow` usa o alfa de `shadow` no `SOFT_OUT` e o de `shadowExpanded` no `--isl-drop`; com alfa 0, a sombra não é desenhada.

**Borda** (some no vidro)

| Linha | Controle | Visível se |
|---|---|---|
| Borda — "Contorno fino em volta das pílulas e da ilha." | switch | sempre |
| Largura | slider 1–6 px | borda ligada |
| Opacidade automática — "Discreta como no design, e mais forte quando o fundo quase some." | switch | borda ligada |
| Opacidade da borda | slider 0–100% | borda ligada, automática desligada |

A borda fica por dentro da superfície (um `Rectangle` com `border` sobre o fundo), então não muda o tamanho de nada.

**Efeitos**

| Linha | Controle | Visível se |
|---|---|---|
| Blur — "Vidro fosco atrás da barra. A força é a do blur do Hyprland." (sem o blur do sistema: "O blur do Hyprland está desligado (decoration:blur:enabled): não tem efeito.") | switch | fundo ligado, sem vidro |
| Grão — "Granulado de filme sobre o fundo, sólido, translúcido ou com blur." | slider 0–100% | fundo ligado |

## Critérios de aceite

- [x] Com o `settings.json` sem a chave de aparência, a barra fica igual à de antes (comparação de capturas no aninhado: só o relógio e os números de hardware mudam).
- [x] O `make smoke` aplica o Vidro com cantos quadrados e blur e passa pelos hot-reloads sem erro no log.
- [x] Editar `appearance` no arquivo vale na hora, e um valor inválido volta ao padrão.
- [x] Com o blur ligado, o que está atrás das pílulas e da ilha fica borrado, e a sombra não.
- [x] Desligar o blur na config do Hyprland e recarregar deixa o fundo opaco de novo.
