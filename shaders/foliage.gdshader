shader_type spatial;
render_mode cull_disabled;
uniform float transmission = .22;
varying vec3 branch;
float hash(vec3 p) {
	p=fract(p*vec3(.1031,.103,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
void vertex() {
	branch=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float tip=hash(floor(branch*13.));
	VERTEX+=NORMAL*(tip-.5)*.35;
	VERTEX.x+=.046*sin(TIME*1.28+branch.z+branch.x*.75);
}
void fragment() {
	float cluster=hash(floor(branch*5.));
	float leaf=hash(floor(branch*18.));
	float rim=1.-abs(dot(NORMAL,VIEW));
	ALPHA=cluster*.63+leaf*.37;
	ALPHA_SCISSOR_THRESHOLD=.29+.3*rim;
	float sunward=smoothstep(-.55,.84,normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz).y);
	ALBEDO=COLOR.rgb*(.21+.39*cluster+.15*leaf)*mix(vec3(.42,.56,.38),vec3(.93,1.,.55),sunward);
	ROUGHNESS=.92;
	SPECULAR=.17;
	BACKLIGHT=ALBEDO*transmission;
}
