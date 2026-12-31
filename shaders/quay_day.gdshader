shader_type sky;
uniform sampler2D cloud_panorama : filter_linear_mipmap, repeat_enable;
void sky(){
	vec2 uv = vec2(atan(EYEDIR.z,EYEDIR.x)/TAU+.928,acos(clamp(EYEDIR.y,-1.,1.))/PI);
	vec3 cloud = textureLod(cloud_panorama,uv,0.).rgb;
	// Constrain the solar disk in the IBL. The separate key supplies direct light.
	cloud = min(cloud,vec3(AT_CUBEMAP_PASS ? 4. : 18.));
	COLOR = cloud*vec3(1.57,1.49,1.41)+vec3(.09,.16,.25)*smoothstep(-.1,.24,EYEDIR.y);
}
