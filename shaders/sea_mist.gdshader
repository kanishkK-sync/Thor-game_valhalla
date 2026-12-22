shader_type fog;
void fog(){
	vec3 q = UVW*2.0-1.0;
	float drift = WORLD_POSITION.x*.25-TIME*.55;
	float banks = .52+.22*sin(drift+sin(WORLD_POSITION.z*.35))+.17*cos(drift*.41+TIME*.31);
	DENSITY = .19*banks*max(0.0,1.0-dot(q,q));
	ALBEDO = vec3(.55,.69,.8);
}
