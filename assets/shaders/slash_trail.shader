shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_always, blend_add;

# Surreal slash ribbon — chiral/ethereal trail
uniform vec4 trail_color : hint_color = vec4(0.4, 0.7, 1.0, 1.0);
uniform float lifetime : hint_range(0.0, 1.0) = 1.0;
uniform float time : hint_range(0.0, 100.0) = 0.0;

void fragment() {
	ALBEDO = trail_color.rgb;
	# Subtle shimmer on the trail
	float shimmer = 0.8 + 0.2 * sin(time * 5.0 + COLOR.a * 20.0);
	ALPHA = trail_color.a * lifetime * COLOR.a * shimmer;
	ALPHA = clamp(ALPHA, 0.0, 1.0);
}

void _process() {
	time += TIMESTEP;
}
