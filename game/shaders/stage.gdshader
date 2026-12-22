shader_type canvas_item;
// One painting made to live: clouds drift, water shimmers, edges parallax by depth, firelight breathes.
uniform float t = 0.0;
uniform vec2 look = vec2(0.0);      // pointer, -1..1
uniform float depth = 1.0;          // 0 turns motion off
uniform float floor_y = 0.66;
uniform float horizon = 0.5;
uniform float aspect_x = 1.0;       // how many paintings wide the screen is
uniform float cloud = 1.0;
uniform float water = 0.0;
uniform vec4 light : source_color = vec4(1.0, 0.75, 0.4, 0.0);
uniform vec2 light_at = vec2(0.5, 0.1);
uniform float dim = 0.0;
uniform float heat = 0.0;
uniform float rage = 0.0;           // a boss in its second form
uniform float teeth = 0.0;          // how hungry the sun is
uniform float lift = 0.0;           // slides the painting up so every floor meets the feet at one height
// The island only: a second painting of the same place, forgotten. Each home is painted back in from its own doorstep.
uniform float mending = 0.0; // 1 while a place is being rebuilt: the edge glows only then
uniform sampler2D ruin : source_color, filter_linear, repeat_disable;
uniform float forgotten = 0.0;      // 1 when the second painting is in use
uniform vec3 home[5];               // x, y, how much is remembered 0..1
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 uv = vec2((UV.x - 0.5) * aspect_x * (aspect_x > 1.02 ? 1.0 : 0.985) + 0.5, UV.y + lift);  // a hair inside the edge, so drift never shows it
	vec2 q = uv;
	float side = smoothstep(0.18, 0.5, abs(q.x - 0.5));
	float up = 1.0 - smoothstep(floor_y - 0.06, floor_y, q.y);
	float sky = 1.0 - smoothstep(horizon - 0.2, horizon + 0.02, q.y);
	// nearer things move more
	float near = mix(0.25, 1.0, side) * up + (1.0 - up);
	q -= look * vec2(0.0055, 0.0032) * near * depth;
	float keep = smoothstep(0.045, 0.1, distance(q * vec2(1.78, 1.0), light_at * vec2(1.78, 1.0)));
	float mid = sky * (1.0 - side) * keep;
	vec2 fl = vec2(noise(vec2(q.x * 5.0 - t * 0.05, q.y * 9.0)), noise(vec2(q.x * 5.0 + 7.0, q.y * 9.0 - t * 0.04))) - 0.5;
	q += fl * vec2(0.022, 0.009) * mid * cloud * depth;
	q.x += sin(t * 0.09 + q.y * 5.0) * 0.004 * mid * cloud * depth;
	// cloth, rope and branches at the frame edges
	q.x += sin(t * 1.35 + q.y * 21.0) * 0.0011 * side * up * smoothstep(0.02, 0.25, q.y) * depth;
	float wat = water * smoothstep(horizon, horizon + 0.03, q.y) * up * (1.0 - side * 0.8);
	q.x += sin(q.y * 210.0 + t * 2.1) * 0.0016 * wat * depth;
	q.y += sin(q.x * 40.0 + t * 1.5) * 0.0009 * wat * depth;
	q += (vec2(noise(uv * 26.0 + vec2(0.0, t * 1.4)), noise(uv * 26.0 + vec2(9.0, t * 1.4))) - 0.5) * 0.0035 * heat * up * depth;
	vec3 c = texture(TEXTURE, clamp(q, 0.001, 0.999)).rgb;
	if (forgotten > 0.5) {
		vec3 lost = texture(ruin, clamp(q, 0.001, 0.999)).rgb;
		lost = mix(vec3(dot(lost, vec3(0.3, 0.59, 0.11))), lost, 0.72) * vec3(0.72, 0.84, 0.88);
		float rough = (noise(uv * vec2(58.0, 33.0)) - 0.5) * 0.030 + (noise(uv * vec2(210.0, 120.0)) - 0.5) * 0.008;
		float e = -1.0;
		for (int i = 0; i < 5; i++) {
			float r = home[i].z * 0.215;
			if (r > 0.001) e = max(e, r - distance(uv * vec2(1.78, 1.0), home[i].xy * vec2(1.78, 1.0)) * (1.0 + 0.12 * sin(atan(uv.y - home[i].y, (uv.x - home[i].x) * 1.78) * 5.0 + float(i))) + rough);
		}
		// Homes come back with a clean torn edge; sky, hills and water only warm by degrees, so no seam crosses them.
		float land = smoothstep(0.36, 0.50, uv.y) * (1.0 - smoothstep(0.635, 0.665, uv.y));
		float soft = mix(0.15, 0.014, land);
		float back = smoothstep(-soft, soft, e - soft * 0.35 * (1.0 - land));
		c = mix(lost, c, back);
		c += vec3(1.0, 0.62, 0.24) * (smoothstep(-0.02, 0.0, e) * (1.0 - smoothstep(0.0, 0.016, e))) * mending * land * (0.42 + 0.1 * sin(t * 1.7 + uv.x * 20.0) * depth);
	}
	float glint = wat * smoothstep(0.82, 0.97, noise(vec2(q.x * 60.0, q.y * 240.0 - t * 0.9)));
	c += vec3(0.32, 0.4, 0.36) * glint * 0.5 * depth;
	float d = distance(uv * vec2(1.78, 1.0), light_at * vec2(1.78, 1.0));
	c += light.rgb * light.a * exp(-d * 2.6) * (0.92 + 0.08 * sin(t * 2.3) * depth);
	float far = smoothstep(0.62, 1.05, distance(UV, vec2(0.5, 0.42)));
	// hunger reddens the sky from the sun down; a changed boss drains the colour and lets embers crawl
	float hot = clamp(teeth * 0.5, 0.0, 1.0) * exp(-d * 1.5) * up;
	c = mix(c, c * vec3(1.35, 0.72, 0.5) + vec3(0.05, 0.0, 0.0), hot * (0.7 + 0.12 * sin(t * 3.1) * depth));
	float g = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(c, mix(vec3(g), c, 0.6) * vec3(1.12, 0.86, 0.84), rage * 0.75);
	float crawl = smoothstep(0.72, 0.9, noise(vec2(uv.x * 16.0 + t * 0.12, uv.y * 11.0 - t * 0.3)) * smoothstep(0.15, 0.6, far + side * 0.5));
	c += vec3(0.75, 0.22, 0.05) * crawl * rage * 0.4;
	c *= 1.0 - far * (0.42 + 0.2 * rage);
	c *= 1.0 - dim;
	// wider than the painting: a torn paper frame, cut in layers, stands in front of its edges
	if (aspect_x > 1.02) {
		float o = max(-uv.x, uv.x - 1.0) + 0.012;
		float tear = (noise(vec2(uv.y * 9.0, step(0.5, uv.x) * 7.0)) - 0.5) * 0.045 + (noise(vec2(uv.y * 46.0, step(0.5, uv.x) * 3.0)) - 0.5) * 0.012;
		for (int i = 0; i < 3; i++) {
			float f = float(i);
			float e = o + tear * (1.0 - f * 0.25) + sin(uv.y * (7.0 + f * 3.0) + f * 2.0) * 0.012 - f * 0.05;
			float cut = smoothstep(0.0, 0.0012, e);
			c *= 1.0 - 0.55 * smoothstep(-0.022, 0.0, e) * (1.0 - cut);
			vec3 sheet = mix(vec3(0.10, 0.27, 0.30), vec3(0.024, 0.078, 0.09), f * 0.5) * (0.92 + 0.12 * noise(uv * vec2(260.0, 150.0)));
			sheet += vec3(0.05, 0.07, 0.06) * smoothstep(0.9, 1.0, sin(e * 420.0 + sin(uv.y * 40.0) * 1.2)) * (1.0 - f * 0.3);
			sheet = mix(sheet, vec3(0.93, 0.80, 0.58), 1.0 - smoothstep(0.0022, 0.0034, e));
			c = mix(c, sheet, cut);
		}
	}
	COLOR = vec4(c, 1.0);
}
