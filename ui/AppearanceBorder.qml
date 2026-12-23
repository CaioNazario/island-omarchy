pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

// Seção Borda da aba Aparência (specs/19-aparencia.md "Seções"). No vidro ela
// some: o brilho da borda é do próprio material.
SettingsSection {
  id: section

  readonly property var look: Tokens.look

  signal changed(string key, var value)

  title: I18n.tr("Border")

  SwitchRow {
    Layout.fillWidth: true
    label: I18n.tr("Border")
    hint: I18n.tr("Thin outline around the pills and the island.")
    on: section.look.border
    onToggled: on => section.changed("border", on)
  }

  SliderRow {
    Layout.fillWidth: true
    visible: section.look.border
    label: I18n.tr("Width")
    from: 1
    to: 6
    unit: "px"
    value: section.look.borderWidth
    onMoved: value => section.changed("borderWidth", value)
  }

  SwitchRow {
    Layout.fillWidth: true
    visible: section.look.border
    label: I18n.tr("Automatic opacity")
    hint: I18n.tr("Subtle as in the design, and stronger when the background nearly fades.")
    on: section.look.borderOpacityAuto
    onToggled: on => section.changed("borderOpacityAuto", on)
  }

  SliderRow {
    Layout.fillWidth: true
    visible: section.look.border && !section.look.borderOpacityAuto
    label: I18n.tr("Border opacity")
    value: section.look.borderOpacity
    onMoved: value => section.changed("borderOpacity", value)
  }
}
