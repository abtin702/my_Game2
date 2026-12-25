shader_type canvas_item;
render_mode unshaded;

uniform sampler2D grain_tex : source_color, repeat_enable, filter_linear;
uniform float travel = 0.0;
varying vec2 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	float depth = max((local_pos.y - 142.0) / 345.0, 0.035);
	float z = 550.0 * (1.0 / depth - 1.0);
	float lateral = (local_pos.x - 480.0) / depth;
	vec2 uv = vec2(lateral, z + travel) / 190.0;
	vec3 grain = texture(grain_tex, uv).rgb;
	COLOR = vec4(grain, 0.32 * smoothstep(0.13, 0.48, depth));
}
