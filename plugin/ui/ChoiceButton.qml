pragma ComponentBehavior: Bound

import QtQuick

// Opção dos grupos de escolha do v5 (escala, DNS, perfil de energia, abas de
// IA): `flex: 1`, raio 9, 12px. Ativa: seletor de vidro (spec 19 "Seletor"),
// texto `accent-100`. Inativa: transparente, anel `neutral-800`, `neutral-300`;
// hover de vidro neutro/`text`.
Rectangle {
  id: choice

  required property string label
  property string glyph: ""
  property int glyphSize: 14
  property bool active: false

  signal clicked

  implicitHeight: 30
  radius: 9
  color: "transparent"
  border.width: active ? 0 : 1
  border.color: Tokens.neutral800

  GlassSelector {
    shown: choice.active || pointer.containsMouse
    accented: choice.active
    radius: choice.radius
  }

  Row {
    anchors.centerIn: parent
    spacing: 7

    PhIcon {
      anchors.verticalCenter: parent.verticalCenter
      visible: choice.glyph !== ""
      glyph: choice.glyph || "info"
      size: choice.glyphSize
      color: text.color
    }

    IslandText {
      id: text

      anchors.verticalCenter: parent.verticalCenter
      text: choice.label
      px: 12
      font.weight: Tokens.weightBody
      color: choice.active ? Tokens.accent100 : pointer.containsMouse ? Tokens.text : Tokens.neutral300
    }
  }

  MouseArea {
    id: pointer

    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: choice.clicked()
  }
}
