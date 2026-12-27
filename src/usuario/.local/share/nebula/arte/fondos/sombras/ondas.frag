#version 440
// Barras de sonido del fondo: cada punto calcula la altura de su propia barra, así que las dibuja entera la tarjeta gráfica
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; float s; float nivel; float golpe; vec2 tam; vec4 acento; vec4 crema; vec4 ambar; };
void main() {
    const float PASO = 15., R = 5.5;
    vec2 p = qt_TexCoord0 * tam; float i = floor(p.x / PASO), n = ceil(tam.x / PASO), x = i / n, k = i / (n - 1.);
    float m = (x - .46 - .05 * sin(s * .31)) * 5.2, e = (x - .88) * 6., g = exp(-x * 7.);
    float r = .5 + .5 * sin(i * .61 + s * 1.9 + sin(i * .23 - s) * 2.1), q = .5 + .5 * sin(i * 1.37 - s * 3.1);
    float h = min(1., nivel * (.10 + .52 * g * (.45 + .55 * r) + .50 * exp(-m * m) * r * r + .30 * exp(-e * e) * r + .10 * q) + golpe * g * r) * tam.y;
    vec2 c = vec2(p.x - i * PASO - 2. - R, tam.y - p.y);                      // desde el eje de la barra y desde el suelo
    float d = c.y > h - R ? length(vec2(c.x, c.y - h + R)) - R : abs(c.x) - R;    // punta redonda
    float a = clamp(.5 - d, 0., 1.) * step(1.5, h) * .92 * qt_Opacity;
    vec3 col = k < .5 ? mix(acento.rgb, crema.rgb, k * 1.5) : mix(crema.rgb, ambar.rgb, (k - .35) / .65);
    fragColor = vec4(col * a, a);
}
