shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, filter_linear, repeat_disable;
uniform float trauma = 0.0;
void fragment(){
	vec2 p = SCREEN_UV-.5;
	float edge = smoothstep(.04,.49,dot(p,p));
	vec3 color = textureLod(scene,SCREEN_UV,0.0).rgb;
	if(trauma>.001){
		vec2 shift = p*trauma*edge*.008;
		vec3 split = vec3(textureLod(scene,SCREEN_UV+shift,0.0).r,color.g,textureLod(scene,SCREEN_UV-shift,0.0).b);
		color = mix(color,split,.55);
		color = mix(color,textureLod(scene,SCREEN_UV-shift*3.0,0.0).rgb,.23);
	}
	COLOR = vec4(color*(1.0-.16*edge),1);
}
