// Winter festival only (scripts/world/festival.gd): slow snow round the camera, moved here on the graphics
// chip, so no script runs for it. One MultiMesh; INSTANCE_CUSTOM is each flake's own place in the box.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform vec4 snow : source_color = vec4(0.96, 0.97, 1.0, 1.0);
uniform vec3 box = vec3(26.0, 13.0, 26.0);
uniform float fall = 0.9;

void vertex() {
	vec3 home = INSTANCE_CUSTOM.xyz * box;
	home.y -= TIME * fall * (0.7 + 0.6 * INSTANCE_CUSTOM.w);
	home.xz += vec2(sin(TIME * 0.5 + INSTANCE_CUSTOM.w * 40.0), cos(TIME * 0.4 + INSTANCE_CUSTOM.x * 40.0)) * 0.5;
	vec3 middle = CAMERA_POSITION_WORLD + vec3(0.0, 1.0, 0.0);
	vec3 place = middle + mod(home - middle, box) - box * 0.5;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(place + VERTEX * (0.7 + 0.6 * INSTANCE_CUSTOM.w), 1.0);
}

void fragment() {
	ALBEDO = snow.rgb;
}
