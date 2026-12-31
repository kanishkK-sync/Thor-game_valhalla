shader_type spatial;
render_mode cull_disabled;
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
	ALBEDO=COLOR.rgb*(.14+.41*cluster+.17*leaf)*vec3(.63,.82,.42);
	ROUGHNESS=.92;
	SPECULAR=.17;
	BACKLIGHT=ALBEDO*.22;
}
