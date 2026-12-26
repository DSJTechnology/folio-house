shader_type spatial;
uniform sampler2D letters : filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D relief : filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D sorts : filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D finish : filter_linear_mipmap,repeat_enable;
uniform sampler2D blocks : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D stock : filter_linear_mipmap, repeat_enable;
varying flat vec4 info;
varying flat vec4 pigment;
varying flat vec2 sizes;

void vertex() {
	info = INSTANCE_CUSTOM;
	pigment = COLOR;
	sizes=vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[2].xyz))/max(.00001,length(MODEL_MATRIX[1].xyz));
}

float inside(vec2 p){
	return step(0.,min(min(p.x,p.y),min(1.-p.x,1.-p.y)));
}
float plate(vec2 u, float id){
	vec2 c=(vec2(mod(id,16.),floor(id/16.))+clamp(u,vec2(.001,.02),vec2(.999,.98)))/vec2(16.,textureSize(letters,0).y>4096 ? 129. : 102.4);
	return texture(letters,c).r*inside(u);
}
float icon(vec2 u,float id) {
	return texture(relief,(vec2(mod(id,4.),floor(id*.25))+clamp(u,.001,.999))*.25).r*inside(u);
}
float numeral(vec2 u,float id){
	return texture(sorts,(vec2(mod(id,8.),floor(id*.125))+clamp(u,.001,.999))*.125).r*inside(u);
}
float rule(float v,float halfwidth) {
	float aa=max(.00015,min(.02,fwidth(v)*.5));
	return (1.-smoothstep(max(halfwidth-aa,0.),halfwidth+aa,abs(v)))*min(1.,halfwidth/aa*1.5);
}
// Screen-space surface gradient for the scarred leather, stitching and hot foil impression.
vec3 impress(vec3 p,vec3 n,float height) {
	vec3 a=dFdx(p), b=dFdy(p);
	vec3 t=cross(b,n), s=cross(n,a);
	float det=dot(a,t);
	vec3 grad=(t*dFdx(height)+s*dFdy(height))*sign(det);
	return normalize(n-grad/max(1e-11,abs(det)));
}


// Three print separations in one atlas. Keep the file linear: these are masks, not colours.
vec3 cut(vec2 uv,float id) {
	vec2 base=vec2(mod(id,4.),floor(id*.25));
	return texture(blocks,(base+.005+.99*clamp(uv,0.,1.))*.25).rgb*inside(uv);
}
float box(vec2 p,vec2 radius) {
	vec2 d=abs(p)-radius;
	return max(d.x,d.y);
}
float coverage(float v) {
	float w=clamp(.5*fwidth(v),.0001,.02);
	return 1.-smoothstep(-w,w,v);
}
float rolls(float depth) {
	return max(max(rule(depth,.0016),rule(depth-.008,.0009)),rule(depth+.0036,.0006));
}
vec3 colour_print(vec3 base, vec3 masks, vec3 high, vec3 shadow, vec3 mid) {
	float blank=clamp(1.-dot(masks,vec3(1.)),0.,1.);
	return base*blank+high*masks.r+shadow*masks.g+mid*masks.b;
}

void fragment() {
	int area=int(round(UV2.x));
	float edition=mod(info.w,8.);
	float motif=mod(info.z,16.);
	float volume=floor(info.z/16.);
	float wear=mod(floor(info.w/8.),8.)/7.;
	float torn=mod(floor(info.w/64.),2.);
	float special=mod(floor(info.w/128.),2.);
	float mended=step(255.5,info.w);
	float art=floor(info.y/128.);
	float writer=1440.+mod(info.y,128.);
	bool hero=art==7.;
	bool jacket=edition==2.;
	bool soft=edition==3.;
	bool leather=edition==4.||edition==0.;
	bool buckram=edition==1.;
	bool printing=soft||jacket;
	bool marbled=!hero&&leather&&(mod(info.x+3.*volume+writer,7.)<1.96);
	float x=UV.x,y=UV.y;
	vec2 edge=min(UV,1.-UV);
	float rim=min(edge.x*.67,edge.y);
	vec3 pigment0=pow(max(vec3(.001),pigment.rgb),vec3(1.91));
	// A faded aniline dye, copper foil and an iron-black key plate.
	vec3 dye=pigment0;
	vec3 key=vec3(.014,.012,.011)+dye*.12;
	vec3 cream=vec3(.885,.746,.503);
	vec3 gold=mix(vec3(1.,.61,.186),vec3(1.,.815,.425),special*.68);
	vec3 second=mix(vec3(.65,.148,.043),vec3(.032,.258,.216),step(dye.g,dye.r*.64));
	if(mod(info.x,4.)==1.)second=vec3(.749,.406,.091);
	if(mod(info.x,4.)==3.)second=vec3(.48,.146,.077);
	vec2 shift=fract(vec2(.7137,.3311)*info.x);
	vec2 st=UV;
	if(area==2)st.x*=sizes.x*1.5;
	vec3 m=texture(finish,st*.89+shift).rgb-.5;
	vec3 surface=texture(stock,(st-vec2(.5)) * vec2(.78,1.04)+shift).rgb;
	float cloud=m.r, fibre=m.g;
	float grain=leather ? surface.r-.5 : (buckram?1.32*(surface.g-.5):fibre*.56);
	float comb=surface.b;
	float raised=0.;
	float foil=0.;
	float printed=0.;
	float emboss=0.;
	float distressed=clamp(.23+wear*.92+torn*.81,0.,1.5);
	float roughness=leather?.506:(buckram?.804:(jacket?.372:.659));
	float patina=1.+.48*cloud+.59*grain+.24*fibre;
	vec3 tint=dye;
	vec3 letter=printing?cream:gold;
	float age=clamp(.54+cloud*1.76+fibre*1.62+grain*.99,0.,1.);
	bool printed_cover=printing&&(area==0||area==1||area==2);
	if(area==0 || area==1) {
		// Along the hinge the board rolls under the case and the line sits in shadow.
		bool front=area==0;
		float spine=front?x:1.-x;
		float groove=rule(spine-.041,.005);
		float roundness=1.-smoothstep(.0,.053,spine);
		float edge_roll=1.-smoothstep(.0,.012,min(min(spine,1.-spine)*.7,edge.y));
		tint*=1.-.58*groove-.22*roundness;
		raised-=groove*.00049+roundness*.00062+edge_roll*.00032;
		vec2 centre=UV-.5;
		float title_y=.193;
		float name_y=.804;
		float vol_y=.881;
		float name_w=.61;
		float title_w=printing?.854:.803;
		float title_h=.148*sizes.y;
		float plaque=0.;
		float art_foil=0.;
		if(printed_cover) {
			// An illustrated removable jacket, or a two-colour sewn paperback.
			vec3 paper=mix(cream,vec3(.68,.5,.307),wear*.49);
			float fold=coverage(spine-.062);
			float cap=soft?.264:.291;
			float foot=soft?.714:.774;
			float turn_under=rule(spine-.034,.0028);
			tint=front?(soft?paper:dye*1.16):paper;
			float p=coverage(box(vec2(x-.5,y-(cap+foot)*.5),vec2(soft?.421:.51,(foot-cap)*.5)));
			if(front) {
				vec2 frame=(UV-vec2(.5,(cap+foot)*.5))/vec2(soft?.837:1.,foot-cap)+.5;
				vec3 block=cut(frame,art);
				vec3 printbase=mix(dye*1.33,vec3(.129,.249,.265),.29);
				vec3 picture=colour_print(printbase,block,paper,key,second);
				if(art>5.){
					vec3 central=cut((UV-vec2(.5,(cap+foot)*.5))/vec2(.678,.43)+.5,art);
					picture=colour_print(printbase,central,paper,key,second);
				}
				tint=mix(tint,picture,p);
				tint=mix(tint,soft?second*.62:paper,step(foot,y));
				tint=mix(tint,second,rule(y-cap+.004,.004));
				tint=mix(tint,key,rule(y-cap+.012,.0009));
				tint=mix(tint,key,rule(y-.062,.0015));
				tint=mix(tint,second,rule(y-.052,.004));
				if(soft) {
					tint=mix(tint,key,rule(box(centre,vec2(.453,.221)),.002));
					tint=mix(tint,key,coverage(y-.024));
					tint=mix(tint,key,rule(y-.957,.002));
					letter=y<.665?key:cream;
					name_y=.801;
					vol_y=.888;
				} else {
					letter=y>.77?key:cream;
					name_y=.846;
					vol_y=.921;
					title_h*=1.13;
				}
				title_y=soft?.158:.174;
				name_w=.69;
			} else {
				float band=coverage(y-.164);
				tint=mix(paper,dye,band);
				tint=mix(tint,second,max(rule(y-.177,.005),rule(y-.854,.004)));
				tint=mix(tint,dye,coverage(.87-y));
				letter= (y<.17 || y>.87) ? cream : key;
				vec3 imprint=cut((UV-vec2(.51,.484))/vec2(.747,.527)+.5,14.);
				printed=max(soft?imprint.g:imprint.r,
					plate((UV-vec2(.51,.099))/vec2(.73,.080)+.5,info.x));
				printed=max(printed,plate((UV-vec2(.51,.928))/vec2(.54,.044)+.5,writer));
				printed=max(printed,cut((UV-vec2(.51,.780))/vec2(.137,.088)+.5,15.).r);
			}
			tint*=1.-.116*fold-.255*turn_under;
			raised-=turn_under*.00023;
			raised+=step(.986,spine)*.00018;
			patina=1.+cloud*.22+fibre*.27;
		} else {
			// Raised, ruled frames and a rolled edge, separate from the hot stamps.
			float border=box(centre*vec2(.663,1.),vec2(.285,.461));
			float outside=rule(border-.008,.003);
			float gilt=rolls(border);
			float beads=rule(border+.007,.00175);
			float bead_axis=abs(centre.x)*.663+abs(centre.y);
			float backtool=cut((edge-vec2(.082,.051))/vec2(.192,.133),12.).r;
			emboss=max(outside,rule(border+.017,.0021));
			raised-=outside*.00018;
			tint*=1.-.34*emboss;
			if(leather) {
				if(marbled) {
					float corner=min(edge.y+.68*(1.-spine),edge.y+.68*spine);
					float leather_edge=min(spine-.202,corner-.15);
					float inner=coverage(-leather_edge);
					vec3 paper=mix(key,second,clamp((comb-.09)*1.21,0.,1.));
					paper=mix(paper,cream*.78,smoothstep(.72,.96,comb));
					tint=mix(tint,paper,inner*.98);
					gilt=max(rule(leather_edge-.008,.0019),rule(leather_edge+.005,.001));
					gilt=max(gilt,rule(border,.0016)*coverage(leather_edge));
					if(front) {
						plaque=coverage(box(centre*vec2(.663,1.),vec2(.261,.355)));
						tint=mix(tint,dye*.61,plaque);
						raised+=plaque*.00071;
						gilt=max(gilt*(1.-plaque),rolls(box(centre*vec2(.663,1.),vec2(.252,.344))));
						title_y=.244;
						title_w=.712;
						title_h=.079;
						name_y=.720;
						vol_y=.782;
					}
				} else {
					if(hero||edition==4.){
						float dots=smoothstep(.22,.74,cos(bead_axis*611.));
						gilt=max(gilt,beads*dots);
					}
					gilt=max(gilt,backtool);
				}
			} else {
				// Woven quarter cloth and dark pencilled ornament.
				float quarter=.098+step(.5,mod(motif,2.))*.022;
				float seam=rule(spine-quarter,.002);
				tint=mix(tint,mix(dye*.36,key,.32),coverage(spine-quarter));
				tint=mix(tint,key,seam);
				raised-=seam*.00034;
				gilt=rule(border,.0013)*.68;
				float corner=cut((edge-vec2(.076,.047))/vec2(.147,.095),15.).r;
				tint=mix(tint,key,max(corner,rule(border+.011,.002))*.89);
				letter=mix(cream,gold,.28);
			}
			foil=gilt;
			if(front) {
				vec2 u=UV-vec2(.504,.497);
				float scale=marbled?.50:(hero?.717:.632);
				vec2 p=u/vec2(scale,scale*.645)+.5;
				if(hero){
					art_foil=cut(p,7.).r;
					// Cut a small diamond and short rules either side of the volume.
					float hem=abs(x-.5);
					art_foil=max(art_foil,rule(y-.882,.001)*coverage(.086-hem)*coverage(hem-.199));
					art_foil=max(art_foil,coverage((abs(hem-.206)*.64+abs(y-.882))-.0051));
					name_y=.797;
					title_w=.904;
					title_h=.091;
				} else {
					float circle=length((p-.5)*vec2(.94,1.));
					float roundel=mod(motif+volume+floor(info.x/13.),3.);
					float surround=roundel==0.?box(p-.5,vec2(.495,.429)):circle-.494;
					float face=coverage(surround);
					float keyline=rolls(surround*.46-.006);
					if(art<6.){
						vec3 block=cut(p,art);
						vec3 sky=mix(dye*.82,vec3(.067,.137,.149),.47);
						vec3 scene=colour_print(sky,block,buckram?cream:gold*.82,key,second);
						tint=mix(tint,scene,face);
						art_foil=keyline;
						raised-=face*.00025;
					} else {
						vec3 vignette=cut((p-.5)*1.081+.5,art);
						tint=mix(tint,key,vignette.g);
						tint=mix(tint,second,vignette.b);
						art_foil=vignette.r;
						if(roundel>0.)art_foil=max(art_foil,keyline);
					}
				}
				foil=max(foil,art_foil);
			} else {
				// A lending plate on selected copies. Other presses emboss their own device.
				if(hero || mod(info.x,4.)==1. || marbled) {
					vec2 p=(centre-vec2(-.011,.031))*vec2(1.8,2.68);
					p=mat2(vec2(.999,.026),vec2(-.026,.999))*p;
					float card=box(p,vec2(.492,.44))+.005*grain;
					bool signed_copy=!hero && mod(writer+volume,3.)!=0.;
					vec3 die=cut(p+.5,13.);
					float card_ink=signed_copy?die.g:die.r;
					if(signed_copy)card=length(p)-.461+grain*.004;
					vec3 stock_colour=vec3(.762,.556,.319)*(.9+.16*cloud+.19*fibre);
					vec3 seal=mix(stock_colour,vec3(.133,.038,.016),card_ink);
					float leaf=coverage(card);
					tint=mix(tint,seal,leaf);
					raised+=leaf*.00031-card_ink*.000064;
					if(hero) foil=max(foil,cut((UV-vec2(.49,.184))/vec2(.173,.12)+.5,15.).r);
				} else {
					vec2 med=centre*vec2(.67,1.);
					float track=length(med);
					float halo=rolls(track-.12);
					float emblem=icon(centre/vec2(.253,.164)+.5,mod(motif+3.,15.));
					emboss=max(halo,emblem);
					foil=max(foil,emboss*(buckram?.42:.84));
					tint=mix(tint,key,coverage(track-.123)*.77);
				}
			}
		}
		if(front) {
			// Titles use the actual catalogue plate, including the second run of new titles.
			float title=plate((UV-vec2(.5,title_y))/vec2(title_w,title_h)+.5,info.x);
			float by=plate((UV-vec2(.5,name_y))/vec2(name_w,.051)+.5,writer);
			float vol=numeral((UV-vec2(.5,vol_y))/vec2(.117,.042)+.5,32.+volume);
			float mask=max(title,max(by,vol));
			if(printed_cover) printed=max(printed,mask);
			else foil=max(foil,mask);
		}
	} else if(area==2){
		// A visible spine needs a readable title above all. Broad backs also take a
		// framed onlay. Thin works leave all the space between the rolls to the type.
		float end=edge.y;
		float wide=smoothstep(.103,.16,sizes.x);
		float saddle=min(abs(end-.152),min(abs(end-.028),abs(y-.65)));
		float band=coverage(saddle-.0098);
		float rules=max(rule(saddle-.007,.0016),rule(saddle-.0118,.00092));
		float badge=box((UV-vec2(.5,.401))*vec2(sizes.x,1.),vec2(.426*sizes.x,.23));
		float panel=coverage(badge);
		float author_panel=coverage(abs(y-.747)-.088);
		float crest=mod(motif,3.)==1.?cut((UV-vec2(.5,.089))/vec2(min(.93,.105/sizes.x),.09)+.5,15.).r:
			icon((UV-vec2(.5,.089))/vec2(min(.815,.091/sizes.x),.088)+.5,mod(motif,15.));
		vec2 along=vec2(y,1.-x);
		float titles=plate((along-vec2(.403,.50))/vec2(.459,clamp(.068/sizes.x,.236,.74))+.5,info.x);
		float by=plate((along-vec2(.748,.50))/vec2(.174,clamp(.028/sizes.x,.124,.387))+.5,writer);
		float vol=numeral((UV-vec2(.5,.908))/vec2(min(.806,.080/sizes.x),.069)+.5,32.+volume);
		float names=max(max(titles,by),max(vol,crest));
		if(printed_cover){
			vec3 body=soft ? mix(second*.57,dye,.55) : dye;
			float white=soft?panel:author_panel;
			if(mod(info.x,2.)==1.&&soft)white=max(white,coverage(end-.142));
			tint=mix(body,cream,white);
			tint=mix(tint,key,rule(edge.y-.155,.0026));
			tint=mix(tint,second,max(rule(end-.025,.006),rule(y-.649,.004)));
			letter=mix(cream,key,white);
			printed=names;
			patina=1.+.13*cloud+.23*fibre;
		} else {
			float inset=rule(badge+.0042,.0011);
			float inner=rule(badge-.0018,.0016);
			if(leather) {
				vec3 onlay=mix(dye*.39,vec3(.132,.017,.009),step(.5,mod(motif+volume,3.))*.52);
				if(hero)onlay=mix(key,dye,.16);
				tint=mix(tint,onlay,panel);
				tint*=1.-band*.31;
				float bead=rule(saddle,.0017)*smoothstep(-.21,.35,cos((x-.5)*sizes.x*698.));
				foil=max(max(rules,bead),max(inner,inset)*wide);
				raised+=.00038*band+.00026*panel;
			} else {
				tint=mix(tint,key,author_panel*.68);
				tint=mix(tint,second,rule(end-.024,.014));
				foil=max(rule(y-.65,.002),rule(end-.151,.002));
				letter=mix(gold,cream,.61);
			}
			foil=max(foil,names);
		}
		tint*=.71+.29*smoothstep(.0,.169,edge.x);
		rim=min(edge.x*sizes.x,edge.y);
	} else if(area==3) {
		// Loose signature edges: individual leaves laid in uneven sewn gatherings.
		float warp=x+.001*cloud;
		float ripple=texture(finish,vec2(warp*1.35,.11+y*.018)).g-.5;
		float stack=warp*max(6.,sizes.x*99.);
		float signatures=rule(fract(stack)-.47,.034);
		float hair=cos(warp*max(77.,sizes.x*985.))*.5+.5;
		vec3 stock_cream=mix(vec3(.718,.563,.349),vec3(.393,.235,.107),wear*.76);
		tint=stock_cream*(.917-.152*signatures+.35*ripple+.125*hair+.168*cloud);
		if(special>.5){
			tint=mix(tint,vec3(.77,.421,.135),.45+comb*.22);
		} else if(marbled) {
			vec3 print=mix(dye,second,smoothstep(.23,.79,comb));
			tint=mix(tint,print,.47*smoothstep(.28,.84,comb));
		}
		tint*=.46+.54*smoothstep(.0,.076,edge.x);
		tint*=.79+.21*smoothstep(.0,.065,edge.y);
		tint*=1.-.36*step(.85,x)*torn*step(.57,cloud+.41);
		tint=mix(tint,vec3(.178,.078,.022),smoothstep(.48,.55,fibre+cloud*.43)*.73);
		raised+=.000064*ripple+.000017*hair-.000086*signatures;
		roughness=special>.5?.47:.775;
		patina=1.+.11*fibre+.067*cloud;
	} else if(area==5) {
		// Combed endpaper at the overhang.
		tint=mix(dye,second,smoothstep(.18,.74,comb));
		tint=mix(tint,cream,smoothstep(.73,.89,comb));
	} else if(area==6) {
		// A striped silk marker dressed over the fore edge.
		tint=mix(vec3(.376,.016,.016),gold,rule(edge.y-.136,.051));
		roughness=.37;
	} else if(area==7) {
		float loop=fract(x*floor(sizes.x*130.+1.));
		tint=mix(vec3(.235,.027,.018),cream,step(.5,loop));
		raised=.00021*sin(loop*12.56637);
		roughness=.72;
	} else {
		tint*=1.33;
	}
	float scuff=age*(1.-smoothstep(.001,.012+distressed*.008,rim+cloud*.009));
	float chip=scuff*clamp(.292+.47*distressed+grain,0.,1.);
	if(printed_cover)chip*=.53;
	if(area==4)chip=age*(.12+.15*distressed);
	if(area>2)chip*=.31;
	if(torn>0. && area<3){
		// Ragged turn-ins expose the folded signatures and the broken sewing.
		float from_spine=area==2?edge.x*sizes.x:(area==0?x:1.-x)*.667;
		float run=sin(y*14.+info.x);
		float pos=from_spine-(area==2?.007:.025);
		float gap=pos+cloud*.013+fibre*.007;
		float wid=.007+.013*smoothstep(-.62,.73,run)+.012*smoothstep(.441,.50,abs(y-.50));
		float liner=coverage(abs(gap)-wid);
		float seam=coverage(abs(gap+wid*.34)-wid*.38);
		float cords=coverage(abs(fract(y*9.+.16)-.5)-.015);
		float fray=coverage(abs(gap)-wid-.003);
		vec3 linen=mix(vec3(.59,.365,.16),vec3(.69,.543,.292),surface.g);
		linen=mix(linen,key,seam);
		linen=mix(linen,cream*.9,cords);
		tint=mix(mix(tint,key,fray),linen,liner);
		raised-=.0009*fray+.0007*seam-.00063*cords*liner;
		chip+=.48*(1.-smoothstep(.025,.053,abs(gap)))*age*(1.-liner);
		foil*=1.-fray;
		printed*=1.-fray;
	} else if(mended>.5 && area<2){
		// The repaired joint retains a narrow binder's guard in matching cloth.
		float fold=area==0?x:1.-x;
		float strip=coverage(fold-.056);
		vec3 linen=dye*(.79+.66*surface.g)*(.57+.43*smoothstep(.038,.061,fold));
		tint=mix(tint,linen,strip);
		foil=max(foil*(1.-strip),rule(fold-.052,.0012)*.80);
		chip*=1.-strip;
		raised+=strip*.00032;
	}
	float flake=clamp(1.-.15*wear*age-.71*chip-.22*smoothstep(.24,.48,grain+.4*cloud),.12,1.);
	foil*=flake;
	printed*=1.-.31*chip-.063*wear;
	tint=mix(tint,vec3(.49,.261,.093),clamp(chip,0.,.84));
	float ink=max(printed,foil);
	ALBEDO=mix(tint*patina,letter*(.957+.164*grain+.108*cloud),ink);
	METALLIC=foil*(buckram?.195:.42);
	ROUGHNESS=clamp(roughness+.12*grain+.086*wear-.189*foil+.072*chip,.18,.93);
	float tooling=raised+foil*.000122+printed*.000019+(grain+.23*fibre)*(leather?.000232:.000158)-chip*.000144;
	NORMAL=impress(VERTEX,NORMAL,tooling);
	EMISSION=(foil*.095+printed*.037)*letter+pigment.a*(.037+pow(1.-max(0.,dot(NORMAL,VIEW)),2.7)*.25)*vec3(.98,.73,.42);
}
