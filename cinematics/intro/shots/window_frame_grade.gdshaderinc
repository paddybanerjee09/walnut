#ifndef WINDOW_FRAME_GRADE_INCLUDED
#define WINDOW_FRAME_GRADE_INCLUDED

#include "res://cinematics/intro/shots/treehouse_grade.gdshaderinc"

vec3 grade_window_frame(vec3 art, vec2 px) {
	// Leave the village visible through either pane ungraded.
	float left = 250.0 + 0.00070 * pow(abs(px.y - 427.0), 2.0);
	float bottom = 635.4 + px.x * 0.174;
	float top = -290.0 + px.x * 0.291;
	float right = 1519.0 - px.y * 0.250;
	float left_pane = min(min(px.x - left, right - px.x), min(bottom - px.y, px.y - top));
	float right_pane = min(px.x - (1687.0 - px.y * 0.278), (1754.0 - px.y * 0.335) - px.x);
	right_pane = min(right_pane, min(px.y - (0.29 * px.x - 293.0), bottom - px.y));
	float glass = smoothstep(-5.0, 5.0, max(left_pane, right_pane));
	return mix(grade_treehouse(art), art, glass);
}

#endif
