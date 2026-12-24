shader_type canvas_item;
render_mode unshaded;
// One little picture on the town map (tools/bake_town_map.gd): the rendered building with a thick
// cream rim, a fine darker line round it and a soft shadow. Tool only, not used in play.
uniform float rim = 6.0;
uniform float line = 1.6;
uniform vec4 rim_color : source_color = vec4(1.0, 0.992, 0.969, 1.0);
uniform vec4 line_color : source_color = vec4(0.086, 0.325, 0.416, 0.55);

float grown(sampler2D tex, vec2 uv, vec2 px, float r) {
	float a = texture(tex, uv).a;
	for (int ring = 1; ring <= 3; ring++) {
		for (int i = 0; i < 24; i++) {
			float t = float(i) / 24.0 * TAU;
			a = max(a, texture(tex, uv + vec2(cos(t), sin(t)) * px * r * float(ring) / 3.0).a);
		}
	}
	return a;
}

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 body = texture(TEXTURE, UV);
	float shade = 0.0;
	for (int i = 0; i < 24; i++) {
		float t = float(i) / 24.0 * TAU;
		shade += texture(TEXTURE, UV + vec2(cos(t) * rim * 1.1, sin(t) * rim * 0.9 - rim * 1.1) * px).a / 24.0;
	}
	vec4 col = vec4(line_color.rgb, shade * 0.28);
	float edge = grown(TEXTURE, UV, px, rim + line);
	float white = grown(TEXTURE, UV, px, rim);
	col = mix(col, vec4(line_color.rgb, max(line_color.a, col.a)), edge * line_color.a);
	col = mix(col, rim_color, white);
	col.rgb = mix(col.rgb, body.rgb / max(body.a, 0.001), body.a);
	col.a = max(col.a, body.a);
	COLOR = col;
}
