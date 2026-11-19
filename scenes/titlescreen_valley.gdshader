shader_type canvas_item;

// Ambient motion for the title valley. Every region is measured in
// pixels of valley.png, so the effects follow the Shot 0 push as well.

uniform float canopy_sway = 3.0;
uniform float foliage_sway = 1.6;
uniform float cloud_drift = 14.0;
uniform float river_sparkle = 0.55;
uniform vec3 door_glow_color : source_color = vec3(0.992, 0.686, 0.161);
uniform float door_glow = 0.45;

float soft_ellipse(vec2 pixel, vec2 center, vec2 radius, float feather) {
	float d = length((pixel - center) / radius);
	return 1.0 - smoothstep(1.0 - feather, 1.0, d);
}

float soft_box(vec2 pixel, vec2 lo, vec2 hi, float feather) {
	vec2 inside = smoothstep(lo, lo + feather, pixel) * (1.0 - smoothstep(hi - feather, hi, pixel));
	return inside.x * inside.y;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

// The crown, minus the treehouse and the trunk. Motion grows toward the
// crown's outer edge so the branches stay rooted at the trunk.
float canopy_mask(vec2 pixel) {
	float crown = soft_ellipse(pixel, vec2(305.0, 315.0), vec2(300.0, 220.0), 0.12);
	float house = soft_box(pixel, vec2(222.0, 292.0), vec2(472.0, 532.0), 14.0);
	float rooted = smoothstep(530.0, 380.0, pixel.y);
	float reach = smoothstep(60.0, 260.0, length(pixel - vec2(300.0, 420.0)));
	return crown * (1.0 - house) * rooted * mix(0.35, 1.0, reach);
}

// Upper sky only. The band near the canopy and the distant mountain
// tops stay still so no other art is pulled into the sky.
float sky_mask(vec2 pixel) {
	float clear_of_tree = 1.0 - soft_ellipse(pixel, vec2(305.0, 315.0), vec2(345.0, 265.0), 0.15);
	float above_hills = smoothstep(455.0, 405.0, pixel.y);
	return clear_of_tree * above_hills;
}

float leafy(vec3 c) {
	float green = smoothstep(0.02, 0.10, c.g - max(c.r, c.b * 0.92));
	float flower = smoothstep(0.10, 0.22, c.b - c.g) * step(0.45, c.r);
	float petal = smoothstep(0.25, 0.4, c.r - c.g) * step(c.b, 0.35);
	return max(green, max(flower, petal));
}

float water(vec3 c) {
	float cyan = smoothstep(0.72, 0.84, c.b) * smoothstep(0.66, 0.78, c.g);
	return cyan * smoothstep(0.30, 0.18, c.r - 0.25 * c.b);
}

void fragment() {
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	float t = TIME;
	vec2 offset = vec2(0.0);

	// Wind passes through the crown as a slow gust with a quicker rustle.
	float canopy = canopy_mask(pixel);
	float gust = 0.65 + 0.35 * sin(t * 0.37);
	offset.x += canopy * canopy_sway * gust * (0.75 * sin(t * 1.15 + pixel.y * 0.011)
		+ 0.25 * sin(t * 2.6 + pixel.x * 0.035 + pixel.y * 0.02));
	offset.y += canopy * canopy_sway * 0.35 * sin(t * 1.5 + pixel.x * 0.018);

	// Foreground grass, vines, and flowers rustle in place.
	vec4 here = texture(TEXTURE, UV);
	float foreground = smoothstep(600.0, 680.0, pixel.y) * smoothstep(760.0, 640.0, pixel.x);
	// Keep the fences, path rails, and the trunk with its steps still.
	float fixed_art = soft_box(pixel, vec2(160.0, 715.0), vec2(385.0, 815.0), 10.0);
	fixed_art = max(fixed_art, soft_box(pixel, vec2(360.0, 615.0), vec2(580.0, 735.0), 10.0));
	fixed_art = max(fixed_art, soft_box(pixel, vec2(170.0, 470.0), vec2(420.0, 712.0), 12.0));
	float rustle = foreground * (1.0 - fixed_art) * leafy(here.rgb) * foliage_sway;
	offset.x += rustle * sin(t * 1.7 + pixel.x * 0.028 - pixel.y * 0.012);

	// Nearer clouds drift farther, giving the sky a little parallax.
	float sky = sky_mask(pixel);
	float depth = 1.0 - pixel.y / 455.0;
	offset.x += sky * cloud_drift * depth * sin(t * 0.045 + pixel.y * 0.004);

	vec4 art = texture(TEXTURE, UV - offset * TEXTURE_PIXEL_SIZE);
	vec3 color = art.rgb;

	// Glints travel downstream along the river and the falls.
	float river = water(art.rgb) * smoothstep(600.0, 650.0, pixel.y);
	vec2 flow = vec2(pixel.x * 0.045 - t * 0.35, pixel.y * 0.11 - t * 1.6);
	float glint = smoothstep(0.80, 0.90, value_noise(flow) * value_noise(flow * 1.7 + 9.0) * 1.9);
	float ripple = 0.5 + 0.5 * sin(pixel.y * 0.09 - t * 2.2 + value_noise(pixel * 0.02) * 6.0);
	float falls = soft_box(pixel, vec2(890.0, 720.0), vec2(955.0, 815.0), 8.0);
	float streak = smoothstep(0.6, 0.85, value_noise(vec2(pixel.x * 0.25, pixel.y * 0.03 - t * 2.8)));
	color += river * river_sparkle * (glint * 0.85 + ripple * 0.06);
	color += falls * water(art.rgb) * streak * 0.18;

	// A warm, flickering light inside the treehouse doorway.
	float doorway = soft_box(pixel, vec2(344.0, 388.0), vec2(398.0, 458.0), 6.0);
	float shadowed = smoothstep(0.32, 0.18, dot(art.rgb, vec3(0.299, 0.587, 0.114)));
	float flicker = 0.85 + 0.1 * sin(t * 3.1) + 0.05 * sin(t * 7.3 + 1.7);
	float lit = doorway * shadowed * door_glow * flicker;
	float falloff = 1.0 - smoothstep(0.0, 55.0, length(pixel - vec2(371.0, 452.0)));
	color = mix(color, door_glow_color * (0.55 + 0.45 * falloff), lit);

	COLOR = vec4(color, art.a);
}
