shader_type spatial;
varying vec3 world_position;
void vertex() { world_position=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment() {
	float waves=sin(world_position.x*0.2+TIME)*0.12+sin(world_position.z*0.33-TIME*1.3)*0.08;
	ALBEDO=vec3(0.035,0.075,0.09);
	METALLIC=0.25;
	ROUGHNESS=0.18;
	NORMAL=normalize(NORMAL+(VIEW_MATRIX*vec4(waves,0.0,waves*0.5,0.0)).xyz);
}
