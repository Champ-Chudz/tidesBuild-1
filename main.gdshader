shader_type spatial;
render_mode unshaded, blend_premul_alpha, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never;

const int MAX_LIGHTS = 8;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler3D noise_tex : repeat_enable, filter_linear;

uniform vec3 fog_color : source_color = vec3(0.02, 0.02, 0.03);
uniform vec3 player_pos;
uniform float clear_radius = 3.0;
uniform float dark_radius = 14.0;
uniform float density = 0.25;
uniform float noise_scale = 0.08;
uniform vec3 wind = vec3(0.02, 0.005, 0.01);
uniform float max_distance = 40.0;
uniform float glow_strength = 0.04;
uniform int steps : hint_range(4, 48) = 20;

uniform int light_count = 0;
uniform vec3 light_pos[MAX_LIGHTS];
uniform vec3 light_col[MAX_LIGHTS];
uniform float light_range[MAX_LIGHTS];

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

// Returns rgb = glow color, a = how much the fog is cleared
vec4 lights_at(vec3 p) {
	vec4 result = vec4(0.0);
	for (int j = 0; j < light_count; j++) {
		float a = 1.0 - smoothstep(0.0, light_range[j], distance(p, light_pos[j]));
		result.rgb += light_col[j] * a * a;
		result.a = max(result.a, a);
	}
	return result;
}

void fragment() {
	float depth = texture(depth_tex, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV, depth) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
#endif
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view.xyz /= view.w;
	vec3 surface = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	vec3 origin = INV_VIEW_MATRIX[3].xyz;

	vec3 ray = surface - origin;
	float len = length(ray);
	vec3 dir = ray / len;
	float step_size = min(len, max_distance) / float(steps);
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));

	vec3 color = vec3(0.0);
	float transmittance = 1.0;
	for (int i = 0; i < steps; i++) {
		vec3 p = origin + dir * (float(i) + jitter) * step_size;
		float n = texture(noise_tex, p * noise_scale + wind * TIME).r;
		float falloff = smoothstep(clear_radius, dark_radius, distance(p, player_pos));
		vec4 lit = lights_at(p);

		float d = density * falloff * n * 2.0 * (1.0 - lit.a);
		float absorbed = 1.0 - exp(-d * step_size);
		color += transmittance * absorbed * fog_color;
		transmittance *= 1.0 - absorbed;
	}

	float wall = smoothstep(clear_radius, dark_radius, distance(surface, player_pos));
	wall *= wall * (1.0 - lights_at(surface).a);

	float alpha = max(1.0 - transmittance, wall);
	color += fog_color * (alpha - (1.0 - transmittance));

	ALBEDO = color;
	ALPHA = alpha;
}
