shader_type spatial;
// Clouds and stars around the camera (scripts/world/sky_decor.gd, 23 Dec 2026). VERTEX is a direction from the
// camera, so the graphics chip keeps them in place and no script runs for it. Unshaded, opaque, no fog.
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;

uniform vec4 light : source_color = vec4(1.0);
uniform vec4 shade : source_color = vec4(0.85, 0.93, 0.97, 1.0);
// Metres from the camera, just inside its far limit.
uniform float reach = 115.0;
// Stars only: NORMAL is the star's middle, COLOR.g its own moment in the twinkle.
uniform float twinkle = 0.0;

void vertex() {
	vec3 toward = mix(VERTEX, NORMAL, twinkle * (0.5 + 0.5 * sin(TIME * 1.4 + COLOR.g * 40.0)));
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(CAMERA_POSITION_WORLD + toward * reach, 1.0);
}

void fragment() {
	ALBEDO = mix(shade.rgb, light.rgb, COLOR.r);
}
