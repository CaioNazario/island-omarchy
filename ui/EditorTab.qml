pragma ComponentBehavior: Bound

import QtQuick

// Aba do cabeçalho do editor (specs/17-editor-ambientes.md "Abas"), no estilo
// das abas de ambiente: 30px, raio 15, padding 0 14px, 13px. Ativa
// no seletor de vidro (spec 19), texto `accent-100`; inativa
// `neutral-900`, texto `neutral-300`, hover `neutral-800`.
Rectangle {
  id: tab

  required property string label
  property bool active: false

  signal clicked

  implicitWidth: caption.implicitWidth + 28
  implicitHeight: 30
  radius: 15
  color: active ? "transparent" : pointer.containsMouse ? Tokens.neutral800 : Tokens.neutral900

  GlassSelector {
    shown: tab.active
    accented: true
    radius: tab.radius
  }

  IslandText {
    id: caption

    anchors.centerIn: parent
    text: tab.label
    color: tab.active ? Tokens.accent100 : Tokens.neutral300
  }

  MouseArea {
    id: pointer

    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: tab.clicked()
  }
}
