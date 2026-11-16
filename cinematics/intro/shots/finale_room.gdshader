shader_type canvas_item;

#include "res://cinematics/intro/shots/treehouse_grade.gdshaderinc"

uniform sampler2D daylight_plate : source_color, filter_linear;
uniform sampler2D conversation_poses : source_color, filter_linear, repeat_disable;
uniform bool packing = true;
uniform int conversation_pose = -1;

float soft_box(vec2 pixel, vec2 from, vec2 to, float feather) {
	vec2 edge = min(pixel - from, to - pixel);
	return smoothstep(0.0, feather, min(edge.x, edge.y));
}

void fragment() {
	const vec2 art_size = vec2(1672.0, 941.0);
	vec2 px = UV * art_size;
	vec4 art = texture(TEXTURE, UV);
	// Each cell contains the complete painted Player and the unchanged art around it.
	vec2 cel_size = vec2(469.0, 618.0);
	vec2 cel_pixel = px - vec2(566.0, 263.0);
	if (conversation_pose >= 0 && all(greaterThanEqual(cel_pixel, vec2(0.0)))
			&& all(lessThan(cel_pixel, cel_size))) {
		cel_pixel = clamp(cel_pixel, vec2(0.5), cel_size - vec2(0.5));
		cel_pixel.x += float(conversation_pose) * cel_size.x;
		art = texture(conversation_poses, cel_pixel / (cel_size * vec2(3.0, 1.0)));
	}
	bool left_window = px.x < 298.0 && px.y > 65.0 && px.y < 590.0;
	bool right_window = px.x > 1260.0 && px.x < 1550.0 && px.y > 95.0 && px.y < 290.0;
	if (left_window || right_window) {
		art = texture(daylight_plate, UV);
	}
	vec4 costume_box = packing ? vec4(557.0, 303.0, 1010.0, 883.0) : vec4(572.0, 276.0, 929.0, 883.0);
	float costume = soft_box(px, costume_box.xy, costume_box.zw, 24.0);
	float olive = smoothstep(0.16, 0.32, art.g - art.b) * (1.0 - smoothstep(0.025, 0.15, art.r - art.g));
	art.rgb -= vec3(0.12, 0.04, 0.05) * costume * olive;
	COLOR = vec4(grade_treehouse(art.rgb), art.a);
}
