shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float outline_width = 1.0;

void fragment() {
	vec4 color = texture(TEXTURE, UV);

	float alpha = color.a;

	if (alpha == 0.0) {
		vec2 pixel_size = TEXTURE_PIXEL_SIZE * outline_width;

		float surrounding_alpha = 0.0;

		surrounding_alpha += texture(TEXTURE, UV + vec2(pixel_size.x, 0.0)).a;
		surrounding_alpha += texture(TEXTURE, UV + vec2(-pixel_size.x, 0.0)).a;
		surrounding_alpha += texture(TEXTURE, UV + vec2(0.0, pixel_size.y)).a;
		surrounding_alpha += texture(TEXTURE, UV + vec2(0.0, -pixel_size.y)).a;

		if (surrounding_alpha > 0.0) {
			color = outline_color;
		}
	}

	COLOR = color;
}