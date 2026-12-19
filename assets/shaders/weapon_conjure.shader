shader_type spatial;
render_mode cull_back, shadows_disabled, unshaded;

uniform vec4 glow_color : hint_color = vec4(0.0, 0.8, 1.0, 1.0);
uniform float dissolve : hint_range(0.0, 1.0) = 1.0;
uniform float edge_glow : hint_range(0.0, 2.0) = 1.0;

void fragment() {
    // Use vertex color alpha or UV for dissolve mask if available
    float d = dissolve;
    if (d > 0.99) {
        discard;
    }
    float edge = smoothstep(d - 0.05, d + 0.05, abs(COLOR.a - d));
    ALBEDO = glow_color.rgb;
    ALPHA = glow_color.a * (1.0 - d) + edge * edge_glow;
}
