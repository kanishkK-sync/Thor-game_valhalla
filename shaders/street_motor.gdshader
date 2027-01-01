shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
varying float sheen;
varying float brake;
void vertex(){
	sheen=UV2.y;
	brake=INSTANCE_CUSTOM.z;
	bool wheel=UV2.x>.5;
	// UV is the axle centre in local metres. Wheels stay grounded under pitch.
	float a=wheel?INSTANCE_CUSTOM.x:INSTANCE_CUSTOM.y;
	vec2 p=wheel?UV:vec2(.75,0.);
	mat2 spin=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
	VERTEX.yz=p+spin*(VERTEX.yz-p);
	NORMAL.yz=spin*NORMAL.yz;
	if(!wheel) VERTEX.y+=INSTANCE_CUSTOM.w;
}
void fragment(){
	ALBEDO=COLOR.rgb;
	ROUGHNESS=sheen;
	METALLIC=sheen<.12?.05:(sheen<.39?.39:.075);
	if(sheen<.13 && COLOR.r>.24 && COLOR.g<.08) EMISSION=COLOR.rgb*(.26+brake*2.);
}
