pragma ComponentBehavior: Bound

import QtQuick

// Botão de mudo do `mixer` (specs/08 "Modo `mixer`"): redondo, com o
// seletor de vidro (spec 19) no hover e no mudo, que tem ícone vermelho claro.
Rectangle {
  id: button

  required property string glyph
  property bool muted: false
  property color restingIconColor: Tokens.neutral400
  property int iconSize: 14

  signal clicked

  implicitWidth: 26
  implicitHeight: 26
  radius: width / 2
  color: "transparent"

  GlassSelector {
    shown: button.muted || pointer.containsMouse
    radius: button.radius
  }

  PhIcon {
    anchors.centerIn: parent
    glyph: button.glyph
    size: button.iconSize
    color: button.muted ? Tokens.powerOffText : pointer.containsMouse ? Tokens.text : button.restingIconColor
  }

  MouseArea {
    id: pointer

    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: button.clicked()
  }
}
