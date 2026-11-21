shader_type canvas_item;

// Modified version of this
// It was not working very well
// FIXME: still not working very well
// I think
// Source: https://godotshaders.com/shader/2d-foliage-wind-effect/
// CC0 license

// See also
// https://godotshaders.com/shader/2d-wind-sway-tree-grass-motion-shader-2/
// https://godotshaders.com/shader/2d-wind-sway/
// https://godotshaders.com/shader/2d-pixel-perfect-wind-sway-effect/

uniform bool render_noise = false;
uniform sampler2D noise_texture : repeat_enable; // set in inspector
uniform float amplitude : hint_range(0.0, 0.5, 0.01) = 0.2;
uniform float time_scale : hint_range(0.0, 5.0, 0.01) = 0.04;
uniform float noise_scale : hint_range(0.0, 2.0, 0.0001) = 0.001;
uniform float rotation_strength : hint_range(0.0, 5.0, 0.1) = 1;
uniform vec2 rotation_pivot = vec2(0.5, 1);
varying vec2 world_position;

void vertex(){
    world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

vec2 get_sample_pos(vec2 pos, float scale, float offset) {
	pos *= scale;
	pos += offset;
	return pos;
}

vec2 rotate_vec(vec2 vec, vec2 pivot, float rotation) {
	float cosa = cos(rotation);
	float sina = sin(rotation);
	vec -= pivot;
	return vec2(
		cosa * vec.x - sina * vec.y,
		cosa * vec.y + sina * vec.x
	) + pivot;
}

void fragment() {
	// get noise from texture
	vec2 noise_sample_pos = get_sample_pos(world_position, noise_scale, TIME * time_scale);
	float noise_amount = texture(noise_texture, noise_sample_pos).r - 0.5f;

	// get rotation position around a pivot
	float rotation = amplitude * noise_amount;
	vec2 rotated_uvs = rotate_vec(UV, rotation_pivot, rotation);

	// blend original uvs and rotated uvs based on distance to pivot
	float dist = distance(UV, rotation_pivot);
	//COLOR = vec4(dist);
	//dist = smoothstep(0.5, 1.0, dist);
	if (UV.y > 0.3) {
		dist = 0.0;
	}
	dist = dist * rotation_strength;
	vec2 result_uvs = mix(UV, rotated_uvs, dist);

	// output color
	//COLOR = vec4(UV.y, UV.y,UV.y, 1.0);
	COLOR = texture(TEXTURE, result_uvs);

	// optional, preview noise texture for debugging
	if (render_noise) {
		vec4 noise_color = texture(noise_texture, noise_sample_pos);
		COLOR = noise_color;
	}
}