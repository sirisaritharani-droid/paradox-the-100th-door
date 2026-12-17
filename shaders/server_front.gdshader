shader_type spatial;
// Front of a server rack: stacked units, vent slots and status lights that blink when power is on.
uniform float seed = 0.0;
global uniform float facility_power;
varying vec2 at;
float hash(vec2 p) { return fract(sin(dot(p + seed, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() { at = UV; }
void fragment() {
	float units = 18.0;
	float row = floor(at.y * units);
	vec2 u = vec2(at.x, fract(at.y * units));
	float gap = step(u.y, 0.07) + step(0.95, u.y);
	float kind = hash(vec2(row, 3.0));
	float slots = kind > 0.35 ? step(0.5, fract(u.x * 34.0)) * step(0.28, u.y) * step(u.y, 0.78) * step(0.36, u.x) * step(u.x, 0.94) : 0.0;
	vec3 base = mix(vec3(0.035, 0.038, 0.042), vec3(0.085, 0.09, 0.095), hash(vec2(row, 9.0)));
	ALBEDO = mix(base, vec3(0.006), clamp(gap + slots, 0.0, 1.0));
	METALLIC = 0.55;
	ROUGHNESS = 0.48;
	vec2 g = vec2(u.x * 30.0, u.y * 3.0);
	vec2 id = floor(g);
	vec2 d = fract(g) - 0.5;
	float dot_ = smoothstep(0.34, 0.2, length(d * vec2(1.0, 0.75)));
	float h = hash(vec2(id.x + row * 37.0, id.y));
	float present = step(1.0, id.x) * step(id.x, 8.0) * step(0.45, h) * step(0.9, id.y) * step(id.y, 1.1);
	float blink = step(0.35, fract(TIME * (0.4 + h * 3.0) + h * 9.0));
	vec3 color = h > 0.93 ? vec3(1.0, 0.15, 0.05) : (h > 0.75 ? vec3(0.35, 0.7, 1.0) : vec3(0.3, 1.0, 0.55));
	EMISSION = color * dot_ * present * blink * facility_power * 2.6;
}
