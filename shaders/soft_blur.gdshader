shader_type canvas_item;

uniform float amount : hint_range(0.0, 1.0) = 0.4;   // 0 = scharf, 1 = volle 1-Pixel-Unschärfe
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 sum = vec4(0.0);
	float total = 0.0;

	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			float w = (x == 0 && y == 0) ? 4.0 : ((x == 0 || y == 0) ? 2.0 : 1.0);
			vec4 c = texture(TEXTURE, UV + vec2(float(x), float(y)) * px);
			sum += vec4(c.rgb * c.a, c.a) * w;   // vormultipliziert, sonst entstehen dunkle Ränder
			total += w;
		}
	}
	sum /= total;

	vec4 o = texture(TEXTURE, UV);
	vec4 sharp = vec4(o.rgb * o.a, o.a);

	vec4 result = mix(sharp, sum, amount);
	vec3 rgb = result.a > 0.0 ? result.rgb / result.a : vec3(0.0);
	COLOR = vec4(rgb, result.a * opacity);
}