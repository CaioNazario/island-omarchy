pragma ComponentBehavior: Bound

import QtQuick
import "../core/environments.mjs" as EnvironmentsCore

// Widget de outro plugin numa pílula (specs/16-widgets.md "Widgets de
// plugins"), desenhado na própria camada da barra: anda com a pílula no mesmo
// quadro quando a ilha abre ou o ambiente troca. O painel do Omarchy
// (`qs.Ui/KeyboardPanel.qml` `cardOrigin`, Omarchy 4.5) abre a `bar.barSizeFor`
// do topo, centrado na posição do botão dentro de `anchorWindow.contentItem`,
// que nesta camada de tela cheia já é a posição na tela.
Item {
  id: place

  required property string widgetId
  required property PluginWidgetHost host

  readonly property string pluginId: EnvironmentsCore.pluginIdOf(widgetId)
  readonly property Item widget: loader.item as Item
  // O item já some quando a destruição chega: guarda o que foi registrado.
  property Item registered: null

  // Widget que se esconde sozinho (o do QCY sem fone conectado) não ocupa lugar.
  // `widget.visible` também cai quando a área esconde o slot por falta de
  // espaço: aí vale a largura do widget, senão ela zeraria, a área o mostraria
  // de novo e o esconderia de novo, sem parar.
  implicitWidth: widget && (widget.visible || !visible) ? widget.implicitWidth : 0
  implicitHeight: 22

  Loader {
    id: loader

    anchors.verticalCenter: parent.verticalCenter
    width: place.widget ? place.widget.implicitWidth : 0
    height: place.widget ? place.widget.implicitHeight : 0
    sourceComponent: place.host.componentFor(place.widgetId)
    onLoaded: {
      place.inject();
      if (place.registered) place.host.unregisterInstance(place.registered);
      place.registered = item;
      place.host.registerInstance(place.pluginId, item);
    }
  }

  // Como plugins/bar/Bar.qml `injectProps`: só o que o widget declara. O
  // tipo do widget vem do plugin, e o qmllint não o conhece.
  // qmllint disable missing-property
  function inject() {
    const target = loader.item;
    if (!target) return;
    if ("bar" in target) target.bar = host.facadeFor(pluginId);
    if ("moduleName" in target) target.moduleName = pluginId;
    if ("settings" in target) target.settings = host.settingsFor(pluginId);
  }
  // qmllint enable missing-property

  Connections {
    target: place.host
    function onLayoutChanged() {
      place.inject();
    }
  }

  Component.onDestruction: if (registered) host.unregisterInstance(registered)
}
