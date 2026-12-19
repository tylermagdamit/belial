shader_type spatial;
render_mode cull_back, shadows_disabled, unshaded, depth_draw_alpha;

# Ethereal weapon conjure/dissolve — Death Stranding BT/chiral aesthetic
uniform vec4 glow_color : hint_color = vec4(0.2, 0.6, 1.0, 1.0);
uniform float dissolve : hint_range(0.0, 1.0) = 1.0;
uniform float edge_glow : hint_range(0.0, 3.0) = 1.5;
uniform float time : hint_range(0.0, 100.0) = 0.0;

void fragment() {
	# Use vertex color alpha as dissolve mask
	float d = dissolve;
	
	# Animated noise-like dissolve edge
	float noise = sin(time * 3.0 + COLOR.a * 10.0) * 0.1;
	float edge = smoothstep(d - 0.08 + noise, d + 0.08 + noise, abs(COLOR.a - d));
	
	ALBEDO = glow_color.rgb;
	ALPHA = glow_color.a * (1.0 - d) + edge * edge_glow;
}

void _process() {
	time += TIMESTEP;
}
