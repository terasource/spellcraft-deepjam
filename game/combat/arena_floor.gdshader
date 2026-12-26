shader_type spatial;
varying vec2 point;

void vertex() {
	point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float line(float d, float width) {
	float aa = max(fwidth(d), 0.001);
	return 1.0 - smoothstep(width, width + aa, abs(d));
}

void fragment() {
	vec2 p = abs(point);
	vec2 tile = abs(fract(point / 2.0 + 0.5) - 0.5);
	float radius = length(p);
	float border = min(8.0 - p.x, 6.0 - p.y);
	float joint = line(min(tile.x, tile.y), 0.002);
	float rim = line(border - 0.46, 0.018) + line(border - 0.58, 0.008);
	float seal = line(radius - 2.8, 0.018) + line(radius - 2.68, 0.006);
	float diamond = line(p.x + p.y - 1.2, 0.016) + line(p.x + p.y - 0.52, 0.012);
	vec3 stone = mix(vec3(0.036, 0.062, 0.10), vec3(0.095, 0.156, 0.18), smoothstep(0.0, 4.5, border));
	ALBEDO = mix(stone * (1.0 - 0.26 * joint), vec3(0.43, 0.33, 0.16), clamp(rim + seal + diamond, 0.0, 1.0));
	ROUGHNESS = 0.93;
}
