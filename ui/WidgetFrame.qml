import QtQuick

// Moldura de widget (specs/16-widgets.md "Pílulas"): 22px, raio 11, padding
// 0 9px, hover com o seletor de vidro, mão só se o widget tiver clique.
Rectangle {
  id: frame

  property bool clickable: false
  default property alias content: row.data
  property alias spacing: row.spacing

  signal clicked

  implicitWidth: row.implicitWidth + 18
  implicitHeight: 22
  radius: 11
  color: "transparent"

  GlassSelector {
    shown: pointer.containsMouse && frame.clickable
    radius: frame.radius
  }

  Row {
    id: row

    anchors.verticalCenter: parent.verticalCenter
    x: 9
    spacing: 6
  }

  MouseArea {
    id: pointer

    anchors.fill: parent
    hoverEnabled: true
    enabled: frame.clickable
    cursorShape: frame.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: frame.clicked()
  }
}
