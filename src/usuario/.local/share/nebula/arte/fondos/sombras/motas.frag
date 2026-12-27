#version 440
#incluir comun.glsl
// Para cualquier foto: motas de luz que flotan por encima (solo suma luz; la foto se ve debajo tal cual)
void main() { vec2 px = qt_TexCoord0 * vec2(1920., 1080.); fragColor = vec4(luz.rgb * (motas(px, 190., vec2(6., -9.), 2.6, 3.) + .8 * motas(px, 125., vec2(-5., -6.), 1.7, 31.) + .6 * motas(px, 80., vec2(3., -4.), 1.1, 57.)), 0.) * qt_Opacity; }
