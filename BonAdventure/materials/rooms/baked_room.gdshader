// Room surfaces with their light baked in (13 Dec 2026, tools/light_bake.gd;
// docs/guides/performance/README.md "Baked room light"). Vertex colour: rgb = the surface's own
// colour (sRGB), a = the light there (lamps, corners) over LIGHT_MAX. room_light is one global
// (project.godot [shader_globals]) that day_night.gd sets to the indoor fill, so rooms follow the
// time of day and the fill like everything else in them. No sun, lamp, probe or reflection is
// worked out per pixel.
shader_type spatial;
render_mode unshaded, shadows_disabled;

global uniform vec3 room_light;
// The same number as tools/light_bake.gd LIGHT_MAX.
const float LIGHT_MAX = 1.3;

void vertex() {
	vec3 colour = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	colour *= room_light * (COLOR.a * LIGHT_MAX);
	// The Compatibility renderer takes ALBEDO as sRGB; without this step every deep colour came
	// out near black (wood dark brown, blue navy).
	COLOR.rgb = OUTPUT_IS_SRGB ? 1.055 * pow(max(colour, vec3(0.0)), vec3(1.0 / 2.4)) - vec3(0.055) : colour;
}

void fragment() {
	ALBEDO = COLOR.rgb;
}
