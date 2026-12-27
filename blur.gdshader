shader_type canvas_item;
uniform float blur: hint_range(0.0, 5.0) = 2.0;
uniform sampler2D screen: hint_screen_texture, filter_linear_mipmap;

void fragment() {
	COLOR = textureLod(screen, SCREEN_UV, blur);
}
