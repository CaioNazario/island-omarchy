pragma ComponentBehavior: Bound

import QtQuick

// Luz do vidro por cima do fundo (specs/19-aparencia.md "Vidro"), adaptada do
// `LiquidGlassLayer.qml` do omadock (MIT, thepathless @ 16e4253): brilho na
// borda, parede interna e, com `interactive`, um reflexo que segue o ponteiro.
// O shader não lê o que está atrás: o fosco é o blur do Hyprland.
Item {
  id: glaze

  // `SurfaceGlass` do core (`surfaceStyle.ts`); null enquanto o Loader sai.
  property var glass: null
  property real radius: 0
  property bool interactive: false

  property real pointerX: width * 0.5
  property real pointerY: height * 0.35
  property real pointerActive: watch.hovered ? 1 : 0

  Behavior on pointerX {
    enabled: watch.hovered
    NumberAnimation {
      duration: 150
      easing.type: Easing.OutCubic
    }
  }
  Behavior on pointerY {
    enabled: watch.hovered
    NumberAnimation {
      duration: 150
      easing.type: Easing.OutCubic
    }
  }
  Behavior on pointerActive {
    NumberAnimation {
      duration: 150
      easing.type: Easing.OutCubic
    }
  }

  HoverHandler {
    id: watch

    enabled: glaze.interactive
    blocking: false
    // Menos de 2px não move o reflexo: mouse de alta frequência reiniciaria a
    // animação a cada evento.
    onPointChanged: {
      if (!hovered) return;
      if (Math.abs(point.position.x - glaze.pointerX) >= 2) glaze.pointerX = point.position.x;
      if (Math.abs(point.position.y - glaze.pointerY) >= 2) glaze.pointerY = point.position.y;
    }
  }

  ShaderEffect {
    property real strength: glaze.glass ? glaze.glass.strength : 0
    property real refraction: glaze.glass ? glaze.glass.refraction : 0
    property real lightMode: glaze.glass && glaze.glass.light ? 1 : 0
    property real radius: glaze.radius
    // 1 é a barra colada na borda da tela do omadock; aqui tudo flutua.
    property real panelMode: 0
    property real pointerActive: glaze.pointerActive
    property size size: Qt.size(width, height)
    property point pointer: Qt.point(glaze.pointerX, glaze.pointerY)

    anchors.fill: parent
    fragmentShader: Qt.resolvedUrl("../shaders/liquidglass.frag.qsb")
  }
}
