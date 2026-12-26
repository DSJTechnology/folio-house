shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

uniform float offset = 0.0;
float seed(vec2 x){
	vec3 w = fract(vec3(x.xyx)*vec3(.1357,.1967,.1023));
	w += dot(w,w.zxy+21.27);
	return fract((w.x+w.z)*w.y);
}
float n(vec2 p){
	vec2 u=smoothstep(vec2(0.),vec2(1.),fract(p));
	vec2 c=floor(p);
	return mix(mix(seed(c),seed(c+vec2(1.,0.)),u.x),mix(seed(c+vec2(0.,1.)),seed(c+1.),u.x),u.y);
}
void fragment(){
	float t = TIME + offset;
	vec2 p = vec2(UV.x,1.-UV.y);
	float h = p.y;
	float u = p.x + .061*h*sin(t*2.1 + h*8.4);
	vec2 q=vec2(u,h*.61);
	vec2 wind=vec2(.4*sin(t*.93),-2.7*t);
	float v=n(q*6.+wind);
	float swirls=n(q*13.+v*1.42+wind*2.3);
	float grains=n(q*29.+swirls*.48+wind*4.2);
	float f=.66*v+.26*swirls+.17*grains-.136*abs(2.*u-1.);
	float blaze = sqrt(max(.0,1.-4.*(u-.5)*(u-.5)))*f;
	float edge = smoothstep(.0,.069,blaze-h*.92)*smoothstep(0.,.036,h);
	vec3 embers = mix(vec3(1.91,.173,.017),vec3(3.8,1.95,.31),smoothstep(.0,.33,blaze-h));
	ALBEDO=embers;
	ALPHA=edge*(1.-h)*.96;
}
