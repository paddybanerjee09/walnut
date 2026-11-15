#ifndef TREEHOUSE_GRADE_INCLUDED
#define TREEHOUSE_GRADE_INCLUDED

// RGB offsets measured against the first coin-stacking illustration, in 8-bit units.
uniform vec3 wood_shift = vec3(0.0);
uniform vec3 sage_shift = vec3(0.0);

vec3 grade_treehouse(vec3 art) {
	float red_green = art.r - art.g;
	float green_blue = art.g - art.b;
	// Restrict the corrections to the painted room materials. Keep blue skies,
	// ink contours, the metal highlights on coins, and most skin tones intact.
	float wood = smoothstep(0.24, 0.33, red_green) * smoothstep(0.10, 0.16, green_blue);
	float sage = smoothstep(-0.13, -0.06, red_green);
	sage *= 1.0 - smoothstep(0.12, 0.20, red_green);
	sage *= smoothstep(0.20, 0.34, green_blue) * smoothstep(0.20, 0.28, art.b);
	sage *= smoothstep(0.45, 0.64, art.g);
	return clamp(art + (wood * wood_shift + sage * sage_shift) / 255.0, vec3(0.0), vec3(1.0));
}

#endif
