#version 440
// Recorta uma camada no retângulo arredondado da SoftSurface
// (specs/19-aparencia.md "Render"). A curva suaviza em 1.4 pixel da
// tela (`fwidth`), seja qual for a escala do monitor e o zoom da barra.
//
// Recompilar depois de editar: scripts/shaders-in-sync.sh --write

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;
    vec2 size;
};
layout(binding = 1) uniform sampler2D source;

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    float r = min(radius, min(size.x, size.y) * 0.5);
    vec2 q = abs(p) - size * 0.5 + vec2(r);
    float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
    float pixel = max(fwidth(p.y), 0.0001);
    // A transição fica do lado de fora da curva: nas retas, que nem sempre caem
    // no pixel inteiro, a última linha sai cheia em vez de escurecida.
    float inside = clamp(1.0 - d / (1.4 * pixel), 0.0, 1.0);
    fragColor = texture(source, qt_TexCoord0) * inside * qt_Opacity;
}
