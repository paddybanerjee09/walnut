shader_type canvas_item;

#include "res://cinematics/intro/shots/treehouse_grade.gdshaderinc"

uniform sampler2D daylight_plate : source_color, filter_linear;
uniform bool packing = true;
uniform float gesture = 0.0;

float soft_box(vec2 pixel, vec2 from, vec2 to, float feather) {
	vec2 edge = min(pixel - from, to - pixel);
	return smoothstep(0.0, feather, min(edge.x, edge.y));
}

// The two painted poses have different head silhouettes. Rebuild the wall
// behind the moving head from the same boards and horizontal rail.
float painted_hood(vec2 px, vec2 center, vec2 radius) {
	return 1.0 - smoothstep(0.98, 1.02, length((px - center) / radius));
}

void fragment() {
	const vec2 art_size = vec2(1672.0, 941.0);
	vec2 px = UV * art_size;
	float desk = smoothstep(1078.0, 1182.0, px.x) * (1.0 - smoothstep(1580.0, 1668.0, px.x));
	desk *= smoothstep(590.0, 605.0, px.y);
	// Move the furniture rightward; the backpack and all of its pixels stay fixed.
	vec2 sample_px = px - vec2(desk * 32.0, 0.0);
	float sleeve = packing ? soft_box(px, vec2(767.0, 566.0), vec2(963.0, 681.0), 34.0)
		: soft_box(px, vec2(682.0, 533.0), vec2(897.0, 662.0), 36.0);
	sample_px -= vec2(4.0, -7.0) * sleeve * gesture;
	vec4 art = texture(TEXTURE, sample_px / art_size);
	bool left_window = px.x < 298.0 && px.y > 65.0 && px.y < 590.0;
	bool right_window = px.x > 1260.0 && px.x < 1550.0 && px.y > 95.0 && px.y < 290.0;
	if (left_window || right_window) {
		art = texture(daylight_plate, UV);
	}
	float hood;
	if (packing) {
		hood = soft_box(px, vec2(739.0, 328.0), vec2(1001.0, 512.0), 6.0);
		hood = max(hood, soft_box(px, vec2(804.0, 480.0), vec2(1001.0, 551.0), 6.0));
		hood = max(hood, painted_hood(px, vec2(840.0, 349.0), vec2(42.0, 39.0)));
		hood = max(hood, painted_hood(px, vec2(949.0, 354.0), vec2(38.0, 33.0)));
	} else {
		hood = soft_box(px, vec2(666.0, 272.0), vec2(909.0, 471.0), 5.0);
		hood = max(hood, soft_box(px, vec2(700.0, 443.0), vec2(870.0, 485.0), 6.0));
		hood = max(hood, painted_hood(px, vec2(715.0, 322.0), vec2(42.0, 42.0)));
		hood = max(hood, painted_hood(px, vec2(803.0, 280.0), vec2(36.0, 29.0)));
	}
	float wall_x = packing ? 998.0 : 930.0;
	vec4 wall = texture(TEXTURE, vec2(wall_x, px.y) / art_size);
	if (px.x > 726.0 && px.x < 791.0 && px.y < 497.0) {
		wall = texture(daylight_plate, vec2(px.x, 227.0) / art_size);
	}
	if (!packing && (px.x < 739.0 || px.y < 304.0)) {
		wall = texture(daylight_plate, UV);
	}
	art.rgb = mix(art.rgb, wall.rgb, hood);
	float costume = soft_box(px, vec2(570.0, 466.0), vec2(971.0, 848.0), 28.0);
	float olive = smoothstep(0.16, 0.32, art.g - art.b) * (1.0 - smoothstep(0.025, 0.15, art.r - art.g));
	art.rgb -= vec3(0.12, 0.04, 0.05) * costume * olive;
	COLOR = vec4(grade_treehouse(art.rgb), art.a);
}
