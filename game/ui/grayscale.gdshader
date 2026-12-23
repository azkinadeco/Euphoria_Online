shader_type canvas_item;
// Heroes not owned yet: the art in cool grey and a little darker, so she is recognisable but clearly locked.
uniform float amount : hint_range(0.0, 1.0) = 0.95;
uniform float bright : hint_range(0.0, 1.5) = 0.9;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float l = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 g = vec3(l * 0.94, l * 0.97, l * 1.06);
	c.rgb = mix(c.rgb, g, amount) * bright;
	COLOR = c;
}
