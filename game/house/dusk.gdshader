shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
varying vec3 mount;
void vertex() {
	mount = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float hash21(vec2 x) {
	vec3 p = fract(x.xyx*vec3(.11369,.13787,.13289));
	p += dot(p,p.yzx+37.674);
	return fract((p.x+p.y)*p.z);
}
float strata(vec2 p){
	vec2 u=smoothstep(0.,1.,fract(p));
	vec2 c=floor(p);
	return mix(mix(hash21(c),hash21(c+vec2(1.,0.)),u.x),mix(hash21(c+vec2(0.,1.)),hash21(c+1.),u.x),u.y);
}
void fragment(){
	vec3 d = normalize(mount-CAMERA_POSITION_WORLD);
	float h=clamp(d.y+.068,0.,1.);
	vec3 night=mix(vec3(.117,.206,.416),vec3(.014,.038,.118),pow(h,.51));
	vec2 dome=d.xz/(1.+h);
	vec2 grid=dome*96.;
	float n=hash21(floor(grid));
	float v=smoothstep(.1,.0,length(fract(grid)-.5))*smoothstep(.64,.87,n);
	float cloud=(strata(d.xz*2.3+vec2(.005,.005)*TIME)+strata(d.xz*8.)*.53)*.42;
	vec3 dawn = vec3(.65,.32,.16)*pow(1.-h,8.)*(1.-cloud);
	float moon=distance(d,normalize(vec3(-.22,.52,-1.)));
	ALBEDO = night + dawn + .47*cloud*vec3(.12,.14,.17)+vec3(1.6,1.38,1.12)*(v*smoothstep(.18,.41,h)+smoothstep(.048,.046,moon)+.55*exp(-moon*12.));
}
