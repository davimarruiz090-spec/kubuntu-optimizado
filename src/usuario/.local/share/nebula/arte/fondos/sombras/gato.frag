#version 440
#incluir comun.glsl
// Luna roja: nubes que cruzan la luna, pétalos, faroles que tiemblan, ramas y papeles que se mecen; el gato parpadea, mueve la cola y mira al ratón.
// a.xy hacia dónde mira (de -1 a 1)
vec4 petalos(vec2 px, float celda, vec2 vel, float s) {      // una sola cuadrícula con pétalos de varios tamaños: lo demás sale enseguida
    vec2 q = (px - vel * t) / celda, i = floor(q), f = fract(q) - .5; float h = h1(i + s), k = h1(i * 1.7 + s + 17.3);
    if (fract(h * 7.7 + k * 3.1) > brio) return vec4(0.);
    float r = 5. + 6.5 * k * k; vec2 c = (vec2(h, k) - .5) * .42 + vec2(sin(t * (.55 + h) + k * 6.28) * .16, cos(t * (.4 + k) + h * 6.28) * .10), d = (f - c) * celda;
    if (dot(d, d) > r * r * 1.5) return vec4(0.);
    float g = t * (.5 + 1.1 * k) * (h > .5 ? 1. : -1.) + h * 6.28, co = cos(g), si = sin(g); d = vec2(d.x * co + d.y * si, d.y * co - d.x * si);
    float an = .30 + .55 * abs(sin(t * (.8 + h) + k * 9.)), e = length(vec2(d.x / r + .22 * d.y * d.y / (r * r), d.y / (r * an)));
    return vec4(mix(vec3(.62, .22, .31), vec3(1., .74, .78), .25 + .75 * h) * (.62 + .45 * an), 1.) * smoothstep(1.10, .80, e);
}
void main() {
    vec2 u = qt_TexCoord0; vec4 m = texture(capas, u);
    if (m.b > .01) { u += vec2(sin(t * .85 + u.x * 7. + u.y * 11.) + .5 * sin(t * 1.7 + u.x * 19.), .45 * cos(t * .67 + u.x * 9.)) * m.b * .0026; m.rg = texture(capas, u).rg; }
    vec2 px = qt_TexCoord0 * vec2(1920., 1080.); vec3 c = texture(foto, u).rgb; vec2 l = px - vec2(960., 428.); float r = length(l);
    if (m.r > .01) {      // cielo: respiración de la luna y nubes (solo en su franja)
        float z = exp(-max(r - 306., 0.) / 120.); c *= 1. + .055 * sin(t * .45) * z;
        if (abs(u.y - .478) < .225) {
        vec2 p = vec2(u.x * .26 - t * .0016, u.y * 1.25), o = vec2(u.x * .36 - t * .0028, u.y * 1.15 + .3); float n = rr(p).r * .60 + rr(o).g * .40, e = exp(-pow((u.y - .478) / .088, 2.));
        float n2 = rr(p - vec2(0., .016)).r * .60 + rr(o - vec2(0., .013)).g * .40, b = smoothstep(.47, .66, n) * e;
        c = mix(c, vec3(.115, .032, .050), b * .80 * m.r); c += m.r * e * z * smoothstep(.0, .13, n - n2) * smoothstep(.44, .55, n) * vec3(1., .45, .34) * .50;
        }
    }
    c *= 1. + m.g * (.42 * (rr(vec2(t * .060, .37 + floor(u.x * 3.) * .21)).g - .5) + .16 * (rr(vec2(t * .33, .71 + floor(u.x * 3.) * .17)).b - .5));
    // ---- cola
    vec2 q = px - vec2(1003., 566.);
    if (q.y > -4. && q.y < 164. && abs(q.x - 6.) < 70.) {
        float v = clamp(q.y / 160., 0., 1.), w = v + .02; float A = .62 * sin(t * .80 - v * 1.9) + .48 * sin(t * .34 + 1.3 - v * 1.1);
        float cx = -7. * sin(v * 3.) + 20. * v * v * v + A * 25. * v * v, cx2 = -7. * sin(w * 3.) + 20. * w * w * w + (.62 * sin(t * .80 - w * 1.9) + .48 * sin(t * .34 + 1.3 - w * 1.1)) * 25. * w * w, k = (cx2 - cx) / 3.2;
        float g = (8.4 + 2.3 * sin(v * 2.7)) * sqrt(max(0., 1. - pow(max(0., (q.y - 144.) / 15.), 2.))), d = abs(q.x - cx) / sqrt(1. + k * k) - g;
        c = mix(c, vec3(.040, .020, .031) + vec3(1., .52, .40) * .30 * smoothstep(-2.8, -.4, d), smoothstep(.8, -.8, d));
    }
    // ---- ojos
    q = px - vec2(958., 384.);
    if (abs(q.x) < 46. && abs(q.y) < 30.) {
        q = vec2(q.x * .9962 - q.y * .0872, q.y * .9962 + q.x * .0872); vec2 e = vec2(abs(q.x) - 17., q.y - 1.); e = vec2(e.x * .966 - e.y * .259, e.y * .966 + e.x * .259);
        float s1 = abs(fract(t / 6.7) - .5), s2 = abs(fract(t / 11.3 + .31) - .5), s3 = abs(fract(t / 11.3 + .345) - .5), ab = smoothstep(.003, .013, min(s1, min(s2 * 1.6, s3 * 1.6)));
        float al = 1. - e.x * e.x / 110., h = 6.8 * ab * al, d = max(-e.y - h, e.y - h * .82), f = smoothstep(.75, -.75, d) * step(0., al);
        vec2 mi = vec2(a.x * 3.6 * sign(q.x) , a.y * 2.0), o = e - vec2(mi.x * 1., mi.y);
        vec3 iris = mix(vec3(1., .90, .52), vec3(.95, .55, .16), smoothstep(-5., 6., e.y)) * (.80 + .35 * smoothstep(9., 3., length(o)));
        iris = mix(iris, vec3(.05, .02, .03), smoothstep(.7, -.7, length(vec2(o.x / 2.3, o.y / 6.2)) * 2.3 - 2.3)); iris += vec3(1.) * smoothstep(1.7, .6, length(e - vec2(-2.4 * sign(q.x), -2.4)));
        c += vec3(1., .66, .22) * .22 * ab * exp(-length(e) / 7.); c = mix(c, iris, f);
    }
    vec4 pe = petalos(px, 236., vec2(-30., 44.), 3.); c = c * (1. - pe.a * .95) + pe.rgb * .95;
    float z = smoothstep(.55, .95, u.y); if (z > 0.) c += vec3(1., .55, .24) * z * motas(px, 130., vec2(3., -16.), 1.7, 9.);
    fragColor = vec4(c, 1.) * qt_Opacity;
}
