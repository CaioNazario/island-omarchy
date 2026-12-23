pragma ComponentBehavior: Bound

import QtQuick

// Recorte arredondado do fundo da `SoftSurface` (specs/19-aparencia.md
// "Render"). O `ClippingRectangle` do Quickshell usa uma máscara sem filtro na
// resolução do item: com o monitor em escala fracionada ou a barra com zoom, os
// cantos saíam serrilhados. O conteúdo entra sem raio próprio: arredondar duas
// vezes endurece a borda.
Item {
  id: surface

  property real radius: 0

  layer.enabled: true
  layer.smooth: true
  layer.effect: ShaderEffect {
    property real radius: surface.radius
    property size size: Qt.size(surface.width, surface.height)

    fragmentShader: Qt.resolvedUrl("../shaders/roundclip.frag.qsb")
  }
}
