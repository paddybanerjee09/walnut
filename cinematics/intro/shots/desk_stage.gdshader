shader_type canvas_item;

#include "res://cinematics/intro/shots/treehouse_grade.gdshaderinc"

uniform sampler2D empty_room : source_color, filter_linear;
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
	// Mask the painted hood and ears; the expression layer moves independently.
	float hood = 1.0 - smoothstep(0.96, 1.02, length((px - vec2(1284.0, 377.0)) / vec2(123.0, 108.0)));
	float ear_left = 1.0 - smoothstep(0.93, 1.02, length((px - vec2(1236.0, 294.0)) / vec2(35.0, 35.0)));
	float ear_right = 1.0 - smoothstep(0.93, 1.02, length((px - vec2(1354.0, 304.0)) / vec2(31.0, 34.0)));
	float mask = max(hood, max(ear_left, ear_right));
	room.rgb = mix(room.rgb, texture(empty_room, UV).rgb, mask);
	float trousers = soft_box(px, vec2(1265.0, 718.0), vec2(1440.0, 790.0), 9.0);
	trousers *= smoothstep(0.03, 0.13, room.g - room.r) * smoothstep(0.04, 0.14, room.g - room.b);
	room.rgb = mix(room.rgb, room.rgb * vec3(0.59, 0.82, 1.13) + vec3(0.0, 0.0, 0.055), trousers);
	COLOR = vec4(grade_treehouse(room.rgb), room.a);
}
