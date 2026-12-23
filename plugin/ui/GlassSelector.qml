pragma ComponentBehavior: Bound

import QtQuick

// Destaque do item selecionado ou sob o ponteiro (specs/19-aparencia.md
// "Seletor"): sempre de vidro, com qualquer estilo de fundo. Fica dentro do
// item, antes do conteúdo. `accented` é a escolha; sem ele, o destaque neutro.
Item {
  id: selector

  property bool shown: false
  property bool accented: false
  property real radius: height / 2

  anchors.fill: parent
  opacity: shown ? 1 : 0
  visible: opacity > 0

  Behavior on opacity {
    NumberAnimation {
      duration: 150
    }
  }

  Rectangle {
    anchors.fill: parent
    radius: selector.radius
    color: selector.accented ? Tokens.selectorAccentFill : Tokens.selectorFill
  }

  GlassLayer {
    anchors.fill: parent
    radius: selector.radius
    glass: Tokens.selectorGlass
  }
}
