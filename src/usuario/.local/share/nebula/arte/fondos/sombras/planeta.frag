#version 440
#incluir comun.glsl
layout(binding = 4) uniform sampler2D suelo;
// Planeta: gira sobre sí mismo con nubes que van a su propio paso, ciudades encendidas en la noche, atmósfera, una luna que lo rodea,
// estrellas que titilan, alguna estrella fugaz y la cola del gato astronauta.
vec4 mapa(vec2 p, float mitad) { return texture(capas, vec2((fract(p.x) * 1535. + .5) / 1536., (clamp(p.y, .002, .998) + mitad) * .5)); }
void main() {
    vec2 u = qt_TexCoord0, px = u * vec2(1920., 1080.); vec3 c = texture(foto, u).rgb; vec2 s = texture(suelo, u).rg;
    const vec2 C = vec2(1262., 700.); const float R = 500.; const vec3 L = vec3(-.800, -.470, .373);
    if (s.r < .995) {
        vec3 e = c; vec2 l = (px - C) / R; float r = length(l);
        vec2 q = px / 120., i = floor(q); float h = h1(i + 3.), k = h1(i * 1.3 + 27.);
        if (h > .50) { vec2 d = (fract(q) - .5 - (vec2(k, h1(i + 51.)) - .5) * .7) * 120.; e += vec3(.80, .90, 1.) * pow(.5 + .5 * sin(t * (.5 + k * 1.4) + h * 70.), 6.) * exp(-dot(d, d) * .42) * .95; }
        float fu = floor(t / 9.), ff = fract(t / 9.) * 9.; if (ff < .95) { vec2 o = vec2(200. + 1200. * h1(vec2(fu, 3.)), 60. + 260. * h1(vec2(fu, 8.))), d = px - o - vec2(.86, .50) * ff * 620.; float a1 = dot(d, vec2(-.86, -.50)), a2 = dot(d, vec2(-.50, .86)); if (a1 > -3. && a1 < 190.) e += vec3(.85, .95, 1.) * exp(-a2 * a2 * .7) * exp(-a1 / 48.) * smoothstep(0., .12, ff) * smoothstep(.95, .55, ff); }
        // luna pequeña en órbita (delante y detrás)
        float g = t * .035 + 2.2; vec2 m = C + vec2(cos(g) * 830., sin(g) * 150. - 190. + cos(g) * 120.), n = (px - m) / 30.; float rm = length(n), lm = smoothstep(1.03, .97, rm); vec3 cm = vec3(0.);
        if (rm < 1.05) { vec3 w = vec3(n, sqrt(max(0., 1. - rm * rm))); cm = vec3(.74, .72, .70) * (max(0., dot(w, L)) * 1.25 + .03) * (.72 + .56 * rr(n * .10 + .3).g); }
        bool detras = sin(g) < 0.; if (detras) e = mix(e, cm, lm);
        float halo = max(0., .30 + dot(l / max(r, .001), L.xy));
        if (r < 1.004) {
            float z = sqrt(max(0., 1. - r * r)); vec3 w = vec3(l, z); vec2 v = vec2(l.x * .921 + l.y * .389, l.y * .921 - l.x * .389);            // eje inclinado
            float la = asin(clamp(v.y, -1., 1.)) / 3.14159 + .5, lo = atan(v.x, z) / 6.28319; vec2 p = vec2(lo + .22 + t * .00115, la); vec3 su = mapa(p, 0.).rgb; vec2 ci = mapa(p, 1.).rg;
            vec2 pn = vec2(lo + .22 + t * .00150 + .006 * (rr(vec2(lo * 2. + t * .001, la * 3.)).r - .5), la); float nu = mapa(pn, 1.).r, sn = mapa(pn + vec2(-.0045, -.0040), 1.).r;
            float d = dot(w, L), dia = smoothstep(-.10, .22, d), agua = smoothstep(-.01, .05, su.b - su.g);
            vec3 b = su * (1. - .50 * sn * (1. - nu)); b += agua * vec3(1., .93, .80) * pow(max(0., dot(reflect(-L, w), vec3(0., 0., 1.))), 22.) * .55; b = mix(b, vec3(.96, .98, 1.), nu * .92);
            vec3 pl = b * (dia * (.25 + 1.05 * max(0., d))) * mix(vec3(1., .62, .42), vec3(1.), smoothstep(.0, .34, d));
            pl += vec3(1., .72, .36) * ci.g * (1. - smoothstep(-.16, .06, d)) * (1. - .75 * nu) * 1.5 * (.9 + .1 * sin(t * 3. + la * 900. + lo * 1300.)); pl += vec3(.02, .035, .07) * z;
            float fr = pow(1. - z, 2.6); pl = mix(pl, vec3(.42, .74, 1.) * (.10 + 1.10 * dia), clamp(fr * .85, 0., 1.)); e = mix(e, pl, smoothstep(1.002, .998, r));
        }
        if (r > .995) { float o = (r - 1.) * R; e += vec3(.32, .66, 1.) * halo * (exp(-o / 9.) * .85 + exp(-o / 42.) * .32 + exp(-o / 150.) * .10) * smoothstep(.996, 1.004, r); }
        if (!detras) e = mix(e, cm, lm);
        c = mix(e, c + (s.g > s.r + .02 ? e * .80 : vec3(0.)), clamp(max(s.r, (s.g - s.r) * 1.6), 0., 1.));
    }
    // cola: apoyada en el suelo, con la punta hacia arriba
    vec2 q = px - vec2(611., 947.);
    if (q.x > -6. && q.x < 112. && q.y > -88. && q.y < 16.) {
        float A = .60 * sin(t * .75) + .45 * sin(t * .31 + 1.), m = 1e3; vec2 a0 = vec2(0.); float g0 = 7.6;
        for (int i = 1; i < 13; ++i) { float v = float(i) / 12., g1 = 7.6 + 1.5 * sin(v * 2.8) - 3.4 * v * v * v; vec2 a1 = vec2(86. * v * (1. - .30 * v * v) + A * 10. * v * v, 5. * sin(v * 2.4) - 66. * v * v * v * (1. + .10 * A)), s1 = a1 - a0, p1 = q - a0; float h = clamp(dot(p1, s1) / dot(s1, s1), 0., 1.); m = min(m, length(p1 - s1 * h) - mix(g0, g1, h)); a0 = a1; g0 = g1; }
        c = mix(c, vec3(.026, .032, .052) + vec3(.50, .83, 1.) * .50 * smoothstep(-2.8, -.3, m), smoothstep(.9, -.7, m));
    }
    fragColor = vec4(c, 1.) * qt_Opacity;
}
