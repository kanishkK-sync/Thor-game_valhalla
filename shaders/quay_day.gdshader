shader_type sky;
uniform sampler2D cloud_panorama : filter_linear_mipmap, repeat_enable;
// Two distant, hazed ridgelines. Integer angular frequencies keep the
// panorama continuous at the wrap. Keep them out of the lighting probe.
uniform bool coast = true;
float ridge(float x){
	return .027*sin(5.*x)+.015*sin(13.*x)+.009*sin(29.*x)
		+.004*sin(66.*x)+.002*sin(139.*x)+.001*sin(323.*x);
}
void sky(){
	vec2 uv = vec2(atan(EYEDIR.z,EYEDIR.x)/TAU+.928,acos(clamp(EYEDIR.y,-1.,1.))/PI);
	vec3 cloud = textureLod(cloud_panorama,uv,0.).rgb;
	// Constrain the solar disk in the IBL. The separate key supplies direct light.
	cloud = min(cloud,vec3(AT_CUBEMAP_PASS ? 4. : 18.));
	COLOR = cloud*vec3(1.57,1.49,1.41)+vec3(.09,.16,.25)*smoothstep(-.1,.24,EYEDIR.y);
	if (coast && !AT_CUBEMAP_PASS && EYEDIR.y<.136) {
		float a = uv.x*TAU;
		float far_bank = .066+ridge(a);
		float near_bank = .022+.72*ridge(1.41-a);
		float h = EYEDIR.y;
		float air = smoothstep(-.02,.104,h);
		vec3 base = vec3(.385,.483,.545);
		COLOR = mix(COLOR,base+vec3(.12,.149,.18)*air,1.-smoothstep(far_bank-.002,far_bank+.002,h));
		COLOR = mix(COLOR,base-vec3(.092,.104,.104)*smoothstep(-.023,.05,h),1.-smoothstep(near_bank-.001,near_bank+.001,h));
	}
}
