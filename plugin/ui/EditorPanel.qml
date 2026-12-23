pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

// Editor de ambientes (specs/17-editor-ambientes.md), o modo `editor` da
// ilha: padding 16px, cabeçalho com as abas Ambientes, Aparência, Clima e
// Ajustes e o "Concluir"; as linhas ficam na `EnvironmentsPage`, na
// `AppearancePage`, na `WeatherPage` e na `SettingsPage`. A ilha acompanha a
// altura da aba, e a aba rola quando não cabe na tela (`editorPanelHeight`).
Item {
  id: panel

  required property var bar
  property var dragProxy: null

  ColumnLayout {
    anchors.fill: parent
    anchors.margins: 16
    spacing: 14

    RowLayout {
      Layout.fillWidth: true
      spacing: 6

      Repeater {
        model: [{ id: "environments", label: I18n.tr("Environments") }, { id: "appearance", label: I18n.tr("Appearance") }, { id: "weather", label: I18n.tr("Weather") }, { id: "settings", label: I18n.tr("Settings") }]

        EditorTab {
          required property var modelData

          label: modelData.label
          active: panel.bar.editorPage === modelData.id
          onClicked: panel.bar.editorPage = modelData.id
        }
      }

      Item {
        Layout.fillWidth: true
      }

      TextButton {
        implicitHeight: 30
        label: I18n.tr("Done")
        primary: true
        // A ilha pode ter gradiente: sem fundo próprio o texto some.
        restingColor: Tokens.neutral900
        onClicked: panel.bar.closeAll()
      }
    }

    Flickable {
      Layout.fillWidth: true
      Layout.fillHeight: true
      contentWidth: width
      contentHeight: pages.implicitHeight
      clip: true
      boundsBehavior: Flickable.StopAtBounds
      flickableDirection: Flickable.VerticalFlick
      interactive: contentHeight > height
      onContentHeightChanged: panel.bar.editorPageHeight = contentHeight
      Component.onCompleted: panel.bar.editorPageHeight = contentHeight

      ColumnLayout {
        id: pages

        width: parent.width

        EnvironmentsPage {
          Layout.fillWidth: true
          visible: panel.bar.editorPage === "environments"
          bar: panel.bar
          dragProxy: panel.dragProxy
        }

        AppearancePage {
          Layout.fillWidth: true
          visible: panel.bar.editorPage === "appearance"
          bar: panel.bar
        }

        WeatherPage {
          Layout.fillWidth: true
          visible: panel.bar.editorPage === "weather"
          bar: panel.bar
        }

        SettingsPage {
          Layout.fillWidth: true
          visible: panel.bar.editorPage === "settings"
          bar: panel.bar
        }
      }
    }
  }
}
