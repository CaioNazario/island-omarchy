pragma Singleton

import QtQuick
import "../core/themes.mjs" as ThemeCore
import "../core/appearance.mjs" as AppearanceCore
import "../core/gradients.mjs" as GradientCore
import "../core/surfaceStyle.mjs" as SurfaceCore
import "../core/shapes.mjs" as ShapeCore
import "../core/barZoom.mjs" as BarZoomCore
import "../core/pomodoroWallpapers.mjs" as PomodoroTheme

// Tokens Nocturne (design/tokens.css, bloco `:root`) e as cores que o design
// calcula em oklch()/color-mix(), já convertidas. specs/01-design-tokens.md
// documenta a origem de cada valor; nenhuma cor da UI fica fora daqui. As
// cores base, os neutros, o acento e as superfícies vêm do tema escolhido
// (`themes.ts`); o Bar.qml liga `theme` e `accentName` às preferências do
// `settings.json`.
QtObject {
  property string theme: "Nocturne"
  // Cor de realce (spec 01 "Realce"): `accent` já é a cor, daí o nome.
  property string accentName: "Roxo"
  readonly property var palette: ThemeCore.themeColors(theme, accentName)
  // Opções de aparência (specs/19-aparencia.md), ligadas pelo Bar.qml ao
  // `settings.json`. O padrão é o visual do design.
  property var appearance: AppearanceCore.DEFAULT_APPEARANCE
  // A `Binding` do Bar.qml pode entregar `null` enquanto o serviço sobe.
  readonly property var look: appearance || AppearanceCore.DEFAULT_APPEARANCE
  // Cores nomeadas do `colors.toml` do tema do Omarchy (spec 19 "Gradiente");
  // vazio sem o arquivo.
  property var omarchyColors: ({})
  // `decoration:blur:enabled` do Hyprland (spec 14, S9).
  property bool blurAvailable: false
  // `decoration:rounding` do Hyprland, para os cantos Tema; -1 sem o valor.
  property int hyprRounding: -1
  // Sem paleta do Omarchy, os tons do realce: `accent-300/500/700`.
  readonly property var gradientColors: GradientCore.gradientColors(look.gradient, omarchyColors, [palette.accents[2], palette.accents[4], palette.accents[6]])
  // Estilo de cada superfície (spec 19 "Superfície"). O gradiente cede para
  // o texto e para os rótulos `neutral-500` (widget de hardware, rótulos
  // dos painéis) continuarem legíveis.
  readonly property var pillStyle: surfaceStyleFor(palette.lane)
  readonly property var islandStyle: surfaceStyleFor(palette.island)

  // Raio de uma superfície com a forma escolhida (spec 19 "Cantos"): `design`
  // é o raio do design dela, `height` a altura.
  function radiusFor(design, height) {
    return ShapeCore.shapedRadius(look.shape, { design: design, height: height }, look.cornerRadius, hyprRounding);
  }

  // Tamanho da barra (spec 02 "Tamanho"), ligado pelo Bar.qml ao
  // `settings.json` (já validado). Vale por monitor: Automático depende do
  // tamanho dele.
  property string barSize: "auto"

  // Zoom da UI num monitor de `width`×`height` lógicos. Os componentes usam
  // as medidas do design; a `ScreenBar` aplica o zoom num `scale` só.
  function zoomFor(width, height) {
    return BarZoomCore.barZoom(barSize, { width: width, height: height });
  }

  function surfaceStyleFor(base) {
    const inks = [{ color: palette.text, min: 4.5 }, { color: palette.neutrals[4], min: 3 }];
    return SurfaceCore.surfaceStyle({ look: look, base: base, gradientColors: gradientColors, inks: inks, blurAvailable: blurAvailable });
  }

  readonly property color bg: palette.bg
  readonly property color surface: palette.surface
  readonly property color text: palette.text
  // Fundos das pílulas, da ilha e do editor (`--isl-lane`, `--isl-surface`,
  // `--isl-panel` do design).
  readonly property color laneBg: palette.lane
  readonly property color islandBg: palette.island
  readonly property color panelBg: palette.panel
  // Botões redondos da linha de controles (`Tile`, `RoundButton`): cada tema
  // garante o contraste (themes.ts).
  readonly property color tileOn: palette.tileOn
  readonly property color tileOnIcon: palette.tileOnIcon
  readonly property color tileOff: palette.tileOff
  readonly property color tileOffIcon: palette.tileOffIcon

  readonly property color neutral100: palette.neutrals[0]
  readonly property color neutral200: palette.neutrals[1]
  readonly property color neutral300: palette.neutrals[2]
  readonly property color neutral400: palette.neutrals[3]
  readonly property color neutral500: palette.neutrals[4]
  readonly property color neutral600: palette.neutrals[5]
  readonly property color neutral700: palette.neutrals[6]
  readonly property color neutral800: palette.neutrals[7]
  readonly property color neutral900: palette.neutrals[8]

  // `acRamp(289, 1)` de design/logic.js no Roxo: a escala que o
  // design calcula ao carregar, não os valores fixos do tokens.css.
  readonly property color accent100: palette.accents[0]
  readonly property color accent200: palette.accents[1]
  readonly property color accent300: palette.accents[2]
  readonly property color accent400: palette.accents[3]
  readonly property color accent500: palette.accents[4]
  readonly property color accent600: palette.accents[5]
  readonly property color accent700: palette.accents[6]
  readonly property color accent800: palette.accents[7]
  readonly property color accent900: palette.accents[8]
  readonly property color accent: palette.accent

  readonly property color alertRed: "#f75d59" // oklch(0.68 0.19 25): IA ≥90%, TEMP ≥70°
  readonly property color alertText: "#fd736d" // oklch(0.72 0.17 25)
  readonly property color batteryRed: "#c62f2f"
  readonly property color batteryGreen: "#2e9e4f"
  readonly property color batterySaver: "#e0b122"
  readonly property color batteryInk: "#000000"
  readonly property color powerOpenBg: "#932b2a" // oklch(0.45 0.14 25)
  readonly property color powerOffText: "#ff958d" // oklch(0.78 0.13 25)
  readonly property color recordOnBg: "#d73337" // oklch(0.58 0.2 25)
  readonly property color passwordErrorBorder: "#bd413f" // oklch(0.55 0.16 25)

  // Acentos do Pomodoro (specs/20 "Cores"): âmbar no foco, teal na pausa, com o
  // texto escuro do protótipo por cima. Não seguem o realce da Island: a
  // troca de cor é o que diz em que etapa o ciclo está.
  readonly property color pomodoroFocus: PomodoroTheme.POMODORO_ACCENTS.focus
  readonly property color pomodoroBreak: PomodoroTheme.POMODORO_ACCENTS.break
  readonly property color pomodoroOnAccent: "#100b05"
  readonly property color pomodoroBreakBase: "#050506"

  // Seletor de vidro (spec 19 "Seletor"): película clara sobre a superfície,
  // ou do realce quando o item é a escolha.
  readonly property var selectorGlass: SurfaceCore.LIQUID_GLASS
  // Recuos do vidro (spec 19 "Vidro"): a película começa sob a linha de luz, e
  // o blur, depois dela. O compositor recorta o blur sem suavizar: na borda, os
  // degraus viravam riscos nas pontas das pílulas.
  readonly property int glassInset: pillStyle.glass ? 1 : 0
  readonly property int blurInset: pillStyle.glass ? 2 : 0
  // Tons apagados da barra. No vidro o fundo pode ser claro, e os cinzas do
  // design somem nele (spec 19 "Vidro").
  readonly property bool barGlass: pillStyle.glass !== null
  readonly property color barLabel: barGlass ? neutral100 : neutral500
  readonly property color barMuted: barGlass ? neutral100 : neutral400
  readonly property color barIcon: barGlass ? neutral100 : neutral300
  readonly property color barFaint: barGlass ? Qt.alpha(text, 0.5) : neutral600
  readonly property color barDot: barGlass ? Qt.alpha(text, 0.5) : neutral700
  readonly property color selectorFill: Qt.alpha(text, 0.09)
  readonly property color selectorAccentFill: Qt.alpha(accent, 0.22)

  readonly property color volumeThumbGlow: Qt.alpha(accent, 0.60)
  readonly property color btnPrimaryHover: Qt.alpha(accent, 0.12)
  readonly property color btnPrimaryActive: Qt.alpha(accent, 0.22)
  readonly property color btnGhostHover: Qt.alpha(accent, 0.10)
  readonly property color btnGhostActive: Qt.alpha(accent, 0.18)
  readonly property color editorTargetGlow: Qt.alpha(accent, 0.22)
  readonly property color divider: Qt.alpha(text, 0.16)
  readonly property color dividerFadeEnd: Qt.alpha(neutral800, 0)

  readonly property string fontFamily: "Inter"
  readonly property int weightLabel: Font.Medium
  readonly property int weightBody: Font.Normal

  readonly property int barHeight: 26
  readonly property int barTopMargin: 2
  // 2px de margem + 26px de barra (specs/02-barra.md "Espaço reservado"),
  // antes do zoom do monitor.
  readonly property int barReserved: barTopMargin + barHeight
  readonly property int sideMargin: 12
  readonly property int pillGap: 6
  readonly property int pillRadius: 13
  readonly property int pillPaddingH: 6

  // Mola da ilha `cubic-bezier(.3,1.2,.4,1)` .46s. O par final (1,1) fecha a
  // curva no formato de `Easing.BezierSpline`.
  readonly property int springMs: 460
  readonly property var springCurve: [0.3, 1.2, 0.4, 1, 1, 1]
  // Cartões `cubic-bezier(.3,1.15,.4,1)` .4s.
  readonly property int cardMs: 400
  readonly property var cardCurve: [0.3, 1.15, 0.4, 1, 1, 1]
  readonly property int chromeMs: 300
  readonly property int fadeMs: 220
  readonly property int fadeDelayMs: 80
  readonly property int scaleMs: 300
  readonly property real hiddenScale: 0.94
}
