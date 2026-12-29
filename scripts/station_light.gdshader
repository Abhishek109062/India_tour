shader_type canvas_item;
render_mode unshaded;

uniform vec2 lamp;
uniform vec2 mask_size;
uniform vec3 tint : source_color = vec3(1., .84, .56);
uniform float reach = 300.0;

void fragment() {
	// The mask is in design pixels and covers the world only. No screen copy.
	vec2 p = UV * mask_size - lamp;
	float depth = max(0., p.y);
	float cone = abs(p.x) / (25. + depth * reach / 425.);
	float halo = 1. - smoothstep(0., 82., length(p));
	float shaft = (1. - smoothstep(.74, 1.02, cone)) * smoothstep(-4., 5., p.y);
	float floor_fade = 1. - smoothstep(422., 526., depth + p.x*p.x * .001);
	float beam = shaft * floor_fade;
	float light = beam * smoothstep(55., 260., depth);
	float haze = beam * (.045 + .15 * (1. - smoothstep(0., 350., depth)));
	haze += .38 * halo * halo;
	float alpha = 1. - light * (1. - haze);
	COLOR = vec4(tint * (haze / max(.001, alpha)), alpha);
}
