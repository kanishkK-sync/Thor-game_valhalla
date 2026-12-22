shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://shaders/brush.gdshaderinc"
uniform sampler2D albedo_map : source_color, hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap_anisotropic;
uniform bool use_normal = false;
uniform vec4 source_tint : source_color = vec4(1.0);
varying vec3 local_position;
void vertex() { local_position = VERTEX; }
void fragment() {
	vec3 source = texture(albedo_map,UV).rgb * source_tint.rgb;
	float detail = dot(source,vec3(0.3,0.59,0.11));
	float grain = brushed(local_position);
	ALBEDO = mix(vec3(0.035,0.045,0.06),vec3(0.16,0.18,0.21),detail);
	METALLIC = 0.82;
	ROUGHNESS = clamp(0.36 + grain*0.035 + (1.0-detail)*0.12,0.28,0.6);
	float red_mask = smoothstep(0.12,0.4,source.r-max(source.g,source.b));
	float seam = smoothstep(0.994,1.0,cos(local_position.y*18.0+sin(local_position.x*4.0)*0.3));
	EMISSION = vec3(1.0,0.012,0.035)*(red_mask*1.6+seam*0.65);
	vec3 base = use_normal ? texture(normal_map,UV).rgb : vec3(0.5,0.5,1.0);
	NORMAL_MAP = base + vec3(grain*0.035,brushed(local_position.zxy)*0.013,0.0);
	NORMAL_MAP_DEPTH = 0.6;
}
