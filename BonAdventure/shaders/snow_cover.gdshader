// Winter festival only (scripts/world/festival.gd): a plain StandardMaterial3D look (one colour, or the
// colours in the vertices) with snow on what faces up. It takes the place of the material it copies, one
// for one, so nothing is drawn twice. Snow lies on roofs (anything above `roof_height`) and on green
// leaves at any height, never on floors, furniture or paths.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
uniform vec4 albedo : source_color = vec4(1.0);
uniform float roughness = 1.0;
uniform float metallic = 0.0;
uniform float specular = 0.5;
uniform bool vertex_colours = false;
uniform bool vertex_srgb = false;
uniform vec4 snow : source_color = vec4(0.93, 0.95, 1.0, 1.0);
uniform float roof_height = 2.6;
// 0 while the player is in a building (festival.gd set_indoors()): no snow on cupboards and upper floors.
global uniform float snow_lies;
#ifdef PICTURE
uniform sampler2D picture : source_color, repeat_enable, filter_linear_mipmap;
uniform vec2 uv_scale = vec2(1.0);
uniform vec2 uv_offset = vec2(0.0);
#endif
varying float cover;

void vertex() {
	vec3 colour = albedo.rgb;
	if (vertex_colours) {
		vec3 c = COLOR.rgb;
		if (vertex_srgb) {
			c = mix(pow((c + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
		}
		colour *= c;
	}
	COLOR.rgb = colour;
	float height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	vec3 up = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	float leaf = step(colour.r * 1.15, colour.g) * step(colour.b * 1.3, colour.g);
	cover = snow_lies * smoothstep(0.35, 0.75, up.y) * max(step(roof_height, height), leaf);
}

void fragment() {
	vec3 colour = COLOR.rgb;
#ifdef PICTURE
	colour *= texture(picture, UV * uv_scale + uv_offset).rgb;
#endif
	ALBEDO = mix(colour, snow.rgb, smoothstep(0.35, 0.65, cover));
	ROUGHNESS = roughness;
	METALLIC = metallic;
	SPECULAR = specular;
}
