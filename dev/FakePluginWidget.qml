import QtQuick
import Quickshell
import Quickshell.Wayland

// Widget de barra de um plugin de mentira, para o harness exercitar a ponte
// da Island (specs/16-widgets.md "Widgets de plugins") sem o qs.Ui do
// Omarchy. Usa o `bar` como os widgets dele: alvo de clique, um painel por
// vez e o painel posto como o `cardOrigin` do `qs.Ui/KeyboardPanel.qml`
// (Omarchy 4.5): a `bar.barSizeFor` (ou `bar.barSize`) + 5 do topo, centrado
// no botão medido em `anchorWindow.contentItem`.
Item {
  id: widget

  property var bar: null
  property string moduleName: ""
  property var settings: ({})
  readonly property bool opened: popup.visible
  readonly property QsWindow anchorWindow: button.QsWindow.window as QsWindow
  readonly property int popupY: !bar || !anchorWindow ? -1 : (typeof bar.barSizeFor === "function" ? bar.barSizeFor(anchorWindow.screen.name) : bar.barSize) + 5
  // `x` do centro do botão; vale como posição na tela porque o
  // KeyboardPanel trata o `contentItem` da janela dele como a tela.
  readonly property real anchorCenterX: {
    // qmllint disable confusing-expression-statement
    watcher.transform;
    // qmllint enable confusing-expression-statement
    return anchorWindow ? button.mapToItem(anchorWindow.contentItem, button.width / 2, 0).x : -1;
  }

  implicitWidth: 27
  implicitHeight: 26

  function open() {
    popup.visible = true;
    bar.requestPopout(widget);
  }

  function close() {
    popup.visible = false;
    if (bar.activePopout === widget) bar.releasePopout(widget);
  }

  function closeForPopoutSwitch() {
    close();
  }

  function toggle() {
    if (opened) close();
    else open();
  }

  Rectangle {
    id: button

    function triggerPress(mouseButton) {
      widget.toggle();
    }

    anchors.fill: parent
    radius: 6
    color: widget.opened ? "#7c5cff" : "#3a3a48"
    Component.onCompleted: if (widget.bar) widget.bar.registerClickTarget(button)
    Component.onDestruction: if (widget.bar) widget.bar.unregisterClickTarget(button)

    MouseArea {
      anchors.fill: parent
      onClicked: widget.toggle()
    }
  }

  onBarChanged: if (bar) bar.registerClickTarget(button)

  TransformWatcher {
    id: watcher

    a: widget.anchorWindow ? widget.anchorWindow.contentItem : null
    b: button
  }

  // Como o KeyboardPanel: camada de cima com o cartão a `popupY` do topo.
  PanelWindow {
    id: popup

    visible: false
    screen: widget.anchorWindow ? widget.anchorWindow.screen : null
    anchors.top: true
    anchors.left: true
    anchors.right: true
    implicitHeight: widget.popupY + 80
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {
      item: card
    }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "island-dev-plugin-popup"

    Rectangle {
      id: card

      x: Math.round(widget.anchorCenterX - width / 2)
      y: widget.popupY
      width: 160
      height: 80
      radius: 12
      color: "#7c5cff"
    }
  }
}
