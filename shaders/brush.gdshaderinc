// Attenuate machining marks as their wavelength approaches a pixel.
float brushed(vec3 p) {
	float phase = dot(p,vec3(27.0,225.0,59.0)) + 1.8*sin(p.x*14.0+p.z*9.0);
	return sin(phase)*(1.0-smoothstep(0.6,3.14,fwidth(phase)));
}
