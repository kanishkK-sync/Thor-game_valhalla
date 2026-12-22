shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 metal_color : source_color = vec4(0.3,0.35,0.4,1.0);
uniform float base_roughness = 0.32;
uniform float edge_light = 0.0;
uniform float metalness = 0.85;
varying vec3 local_position;
float hash21(vec2 p) {
	vec3 q=fract(vec3(p.xyx)*0.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
#include "res://shaders/brush.gdshaderinc"
void vertex() { local_position=VERTEX; }
void fragment() {
	float brush=0.5+0.5*brushed(local_position);
	float variation=0.5+0.5*brushed(local_position.zxy*0.41);
	float scratch = smoothstep(.82,.99,brushed(local_position.yzx*2.4))*variation;
	float rim = pow(1.0-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float wear = rim*(.38+.62*brush)+scratch*.21;
	EMISSION = vec3(.13,.62,1.)*edge_light*(.32+rim+scratch*.28);
	ALBEDO=metal_color.rgb*(0.92+variation*0.08)*COLOR.rgb+vec3(.14,.16,.17)*wear;
	METALLIC=metalness;
	ROUGHNESS=clamp(base_roughness+(brush-0.5)*0.12-wear*.085,0.12,0.8);
	SPECULAR=0.65;
	NORMAL_MAP=vec3(0.5+(brush-0.5)*0.06,0.5+(variation-0.5)*0.06,1.0);
	NORMAL_MAP_DEPTH=0.25;
}
