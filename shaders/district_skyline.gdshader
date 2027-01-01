shader_type spatial;
#include "res://shaders/quay_distance.gdshaderinc"
varying vec3 world;
varying vec3 face;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	// Far proxies carry a surface code in instance alpha. No transparency.
	float slot=round(COLOR.a*5.);
	vec3 tint=COLOR.rgb;
	vec3 finish=tint;
	float glass=0.;
	if(slot==1.){
		vec4 bays=distant_bays(world,face,tint);
		glass=bays.a;
		finish=bays.rgb;
	}else if(slot==2.){finish=vec3(.05,.056,.065);}
	else if(slot==3.){finish=vec3(.14,.145,.14);}
	else if(slot==4.){glass=1.;finish=tint*.52;}
	ALBEDO=finish;
	ROUGHNESS=.72-.43*glass;
	METALLIC=.075+.39*glass;
}
