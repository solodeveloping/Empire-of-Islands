shader_type canvas_item;

// From https://godotshaders.com/shader/simple-paper-like-illustration-effect/
// CC0 license

// FIXME: implement this?

uniform float cut: hint_range(0.0, 0.97, 0.01) = 2.0;
uniform sampler2D paper_tex: repeat_enable, source_color;

float get_pixel(sampler2D tex, vec2 uv, vec2 offset) {
	return step(cut, 1.0 - distance(texture(tex, uv), texture(tex, uv + offset)));
}

void vertex() {
	//Called for every vertex the material is visible on.
}

void fragment() {
	
	//outline
	vec2 ps = TEXTURE_PIXEL_SIZE;
	vec2 uv = UV;
	float pixel = get_pixel(TEXTURE, uv, vec2(ps.x, 0.0)) * 
					get_pixel(TEXTURE, uv, vec2(-ps.x, 0.0)) *
					get_pixel(TEXTURE, uv, vec2(0.0, ps.y)) * 
					get_pixel(TEXTURE, uv, vec2(0.0, -ps.y));
	COLOR = vec4(texture(TEXTURE, UV) .rgb * vec3(pixel), 1.0);
	
	
	//noise_texture
	COLOR *= texture(paper_tex, UV);
	// Called for every pixel the material is visible on.
}
