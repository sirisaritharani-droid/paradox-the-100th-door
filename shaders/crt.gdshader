shader_type canvas_item;
// Glass, scanlines and slow roll for the terminal screen.
uniform vec3 tint : source_color = vec3(0.70, 0.92, 0.86);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float edge = smoothstep(1.35, 0.35, length(p * vec2(0.92, 1.0)));
	float line = 0.5 + 0.5 * sin(FRAGCOORD.y * 2.1);
	float roll = smoothstep(0.0, 0.12, fract(UV.y - TIME * 0.07)) * smoothstep(0.24, 0.12, fract(UV.y - TIME * 0.07));
	float glow = 0.055 * edge + 0.012 * roll + 0.006 * sin(TIME * 47.0);
	COLOR = vec4(tint * glow * (0.75 + 0.25 * line) + vec3(0.006, 0.010, 0.011), 1.0);
}
