shader_type canvas_item;
// Film grain and vignette over the 3D view.
uniform float grain = 0.032;
uniform float vignette = 0.55;
uniform vec4 flash : source_color = vec4(0.0);
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	float n = hash(floor(FRAGCOORD.xy * 0.75) + fract(TIME * 7.0) * 91.0) - 0.5;
	float r = length((UV - 0.5) * vec2(1.25, 1.1));
	float dark = smoothstep(0.35, 0.95, r) * vignette;
	// Black or white at low alpha gives grain without reading the screen back.
	vec3 c = n > 0.0 ? vec3(1.0) : vec3(0.0);
	float a = abs(n) * grain * 2.0;
	COLOR = vec4(mix(c, vec3(0.0), dark / max(dark + a, 0.0001)), clamp(a + dark, 0.0, 1.0));
	COLOR = mix(COLOR, vec4(flash.rgb, 1.0), flash.a);
}
