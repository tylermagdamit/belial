shader_type spatial;
render_mode cull_back, shadows_enabled;

# Surreal hit flash — brief ethereal white-blue pulse
uniform vec4 flash_color : hint_color = vec4(0.6, 0.8, 1.0, 1.0);
uniform float flash_intensity : hint_range(0.0, 3.0) = 1.0;

void fragment() {
	ALBEDO = ALBEDO * (1.0 - flash_intensity * 0.7) + flash_color.rgb * flash_intensity;
	EMISSION = flash_color.rgb * flash_intensity * 0.8;
}
