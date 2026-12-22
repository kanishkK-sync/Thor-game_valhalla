shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void vertex(){
	vec3 up = normalize(MODEL_MATRIX[1].xyz);
	vec3 side = normalize(cross(up,INV_VIEW_MATRIX[2].xyz));
	POSITION = PROJECTION_MATRIX*VIEW_MATRIX*vec4(MODEL_MATRIX[3].xyz+side*VERTEX.x+up*VERTEX.y,1.);
}
void fragment(){
	vec2 v = UV*2.0-1.0;
	ALBEDO = vec3(.61,.76,.89);
	ALPHA = .24*pow(max(0.,1.-abs(v.x)),2.)*(1.-v.y*v.y)*smoothstep(.9,3.,-VERTEX.z);
}
