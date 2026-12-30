shader_type spatial;
render_mode unshaded;
varying vec3 world;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec2 p = world.xz;
	float d = length(CAMERA_POSITION_WORLD.xz - p);
	float wave = sin(p.y * 8. + 1.1 * sin(p.x * 2. + TIME) + TIME)
		+ sin(15. * p.y + p.x * 0.7 - TIME * 1.1) + sin(3.*p.x + p.y + TIME * 0.7);
	vec3 lake = mix(vec3(0.085,0.54,0.49),vec3(0.055,0.29,0.39),smoothstep(0.,24.,d));
	lake = mix(lake,vec3(0.29,0.58,0.66),smoothstep(24.,70.,d));
	float fleck = smoothstep(2.22,2.55,wave) * (1.-smoothstep(15.,42.,d));
	ALBEDO = lake + 0.013*wave + fleck*vec3(0.55,0.52,0.38);
}
