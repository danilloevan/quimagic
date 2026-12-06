shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float convergence : hint_range(0.0, 1.0) = 0.0;
uniform vec2 hidra_uv = vec2(0.445, 0.56);
uniform vec2 miriam_uv = vec2(0.925, 0.42);
uniform vec2 viewport_aspect = vec2(1.7778, 1.0);
uniform vec4 glow_tint : source_color = vec4(1.0, 0.48, 0.10, 1.0);
uniform float single_focus : hint_range(0.0, 1.0) = 0.0;

float segment_distance(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;
	float denom = max(dot(ab, ab), 0.0001);
	float t = clamp(dot(p - a, ab) / denom, 0.0, 1.0);
	return length(p - (a + ab * t));
}

void fragment() {
	if (intensity <= 0.001) {
		COLOR = vec4(0.0, 0.0, 0.0, 0.0);
	} else if (single_focus > 0.5) {
		vec2 p = SCREEN_UV * viewport_aspect;
		vec2 c_hidra = hidra_uv * viewport_aspect;
		vec2 d_h = p - c_hidra;
		float dist_h = length(d_h);

		float radius_h = mix(0.18, 0.32, convergence);
		float field = smoothstep(radius_h, 0.0, dist_h);

		float t = TIME * (3.6 + convergence * 3.4);
		float wave_h = sin(dist_h * 38.0 - t * 2.5) * field;

		vec2 dir_h = d_h / max(dist_h, 0.001);
		vec2 swirl_h = vec2(-dir_h.y, dir_h.x) * field * (0.016 + 0.028 * convergence);
		vec2 ripple_offset = dir_h * wave_h * (0.012 + 0.016 * convergence);
		vec2 total_offset = (ripple_offset + swirl_h) * intensity;
		vec2 displaced_uv = clamp(SCREEN_UV + total_offset, vec2(0.002), vec2(0.998));

		vec2 chroma = total_offset * (0.40 + 0.55 * convergence);
		float r = texture(screen_texture, clamp(displaced_uv + chroma, vec2(0.002), vec2(0.998))).r;
		float g = texture(screen_texture, displaced_uv).g;
		float b = texture(screen_texture, clamp(displaced_uv - chroma, vec2(0.002), vec2(0.998))).b;
		vec3 warped_rgb = vec3(r, g, b);

		float ring_h = smoothstep(0.04, 0.35, field) * (1.0 - smoothstep(0.55, 0.98, field));
		float glow = clamp(ring_h * 0.85 + field * convergence * 0.55, 0.0, 1.0);
		vec3 final_rgb = mix(warped_rgb, glow_tint.rgb * 1.25, glow * intensity * (0.42 + 0.44 * convergence));

		float alpha = smoothstep(0.02, 0.22, field) * intensity;
		COLOR = vec4(final_rgb, alpha);
	} else {
		vec2 p = SCREEN_UV * viewport_aspect;
		vec2 c_hidra = hidra_uv * viewport_aspect;
		vec2 c_miriam = miriam_uv * viewport_aspect;
		vec2 c_mid = (c_hidra + c_miriam) * 0.5;

		// Em convergência máxima, os dois polos puxam em direção ao centro entre Hidra e Miriam
		vec2 p_hidra = mix(c_hidra, c_mid, convergence * 0.35);
		vec2 p_miriam = mix(c_miriam, c_mid, convergence * 0.35);

		vec2 d_h = p - p_hidra;
		vec2 d_m = p - p_miriam;
		float dist_h = length(d_h);
		float dist_m = length(d_m);
		float dist_bridge = segment_distance(p, p_hidra, p_miriam);

		float radius_h = mix(0.24, 0.34, convergence);
		float radius_m = mix(0.22, 0.32, convergence);
		float radius_b = mix(0.11, 0.24, convergence);

		float field_h = smoothstep(radius_h, 0.0, dist_h);
		float field_m = smoothstep(radius_m, 0.0, dist_m);
		float field_b = smoothstep(radius_b, 0.0, dist_bridge) * (0.28 + 0.72 * convergence);
		float field = clamp(max(max(field_h, field_m), field_b), 0.0, 1.0);

		float t = TIME * (3.2 + convergence * 3.0);
		float wave_h = sin(dist_h * 34.0 - t * 2.2) * field_h;
		float wave_m = sin(dist_m * 34.0 - t * 2.2 + 1.1) * field_m;

		vec2 dir_h = d_h / max(dist_h, 0.001);
		vec2 dir_m = d_m / max(dist_m, 0.001);
		vec2 swirl_h = vec2(-dir_h.y, dir_h.x) * field_h * (0.010 + 0.022 * convergence);
		vec2 swirl_m = vec2(dir_m.y, -dir_m.x) * field_m * (0.010 + 0.022 * convergence);

		vec2 ripple_offset = (dir_h * wave_h + dir_m * wave_m) * (0.011 + 0.015 * convergence);
		vec2 total_offset = (ripple_offset + swirl_h + swirl_m) * intensity;
		vec2 displaced_uv = clamp(SCREEN_UV + total_offset, vec2(0.002), vec2(0.998));

		// Dispersão cromática quente sutil apenas no interior da anomalia
		vec2 chroma = total_offset * (0.35 + 0.55 * convergence);
		float r = texture(screen_texture, clamp(displaced_uv + chroma, vec2(0.002), vec2(0.998))).r;
		float g = texture(screen_texture, displaced_uv).g;
		float b = texture(screen_texture, clamp(displaced_uv - chroma, vec2(0.002), vec2(0.998))).b;
		vec3 warped_rgb = vec3(r, g, b);

		// Halo âmbar-alaranjado energético ao redor dos campos e da ponte entre as duas personagens
		float ring_h = smoothstep(0.04, 0.35, field_h) * (1.0 - smoothstep(0.55, 0.98, field_h));
		float ring_m = smoothstep(0.04, 0.35, field_m) * (1.0 - smoothstep(0.55, 0.98, field_m));
		float glow = clamp((ring_h + ring_m) * 0.65 + field_b * 0.55 + field * convergence * 0.55, 0.0, 1.0);
		vec3 final_rgb = mix(warped_rgb, glow_tint.rgb * 1.15 + vec3(0.18, 0.08, 0.0), glow * intensity * (0.36 + 0.44 * convergence));

		float alpha = smoothstep(0.02, 0.22, field) * intensity;
		COLOR = vec4(final_rgb, alpha);
	}
}
