shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://shaders/quay_distance.gdshaderinc"
// Per-instance colour is the opaque masonry finish. Glazing is shaded in metre space.
uniform sampler2D brick : source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D brick_n : hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D brick_r : filter_linear_mipmap_anisotropic;
varying vec3 pos;
varying vec3 wall;
float hash(vec2 p) {
	vec3 a = fract(p.xyx*vec3(.1031,.103,.0973));
	a += dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	wall = MODEL_NORMAL_MATRIX * NORMAL;
}
void fragment() {
	vec3 trim = COLOR.rgb;
	vec2 plane = vec2(abs(wall.x)>.5 ? pos.z : pos.x, pos.y);
	float family = cadence(trim);
	bool curtain = trim.b>trim.r;
	vec2 grid = window_grid(plane,trim);
	vec2 cell = floor(grid);
	vec2 pane = fract(grid);
	vec2 edge = min(pane,1.-pane);
	float rng = hash(cell+floor(pos.zx*.012)*.12);
	float distance_fade = smoothstep(75.,310.,distance(pos,CAMERA_POSITION_WORLD));
	float glass = curtain ? smoothstep(.016,.031,edge.x)*smoothstep(.042,.06,edge.y) :
		smoothstep(.095,.113,edge.x)*smoothstep(.164,.182,edge.y);
	float pilaster=step(.72,family)*step(3.5,mod(cell.x,5.));
	glass*=1.-pilaster;
	float fin = 1.-smoothstep(.012,.026,edge.x);
	float sill = 1.-smoothstep(.016,.025,edge.y);
	float frame = (1.-smoothstep(.005,.019,abs(pane.x-.5)))*(1.-distance_fade);
	vec2 stone = floor(vec2(plane.x*2.4+step(.5,fract(pos.y*2.4))*.5,pos.y*4.8));
	float stain = hash(stone)*.13 + hash(vec2(floor(pos.y*.28),0.))*.09;
	vec3 base = trim*(.58+stain)*(1.-.34*sill+.17*fin);
	// Front windows have recessed, staggered shades and an upper transom.
	vec3 room = mix(vec3(.003,.012,.024),vec3(.027,.062,.102),rng*.85+.07);
	float blinds = step(.95-.6*hash(cell+4.),pane.y);
	float transom = 1.-smoothstep(.007,.015,abs(pane.y-.72));
	float shade = mix(1.,.51,blinds)*mix(1.,.38,frame)*mix(1.,.5,transom);
	float lamp = step(curtain?.84:.77,rng)*glass;
	vec3 light = mix(vec3(1.,.53,.21),vec3(.69,.85,1.),step(.85,hash(cell+3.)));
	float stripes = 1.-.18*blinds*step(.5,fract(pane.y*23.))*(1.-distance_fade);
	vec3 view_world = normalize(CAMERA_POSITION_WORLD-pos);
	float horizon = smoothstep(-.3,.24,reflect(-view_world,normalize(wall)).y);
	float offices = smoothstep(.08,.13,abs(pane.x-hash(cell+12.)))*step(.38,pane.y);
	vec3 emission = lamp*light*(.061+hash(cell+1.8)*.36)*shade*stripes*(.47+.53*offices);
	if (abs(wall.y)>.6) {
		glass = 0.; emission = vec3(0.);
		base = vec3(.113,.145,.165)*(1.+.05*hash(floor(pos.xz*3.)));
	}
	float masonry=step(trim.b,trim.r)*step(trim.g*.96,trim.r)*(1.-step(.6,abs(wall.y)));
	vec2 uv=plane/vec2(3.,-3.);
	vec3 grit=texture(brick,uv).rgb;
	float worn=texture(brick_r,uv).r;
	float stain_mix=mix(.17,.83,masonry);
	base*=mix(vec3(1.),grit*3.6+.154,stain_mix);
	float contact=smoothstep(.02,.13,min(edge.x,edge.y));
	// Shallow reveal shadow, alternating office partitions and floor spandrels.
	vec2 reveal = smoothstep(vec2(.03), vec2(.18), vec2(edge.x,1.-pane.y));
	float inset = .56+.44*reveal.x*reveal.y;
	float band = (1.-smoothstep(.035,.09,edge.y))*step(family,.36);
	base = mix(base,trim*1.17,pilaster);
	base = mix(base,vec3(.11,.083,.061),band*.68);
	ALBEDO = mix(base*(.73+.27*contact),room*shade*stripes*inset,glass);
	NORMAL_MAP=texture(brick_n,uv).rgb;
	NORMAL_MAP_DEPTH=(1.-glass)*stain_mix*.73;
	METALLIC = .12+glass*.41;
	ROUGHNESS = mix(.576+.25*worn,.23+.12*rng,glass);
	EMISSION = emission + glass*horizon*vec3(.008,.019,.039);
	if(abs(pos.x)>180.) {
		float lod = smoothstep(80.,120.,distance(pos.xz,CAMERA_POSITION_WORLD.xz));
		vec4 bays = distant_bays(pos,wall,trim);
		ALBEDO = mix(ALBEDO,bays.rgb,lod);
		EMISSION *= 1.-lod;
		NORMAL_MAP_DEPTH *= 1.-lod;
		METALLIC = mix(METALLIC,.075+.39*bays.a,lod);
		ROUGHNESS = mix(ROUGHNESS,.72-.43*bays.a,lod);
	}
}
