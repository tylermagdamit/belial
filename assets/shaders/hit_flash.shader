shader_type spatial;
render_mode cull_back, shadows_enabled;

uniform vec4 flash_color : hint_color = vec4(1.0, 0.4, 0.4, 1.0);
uniform float flash_intensity : hint_range(0.0, 2.0) = 1.0;

void fragment() {
    ALBEDO = ALBEDO * (1.0 - flash_intensity) + flash_color.rgb * flash_intensity;
    EMISSION = flash_color.rgb * flash_intensity * 0.5;
}
