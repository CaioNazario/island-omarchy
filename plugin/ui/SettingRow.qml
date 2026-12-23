pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

// Linha da aba Aparência do editor (specs/19-aparencia.md "Aba Aparência"):
// rótulo 12.5px/500 com dica opcional 11px `neutral-500` embaixo, controle à
// direita, ou embaixo na largura toda com `stacked`. `SwitchRow`, `SliderRow` e `ChoiceRow` põem o controle no `slot`.
GridLayout {
  id: row

  required property string label
  property string hint: ""
  property bool stacked: false
  default property alias control: slot.data

  columns: stacked ? 1 : 2
  columnSpacing: 12
  rowSpacing: 8

  ColumnLayout {
    Layout.fillWidth: true
    spacing: 2

    IslandText {
      Layout.fillWidth: true
      text: row.label
      px: 12.5
    }

    IslandText {
      Layout.fillWidth: true
      visible: row.hint !== ""
      text: row.hint
      px: 11
      font.weight: Tokens.weightBody
      color: Tokens.neutral500
      wrapMode: Text.WordWrap
    }
  }

  RowLayout {
    id: slot

    Layout.fillWidth: row.stacked
    Layout.alignment: Qt.AlignVCenter
    spacing: 6
  }
}
