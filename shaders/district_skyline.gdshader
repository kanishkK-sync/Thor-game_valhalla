shader_type spatial;
render_mode diffuse_lambert;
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
		vec2 p=vec2(abs(face.x)>.5 ? world.z : world.x,world.y);
		vec2 grid=p/vec2(tint.r>.25?3.2:1.95,3.6);
		vec2 edge=abs(fract(grid)-.5);
		vec2 width=tint.b>tint.r ? vec2(.48,.45) : vec2(.4,.337);
		vec2 pane=1.-smoothstep(width-.025,width+.025,edge);
		glass=pane.x*pane.y;
		float shade=fract(dot(floor(grid),vec2(.343,.123)));
		finish=mix(tint*.68,vec3(.045,.092,.14)*(.74+.53*shade),glass);
		if(abs(face.y)>.5){finish=vec3(.11,.128,.14);glass=0.;}
	}else if(slot==2.){finish=vec3(.05,.056,.065);}
	else if(slot==3.){finish=vec3(.14,.145,.14);}
	else if(slot==4.){glass=1.;finish=tint*.52;}
	ALBEDO=finish;
	ROUGHNESS=.72-.43*glass;
	METALLIC=.075+.39*glass;
}
