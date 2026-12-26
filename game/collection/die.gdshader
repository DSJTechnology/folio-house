shader_type spatial;
uniform sampler2D sorts : filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D finish : filter_linear_mipmap,repeat_enable;
varying flat vec4 info;
varying flat vec4 pigment;
varying vec3 pos;
void vertex() {
	info=INSTANCE_CUSTOM; pigment=COLOR; pos=VERTEX;
}
float glyph(vec2 uv,float id) {
	float ok=step(0.,min(min(uv.x,uv.y),min(1.-uv.x,1.-uv.y)));
	return ok*texture(sorts,(vec2(mod(id,8.),floor(id/8.))+clamp(uv,.001,.999))*.125).r;
}
float pip(vec2 p,float radius){
	float d=length(p);
	float band=max(.001,min(.08,fwidth(d)*.75));
	return 1.-smoothstep(radius-band,radius+band,d);
}
float spots(vec2 uv,float id){
	vec2 p=uv-.5;
	float v=mod(id,2.)*pip(p,.107);
	if(id>1.5){
		v+=pip(p-vec2(.276),.095)+pip(p+vec2(.276),.095);
	}
	if(id>3.5){
		v+=pip(p-vec2(.276,-.276),.095)+pip(p+vec2(.276,-.276),.095);
	}
	if(id>5.5){
		v+=pip(p-vec2(.276,0.),.095)+pip(p+vec2(.276,0.),.095);
	}
	return min(1.,v);
}
float foil_specks(vec2 p) {
	vec2 uv=p*52.;
	vec2 cell=floor(uv);
	vec2 t=fract(uv)-.5;
	float h=fract(sin(dot(cell,vec2(17.49,52.719)))*321.524);
	float r=length(t*vec2(1.,1.8));
	float aa=max(.012,min(.25,length(fwidth(uv))));
	return step(.884,h)*(1.-smoothstep(.155-aa,.155+aa,r))*max(0.,1.-length(fwidth(uv))*.28);
}
void fragment(){
	float region=round(UV2.x), id=round(UV2.y);
	vec3 body=pow(pigment.rgb,vec3(2.19));
	float ink=glyph(UV,id)*(1.-region);
	if(info.z==2. && info.x==1.) ink=spots(UV,id)*(1.-region);
	if(info.z==1. && info.x!=0.) ink=smoothstep(.10,.641,ink);
	float wood=step(1.9,info.y)*step(info.y,2.1);
	float brass=step(.9,info.y)*step(info.y,1.1);
	vec2 plane=(pos.xy+pos.zz*vec2(.36,.68))*.83+vec2(.33);
	vec3 grit=texture(finish,plane).rgb;
	vec3 veins=texture(finish,plane*.194+grit.r*.076).rgb;
	float wave=sin(veins.r*18.+pos.x*6.-pos.y*6.+grit.g*.53);
	float fleck=smoothstep(.81,.974,grit.r);
	vec3 glint=vec3(.96,.71,.298);
	float rim=pow(1.-max(0.,dot(NORMAL,VIEW)),2.);
	if(wood>.5) {
		body*=.682+.322*sin(pos.y*72.+pos.z*8.+veins.r*13.)+.56*grit.r;
		glint=vec3(.98,.88,.54);
	} else if(brass>.5) {
		body*=.621+grit.g*.39+grit.r*.39+region*.20;
		glint=vec3(.027,.016,.011);
	} else {
		if(info.z==1. || info.y==3.) body=mix(body,body.brg+vec3(.149,.034,.021),smoothstep(.49,.957,wave)*.47);
		else if(info.z==2.) body=mix(body,glint,fleck*.85);
		else body*=.456+veins.r*.85+.62*grit.r;
		if(info.y==4.) body+=.225*rim+vec3(.035,.079,.08)*smoothstep(.35,.95,grit.r);
		if(info.y==0. || info.y==4.) {
			float weight=sin(veins.r*8.+pos.x*7.+pos.y*11.+pos.z*9.);
			body*=.878+.346*weight;
			body+=vec3(.036,.048,.038)*smoothstep(.79,.99,weight);
			float a=UV2.x*4.;
			float aa=max(.0008,min(.06,.7*fwidth(a)));
			float edge=1.-smoothstep(max(.0,.008-aa),.008+aa,abs(a-.064));
			float line=1.-smoothstep(max(.0,.003-aa),.003+aa,abs(a-.101));
			float flecks=foil_specks(plane);
			body=mix(body,glint,max(flecks*.67,(.55*edge+.28*line)*min(1.,.012/aa))*(1.-region));
			if(region>.5) body=mix(body,glint,.32);
		}
	}
	ALBEDO=mix(body,glint,ink);
	float cut=-ink*.00011;
	vec3 a=dFdx(VERTEX),b=dFdy(VERTEX);
	vec3 tangent=cross(b,NORMAL),bi=cross(NORMAL,a);
	float det=dot(a,tangent);
	NORMAL=normalize(NORMAL-(tangent*dFdx(cut)+bi*dFdy(cut))*sign(det)/max(abs(det),1e-11));
	METALLIC=mix(brass*.61,.252,ink);
	ROUGHNESS=.16+wood*.48+.125*grit.g+.209*ink;
	CLEARCOAT=(1.-wood)*.68;
	EMISSION=glint*.07*ink+body*(.035+rim*.157)+pigment.a*vec3(.151,.083,.013);
#ifdef CAST_RESIN
	ALPHA=FRONT_FACING ? clamp(.625+rim*.36+region*.19+ink*.4,0.,1.) : .248;
	if(!FRONT_FACING) ALBEDO=body*.78;
#endif
}



