pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../core/calendar.mjs" as CalendarCore

// Progresso do ano (specs/06-calendario.md "Progresso do ano"): ano · barra
// 3px · %. É sempre o ano de hoje, mesmo com outro mês na grade.
RowLayout {
  id: row

  required property var bar
  property real textPx: 10.5

  readonly property var progress: CalendarCore.yearProgress(new Date(bar.nowMs))

  spacing: 8

  IslandText {
    text: row.progress.year
    px: row.textPx
    font.weight: Tokens.weightBody
    color: Tokens.neutral500
  }

  Rectangle {
    Layout.fillWidth: true
    implicitHeight: 3
    radius: 1.5
    color: Tokens.neutral800

    Rectangle {
      width: parent.width * row.progress.fraction
      height: parent.height
      radius: 1.5
      color: Tokens.accent
    }
  }

  IslandText {
    text: row.progress.percent + "%"
    px: row.textPx
    font.weight: Tokens.weightBody
    color: Tokens.neutral300
  }
}
