// Both wall passes converge on the same windows before a cell changes hands.
vec4 distant_bays(vec3 world_pos, vec3 facing, vec3 tint) {
	vec2 p = vec2(abs(facing.x)>.5 ? world_pos.z : world_pos.x, world_pos.y);
	vec2 grid = p/vec2(tint.r>.25 ? 3.2 : 1.95, 3.6);
	vec2 edge = abs(fract(grid)-.5);
	vec2 width = tint.b>tint.r ? vec2(.48,.45) : vec2(.4,.337);
	vec2 feather = clamp(fwidth(grid)*.46,vec2(.025),vec2(.21));
	vec2 pane = 1.-smoothstep(width-feather,width+feather,edge);
	float glass = pane.x*pane.y;
	float shade = fract(dot(floor(grid),vec2(.343,.123)));
	vec3 finish = mix(tint*.66,vec3(.021,.053,.084)*(.68+.62*shade),glass);
	if(abs(facing.y)>.5) return vec4(.11,.128,.14,0.);
	return vec4(finish,glass);
}
