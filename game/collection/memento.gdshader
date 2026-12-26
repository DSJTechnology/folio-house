shader_type spatial;
render_mode cull_disabled;
uniform sampler2D finish : filter_linear_mipmap,repeat_enable;
uniform sampler2D maps : filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D plates : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
varying flat vec4 mark;
varying flat vec3 enamel;
varying vec3 position_mm;

void vertex() {
	mark=INSTANCE_CUSTOM;
	enamel=pow(max(COLOR.rgb,vec3(.002)),vec3(1.98));
	position_mm=VERTEX*1000.;
}
float silk(float x,float w) {
	float aa=max(.0001,fwidth(x)*.53);
	return (1.-smoothstep(max(.0,w-aa),w+aa,abs(x)))*min(1.,w/aa);
}
float linegrid(float x,float n,float w) {
	return silk(fract(x*n+.5)-.5,w);
}
void fragment() {
	int tag=int(round(UV2.x));
	vec2 plane=(position_mm.xy+position_mm.zz*vec2(.583,.073))*.005;
	vec3 detail=texture(finish,plane+mark.y).rgb-.5;
	float age=detail.r*.24+detail.g*.35;
	vec3 brass=vec3(.716,.359,.091);
	vec3 gilt=vec3(1.,.665,.205);
	vec3 bone=vec3(.823,.648,.416);
	vec3 teal=vec3(.014,.107,.116);
	float metal=0.;
	float matte=.51;
	vec3 col=brass;
	if(tag==0 || tag==1){
		col=tag==0 ? brass : gilt;
		metal=.556;
		matte=.272;
		col*=.88+detail.r*.24;
	} else if(tag==2){
		float whorl=sin(position_mm.x*.283+position_mm.z*.073+mark.y+sin(position_mm.y*.109)+detail.r*4.);
		col=vec3(.145,.046,.022)*(.86+whorl*.112+detail.r*.48);
		matte=.328;
	} else if(tag==3){
		col=enamel;
		matte=.241;
	} else if(tag==4){
		col=vec3(.77,.597,.371);
		matte=.812;
	} else if(tag==5){
		col=texture(plates,(vec2(mod(mark.x,4.),floor(mark.x*.25))+UV)/vec2(4.,2.)).rgb*.681;
		matte=.74;
	} else if(tag==6){
		vec2 p=vec2(fract(UV.x+mark.y),UV.y);
		float shore=texture(maps,p).r;
		float coast=smoothstep(.15,.44,shore);
		float bank=smoothstep(.54,.89,shore);
		col=mix(mix(teal,enamel,.31),mix(vec3(.46,.227,.068),bone,.39+sin(p.y*13.)*.31),coast);
		col=mix(col,gilt,bank*.68);
		float meridian=max(linegrid(p.x,24.,.022),linegrid(p.y,12.,.014));
		float equator=silk(p.y-.5,.0048);
		col=mix(col,gilt,max(equator,meridian*.46));
		metal=.261*coast;
		matte=.38;
	} else if(tag==7 || tag==15){
		col=teal;
		if(tag==7) col=mix(bone,enamel,.49+detail.r*.28)*(1.-.25*linegrid(UV.y,3.,.19));
	} else if(tag==8){
		float winding=cos(position_mm.y*4.5+position_mm.x*.089+detail.r*.74);
		float twist=cos(position_mm.y*13.+position_mm.z*1.34);
		col=enamel*(1.26+.28*winding+.15*twist+detail.b*.57);
		matte=.756;
	} else if(tag==9){
		col=bone;
		matte=.269;
	} else if(tag==10){
		col=vec3(.829,.419,.153)*(1.+detail.g*.89);
		matte=.803;
	} else if(tag==11){
		col=mix(vec3(.052,.126,.024),vec3(.169,.295,.053),.53+.39*sin(position_mm.y*.072+mark.y));
		col*=1.+detail.r*.72;
		matte=.59;
	} else if(tag==12){
		vec2 u=UV;
		float d=position_mm.y;
		float petal=sin(u.x*81.681+sin(d*.13)*1.36);
		float garland=silk(sin(d*.109+u.x*62.832),.116);
		float lattice=step(54.,d)*step(d,110.)*max(garland,step(.866,petal));
		col=mix(mix(enamel,teal,.25),brass,lattice);
		metal=lattice*.53;
		matte=.202;
	} else if(tag==13){
		col=vec3(.015,.019,.013);
		matte=.218;
	} else if(tag==14){
		col=vec3(.366,.037,.013);
	} else if(tag==16){
		col=vec3(.034,.018,.009);
	} else if(tag==18){
		col=vec3(.572,.648,.594);
	}
	ALBEDO=col*(1.+age);
	METALLIC=metal;
	ROUGHNESS=matte+.095*detail.g;
	CLEARCOAT=max(0.,.63-matte);
	EMISSION=col*(tag==5 ? .060 : .018);
#ifdef CRYSTAL_BULB
	float rim=pow(1.-abs(dot(VIEW,NORMAL)),2.);
	float shine=silk(UV.x-.442,.004)+silk(UV.x-.572,.009);
	ALPHA=clamp(.067+.49*rim+.241*shine,.04,.91);
	ROUGHNESS=.11;
#endif
}

