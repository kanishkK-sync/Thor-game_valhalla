shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 base_color : source_color = vec4(0.08,0.11,0.14,1.0);
uniform float puddle_coverage : hint_range(0.0,1.0) = 0.55;
varying vec3 world_position;
varying vec3 world_normal;
float hash21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float noise2(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+vec2(1,1)),f.x),f.y);
}
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
void fragment() {
	vec3 weight = pow(abs(world_normal),vec3(4.0));
	weight /= max(dot(weight,vec3(1.0)),0.001);
	vec3 p = world_position * 0.35;
	p += vec3(noise2(world_position.xz*0.07),0.0,noise2(world_position.xz*0.05+13.0))*2.0;
	float patch = dot(vec3(noise2(p.yz),noise2(p.xz),noise2(p.xy)),weight)*0.75 + noise2(world_position.xz*0.11)*0.25;
	float puddle = smoothstep(1.0-puddle_coverage-0.12,1.0-puddle_coverage+0.12,patch) * weight.y;
	vec3 detail = world_position * 12.0;
	float grain = dot(vec3(noise2(detail.yz),noise2(detail.xz),noise2(detail.xy)),weight);
	ALBEDO = base_color.rgb * mix(0.8+grain*0.3,0.4,puddle);
	ROUGHNESS = mix(0.55,0.08,puddle);
	SPECULAR = mix(0.45,0.65,puddle);
	METALLIC = 0.0;
	vec2 cell = floor(world_position.xz * 1.4);
	vec2 uv = fract(world_position.xz * 1.4)-0.5;
	float phase = fract(TIME * 0.8 + hash21(cell));
	float radius = length(uv);
	float ring = sin((radius-phase*0.75)*65.0) * exp(-abs(radius-phase*0.75)*30.0) * (1.0-phase);
	vec3 ripple = vec3(uv.x,0.0,uv.y) * ring * 0.08 * puddle;
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(ripple,0.0)).xyz);
}
