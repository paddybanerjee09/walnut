shader_type canvas_item;

// The title floats gently and a gleam crosses the gold lettering.

uniform float float_height = 4.0;
uniform float float_period = 4.2;
uniform float gleam_period = 5.5;
uniform float gleam_duration = 1.1;
uniform vec3 gleam_color : source_color = vec3(1.0, 0.973, 0.827);

void vertex() {
	VERTEX.y += sin(TIME * TAU / float_period) * float_height;
}

void fragment() {
	vec4 art = texture(TEXTURE, UV);
	float cycle = mod(TIME, gleam_period) / gleam_duration;
	float sweep = mix(-0.35, 1.45, cycle);
	float band = UV.x + (UV.y - 0.5) * 0.45;
	float gleam = 1.0 - smoothstep(0.0, 0.07, abs(band - sweep));
	gleam *= step(cycle, 1.0);
	// Light the gold faces only, never the dark teal outline.
	float gold = smoothstep(0.35, 0.55, max(art.r, art.g));
	COLOR = vec4(mix(art.rgb, gleam_color, gleam * gold * 0.65), art.a);
}
