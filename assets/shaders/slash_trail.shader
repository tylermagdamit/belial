shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_always;

uniform vec4 trail_color : hint_color = vec4(1.0, 0.9, 0.7, 1.0);
uniform float lifetime : hint_range(0.0, 1.0) = 1.0;

void fragment() {
    ALBEDO = trail_color.rgb;
    ALPHA = trail_color.a * lifetime * COLOR.a;
    // Additive over dark surfaces
    ALPHA = clamp(ALPHA, 0.0, 1.0);
}
