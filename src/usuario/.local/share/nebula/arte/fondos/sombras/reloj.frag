#version 440
#incluir comun.glsl
// Reloj de oro: dos coronas que giran en sentidos contrarios, un brillo que recorre el metal, un cometa que marca los segundos,
// la luna del centro con la fase de hoy, estrellas que titilan y polvo de oro.   a.x fase de la luna (0 nueva, .5 llena), a.y segundos (0 a 1)
vec2 rot(vec2 p, float g) { float c = cos(g), s = sin(g); return vec2(p.x * c + p.y * s, p.y * c - p.x * s); }
void main() {
    vec2 u = qt_TexCoord0, px = u * vec2(1920., 1080.), l = px - vec2(960., 540.); float r = length(l); vec3 c = texture(foto, u).rgb;
    if (r < 478.) {
        if (r > 137. && r < 347.) { float g = r > 257. ? t * .0262 : -t * .0349; vec4 k = texture(capas, rot(l, g) / 720. + .5); c = c * (1. - k.a) + k.rgb; }
        if (r < 97.) { vec2 n = l / 96.; float z = sqrt(max(0., 1. - dot(n, n))), f = a.x * 6.2832, d = n.x * sin(f) - z * cos(f), s = smoothstep(-.07, .16, d); c = mix(c * vec3(.10, .11, .17) + vec3(.004, .006, .014), c, s); }
        if (r > 100.) {
            vec2 n = l / r; float b = max(dot(n, vec2(cos(t * .21), sin(t * .21))), dot(n, vec2(cos(-t * .13 + 2.4), sin(-t * .13 + 2.4)))); c += c * c * vec3(1., .86, .62) * 1.5 * pow(max(b, 0.), 26.);
            float q = r - 463.; if (abs(q) < 13.) { float g = fract((atan(n.x, -n.y)) / 6.2832 + 1.), d = fract(a.y - g + 1.); c += vec3(1., .80, .45) * (exp(-d * 26.) * exp(-q * q / 3.2) * 1.1 + exp(-d * 60.) * exp(-abs(q) / 4.) * .5) * step(d, .5); }
        }
    } else {
        vec2 q = px / 176., i = floor(q); float h = h1(i + 5.), k = h1(i * 1.3 + 21.);
        if (h > .52) { vec2 d = abs((fract(q) - .5 - (vec2(k, h1(i + 33.)) - .5) * .6) * 176.); float b = pow(.5 + .5 * sin(t * (.35 + k * .8) + h * 60.), 5.), g = 2.2 + 3.4 * k; c += vec3(1., .86, .60) * b * (exp(-d.x / g - d.y * 1.7) + exp(-d.y / g - d.x * 1.7) + .8 * exp(-dot(d, d) / 5.)); }
    }
    if (r > 300.) c += luz.rgb * smoothstep(300., 520., r) * (motas(px, 170., vec2(4., -9.), 1.9, 3.) + .7 * motas(px, 105., vec2(-3., -5.), 1.2, 31.));
    fragColor = vec4(c, 1.) * qt_Opacity;
}
