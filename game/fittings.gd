extends Node3D
## Joinery. Each piece of static trim is batched by finish and turning profile.
var mats = {}
var batches = {}
var bays = []
var rows = []
var ladder
var locator
var bench
var cart
var stool
var press
var spindle
var font
var mount = Transform3D.IDENTITY
const PITCH = .371
const BASE = .205

func material(hex, metal=0.0, rough=.55, wood=false):
	var m = StandardMaterial3D.new()
	m.albedo_color=Color(hex)
	m.metallic=metal
	m.roughness=rough
	if wood:
		m.albedo_texture=preload("res://house/walnut.png")
		m.normal_enabled=true
		m.normal_texture=preload("res://house/walnut_n.png")
		m.normal_scale=.36
		m.uv1_triplanar=true
		m.uv1_world_triplanar=true
		m.uv1_scale=Vector3.ONE*.8
	if m.albedo_color.a<.99:
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode=BaseMaterial3D.CULL_DISABLED
	return m

func part(m,p,size,rot=Vector3.ZERO,shape="b"):
	var k = m+shape
	if not batches.has(k): batches[k]=[]
	batches[k].append(mount*Transform3D(Basis.from_euler(rot).scaled_local(size),p))
func rod(m,p,d,h,rot=Vector3.ZERO):
	part(m,p,Vector3(d,h,d),rot,"c")
func bead(m,p,d):
	part(m,p,Vector3.ONE*d,Vector3.ZERO,"s")
func fix(parent):
	for k in batches:
		var shape = k.right(1)
		var geo
		if shape=="b":geo=BoxMesh.new()
		elif shape=="s":
			geo=SphereMesh.new()
			geo.radial_segments=12
			geo.rings=6
		else:
			geo=CylinderMesh.new()
			geo.height=1
			geo.radial_segments=14
			geo.rings=1
		geo.material=mats[k.left(-1)]
		var inst=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=geo
		mm.instance_count=batches[k].size()
		for n in mm.instance_count: mm.set_instance_transform(n,batches[k][n])
		inst.multimesh=mm
		parent.add_child(inst)
	batches.clear()
	mount=Transform3D.IDENTITY
func solid(at:Transform3D,size:Vector3,center:Vector3,tag:String,layer=1):
	var body=StaticBody3D.new()
	body.collision_layer=layer
	body.collision_mask=0
	body.transform=at
	body.set_meta("tag",tag)
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=size
	col.position=center
	body.add_child(col)
	add_child(body)
	return body
func label(parent,p,words,height,clr="362116"):
	var l=Label3D.new()
	l.font=font
	l.pixel_size=height/64
	l.font_size=64
	l.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	l.modulate=Color(clr)
	l.outline_size=0
	l.double_sided=false
	l.text=words
	l.position=p
	l.visibility_range_end=9
	parent.add_child(l)
	return l

func build(anchors,kinds):
	mats={
		"walnut":material("916045",.01,.34,true), "edge":material("b77a4e",0,.44,true),
		"dark":material("673822",0,.48,true),"brass":material("c78b41",.65,.29),
		"glint":material("efc780",.55,.26),"bone":material("f1d9ad",0,.59),
		"olive":material("486b51",0,.56,true),"felt":material("632632",.01,.92),
		"ink":material("282326",.27,.45),"glass":material("a2dfd51f",.23,.12),
		"hide":material("4b2720",0,.68),"pad":material("20433b",0,.83)}
	font=SystemFont.new()
	font.font_names=["Georgia","Cambria"]
	font.font_weight=700
	for n in anchors.size():
		var frame=Transform3D(Basis(Vector3.UP,anchors[n][1]),anchors[n][0])
		bays.append(frame)
		var body=solid(frame,Vector3(1.3,2.55,.44),Vector3(0,1.275,0),"bay")
		body.set_meta("bay",n)
		var wood="olive" if kinds[n]=="yarn" else "walnut"
		mount=frame
		part("dark",Vector3(0,1.29,-.178),Vector3(1.28,2.48,.041))
		for y in [.083,2.395]:
			part(wood,Vector3(0,y,0),Vector3(1.28,.16,.41))
			for d in [-.07,.07]:
				part("edge",Vector3(0,y+d,0),Vector3(1.299,.034,.459))
				part("brass",Vector3(0,y+d,.231),Vector3(1.28,.005,.006))
		for s in [-1,1]:
			part(wood,Vector3(.622*s,1.29,0),Vector3(.055,2.568,.414))
			for t in [-.018,0,.018]:
				rod("edge" if t else "brass",Vector3(.622*s+t,1.25,.211),.013,2.18)
			for y in [.24,2.258]:
				part("edge",Vector3(.622*s,y,.212),Vector3(.075,.145,.05))
				bead("brass",Vector3(.622*s,y,.238),.031)
		for r in 6:
			var h=BASE+PITCH*r
			var kind=kinds[n]
			var code=String.chr(65+n)+" %02d"%(r+1)
			var row={"frame":frame.translated_local(Vector3(0,h,0)),"code":code,"kind":kind,"bay":n,"items":[],"mode":0,"open":false,"width":1.17,"title":"","capacity":0}
			rows.append(row)
			part(wood,Vector3(0,h-.019,0),Vector3(1.21,.038,.43))
			part("edge",Vector3(0,h-.021,.214),Vector3(1.21,.042,.023))
			for d in [-.036,-.006]:
				part("brass",Vector3(0,h+d,.227),Vector3(1.2,.003,.004))
			if kind=="yarn":
				# Divisions stop short, allowing the keeper to grip the skeins.
				# A low brass guard keeps round stock from rolling to the floor.
				for i in range(1,7):
					var dx=(i-3.5)*.169
					part(wood,Vector3(dx,h+.164,-.06),Vector3(.011,.334,.276))
					part("edge",Vector3(dx,h+.164,.079),Vector3(.012,.334,.007))
					part(wood,Vector3(dx,h+.012,.138),Vector3(.01,.024,.12))
					part("brass",Vector3(dx,h+.016,.203),Vector3(.009,.032,.013))
				part("glint",Vector3(0,h+.021,.209),Vector3(1.195,.006,.006))
			part("brass",Vector3(0,h-.021,.231),Vector3(.18,.06,.01))
			part("bone",Vector3(0,h-.021,.238),Vector3(.153,.046,.006))
			for s in [-1,1]:bead("glint",Vector3(.083*s,h-.021,.237),.009)
			row.label=label(body,Vector3(0,h-.021,.242),code,.036)
			row.strap=null
		part("edge",Vector3(0,2.506,0),Vector3(1.295,.058,.46))
		part(wood,Vector3(0,2.55,0),Vector3(1.299,.035,.49))
		for i in 30:part("walnut",Vector3((i-14.5)*.041,2.497,.226),Vector3(.022,.034,.025))
		label(body,Vector3(0,2.396,.211),String.chr(65+n),.103,"ffdd8c")
		# Enamel aisle blades, readable from either approach above the ladder wheels.
		var face=Vector3(.006,2.751,.442)
		rod("brass",Vector3(0,2.763,.272),.028,.826,Vector3(PI/2,0,0))
		rod("brass",Vector3(0,2.657,.105),.036,.281)
		bead("glint",Vector3(0,2.763,.689),.065)
		rod("brass",face,.248,.026,Vector3(0,0,PI/2))
		rod("pad" if n%2==0 else "felt",face,.226,.032,Vector3(0,0,PI/2))
		for side in [-1,1]:
			var plaque=label(body,face+Vector3(.018*side,0,0),String.chr(65+n),.163,"ffdf93")
			plaque.rotation.y=side*PI/2
			plaque.shaded=false
	fix(self)
	for row in rows:
		if row.kind=="die":drawer(row)
	workshop()
	trolley()
	rail_ladder()

func drawer(row):
	var node=Node3D.new()
	add_child(node)
	row.drawer=node
	node.transform=row.frame
	part("edge",Vector3(0,.022,.01),Vector3(1.156,.044,.322))
	part("felt",Vector3(0,.049,.01),Vector3(1.138,.011,.316))
	# Velvet sloping display, low glass guard and a fine back rail.
	part("glass",Vector3(0,.093,.176),Vector3(1.135,.09,.005))
	part("felt",Vector3(0,.155,-.14),Vector3(1.14,.3,.01))
	part("walnut",Vector3(0,.295,-.134),Vector3(1.147,.033,.047))
	part("glint",Vector3(0,.269,-.126),Vector3(1.14,.004,.015))
	part("felt",Vector3(0,.105,-.011),Vector3(1.13,.024,.296),Vector3(.31,0,0))
	for i in 7:
		var x=(i-3)*.149
		part("brass",Vector3(x,.123,.009),Vector3(.083,.016,.079))
		part("pad",Vector3(x,.134,.009),Vector3(.075,.011,.071))
		rod("ink",Vector3(x,.14,.009),.037,.002)
		for side in [-1,1]:
			part("glint",Vector3(x+.037*side,.139,.009),Vector3(.003,.006,.07))
		label(node,Vector3(x,.211,-.125),["D4","D6","D8","D10","D12","D20","D%"][i],.027,"f2db9a")
	for s in [-1,1]:
		part("walnut",Vector3(s*.57,.09,.013),Vector3(.018,.145,.324))
		part("brass",Vector3(s*.56,.096,.176),Vector3(.014,.097,.014))
		rod("brass",Vector3(s*.097,.05,.19),.017,.085,Vector3(PI/2,0,0))
	part("walnut",Vector3(0,.044,.174),Vector3(1.146,.055,.032))
	part("brass",Vector3(0,.138,.174),Vector3(1.146,.006,.009))
	rod("glint",Vector3(0,.05,.231),.019,.213,Vector3(0,0,PI/2))
	fix(node)

func rail_ladder():
	ladder=solid(Transform3D(Basis(Vector3.UP,PI/2),Vector3(-5.98,0,-4.55)),Vector3(.535,2.5,.44),Vector3(0,1.26,.355),"ladder",4)
	for s in [-1,1]:
		var x=.24*s
		part("walnut",Vector3(x,1.343,.348),Vector3(.06,2.62,.07),Vector3(-.217,0,0))
		for y in [.236,2.49]:
			part("brass",Vector3(x,y,.35+(1.34-y)*.22),Vector3(.07,.117,.083),Vector3(-.217,0,0))
		for p in [Vector3(x,.059,.635),Vector3(x,2.635,.059)]:
			rod("ink",p,.118,.051,Vector3(0,0,PI/2))
			rod("brass",p,.09,.056,Vector3(0,0,PI/2))
			rod("glint",p,.023,.065,Vector3(0,0,PI/2))
	for i in 10:
		var y=.27+.24*i
		part("walnut",Vector3(0,y,.35+(1.34-y)*.22),Vector3(.48,.033,.12))
		rod("brass",Vector3(0,y,.405+(1.34-y)*.22),.013,.474,Vector3(0,0,PI/2))
	fix(ladder)
	rod("brass",Vector3(-5.915,2.61,-1.3),.045,10.35,Vector3(PI/2,0,0))
	fix(self)

func leg(p,h,finish):
	rod(finish,p+Vector3.UP*.5*h,.058,h)
	for y in [.087,.25,.74,.9]:
		rod("brass",p+Vector3.UP*y*h,.073,.014)
	for y in [.16,.84]:
		bead(finish,p+Vector3.UP*y*h,.082)

func trolley():
	cart=solid(Transform3D(Basis(Vector3.UP,-.38),Vector3(-3.53,0,4.89)),Vector3(1,.18,.49),Vector3(0,.864,0),"cart")
	add_solid_part(cart,Vector3(-.525,.987,0),Vector3(.117,.107,.45))
	add_solid_part(cart,Vector3(0,.28,0),Vector3(.95,.125,.476))
	for x in [-.445,.445]:
		for z in [-.203,.203]:
			leg(Vector3(x,.09,z),.82,"brass")
			add_solid_part(cart, Vector3(x,.43,z),Vector3(.07,.86,.07))
			var p=Vector3(x,.068,z)
			rod("ink",p,.134,.043,Vector3(PI/2,0,0))
			rod("brass",p,.101,.055,Vector3(PI/2,0,0))
			rod("ink",p,.066,.058,Vector3(PI/2,0,0))
			bead("glint",p,.07)
			bead("glint",Vector3(x,.927,z),.046)
	for y in [.24,.87]:
		part("edge",Vector3(0,y,0),Vector3(.96,.049,.472))
		part("pad",Vector3(0,y+.026,0),Vector3(.91,.009,.421))
		for z in [-.205,.205]:
			for i in 16:rod("brass",Vector3((i-7.5)*.055,y+.057,z),.009,.062)
			rod("brass",Vector3(0,y+.091,z),.017,.897,Vector3(0,0,PI/2))
		for x in [-.447,.447]:rod("brass",Vector3(x,y+.09,0),.017,.41,Vector3(PI/2,0,0))
	for z in [-.208,.208]:rod("brass",Vector3(-.497,.95,z),.026,.215,Vector3(0,0,.79))
	rod("brass",Vector3(-.57,1.025,0),.037,.434,Vector3(PI/2,0,0))
	rod("hide",Vector3(-.57,1.025,0),.043,.33,Vector3(PI/2,0,0))
	fix(cart)

func workshop():
	bench=solid(Transform3D(Basis(Vector3.UP,-.18),Vector3(2.42,0,5.42)),Vector3(1.62,.25,.72),Vector3(0,.775,0),"bench")
	add_solid_part(bench,Vector3(-.493,1.12,.047),Vector3(.416,.467,.213))
	add_solid_part(bench,Vector3(.516,1.071,0),Vector3(.365,.34,.20))
	add_solid_part(bench,Vector3(0,.102,0),Vector3(1.47,.204,.571))
	part("dark",Vector3(0,.084,0),Vector3(1.389,.166,.495))
	part("edge",Vector3(0,.033,0),Vector3(1.422,.041,.525))
	for s in [-1,1]:
		for z in [-.26,.26]:
			leg(Vector3(s*.70,0,z),.86,"walnut")
			add_solid_part(bench,Vector3(s*.70,.354,z),Vector3(.071,.708,.071))
		part("walnut",Vector3(.36*s,.732,0),Vector3(.699,.156,.62))
		part("edge",Vector3(.36*s,.732,.309),Vector3(.627,.113,.026))
		bead("brass",Vector3(.36*s,.737,.34),.047)
	part("edge",Vector3(0,.178,0),Vector3(1.47,.05,.571))
	part("edge",Vector3(0,.819,0),Vector3(1.553,.047,.677))
	part("walnut",Vector3(0,.863,0),Vector3(1.608,.052,.721))
	part("pad",Vector3(.008,.892,.059),Vector3(.607,.006,.497))
	for s in [-1,1]:
		rod("brass",Vector3(.516+s*.166,1.025,0),.022,.248)
		bead("glint",Vector3(.516+s*.166,1.16,0),.039)
	for y in [.911,1.136]:
		part("brass",Vector3(.516,y,0),Vector3(.349,.034,.208 if y<1 else .063))
	part("dark",Vector3(-.493,.927,.019),Vector3(.421,.071,.219))
	rod("brass",Vector3(-.493,1.062,-.046),.028,.273)
	fix(bench)
	press=Node3D.new()
	bench.add_child(press)
	press.position=Vector3(.516,1.05,0)
	part("edge",Vector3.ZERO,Vector3(.306,.042,.216))
	rod("ink",Vector3(0,.104,0),.027,.20)
	for i in 15:rod("brass",Vector3(0,.035+i*.011,0),.035,.004)
	rod("brass",Vector3(0,.209,0),.021,.237,Vector3(0,0,PI/2))
	for s in [-1,1]:bead("brass",Vector3(.12*s,.209,0),.043)
	fix(press)
	spindle=Node3D.new()
	bench.add_child(spindle)
	spindle.position=Vector3(-.493,1.171,.04)
	rod("brass",Vector3.ZERO,.047,.244,Vector3(PI/2,0,0))
	for z in [-.055,.055]:
		for i in 12:
			var a=TAU*i/12
			rod("walnut",Vector3(.157*cos(a),.157*sin(a),z),.013,.086,Vector3(0,0,a))
			if i%2==0:
				rod("brass",Vector3(.078*cos(a),.078*sin(a),z),.008,.156,Vector3(0,0,a-PI/2))
				rod("edge",Vector3(.148*cos(a),.148*sin(a),0),.017,.129,Vector3(PI/2,0,0))
	rod("dark",Vector3(.125,0,.119),.023,.117,Vector3(PI/2,0,0))
	fix(spindle)
	stool=solid(Transform3D(Basis(Vector3.BACK,PI/2),Vector3(2.83,.185,4.45)),Vector3(.36,.449,.36),Vector3(0,.223,0),"stool")
	for a in 4:
		var p=Vector3(.119 if a%2 else -.119,0,.119 if a<2 else -.119)
		leg(p,.387,"walnut")
	rod("edge",Vector3(0,.372,0),.369,.047)
	rod("hide",Vector3(0,.412,0),.362,.062)
	for i in 23:bead("brass",Vector3(.181*cos(TAU*i/23),.412,.181*sin(TAU*i/23)),.011)
	fix(stool)



var guide
var blade
var tongue
var plates=[]
func make_guide():
	guide=Node3D.new()
	add_child(guide)
	# A folding brass rule. End tabs are just wider than the selected binding.
	for sign_x in [-1,1]:
		var tab=Node3D.new()
		guide.add_child(tab)
		part("glint",Vector3(0,.033,.167),Vector3(.004,.066,.098))
		part("brass",Vector3(sign_x*.006,-.012,.224),Vector3(.015,.049,.007))
		part("bone",Vector3(sign_x*.006,-.008,.229),Vector3(.009,.031,.003))
		fix(tab)
		plates.append(tab)
	blade=Node3D.new()
	guide.add_child(blade)
	part("glint",Vector3(0,.002,.173),Vector3(1,.003,.11))
	part("brass",Vector3(0,-.016,.225),Vector3(1,.036,.005))
	part("bone",Vector3(0,-.014,.229),Vector3(1,.024,.002))
	fix(blade)
	guide.visible=false
func preview(row,x,width):
	if not guide:make_guide()
	guide.transform=row.frame.translated_local(Vector3(x,0,0))
	guide.visible=true
	blade.scale.x=width
	plates[0].position.x=-.5*width
	plates[1].position.x=.5*width
func locate_socket(row,rank):
	if not locator:
		locator=MeshInstance3D.new()
		var mesh=TorusMesh.new()
		mesh.inner_radius=.024
		mesh.outer_radius=.027
		mesh.rings=32
		mesh.ring_segments=8
		var mat=material("ffdc83",.44,.26)
		mat.emission_enabled=true
		mat.emission=Color("ffc349")*.56
		mesh.material=mat
		locator.mesh=mesh
		add_child(locator)
	locator.transform=row.drawer.transform.translated_local(Vector3((rank-3)*.149,.144,.009))
	locator.visible=true
func retract():
	if guide:guide.visible=false
	if locator:locator.visible=false


func pocket(grip,it):
	# Thumb tray for carrying loose dice. Rim and insert kept clear of the die.
	var leaf=Node3D.new()
	grip.add_child(leaf)
	leaf.position=Vector3(0,-it.size.y*.51,-.003)
	rod("hide",Vector3(0,-.0075,0),.128,.013)
	rod("brass",Vector3(0,-.001,0),.124,.0025)
	rod("pad",Vector3(0,.0001,0),.116,.0015)
	for i in 23:
		bead("bone",Vector3(.054*cos(TAU*i/23),.001,.054*sin(TAU*i/23)),.0016)
	fix(leaf)


func add_solid_part(parent,p,size):
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=size
	col.position=p
	parent.add_child(col)

