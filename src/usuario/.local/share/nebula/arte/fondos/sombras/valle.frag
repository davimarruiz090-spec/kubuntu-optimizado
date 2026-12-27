#version 440
#incluir comun.glsl
// Valle: aurora que ondula y se refleja, agua que se mueve, luz de la cabaña que tiembla, estrellas que titilan y luciérnagas.
// a.x aurora, a.y altura del horizonte, a.z niebla que pasa, a.w brillo del agua
layout(binding = 4) uniform sampler2D cielo;
void main() {
    vec2 u = qt_TexCoord0, px = u * vec2(1920., 1080.); vec4 m = texture(capas, u); vec3 c;
    if (m.g > .01) {
        float p = clamp((u.y - a.y) / (1. - a.y), 0., 1.), e = 1. / (.06 + p);
        vec4 n = rr(vec2(u.x * .55 * e * .30 + t * .006, u.y * 2.1 * e * .22 - t * .013)), k = rr(vec2(u.x * 1.7 - t * .009, u.y * 7.3 + t * .017));
        float o = n.r + k.g - 1.; c = texture(foto, u + vec2(o * .0075, (n.g - .5) * .005) * (.2 + p) * m.g).rgb;
        if (a.x > 0.) c += texture(cielo, vec2(u.x + o * .035, 2. * a.y - u.y + o * .05)).rgb * m.g * (.42 - .22 * p) * (.55 + .9 * n.b);
        c += (c * .9 + .04) * a.w * m.g * smoothstep(.60, .86, n.b * .55 + k.r * .55) * (1. - .5 * p);
    } else c = texture(foto, u).rgb;
    if (m.r > .01) {
        float l = dot(c, vec3(.3, .59, .11));
        if (a.x > 0.) { c += texture(cielo, u).rgb * m.r * (1. - .65 * smoothstep(.25, .7, l)); vec2 q = px / 46., i = floor(q); float h = h1(i), d = length((fract(q) - .5 - (vec2(h, h1(i + 9.)) - .5) * .8) * 46.); c += m.r * step(.72, h) * pow(.5 + .5 * sin(t * (.7 + 2. * h) + h * 90.), 6.) * exp(-d * d * .55) * vec3(.85, .92, 1.) * .9; }
    }
    if (a.z > 0.) { float b = exp(-pow((u.y - a.y - .005) / .045, 2.)); if (b > .02) c = mix(c, bruma.rgb, a.z * b * smoothstep(.42, .80, rr(vec2(u.x * .16 - t * .0022, u.y * .9 + t * .0008)).r + .25 * (rr(vec2(u.x * .7 - t * .005, u.y * 2.)).g - .5))); }
    if (a.x <= 0.) {      // de día pasa una bandada
        float f = fract(t / 70.); vec2 d = px - vec2(-160. + 2260. * f, 262. - 70. * f + 26. * sin(t * .07));
        if (abs(d.x) < 130. && abs(d.y) < 90.) for (int i = 0; i < 7; ++i) { float j = float(i), k = abs(j - 3.); vec2 q = d - vec2(40. - k * 30. + 6. * sin(t * .41 + j), (j - 3.) * 17. + 5. * sin(t * .33 + j * 2.)); float x = abs(q.x) / (6.5 + k * .5), al = sin(t * (6.2 + .5 * sin(j * 3.)) + j * 1.9), y = q.y + 6.5 * x * (.20 + .62 * al) - 3.2 * x * x * (.3 + .4 * al); c = mix(c, c * .20 + .02, .85 * m.r * smoothstep(1.35, .35, abs(y)) * smoothstep(1.08, .92, x)); }
    }
    c *= 1. + m.b * (.34 * (rr(vec2(t * .055, .37)).g - .5) + .10 * (rr(vec2(t * .31, .71)).b - .5));
    float z = smoothstep(.50, .80, u.y);
    if (z > 0.) c += luz.rgb * z * (motas(px, 150., vec2(5., -7.), 2.3, 3.) + motas(px, 95., vec2(-4., -4.), 1.5, 31.) * .8);
    fragColor = vec4(c, 1.) * qt_Opacity;
}
