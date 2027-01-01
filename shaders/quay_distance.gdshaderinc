// A shared facade address keeps mullion phase stable when swapping physical cells.
float cadence(vec3 tint) {
	return fract(dot(tint,vec3(15.13,23.87,7.31)));
}
vec2 window_grid(vec2 p,vec3 tint) {
	float family=cadence(tint);
	float pitch=tint.r>.25 ? 3.2 : 1.95;
	pitch*=family<.28 ? 1.28 : (family>.7?.83:1.);
	return p/vec2(pitch,3.6);
}
// Both wall passes converge on the same windows before a cell changes hands.
vec4 distant_bays(vec3 world_pos, vec3 facing, vec3 tint) {
	vec2 p = vec2(abs(facing.x)>.5 ? world_pos.z : world_pos.x, world_pos.y);
	vec2 grid = window_grid(p,tint);
	vec2 edge = abs(fract(grid)-.5);
	vec2 width = tint.b>tint.r ? vec2(.48,.45) : vec2(.4,.337);
	vec2 feather = clamp(fwidth(grid)*.46,vec2(.025),vec2(.21));
	vec2 pane = 1.-smoothstep(width-feather,width+feather,edge);
	float glass = pane.x*pane.y;
	float pilaster=step(.72,cadence(tint))*step(3.5,mod(floor(grid.x),5.));
	glass*=1.-pilaster;
	float shade = fract(dot(floor(grid),vec2(.343,.123)));
	vec3 finish = mix(tint*.66,vec3(.021,.053,.084)*(.68+.62*shade),glass);
	if(abs(facing.y)>.5) return vec4(.11,.128,.14,0.);
	return vec4(mix(finish,tint*1.17,pilaster),glass);
}
