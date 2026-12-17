shader_type spatial;
render_mode cull_disabled;

// Asphalt for the loop road, driveways and parking pads (see world_refinements.gd::
// road_surfaces). World-space, so ribbons and pads match where they meet. Static and
// opaque: faint wear patches plus a fine aggregate grain that fades with distance.
// Painted lines (16 Dec 2026, scripts/buildings/road_markings.gd): only the loop road's own
// material has `markings` on. Its UVs run across (x, 0..1) and along (y, town units) the road;
// `mask_tex` (one texel per 0.25 along) turns each line off at crossings and drive mouths:
// red the first edge line, green the dashed yellow centre line, blue the second edge line.
uniform vec4 base_color : source_color = vec4(0.345, 0.420, 0.431, 1.0);
uniform float patch_strength = 0.06;
uniform float grain_strength = 0.09;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform bool markings = false;
uniform sampler2D mask_tex : filter_linear, repeat_disable, hint_default_white;
uniform float mask_length = 1.0;
uniform float road_width = 10.8;
// Sizes in town units (1 = 1.3 m).
uniform float centre_width = 0.2;
uniform float dash_length = 2.4;
uniform float dash_period = 5.6;
uniform float edge_width = 0.15;
uniform float edge_inset = 0.45;
uniform vec3 centre_paint : source_color = vec3(0.95, 0.82, 0.42);
uniform vec3 edge_paint : source_color = vec3(0.94, 0.93, 0.88);
varying vec2 ground_position;
varying float view_distance;

void vertex() {
    vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    ground_position = world.xz;
    view_distance = distance(world, CAMERA_POSITION_WORLD);
}

void fragment() {
    float patches = texture(noise_tex, ground_position * 0.018).r - 0.5;
    float grain = texture(noise_tex, ground_position * 1.9 + vec2(0.37, 0.11)).r * 0.6
        + texture(noise_tex, ground_position * 4.7 + vec2(0.71, 0.23)).r * 0.4 - 0.5;
    float near = 1.0 - smoothstep(8.0, 45.0, view_distance);
    vec3 colour = base_color.rgb * (1.0 + patches * patch_strength * 2.0);
    colour *= 1.0 + grain * grain_strength * 2.0 * (0.3 + 0.7 * near);
    float roughness = 0.93;
    if (markings) {
        // Distance across and along the road, in town units; fwidth keeps the edges soft and
        // the lines from shimmering once they are thinner than a pixel.
        float across = UV.x * road_width;
        float along = UV.y;
        vec3 mask = texture(mask_tex, vec2(along / mask_length, 0.5)).rgb;
        float aa = fwidth(across) * 0.75 + 1e-4;
        float centre_d = abs(across - road_width * 0.5);
        float centre = clamp((centre_width * 0.5 - centre_d) / aa + 0.5, 0.0, 1.0);
        float phase = mod(along, dash_period);
        float aa_along = fwidth(along) * 0.75 + 1e-4;
        centre *= clamp((dash_length - phase) / aa_along + 0.5, 0.0, 1.0) * clamp(phase / aa_along + 0.5, 0.0, 1.0);
        centre *= mask.g;
        float first = clamp((edge_width * 0.5 - abs(across - edge_inset)) / aa + 0.5, 0.0, 1.0) * mask.r;
        float second = clamp((edge_width * 0.5 - abs(across - (road_width - edge_inset))) / aa + 0.5, 0.0, 1.0) * mask.b;
        // Lines thinner than a pixel fade instead of breaking up.
        float thin = clamp(edge_width / (aa * 2.0), 0.0, 1.0);
        float wear = 0.9 + grain * 0.5;
        vec3 painted = mix(colour, centre_paint * wear, centre * thin);
        painted = mix(painted, edge_paint * wear, max(first, second) * thin);
        roughness = mix(roughness, 0.8, max(centre, max(first, second)));
        colour = painted;
    }
    ALBEDO = colour;
    ROUGHNESS = roughness;
    SPECULAR = 0.2;
}
