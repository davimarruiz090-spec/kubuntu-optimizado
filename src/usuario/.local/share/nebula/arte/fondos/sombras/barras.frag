#version 440
// Barras de la página de música: cada punto calcula la altura de su propia barra, así que las dibuja enteras la tarjeta gráfica
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; float s; float nivel; float n; vec2 tam; vec4 acento; vec4 claro; };
void main() {
    const float HUECO = 5.;
    vec2 p = qt_TexCoord0 * tam; float w = max(3., (tam.x - HUECO * (n - 1.)) / n), i = floor(p.x / (w + HUECO)), r = w * .5;
    float h = max(w, tam.y * nivel * (1. - abs(i / (n - 1.) - .5) * .9) * (.42 + .58 * abs(sin(s * (.21 + mod(i * 7., 11.) * .031) + i * 1.7))));
    float d = length(vec2(p.x - i * (w + HUECO) - r, max(abs(p.y - tam.y * .5) - h * .5 + r, 0.))) - r;
    float a = clamp(.5 - d, 0., 1.) * step(i, n - .5) * qt_Opacity;
    fragColor = vec4(mix(acento.rgb, claro.rgb, max(0., i / n - .35) * 1.1) * a, a);
}
