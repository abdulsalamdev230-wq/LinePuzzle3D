shader_type canvas_item;

// Reference-matched backdrop. Four corner colours build the soft mesh gradient
// seen in the supplied key art (sunny gold for the splash, pastel blue / teal /
// lavender / pink for menus and gameplay). Two drifting radial glows, optional
// light rays and sparse plus-shaped sparkles keep it alive without noise.

uniform vec4 top_left : source_color = vec4(1.0, 0.84, 0.24, 1.0);
uniform vec4 top_right : source_color = vec4(1.0, 0.77, 0.12, 1.0);
uniform vec4 bottom_left : source_color = vec4(1.0, 0.69, 0.08, 1.0);
uniform vec4 bottom_right : source_color = vec4(1.0, 0.58, 0.04, 1.0);
uniform vec4 glow_color : source_color = vec4(1.0, 0.95, 0.66, 1.0);
uniform vec4 glow_color_2 : source_color = vec4(1.0, 0.99, 0.93, 1.0);
uniform vec2 glow_pos = vec2(0.5, 0.32);
uniform vec2 glow_pos_2 = vec2(0.82, 0.72);
uniform float glow_strength = 0.55;
uniform float glow_strength_2 = 0.18;
uniform float glow_radius = 0.62;
uniform float sparkle = 1.0;
uniform float rays = 1.0;
uniform float vignette = 0.05;
uniform float t = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	vec3 top = mix(top_left.rgb, top_right.rgb, smoothstep(0.0, 1.0, uv.x));
	vec3 bottom = mix(bottom_left.rgb, bottom_right.rgb, smoothstep(0.0, 1.0, uv.x));
	vec3 col = mix(top, bottom, smoothstep(0.0, 1.0, uv.y));

	// Large soft glows: the sunny splash uses one warm core, pastel screens use
	// a teal core plus a pink edge glow.
	vec2 g1 = glow_pos + vec2(sin(t * 0.21) * 0.025, cos(t * 0.17) * 0.02);
	float d1 = distance(uv, g1);
	col = mix(col, glow_color.rgb, smoothstep(glow_radius, 0.0, d1) * glow_strength);
	vec2 g2 = glow_pos_2 + vec2(cos(t * 0.19) * 0.03, sin(t * 0.23) * 0.025);
	float d2 = distance(uv, g2);
	col = mix(col, glow_color_2.rgb, smoothstep(glow_radius * 0.85, 0.0, d2) * glow_strength_2);

	// Soft sun rays fanning from the main glow, as in the splash key art.
	if (rays > 0.001) {
		float ang = atan(uv.y - g1.y, uv.x - g1.x);
		float beam = pow(0.5 + 0.5 * sin(ang * 11.0 + 0.6), 10.0);
		float fall = smoothstep(1.05, 0.05, d1);
		col = mix(col, vec3(1.0, 0.99, 0.90), beam * fall * 0.16 * rays);
	}

	// Sparse plus-shaped sparkles; only a few cells light up so it reads as
	// confetti dust rather than a pattern.
	if (sparkle > 0.001) {
		vec2 scaled = uv * vec2(9.0, 15.0);
		vec2 grid = floor(scaled);
		vec2 cell = fract(scaled) - 0.5;
		float h = hash(grid);
		float twinkle = 0.45 + 0.55 * sin(t * 1.4 + h * 6.283);
		float star = smoothstep(0.10, 0.0, abs(cell.x)) * smoothstep(0.30, 0.0, abs(cell.y))
			+ smoothstep(0.10, 0.0, abs(cell.y)) * smoothstep(0.30, 0.0, abs(cell.x));
		col = mix(col, vec3(1.0, 1.0, 0.97), step(0.90, h) * clamp(star, 0.0, 1.0) * twinkle * 0.55 * sparkle);
	}

	float vig = smoothstep(1.10, 0.35, distance(uv, vec2(0.5, 0.48)));
	col *= mix(1.0 - vignette, 1.0, vig);
	COLOR = vec4(col, 1.0);
}
