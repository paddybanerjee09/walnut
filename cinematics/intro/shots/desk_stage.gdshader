shader_type canvas_item;

#include "res://cinematics/intro/shots/treehouse_grade.gdshaderinc"

uniform sampler2D head_pose : source_color, filter_linear;
uniform bool change_head = false;
uniform float reach = 0.0;

float soft_box(vec2 pixel, vec2 from, vec2 to, float feather) {
	vec2 edge = min(pixel - from, to - pixel);
	return smoothstep(0.0, feather, min(edge.x, edge.y));
}

void fragment() {
	const vec2 art_size = vec2(1672.0, 941.0);
	vec2 px = UV * art_size;
	// Keep the base room and desk; clear the old painted stacks using the
	// adjacent clean tabletop. The animated coins are a separate layer.
	float near_coins = soft_box(px, vec2(1296.0, 615.0), vec2(1511.0, 654.0), 4.0);
	float tall_stack = soft_box(px, vec2(1401.0, 600.0), vec2(1462.0, 648.0), 5.0);
	vec3 clean_wood = texture(TEXTURE, vec2(1531.0 + (px.x - 1296.0) * 0.14, 630.0) / art_size).rgb;
	float arm = soft_box(px, vec2(1331.0, 513.0), vec2(1437.0, 624.0), 31.0);
	vec2 arm_offset = reach * arm * vec2(12.0, -19.0);
	vec4 room = texture(TEXTURE, (px - arm_offset) / art_size);
	room.rgb = mix(room.rgb, clean_wood, max(near_coins, tall_stack));
	if (change_head) {
		float head = soft_box(px, vec2(1154.0, 250.0), vec2(1411.0, 508.0), 15.0);
		room.rgb = mix(room.rgb, texture(head_pose, UV).rgb, head);
	}
	COLOR = vec4(grade_treehouse(room.rgb), room.a);
}
