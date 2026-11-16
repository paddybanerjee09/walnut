shader_type canvas_item;

#include "res://cinematics/intro/shots/treehouse_grade.gdshaderinc"

uniform sampler2D arm_plate : source_color, filter_linear, repeat_disable;
uniform bool animating_pickup = false;

float soft_box(vec2 pixel, vec2 from, vec2 to, float feather) {
	vec2 edge = min(pixel - from, to - pixel);
	return smoothstep(0.0, feather, min(edge.x, edge.y));
}

void fragment() {
	const vec2 art_size = vec2(1672.0, 941.0);
	vec2 px = UV * art_size;
	// Keep the base room and desk; clear the old painted stacks using the
	// adjacent clean tabletop. The animated coins are a separate layer.
	float painted_coins = soft_box(px, vec2(1300.0, 623.0), vec2(1350.0, 652.0), 3.0);
	painted_coins = max(painted_coins, soft_box(px, vec2(1351.0, 615.0), vec2(1403.0, 650.0), 2.0));
	painted_coins = max(painted_coins, soft_box(px, vec2(1403.0, 603.0), vec2(1457.0, 648.0), 3.0));
	painted_coins = max(painted_coins, soft_box(px, vec2(1457.0, 623.0), vec2(1510.0, 652.0), 3.0));
	vec3 clean_wood = texture(TEXTURE, vec2(1529.0, px.y) / art_size).rgb;
	vec4 room = texture(TEXTURE, UV);
	room.rgb = mix(room.rgb, clean_wood, painted_coins);
	if (animating_pickup) {
		vec2 arm_uv = (px - vec2(1322.0, 541.0)) / vec2(111.0, 87.0);
		if (all(greaterThanEqual(arm_uv, vec2(0.0))) && all(lessThan(arm_uv, vec2(1.0)))) {
			vec4 plate = texture(arm_plate, arm_uv);
			room.rgb = mix(room.rgb, plate.rgb, plate.a);
		}
	}
	float trousers = soft_box(px, vec2(1265.0, 718.0), vec2(1440.0, 790.0), 9.0);
	trousers *= smoothstep(0.03, 0.13, room.g - room.r) * smoothstep(0.04, 0.14, room.g - room.b);
	room.rgb = mix(room.rgb, room.rgb * vec3(0.59, 0.82, 1.13) + vec3(0.0, 0.0, 0.055), trousers);
	COLOR = vec4(grade_treehouse(room.rgb), room.a);
}
