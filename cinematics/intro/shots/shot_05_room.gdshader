shader_type canvas_item;

#include "res://cinematics/intro/shots/treehouse_grade.gdshaderinc"

uniform sampler2D pose_plate : source_color, filter_linear, repeat_disable;
uniform sampler2D pose_mask : filter_linear, repeat_disable;
uniform sampler2D open_door_plate : source_color, filter_linear, repeat_disable;
uniform sampler2D storm_sky : source_color, filter_linear, repeat_disable;
uniform sampler2D player_head : source_color, filter_linear, repeat_disable;
uniform vec4 pose_bounds;
uniform vec4 hood_bounds;
uniform vec4 head_bounds;
uniform vec4 old_head_bounds;
uniform vec3 source_green;
uniform vec2 source_foot;
uniform vec2 screen_foot;
uniform float pose_scale = 1.0;
uniform bool use_cutout = false;
uniform bool door_open = false;
uniform bool head_flipped = false;

const vec2 PLATE_SIZE = vec2(1672.0, 941.0);
const vec3 PLAYER_HOOD = vec3(71.0, 112.0, 67.0) / 255.0;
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

vec3 match_hood(vec3 art, vec2 pixel) {
	float hood = box_mask(pixel, hood_bounds, 3.0);
	float tone = dot(art, LUMA);
	float source_tone = dot(source_green, LUMA);
	vec3 chroma = art - vec3(tone);
	vec3 source_chroma = source_green - vec3(source_tone);
	float fabric = 1.0 - smoothstep(0.095, 0.16, length(chroma - source_chroma));
	fabric *= smoothstep(0.08, 0.22, tone);
	fabric *= 1.0 - smoothstep(source_tone + 0.10, source_tone + 0.20, tone);
	vec3 matched = PLAYER_HOOD * (tone / max(source_tone, 0.01));
	return mix(art, matched, fabric * hood);
}

void fragment() {
	vec2 pixel = UV * PLATE_SIZE;
	vec3 art = COLOR.rgb;
	if (door_open) {
		art = opened_door(art, pixel);
	}
	vec2 pose_pixel = (pixel - screen_foot) / pose_scale + source_foot;
	float pose_alpha = box_mask(pose_pixel, pose_bounds, 12.0);
	if (pose_alpha > 0.0) {
		vec2 pose_uv = pose_pixel / PLATE_SIZE;
		vec3 pose = texture(pose_plate, pose_uv).rgb;
		if (use_cutout) {
			vec2 mask_uv = (pose_pixel - pose_bounds.xy) / (pose_bounds.zw - pose_bounds.xy);
			pose_alpha = texture(pose_mask, mask_uv).a;
			// Exclude a sliver of blue sky beside the cape in the source threshold art.
			pose_alpha *= 1.0 - smoothstep(0.13, 0.24, pose.b - pose.r);
		}
		pose_alpha *= 1.0 - box_mask(pixel, old_head_bounds, 2.0);
		art = mix(art, match_hood(pose, pose_pixel), pose_alpha);
	}
	if (box_mask(pixel, head_bounds, 1.0) > 0.0) {
		vec2 head_uv = (pixel - head_bounds.xy) / (head_bounds.zw - head_bounds.xy);
		if (head_flipped) {
			head_uv.x = 1.0 - head_uv.x;
		}
		vec4 head = texture(player_head, head_uv);
		art = mix(art, head.rgb, head.a);
	}
	COLOR.rgb = grade_treehouse(art);
}
