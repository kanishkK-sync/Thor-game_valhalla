shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float speed = 0.0;
void fragment() {
	vec2 p = UV*2.0-1.0;
	float angle = atan(p.y,p.x);
	float radius = length(p);
	float streak = pow(max(0.0,sin(angle*71.0+sin(angle*13.0))),28.0);
	float travel = smoothstep(0.65,0.95,fract(radius*0.35-TIME*1.8+sin(angle*19.0)));
	float edge = smoothstep(0.68,1.25,radius);
	COLOR = vec4(0.35,0.65,0.8,streak*travel*edge*speed*0.35);
}
