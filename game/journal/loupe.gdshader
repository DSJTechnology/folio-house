shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_never;

// The convex hand lens samples the visible region behind its own optical axis.
// Screen coordinates are derived from the real handle transform, including zoom.
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
varying vec2 lens_center;
varying vec2 lens_xy;
void vertex() {
	vec3 centre = vec3(-0.061, 0.010, 0.0);
	vec4 ndc = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(centre, 1.0);
	lens_center = vec2(0.5) + vec2(0.5, -0.5) * ndc.xy / ndc.w;
	lens_xy = (VERTEX - centre).xz / 0.0345;
}
void fragment() {
	float radius = length(lens_xy);
	vec2 uv = lens_center + (SCREEN_UV - lens_center) * (0.49 + 0.055 * radius * radius);
	vec3 behind = textureLod(scene, uv, 0.0).rgb;
	float edge = smoothstep(0.79, 1.0, radius);
	float streak = 1.0 - smoothstep(0.017, 0.13, abs(lens_xy.x + lens_xy.y * 0.19 + 0.73));
	ALBEDO = behind * vec3(0.996, 1.0, 1.025) + vec3(0.75, 0.89, 1.0) * (0.086 * edge + 0.075 * streak);
	ALPHA = 1.0;
}
