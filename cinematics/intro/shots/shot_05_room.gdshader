shader_type canvas_item;

#include "res://cinematics/intro/shots/treehouse_grade.gdshaderinc"

uniform sampler2D open_door_plate : source_color, filter_linear, repeat_disable;
uniform sampler2D storm_sky : source_color, filter_linear, repeat_disable;
uniform bool door_open = false;

const vec2 PLATE_SIZE = vec2(1672.0, 941.0);
const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

float box_mask(vec2 pixel, vec4 bounds, float feather) {
	vec2 edge = min(pixel - bounds.xy, bounds.zw - pixel);
	return smoothstep(0.0, feather, min(edge.x, edge.y));
}

vec3 opened_door(vec3 room, vec2 pixel) {
	// Draw the view inside the existing jamb. The frame comes from the closed room.
	vec2 opening = vec2((pixel.x - 566.0) / 80.0, min(pixel.y - 251.0, 0.0) / 105.0);
	float aperture = (1.0 - smoothstep(0.985, 1.01, length(opening))) *
		(1.0 - smoothstep(503.0, 507.0, pixel.y));
	vec2 open_pixel = pixel + vec2(4.0, 0.0);
	vec3 view = texture(open_door_plate, open_pixel / PLATE_SIZE).rgb;
	float atmosphere = 1.0 - smoothstep(365.0, 392.0, pixel.y);
	vec2 sky_uv = vec2(0.23, 0.06) + (pixel - vec2(480.0, 142.0)) / vec2(370.0, 530.0);
	vec3 clouds = texture(storm_sky, sky_uv).rgb;
	float view_tone = dot(view, LUMA);
	vec3 grey_view = mix(vec3(view_tone), view, 0.24) * vec3(0.62, 0.64, 0.68);
	room = mix(room, mix(grey_view, clouds, atmosphere), aperture);

	// Isolate the original-size handle and the open leaf in front of the jamb.
	vec3 leaf = texture(open_door_plate, pixel / PLATE_SIZE).rgb;
	float leaf_shape = box_mask(pixel, vec4(418.0, 150.0, 507.0, 542.0), 4.0);
	float leaf_material = 1.0 - smoothstep(0.19, 0.28, leaf.r - leaf.g);
	float leaf_floor = 1.0 - smoothstep(500.0 - (pixel.x - 496.0) * 0.53,
		508.0 - (pixel.x - 496.0) * 0.53, pixel.y);
	leaf_shape *= leaf_material * leaf_floor;
	return mix(room, leaf, leaf_shape);
}

void fragment() {
	vec2 pixel = UV * PLATE_SIZE;
	vec3 art = COLOR.rgb;
	if (door_open) {
		art = opened_door(art, pixel);
	}
	COLOR.rgb = grade_treehouse(art);
}
