shader_type canvas_item;

#include "res://cinematics/intro/shots/window_frame_grade.gdshaderinc"

float figure_mask(vec2 pixel, vec2 center, vec2 radius) {
	return 1.0 - smoothstep(0.82, 1.17, length((pixel - center) / radius));
}

float crowd_mask(vec2 pixel) {
	float crowd = figure_mask(pixel, vec2(455.0, 195.0), vec2(35.0, 42.0));
	crowd = max(crowd, figure_mask(pixel, vec2(846.0, 294.0), vec2(49.0, 43.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(983.0, 301.0), vec2(37.0, 48.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(1107.0, 330.0), vec2(28.0, 44.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(1293.0, 249.0), vec2(29.0, 44.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(722.0, 379.0), vec2(32.0, 38.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(649.0, 446.0), vec2(45.0, 48.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(884.0, 426.0), vec2(120.0, 88.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(1104.0, 405.0), vec2(48.0, 52.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(1202.0, 414.0), vec2(32.0, 51.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(473.0, 538.0), vec2(30.0, 52.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(756.0, 539.0), vec2(32.0, 42.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(1047.0, 516.0), vec2(31.0, 44.0)));
	crowd = max(crowd, figure_mask(pixel, vec2(874.0, 584.0), vec2(50.0, 45.0)));
	return max(crowd, figure_mask(pixel, vec2(520.0, 626.0), vec2(32.0, 55.0)));
}

// Work in pixels so each warp follows its illustrated ribbon. Keep the
// motion at zero where the ribbon meets the still villager's hand.
float ribbon_wave(vec2 pixel, float anchor, float extent, float top, float bottom, float phase) {
	float along = (pixel.x - anchor) / extent;
	float free_end = smoothstep(0.04, 0.92, along);
	float edge = 1.0 - smoothstep(1.0, 1.17, along);
	float band = smoothstep(top, top + 11.0, pixel.y);
	band *= 1.0 - smoothstep(bottom - 11.0, bottom, pixel.y);
	float wind = sin(TIME * 4.5 - along * 4.0 + phase);
	wind += 0.28 * sin(TIME * 7.0 - along * 7.0 + phase);
	return wind * free_end * edge * band * 7.5;
}

void fragment() {
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	float sway = ribbon_wave(pixel, 744.0, -52.0, 470.0, 519.0, 0.0);
	sway += ribbon_wave(pixel, 744.0, 35.0, 454.0, 502.0, 1.2);
	// The lower edge rises near the girl's raised hand and hair.
	float ribbon_bottom = min(502.0, 477.0 + max(pixel.x - 1058.0, 0.0) * 0.63);
	sway += ribbon_wave(pixel, 1032.0, 81.0, 438.0, ribbon_bottom, 0.65);
	vec4 art = texture(TEXTURE, UV + vec2(0.0, sway) * TEXTURE_PIXEL_SIZE);

	float grey = dot(art.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 paving = vec3(1.0, 0.77, 0.49);
	float off_paving = smoothstep(0.09, 0.24, distance(art.rgb, paving));
	float stillness = crowd_mask(pixel) * off_paving * 0.30;
	COLOR = vec4(grade_window_frame(mix(art.rgb, vec3(grey), stillness), pixel), art.a);
}
