shader_type spatial;
render_mode cull_disabled;
varying vec3 world_pos;
float coast(float x) { return -108.0 + sin(x * 0.027) * 10.0; }
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	VERTEX.y += sin(world_pos.x * 0.13 + TIME * 0.9) * 0.2 + sin(world_pos.z * 0.19 - TIME * 1.2) * 0.12;
}
void fragment() {
	vec2 p = world_pos.xz;
	float a = cos(p.x * 0.13 + TIME * 0.9) * 0.12;
	float b = cos(p.y * 0.19 - TIME * 1.2) * 0.1;
	NORMAL_MAP = vec3(0.5+a,0.5+b,1.0);
	NORMAL_MAP_DEPTH = 0.7;
	float fresnel = pow(1.0-max(dot(normalize(NORMAL),normalize(VIEW)),0.0),5.0);
	float shore = coast(p.x) + 7.0;
	float band = exp(-abs(p.y - shore) * 0.28);
	float foam = band * smoothstep(0.1,0.8,sin(p.y*2.0 + sin(p.x*0.8) - TIME*2.5));
	ALBEDO = mix(vec3(0.014,0.04,0.05),vec3(0.14,0.22,0.26),fresnel) + foam*vec3(0.38,0.45,0.45);
	ROUGHNESS = mix(0.12,0.48,foam);
	METALLIC = 0.15;
	SPECULAR = 0.9;
}
