pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../core/barPointer.mjs" as BarPointerCore

// Clique fora (specs/02-barra.md "Clique fora"). O `hypr/island.lua` só avisa
// que houve um clique enquanto `watching`, e sem coordenadas: o socket de
// eventos do Hyprland é lido por qualquer programa da sessão. A posição vem do
// `hyprctl cursorpos`, só para a Island.
Scope {
  id: source

  // Há algo da Island aberto que um clique fora fecha.
  required property bool watching
  property var sent: null

  // Resposta do `hyprctl cursorpos` no clique.
  signal pressed(string cursor)

  function sync() {
    if (gate.running || sent === watching) return;
    sent = watching;
    gate.command = ["hyprctl", "eval", `_G.island_watch_clicks = ${watching}`];
    gate.running = true;
  }

  onWatchingChanged: sync()
  Component.onCompleted: sync()

  Connections {
    target: Hyprland
    function onRawEvent(event) {
      // O reload zera o estado do Lua.
      if (event.name === "configreloaded") {
        source.sent = null;
        source.sync();
      } else if (source.watching && event.name === "custom" && BarPointerCore.isPressEvent(event.data)) {
        cursor.running = true;
      }
    }
  }

  Process {
    id: gate

    // Mudou durante o envio: manda o valor atual.
    onExited: source.sync()
  }

  Process {
    id: cursor

    command: ["hyprctl", "cursorpos"]
    stdout: StdioCollector {
      onStreamFinished: source.pressed(text)
    }
  }
}
