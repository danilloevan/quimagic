shader_type canvas_item;
render_mode blend_add, unshaded;

uniform float sweep_progress : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float diagonal = UV.x + 0.45 * UV.y;
	float sweep = mix(-0.25, 1.70, sweep_progress);
	float band = 1.0 - smoothstep(0.015, 0.22, abs(diagonal - sweep));
	vec2 edge = smoothstep(vec2(0.01), vec2(0.18), UV)
		* smoothstep(vec2(0.01), vec2(0.18), 1.0 - UV);
	float grain = fract(sin(dot(floor(UV * vec2(80.0, 40.0)), vec2(12.9898, 78.233))) * 43758.5453);
	COLOR = vec4(1.0, 0.76, 0.37, band * edge.x * edge.y * mix(0.18, 0.29, grain));
}
