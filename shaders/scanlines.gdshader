shader_type canvas_item;
void fragment() {
	float line = 0.5 + 0.5 * sin(FRAGCOORD.y * 2.1);
	vec2 p = UV * 2.0 - 1.0;
	COLOR = vec4(0.0, 0.0, 0.0, 0.20 * line + 0.55 * smoothstep(0.75, 1.5, length(p)));
}
