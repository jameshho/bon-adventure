shader_type canvas_item;
render_mode unshaded;
// The drawn ground of the town map (tools/bake_town_map.gd): each mask is one kind of ground in
// the real town, softened so its outline is round; 0.5 is its edge. Tool only, not used in play.
uniform sampler2DArray masks : filter_linear;
// The masks' order, as bake_town_map.gd MASKS.
const float beach = 0.0;
const float beach_wide = 1.0;
const float land = 2.0;
const float park = 3.0;
const float walk = 4.0;
const float road = 5.0;
const float yard = 6.0;
const float path = 7.0;
const float water = 8.0;
const float water_wide = 9.0;
const float isle = 10.0;
const float runway = 11.0;
const float marks = 12.0;
const float wood = 13.0;
const float zoo = 14.0;
const float plaza = 15.0;
const float sand = 16.0;
const float flowers = 17.0;
const float bridge = 18.0;

vec3 c(int hex) {
	return vec3(float((hex >> 16) & 255), float((hex >> 8) & 255), float(hex & 255)) / 255.0;
}

// 1 inside the mask, with a soft pixel edge at level `at`.
float inside(float mask, vec2 uv, float at) {
	float m = texture(masks, vec3(uv, mask)).r;
	float w = max(fwidth(m), 0.004) * 0.8;
	return smoothstep(at - w, at + w, m);
}

void fragment() {
	vec2 uv = UV;
	float far = texture(masks, vec3(uv, beach_wide)).r;
	vec3 sea = mix(c(0x8bd3e0), c(0xaee5e6), smoothstep(0.02, 0.45, far));
	// Two gentle rings of light water round the beach.
	float w = max(fwidth(far), 0.0005);
	sea = mix(sea, c(0xc9f0ec), (1.0 - smoothstep(w, w * 2.4, abs(far - 0.13))) * 0.75);
	sea = mix(sea, c(0xd6f5f0), smoothstep(0.27, 0.27 + w * 1.5, far));
	vec3 col = sea;
	// Beach with a white foam line, then grass with a darker lip.
	col = mix(col, c(0xffffff), inside(beach, uv, 0.12));
	col = mix(col, c(0xfbe7bd), inside(beach, uv, 0.5));
	col = mix(col, c(0xf3d8a2), inside(land, uv, 0.12));
	col = mix(col, c(0x9ccf6f), inside(land, uv, 0.42));
	col = mix(col, c(0xc3e59a), inside(land, uv, 0.72));
	// Roads: white kerb, warm road.
	col = mix(col, c(0xa8d47c), inside(walk, uv + vec2(0.0, -0.0022), 0.35));
	col = mix(col, c(0xfffaf0), inside(walk, uv, 0.35));
	col = mix(col, c(0xfffaf0), inside(yard, uv, 0.18));
	col = mix(col, c(0xf0e0c4), inside(yard, uv, 0.5));
	col = mix(col, c(0xe9d5b4), inside(road, uv, 0.5));
	float in_park = inside(park, uv, 0.5);
	col = mix(col, c(0xb2dc86), in_park * (1.0 - inside(walk, uv, 0.35)));
	col = mix(col, c(0xc99a62), inside(zoo, uv, 0.24));
	col = mix(col, c(0xcfe9a4), inside(zoo, uv, 0.5));
	col = mix(col, c(0xe6cf9c), inside(sand, uv, 0.2));
	col = mix(col, c(0xfdeec9), inside(sand, uv, 0.5));
	// Park paths.
	col = mix(col, c(0x98cb6d), inside(path, uv, 0.16) * in_park);
	col = mix(col, c(0xfbefd6), inside(path, uv, 0.42));
	col = mix(col, c(0xe2cda3), inside(plaza, uv, 0.2));
	col = mix(col, c(0xfbefd6), inside(plaza, uv, 0.5));
	col = mix(col, c(0xf6a9b4), inside(flowers, uv, 0.4));
	// Lake.
	col = mix(col, c(0xfffaf0), inside(water, uv, 0.18));
	vec3 lake = mix(c(0xa5e2ea), c(0x74c6de), smoothstep(0.55, 0.95, texture(masks, vec3(uv, water_wide)).r));
	col = mix(col, lake, inside(water, uv, 0.5));
	col = mix(col, c(0xfbe7bd), inside(isle, uv, 0.3));
	col = mix(col, c(0xb2dc86), inside(isle, uv, 0.6));
	col = mix(col, c(0xc7ad84), inside(bridge, uv, 0.25));
	col = mix(col, c(0xfdf0d8), inside(bridge, uv, 0.6));
	// Runway.
	col = mix(col, c(0xfffaf0), inside(runway, uv, 0.16));
	col = mix(col, c(0xb4c3cf), inside(runway, uv, 0.5));
	col = mix(col, c(0xfffdf7), clamp(texture(masks, vec3(uv, marks)).r * 1.6, 0.0, 1.0));
	// Piers.
	col = mix(col, c(0xb98a58), inside(wood, uv, 0.25));
	col = mix(col, c(0xe3b780), inside(wood, uv, 0.55));
	COLOR = vec4(col, 1.0);
}
