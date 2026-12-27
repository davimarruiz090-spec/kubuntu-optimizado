layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float t;           // segundos
    float brio;        // cuántas motas y con qué fuerza
    float modo;        // variante de la escena
    vec4 luz;          // color de las motas
    vec4 a;            // números libres de cada escena
    vec4 bruma;        // color de la niebla
};
layout(binding = 1) uniform sampler2D foto;
layout(binding = 2) uniform sampler2D capas;
layout(binding = 3) uniform sampler2D ruido;
// ruido suave que se repite sin costura: el dibujo entero ocupa de 0 a 1
vec4 rr(vec2 p) { return texture(ruido, (fract(p) * 256. + .5) / 257.); }
float h1(vec2 p) { p = fract(p * vec2(.12334, .45621)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
// motas de luz que flotan: px en píxeles de una pantalla de 1920 de ancho
float motas(vec2 px, float celda, vec2 vel, float radio, float s) {
    vec2 q = (px - vel * t) / celda, i = floor(q), f = fract(q) - .5;
    float h = h1(i + s), k = h1(i * 1.7 + s + 17.3);
    if (fract(h * 7.7 + k * 3.1) > brio) return 0.;
    vec2 c = vec2(h - .5, k - .5) * .5 + vec2(sin(t * (.35 + h) + k * 6.28), cos(t * (.27 + k) + h * 6.28)) * .15;
    float d = length(f - c) * celda, r = radio * (.45 + k), v = smoothstep(.5, .40, max(abs(f.x), abs(f.y)));
    return v * (.5 + .5 * sin(t * (.6 + 1.5 * h) + k * 40.)) * (exp(-d * d / (r * r)) + .30 * exp(-d / (r * 3.)));
}
