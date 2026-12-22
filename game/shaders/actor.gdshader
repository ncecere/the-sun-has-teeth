shader_type canvas_item;
// Breathing, cloth sway, lean and squash on a grid mesh, plus hit flash, target outline and a paper-burn death.
uniform float t = 0.0;
uniform float amp = 1.0;
uniform float breath = 1.0;
uniform float lean = 0.0;     // px of shear at the top
uniform float squash = 0.0;   // + squashes, - stretches
uniform float wind = 0.0;
uniform float smear = 0.0;    // px the trailing side drags behind, signed by the way it is moving
uniform float trim = 0.0;
uniform vec2 size = vec2(100.0);
uniform float foot = 0.5;
uniform vec2 pad = vec2(0.0);  // fraction of the mesh around the art
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_col : source_color = vec4(1.0, 0.93, 0.75, 1.0);
uniform vec4 glow : source_color = vec4(0.0);
uniform float burn : hint_range(0.0, 1.0) = 0.0;
uniform float dark : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rim : source_color = vec4(0.0);
uniform float flicker = 0.0;
uniform float sink = 0.0;     // px below the floor: whatever is under it is not drawn
uniform float spirit = 0.0;   // a stolen likeness: ink silhouette, lit from inside, edges on fire
uniform vec4 spirit_col : source_color = vec4(1.0, 0.6, 0.2, 1.0);
varying vec2 art;
varying vec4 tint;  // in fragment() COLOR already holds the texture, so carry the plain modulate here
void vertex() {
	tint = COLOR;
	art = (UV - pad) / (1.0 - 2.0 * pad);
	float h = clamp(1.0 - art.y, 0.0, 1.15);
	float side = art.x - foot;
	float edge = clamp(abs(side) * 2.0, 0.0, 1.0);
	float br = sin(t * 1.9) * breath;
	VERTEX.y -= h * size.y * (0.011 * br - squash * 0.5);
	VERTEX.x += side * size.x * (-0.009 * br * h + squash * 0.42);
	float sway = sin(t * 1.15 + h * 1.9) * 0.6 + sin(t * 0.53 + 1.7) * 0.4;
	VERTEX.x += sway * h * h * size.y * 0.013 * amp + lean * h * h;
	float cloth = edge * edge * (0.35 + 0.65 * (1.0 - h));
	VERTEX.x += sin(t * 2.7 + art.y * 9.0 + side * 5.0) * cloth * h * size.x * 0.011 * (amp + wind);
	// drawn-out ink between two paintings: each row of the trailing side lets go at its own length
	float trail = clamp(0.62 - side * sign(smear) * 1.1, 0.0, 1.0);
	float row = floor(art.y * 18.0 + 0.5);
	VERTEX.x -= smear * trail * trail * (0.35 + 0.65 * fract(sin(row * 12.9898) * 43.758)) * smoothstep(0.0, 0.25, h);
	VERTEX.y += sin(t * 2.2 + art.x * 8.0) * cloth * h * size.y * 0.009 * (amp + wind);
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
// Sample first, then mask. Sampling inside the branch breaks mip selection and leaves lines at the box edge.
#define AL(uv) (textureLod(TEXTURE, clamp(uv, 0.0, 1.0), trim > 0.0 ? 1.6 : 0.0).a * step(0.0, (uv).x) * step((uv).x, 1.0) * step(0.0, (uv).y) * step((uv).y, 1.0))
void fragment() {
	if (sink > 0.0 && (art.y - 1.0) * size.y + sink > 6.0) discard;
	vec4 c = texture(TEXTURE, clamp(art, 0.0, 1.0));
	c.a = AL(art);
	vec3 col = c.rgb;
	// firelight from the sun: warm tops, cool feet
	col *= mix(vec3(0.86, 0.93, 0.97), vec3(1.06, 1.02, 0.95), clamp(1.15 - art.y, 0.0, 1.0)) * (1.0 + flicker);
	col += glow.rgb * glow.a * (0.35 + 0.65 * smoothstep(0.5, 0.95, max(col.r, col.g)));
	col = mix(col, flash_col.rgb, flash);
	col = mix(col, col * vec3(0.24, 0.34, 0.38), dark);
	float a = c.a;
	if (spirit > 0.0) {
		float lum = dot(c.rgb, vec3(0.3, 0.59, 0.11));
		float fl = noise(vec2(art.x * 7.0, art.y * 9.0 + t * 2.6)) * 0.65 + noise(vec2(art.x * 19.0, art.y * 24.0 + t * 5.0)) * 0.35;
		vec2 ex = 9.0 / size;
		float inner = min(min(AL(art + vec2(ex.x, 0.0)), AL(art - vec2(ex.x, 0.0))), min(AL(art + vec2(0.0, ex.y)), AL(art - vec2(0.0, ex.y))));
		vec3 g = mix(vec3(0.05, 0.03, 0.05), spirit_col.rgb, smoothstep(0.25, 0.85, lum) * (0.55 + 0.6 * fl));
		g = mix(vec3(1.0, 0.86, 0.5), g, inner);
		col = mix(col, g, spirit);
		a *= mix(1.0, smoothstep(0.12, 0.42, fl + (1.0 - art.y) * 0.1 + inner * 0.35), spirit);
	}
	if (trim > 0.0) {  // small figures: take off the cream margin the cutout was painted with
		vec2 tx = trim / size; float in_ = 1.0;
		for (int i = 0; i < 8; i++) { float an = float(i) * 0.7854; in_ = min(in_, AL(art + vec2(cos(an), sin(an)) * tx)); }
		a *= smoothstep(0.1, 0.9, in_);
	}
	if (rim.a > 0.0) {
		vec2 px = (trim > 0.0 ? 0.5 : 5.0) / size;  // a small figure only has its margin inked in, so the gaps in hair and rope stay open
		 float o = 0.0;
		for (int i = 0; i < 12; i++) { float an = float(i) * 0.5236; o = max(o, AL(art + vec2(cos(an), sin(an)) * px)); }
		float r = o * (1.0 - a) * rim.a;
		col = mix(col, rim.rgb, clamp(r / max(a + r, 0.001), 0.0, 1.0));
		a = max(a, r);
	}
	if (burn > 0.0) {
		float n = noise(art * size / 34.0) * 0.6 + noise(art * size / 11.0) * 0.28 + (1.0 - art.y) * 0.12;
		float e = n - burn * 1.12;
		if (e < 0.0) discard;
		float ember = smoothstep(0.11, 0.0, e);
		col = mix(col, mix(vec3(0.03, 0.05, 0.05), mix(vec3(0.95, 0.3, 0.1), vec3(1.0, 0.82, 0.35), smoothstep(0.05, 0.0, e)), smoothstep(0.075, 0.03, e)), ember);
	}
	COLOR = vec4(col, a) * tint;
}
