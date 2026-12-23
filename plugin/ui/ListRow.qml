pragma ComponentBehavior: Bound

import QtQuick

// Linha das listas de `wifi` e `bt`: raio 10, padding 0 8px, seletor
// de vidro (spec 19) com o realce quando ativa, neutro no hover das outras.
Rectangle {
  id: row

  property bool active: false
  default property alias content: inner.data

  signal clicked

  radius: 10
  color: "transparent"

  GlassSelector {
    shown: row.active || pointer.containsMouse
    accented: row.active
    radius: row.radius
  }

  Item {
    id: inner

    anchors.fill: parent
    anchors.leftMargin: 8
    anchors.rightMargin: 8
  }

  MouseArea {
    id: pointer

    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: row.clicked()
  }
}
