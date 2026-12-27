shader_type canvas_item;

uniform float surface_y = 0.0;                      // Welt-Y der Oberfläche
uniform float amplitude_px : hint_range(0.0, 2.0) = 1.0;
uniform float wave_speed = 2.0;
uniform float wave_freq = 0.8;
uniform vec4 tint : source_color = vec4(0.3, 0.8, 0.4, 1.0);
uniform float tint_strength : hint_range(0.0, 1.0) = 0.0;

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float below = step(surface_y, world_pos.y);
	// In ganzen Pixeln wackeln, damit es zur Pixelgrafik passt
	float shift = round(sin(world_pos.y * wave_freq + TIME * wave_speed) * amplitude_px);
	vec4 c = texture(TEXTURE, UV + vec2(shift * TEXTURE_PIXEL_SIZE.x * below, 0.0));
	c.rgb = mix(c.rgb, c.rgb * tint.rgb, tint_strength * below);
	COLOR = c;
}