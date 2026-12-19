shader_type spatial;
render_mode cull_back, shadows_enabled, specular_ggx;

# Surreal Death Stranding-style rim highlight
# Ethereal blue rim that makes Heath's black tracksuit pop against muted backgrounds

uniform vec4 rim_color : hint_color = vec4(0.3, 0.5, 0.9, 1.0);
uniform float rim_power : hint_range(1.0, 12.0) = 5.0;
uniform float rim_strength : hint_range(0.0, 3.0) = 1.2;
uniform float time : hint_range(0.0, 100.0) = 0.0;

void fragment() {
	vec3 view_normal = normalize(NORMAL);
	vec3 view_dir = -normalize(VIEW_MATRIX[3].xyz - (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	float rim = 1.0 - max(dot(view_normal, view_dir), 0.0);
	rim = pow(rim, rim_power) * rim_strength;
	
	# Subtle pulse for surreal life-like quality
	float pulse = 0.85 + 0.15 * sin(time * 2.0);
	rim *= pulse;
	
	ALBEDO = ALBEDO * (1.0 - rim) + rim_color.rgb * rim;
	ALPHA = ALPHA * (1.0 - rim) + rim_color.a * rim;
}

void _process() {
	time += TIMESTEP;
}
