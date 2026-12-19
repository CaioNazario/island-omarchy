pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../core/barPointer.mjs" as BarPointerCore

// Barra de um monitor (specs/02-barra.md). Duas superfícies: uma faixa
// invisível que reserva os 28px do topo (vezes o zoom), e uma camada transparente de tela
// cheia onde a ilha cresce para baixo. Uma superfície só não serve: ancorada
// nas quatro bordas, o layer-shell ignora a zona exclusiva.
Scope {
  id: screenBar

  required property ShellScreen screen
  required property var bar

  readonly property string screenName: screen ? screen.name : ""
  readonly property bool isTarget: bar.targetScreen === screenName
  // Modo aberto neste monitor: os demais ficam em `compact`.
  // O cartão central é a ilha expandida (specs/05): também só no alvo.
  readonly property string mode: !isTarget ? "compact" : bar.cardOpen ? "card" : bar.mode
  readonly property bool holdsFocus: isTarget && (bar.fixed || bar.editorOpen)
  readonly property bool editing: isTarget && bar.editorOpen
  // Zoom da UI neste monitor (specs/02-barra.md "Tamanho"): tudo o que a
  // barra desenha fica dentro de `zoomed`, medido no tamanho do design.
  readonly property real zoom: screen ? Tokens.zoomFor(screen.width, screen.height) : 1
  readonly property int reserved: Math.ceil(Tokens.barReserved * zoom)
  // Janela em tela cheia neste monitor (specs/02-barra.md "Tela cheia e
  // lock"): a camada some e não pega clique.
  readonly property bool underFullscreen: bar.fullscreenOn(screenName)

  function surfaceRect(item) {
    const pos = item.mapToItem(overlay.contentItem, 0, 0);
    return { x: screen.x + pos.x, y: screen.y + pos.y, width: item.width * zoom, height: item.height * zoom };
  }

  function outsidePress(event) {
    if (!isTarget || underFullscreen || editing || event.name !== "custom") return;
    const surfaces = [barRow.leftPill, barRow.island, barRow.rightPill];
    if (barRow.banner.visible) surfaces.push(barRow.banner);
    if (!BarPointerCore.outsideBarPress(event.data, surfaces.map(item => surfaceRect(item)))) return;
    bar.hideBanner();
    bar.closeAll();
  }

  Connections {
    target: Hyprland
    enabled: screenBar.isTarget && (screenBar.holdsFocus || screenBar.mode === "notif" || screenBar.bar.bannerEntry !== null)
    function onRawEvent(event) { screenBar.outsidePress(event); }
  }

  // Tela de pausa do Pomodoro (spec 20): uma janela por monitor, só enquanto
  // há pausa com bloqueio ou a pré-visualização.
  LazyLoader {
    active: screenBar.bar.service !== null && screenBar.bar.service.pomodoro.breakActive

    PomodoroBreakScreen {
      screen: screenBar.screen
      pomodoro: screenBar.bar.service.pomodoro
      keyboardOwner: screenBar.isTarget
    }
  }

  PanelWindow {
    screen: screenBar.screen
    anchors {
      top: true
      left: true
      right: true
    }
    implicitHeight: screenBar.reserved
    exclusiveZone: screenBar.reserved
    color: "transparent"
    WlrLayershell.namespace: "island-strut"
    WlrLayershell.layer: WlrLayer.Bottom
    mask: Region {}
  }

  PanelWindow {
    id: overlay

    screen: screenBar.screen
    anchors {
      top: true
      bottom: true
      left: true
      right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "island"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: screenBar.holdsFocus && !screenBar.underFullscreen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    // Só o editor é modal; os painéis deixam a rolagem chegar às janelas.
    // O clique fora vem do evento não consumidor em hypr/island.lua. Sob tela
    // cheia, nada: o Hyprland pode levantar a camada acima da janela, e ela
    // pegaria os cliques do topo do vídeo.
    mask: screenBar.underFullscreen ? noInput : screenBar.editing ? null : barRegion
    // Blur do compositor só sob as superfícies (specs/14-spikes.md, S9;
    // spec 19 "Blur"): uma regra de camada borraria a camada de tela cheia
    // inteira, sombras incluídas.
    BackgroundEffect.blurRegion: Tokens.pillStyle.blur ? blurRegion : null

    // As regiões com `item` saem em coordenadas da cena, com o zoom; os raios
    // não (quickshell src/core/region.cpp `PendingRegion::build`, 0.3.2).
    Region {
      id: blurRegion

      Region {
        item: barRow.leftPill
        radius: barRow.leftPill.surfaceRadius * screenBar.zoom
      }
      Region {
        item: barRow.island
        radius: barRow.island.surfaceRadius * screenBar.zoom
      }
      Region {
        item: barRow.rightPill
        radius: barRow.rightPill.surfaceRadius * screenBar.zoom
      }
      Region {
        item: barRow.banner.visible ? barRow.banner : null
        radius: barRow.banner.surfaceRadius * screenBar.zoom
      }
    }

    Region {
      id: noInput
    }

    Region {
      id: barRegion

      Region {
        item: barRow.leftPill
      }
      Region {
        item: barRow.island
      }
      Region {
        item: barRow.rightPill
      }
      Region {
        item: barRow.banner.visible ? barRow.banner : null
      }
    }

    // Editor de ambientes (spec 17): fundo `bg` 50% que fecha o editor; a
    // barra fica por cima e continua clicável.
    Rectangle {
      anchors.fill: parent
      visible: screenBar.editing && !screenBar.underFullscreen
      color: Tokens.editorDim

      MouseArea {
        anchors.fill: parent
        onPressed: screenBar.bar.closeEditor()
      }
    }

    Item {
      id: zoomed

      visible: !screenBar.underFullscreen
      width: parent.width / scale
      height: parent.height / scale
      scale: screenBar.zoom
      transformOrigin: Item.TopLeft

      BarRow {
        id: barRow

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.barTopMargin
        anchors.leftMargin: Tokens.sideMargin
        anchors.rightMargin: Tokens.sideMargin
        bar: screenBar.bar
        mode: screenBar.mode
        screenName: screenBar.screenName
        dragProxy: editorDragProxy
      }

      EditorPanel {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 48
        width: 880
        visible: screenBar.editing
        bar: screenBar.bar
        dragProxy: editorDragProxy
      }

      EditorDragProxy {
        id: editorDragProxy

        bar: screenBar.bar
      }
    }

    Shortcut {
      sequence: "Escape"
      enabled: screenBar.holdsFocus
      onActivated: screenBar.bar.pressEscape()
    }
  }
}
