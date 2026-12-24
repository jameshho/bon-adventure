shader_type spatial;

// Hospital floors and ceilings (31 Oct 2026; calmer since 23 Dec 2026,
// docs/evidence/civic-redraw-20261223): large pale stone tiles laid in world space, so the grid runs
// on unbroken across rooms and storeys, thin soft joints and a small inlay in each corner, both in a
// darker shade of the slab's own tint. No speckle and no tone per tile. A slab's underside is the
// ceiling of the storey below: plain, no grid. base_color is each slab's own floor or room tint.
uniform vec4 base_color : source_color = vec4(0.902, 0.886, 0.855, 1.0);
// 90 cm town tiles at the Apartment's 1.3 world scale.
uniform float tile_size = 1.17;
uniform float grout_width = 0.022;
uniform float inlay = 0.1;
uniform vec4 pale : source_color = vec4(0.945, 0.925, 0.875, 1.0);
varying vec2 floor_position;
varying float up;

void vertex() {
    floor_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
    up = NORMAL.y;
}

void fragment() {
    vec2 edge = (0.5 - abs(fract(floor_position / tile_size) - 0.5)) * tile_size;
    // As wide as a pixel at least, and fainter instead: far floors do not shimmer.
    float pixel = fwidth(floor_position.x) + fwidth(floor_position.y);
    float joint = 1.0 - smoothstep(grout_width * 0.5, grout_width * 0.5 + pixel, min(edge.x, edge.y));
    float corner = 1.0 - smoothstep(inlay, inlay + pixel, edge.x + edge.y);
    float fade = 1.0 / (1.0 + pixel * 12.0);
    vec3 tile = mix(base_color.rgb, pale.rgb, 0.45);
    ALBEDO = up < -0.5 ? pale.rgb : mix(tile, base_color.rgb * 0.72, max(joint * 0.42, corner * 0.48) * fade);
    ROUGHNESS = 0.8;
    SPECULAR = 0.25;
}
