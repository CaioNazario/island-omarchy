pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

// `SettingRow` com um grupo de `ChoiceButton`. `options`: `[{id, label}]`.
SettingRow {
  id: row

  property var options: []
  property string current: ""

  // A dica não cabe ao lado dos botões na meia coluna.
  stacked: hint !== ""

  signal chosen(string id)

  Repeater {
    model: row.options

    ChoiceButton {
      required property var modelData

      Layout.fillWidth: row.stacked
      Layout.preferredWidth: 88
      label: modelData.label
      active: row.current === modelData.id
      onClicked: row.chosen(modelData.id)
    }
  }
}
