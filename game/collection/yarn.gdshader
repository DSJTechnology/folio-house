shader_type spatial;
render_mode cull_disabled;
uniform sampler2D letters : filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D sorts : filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D finish : filter_linear_mipmap,repeat_enable;
varying flat vec4 info;
varying flat vec4 pigment;
varying vec3 local;
void vertex() {
	info=INSTANCE_CUSTOM;
	pigment=COLOR;
	if(UV2.x==4.&&INSTANCE_CUSTOM.w<16.) VERTEX*=0.;
	if(UV2.x==5. && (INSTANCE_CUSTOM.y==1. || INSTANCE_CUSTOM.y==3.) && UV2.y<.5) VERTEX*=0.;
	local=VERTEX;
}
float visible_box(vec2 p){
	return step(0.,min(min(p.x,p.y),min(1.-p.x,1.-p.y)));
}
float plate(vec2 u,float id){
	vec2 c=(vec2(mod(id,16.),floor(id/16.))+clamp(u,vec2(.001,.02),vec2(.999,.98)))/vec2(16.,textureSize(letters,0).y>4096 ? 129. : 102.4);
	return texture(letters,c).r*visible_box(u);
}
float glyph(vec2 u,float id){
	return texture(sorts,(vec2(mod(id,8.),floor(id/8.))+clamp(u,.001,.999))*.125).r*visible_box(u);
}
void fragment(){
	int region=int(round(UV2.x));
	vec3 yarn=pow(max(vec3(.01),pigment.rgb),vec3(2.05));
	vec3 fuzz=texture(finish,UV*vec2(2.,1.33)).rgb-.5;
	vec3 n=normalize(local);
	float gradient=mod(floor(info.w/8.),2.);
	vec3 dye=mix(yarn,yarn.gbr,gradient*(.28+.23*sin(local.y*10.+fuzz.r*2.6)));
	dye*=1.+.24*fuzz.r+.33*fuzz.g+.31*fuzz.b;
	float plies=23.-2.*mod(info.z,5.);
	float thread=0.;
	float strand=0.;
	float patch=0.;
	vec3 dark=vec3(.059,.016,.007);
	if(region==3) {
		float repeats=mod(info.w,8.)==3. ? 5. : 3.;
		vec2 u=vec2(fract(UV.x*repeats),UV.y);
		float e=min(u.y,1.-u.y);
		float name=plate((u-vec2(.5,.341))/vec2(.86,.335)+.5,1568.+mod(info.x,8.));
		float fibre=glyph((u-vec2(.418,.583))/vec2(.346,.498)+.5,52.+info.y);
		float weight=glyph((u-vec2(.693,.583))/vec2(.141,.223)+.5,58.+info.z);
		float serial=floor(info.x*.125);
		float lot=glyph((u-vec2(.44,.778))/vec2(.054,.131)+.5,floor(serial*.01));
		lot=max(lot,glyph((u-vec2(.5,.778))/vec2(.054,.131)+.5,mod(floor(serial*.1),10.)));
		lot=max(lot,glyph((u-vec2(.56,.778))/vec2(.054,.131)+.5,mod(serial,10.)));
		lot=max(lot,(1.-smoothstep(.005,.012,abs(u.y-.777)))*step(.112,abs(u.x-.5))*step(abs(u.x-.5),.226));
		float rules=max(1.-smoothstep(.01,.016,abs(e-.077)),1.-smoothstep(.005,.012,abs(e-.119)));
		ALBEDO=mix(vec3(.521,.329,.157)+fuzz.r*.118,dark,max(max(lot,rules),max(name,max(fibre,weight))));
		ROUGHNESS=.67;
	} else if(region==5) {
		ALBEDO=yarn*(.72+.71*UV2.y)+vec3(.034,.028,.021);
		ROUGHNESS=.959;
	} else {
		if(region==0){
			float b=n.x;
			float g=dot(n,vec3(.64,.56,.52));
			if(abs(g)<.56){ b=g;patch=.22; }
			g=dot(n,vec3(-.69,.44,.566));
			if(abs(g)<.35){ b=g;patch=.47; }
			g=dot(n,vec3(.28,.949,-.123));
			if(abs(g)<.39){ b=g;patch=.68; }
			g=dot(n,vec3(-.29,.22,.93));
			if(abs(g)<.306){ b=g;patch=.87; }
			thread=b*plies+fuzz.r*.099+sin(dot(n,vec3(3.,7.,6.)))*.55;
			strand=dot(n,vec3(4.,23.,5.));
		} else if(region==1){
			thread=UV.x*round(plies*1.83)+UV.y*.67;
			strand=UV.y*9.;
		} else if(region==2){
			thread=abs(local.y)>.45 ? length(local.xz)*plies*2. : local.y*plies*2.+sin(UV.x*12.57)*1.3;
			strand=UV.x*44.;
		} else {
			thread=UV.x*2.+UV.y*5.;
			strand=UV.y*8.;
			if(region==4) dye=mix(dye,vec3(.422,.222,.111),.63);
			if(region==6) dye*=1.17;
		}
		float contrast=1.-smoothstep(.39,.99,fwidth(thread));
		float wave=(cos(thread*6.283)+1.)*.5;
		float strand2=cos(thread*18.85+strand*5.);
		float value=mix(.824,.36+.72*sqrt(wave)+.136*strand2,contrast);
		ALBEDO=dye*(.87+patch*.198)*value;
		float height=value*.00076;
		vec3 a=dFdx(VERTEX),b=dFdy(VERTEX);
		vec3 t=cross(b,NORMAL),s=cross(NORMAL,a);
		float det=dot(a,t);
		NORMAL=normalize(NORMAL-(t*dFdx(height)+s*dFdy(height))*sign(det)/max(abs(det),1e-11));
		ROUGHNESS=.845;
		SPECULAR=.207;
		AO=.84+.16*value;
	}
	EMISSION=pigment.a*vec3(.127,.083,.023);
}




