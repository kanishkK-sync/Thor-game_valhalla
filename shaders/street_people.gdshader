shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Three consecutive palette texels are the rows of an affine skinning matrix.
// The alpha channel is used for translation. Poses are exact Blender samples.
uniform sampler2D palette : filter_nearest, repeat_disable;
varying float surface;

mat4 joint(float id, int pose) {
	int x = int(round(id))*3;
	return mat4(texelFetch(palette,ivec2(x,pose),0),texelFetch(palette,ivec2(x+1,pose),0),
		texelFetch(palette,ivec2(x+2,pose),0),vec4(0.,0.,0.,1.));
}
void vertex(){
	int pose = int(round(INSTANCE_CUSTOM.x));
	mat4 skin = joint(UV.x,pose);
	if(UV2.x>.001) skin = skin*(1.-UV2.x)+joint(UV.y,pose)*UV2.x;
	if(INSTANCE_CUSTOM.z>.001){
		int last = int(round(INSTANCE_CUSTOM.y));
		mat4 old = joint(UV.x,last);
		if(UV2.x>.001) old=old*(1.-UV2.x)+joint(UV.y,last)*UV2.x;
		skin = skin*(1.-INSTANCE_CUSTOM.z)+old*INSTANCE_CUSTOM.z;
	}
	VERTEX = (vec4(VERTEX,1.)*skin).xyz;
	NORMAL = normalize(NORMAL*mat3(skin));
	surface = UV2.y;
	COLOR.rgb *= INSTANCE_CUSTOM.w;
}
void fragment(){
	ALBEDO = COLOR.rgb;
	ROUGHNESS = surface;
}
