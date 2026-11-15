shader_type canvas_item;

uniform sampler2D village_plate : source_color, filter_linear;

float ellipse(vec2 pixel, vec2 center, vec2 radius) {
	return 1.0 - smoothstep(0.68, 1.10, length((pixel - center) / radius));
}

vec3 look_left(vec3 original, vec2 pixel, vec2 old_center, vec2 new_center, vec3 amber) {
	vec3 repainted = mix(original, amber, ellipse(pixel, old_center, vec2(3.25, 3.2)));
	repainted = mix(repainted, vec3(0.105, 0.071, 0.065), ellipse(pixel, new_center, vec2(2.1, 2.45)));
	return mix(repainted, vec3(0.95, 0.81, 0.57), ellipse(pixel, new_center - vec2(0.40, 0.68), vec2(0.52)));
}

void fragment() {
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	vec4 owl = texture(TEXTURE, UV);
	vec3 street = texture(village_plate, UV).rgb;
	// The owl and clean village plates share their ground and camera registration.
	// Remove the baked backdrop around the hand-traced feather boundary.
	float feather_edge = smoothstep(0.035, 0.14, distance(owl.rgb, street));
	float face_core = ellipse(pixel, vec2(1156.0, 676.0), vec2(32.0, 37.0));
	owl.a *= COLOR.a * max(feather_edge, face_core);
	// Turn the facial disc up-left. The far eye compresses and the beak shifts
	// toward Player while the ear tufts, feather edge and body stay registered.
	float turn = smoothstep(634.0, 659.0, pixel.y) * (1.0 - smoothstep(685.0, 707.0, pixel.y));
	turn *= 1.0 - smoothstep(16.0, 42.0, abs(pixel.x - 1156.0));
	vec2 facing = pixel + vec2(13.0, 3.0) * turn;
	owl.rgb = texture(TEXTURE, facing * TEXTURE_PIXEL_SIZE).rgb;
	vec3 left_amber = texture(TEXTURE, vec2(1137.0, 674.0) * TEXTURE_PIXEL_SIZE).rgb;
	vec3 right_amber = texture(TEXTURE, vec2(1178.0, 670.0) * TEXTURE_PIXEL_SIZE).rgb;
	owl.rgb = look_left(owl.rgb, facing, vec2(1141.0, 672.0), vec2(1136.5, 671.4), left_amber);
	owl.rgb = look_left(owl.rgb, facing, vec2(1173.2, 669.6), vec2(1169.7, 668.6), right_amber);
	COLOR = owl;
}
