#version 440
#incluir comun.glsl
// La aurora se calcula en pequeño (480x270) y se amplía: es suave y así cuesta 16 veces menos
vec3 cortina(vec2 u, float y0, float amp, float fr, float ph, float al, vec3 c1, vec3 c2) {
    float s = u.x, w = t * .05, n = rr(vec2(s * .28 + ph, w * .10)).r;
    float yb = a.y * (y0 + amp * sin(s * fr * 6.2832 + ph + w * .8) + .05 * sin(s * 7.1 + ph * 2. - w * 1.3) + .06 * (n - .5));
    float d = (yb - u.y) / (a.y * al);
    float ry = .42 + 1.25 * rr(vec2(s * 1.45 + ph + .03 * n + w * .045, d * .012 + w * .05)).g + .55 * (rr(vec2(s * 4.1 - w * .07, d * .006 + ph)).b - .5);
    float f = (d > 0. ? exp(-d * 2.5) : exp(d * 8.5)) * clamp(ry - .25, 0., 1.5) * (.45 + .9 * rr(vec2(s * .10 + ph * .3 - w * .05, .3 + w * .03)).r);
    return f * mix(c1, c2, clamp(d, 0., 1.));
}
vec3 aurora(vec2 u) {
    return cortina(u, .43, .10, 1.25, .3, .34, vec3(.216, .941, .643), vec3(.416, .361, 1.)) * .95 + cortina(u, .30, .08, 1.7, 2.1, .26, vec3(.184, .851, .816), vec3(.694, .361, 1.)) * .60;
}
void main() { fragColor = vec4(aurora(qt_TexCoord0) * a.x, 1.) * qt_Opacity; }
