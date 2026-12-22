shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 concrete_color : source_color = vec4(0.34,0.36,0.35,1.0);
uniform vec2 module_size = vec2(2.4,3.0);
uniform float interior_fraction = 0.22;
varying vec3 world_position;
varying vec3 world_normal;
float hash21(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*0.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise2(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+vec2(1,1)),f.x),f.y);
}
void vertex() {
	world_position=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	world_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment() {
	vec3 weights=pow(abs(world_normal),vec3(12.0));
	weights/=max(dot(weights,vec3(1)),0.001);
	vec2 uv=world_position.zy*weights.x+world_position.xy*weights.z+world_position.xz*weights.y;
	vec2 grid=uv/module_size;
	vec2 cell=floor(grid);
	vec2 f=fract(grid);
	float wall=1.0-weights.y;
	vec2 edge=min(f,1.0-f);
	float opening=step(0.14,edge.x)*step(0.17,edge.y)*wall;
	float glass=step(0.166,edge.x)*step(0.19,edge.y)*wall;
	float frame=max(opening-glass,0.0);
	float seam=1.0-smoothstep(0.006,0.016,min(edge.x,edge.y));
	float streak=noise2(vec2(uv.x*5.0,uv.y*0.14));
	float grain=noise2(uv*18.0);
	vec3 concrete=concrete_color.rgb*(0.85+grain*0.12-streak*0.13)*(1.0-seam*0.35);
	vec3 view_world=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.0)).xyz);
	vec2 parallax=vec2(dot(view_world,vec3(world_normal.z,0,-world_normal.x)),view_world.y)*0.09;
	vec2 room=f+parallax;
	float room_depth=smoothstep(0.18,0.32,room.y)*(1.0-smoothstep(0.76,0.85,room.y));
	float blinds=0.65+0.35*smoothstep(0.04,0.09,abs(fract(room.y*18.0)-0.5));
	float occupied=step(1.0-interior_fraction,hash21(cell));
	vec3 interior=mix(vec3(0.022,0.05,0.065),vec3(0.24,0.18,0.10)*blinds,occupied*room_depth);
	float desk=step(0.35,room.y)*step(room.y,0.39)*step(0.23,room.x)*step(room.x,0.76);
	float monitor=step(0.39,room.y)*step(room.y,0.51)*step(0.44,room.x)*step(room.x,0.59);
	float furniture=clamp(desk+monitor,0.0,1.0)*occupied;
	interior*=1.0-furniture*0.8;
	ALBEDO=mix(concrete,vec3(0.13,0.16,0.18),opening);
	ALBEDO=mix(ALBEDO,interior,glass);
	METALLIC=frame*0.85+glass*0.08;
	ROUGHNESS=mix(0.65,0.15,opening);
	SPECULAR=0.6;
	EMISSION=vec3(1.0,0.64,0.29)*occupied*glass*room_depth*blinds*(1.0-furniture)*0.35;
	AO=mix(1.0,0.72,opening);
}
