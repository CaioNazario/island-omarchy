pragma ComponentBehavior: Bound

import QtQuick

// Botão da pílula direita (specs/02-barra.md): 22px de altura, raio 11,
// transparente, hover e aberto com o seletor de vidro (spec 19 "Seletor"). Botões de ícone têm 30px de largura.
Rectangle {
  id: button

  property bool active: false
  default property alias content: inner.data
  property int horizontalPadding: 0

  signal clicked

  implicitWidth: horizontalPadding > 0 ? inner.childrenRect.width + 2 * horizontalPadding : 30
  implicitHeight: 22
  radius: 11
  color: "transparent"

  GlassSelector {
    shown: pointer.containsMouse || button.active
    radius: button.radius
  }

  Item {
    id: inner

    anchors.fill: parent
    anchors.leftMargin: button.horizontalPadding
    anchors.rightMargin: button.horizontalPadding
  }

  MouseArea {
    id: pointer

    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: button.clicked()
  }
}
