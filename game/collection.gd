extends Node3D
## Folio House collection. The dictionaries are serialisable facts, the batches are disposable.
## Coordinates are metres in the physics world. The geometry itself is unit-scaled around (0,0,0).
const Copy = preload("res://collection/copy.gd")
const Cut = preload("res://collection/cut.gd")
const CALF = ["22473b","7c382e","28374b","9e593d","604238","543440","5a5942","89412c","314c52","71343a","805332","393638","804329","41584e","6d5338","483c4a","393e38","744747","31535a","a77146","805747","633024","222f36","74745e"]
const BINDINGS = ["Calfskin","Bookcloth","Dust jacket","Paperback","Morocco"]
const SUBJECT = ["Maritime","Literature","Textiles","Games","History","Astronomy","Arts","Nature"]
const FIBRES = ["Wool","Cotton","Acrylic","Linen","Mohair","Blend"]
const WEIGHTS = ["Lace","Sport","DK","Aran","Bulky","4 ply"]
const FORMS = ["Ball","Skein","Hank","Cake","Remnant"]
const STONE = ["Cast resin","Brass","Fruitwood","Agate","Clear resin"]
const DYES = ["Rose","Henna","Copper","Ochre","Pollen","Lichen","Fern","Pine","Tide","Lagoon","Marine","Lapis","Iris","Violet","Damson","Orchid","Berry","Peony"]
const DICE = ["D4","D6","D8","D10","D12","D20","D%"]
const SETS = ["Reef","Harrier","Birch","Winter","Aster","Reed","Smelter","Briar","Ink","Maple","Forge","Cress","Dahlia","Dawn","Sable","Finch"]
const CUTS = ["Quay","Hill","Down","Vale","Bay","Yard","House","Row","End","Mill","View","Park","Wood","Field","Bridge","Gate"]
const DICE_PALETTE = ["1a706e","913930","815e37","52659c","9a4569","59703e","bb772d","346278","35428e","65373b","944d39","2c6955","693669","b89765","293340","a05d3e"]
# Three inks cut for these collections. The first six plates are landscape
# panels, the rest spot illustrations. Plate seven belongs to the Tidal Atlas.
const CUTS_BY_ROOM = [
	[0,1,9,0,1,10,0,1,9,6], [2,0,1,8,2,4,5,1,6,2],
	[11,5,8,6,2,5,8,11,6,2], [4,2,5,10,1,0,4,2,8,6],
	[4,1,2,4,0,2,4,5,8,9], [3,10,3,0,1,10,3,9,3,10],
	[4,5,8,6,11,3,1,9,10,0], [6,8,2,1,9,2,0,6,3,8]
]
var _batches:Dictionary = {}
var _die_hulls:Dictionary = {}
var _materials:Dictionary = {}
var _shapes:Dictionary = {}
var _links:Dictionary = {}
var _focused:Dictionary = {}
var _next_id:int = -1
var _room:int = 0

func make(kind:String, room:int, ordinal:int) -> Dictionary:
	_room = room
	if kind == "book":
		return _book(room, ordinal)
	if kind == "yarn":
		return _yarn(room, ordinal)
	return _die(room, ordinal)

func _book(room:int, n:int) -> Dictionary:
	var index:int = n % 1920
	var series_index:int = index / 20
	var v:int = index % 20
	var cluster:int = series_index + 72*room
	var a:int = (index*43+room*47) % 128
	var words:Array = Copy.ROOMS[room]
	var j:int = (index*137)%1440 if index<1440 else 1440+((index-1440)*137)%480
	var title:String = words[0][j/36]+" "+words[1][j%36]
	var group:String = words[2][series_index]
	var serial:int = (n*1949+room*397+v*41) % 7919
	var year:int = 1829 + (serial*83+cluster)%155
	var binding:int = (cluster*7+serial%3) % 5
	if year < 1910 and (binding == 2 or binding == 3): binding = 1
	var rare:bool = (serial+4)%29==0 or (room==6 and v%3 == 0)
	if rare: binding = 4
	var dim := Vector3(14+(serial*37)%44,167+(cluster*29)%103+(serial*23)%31,0)
	if binding == 3:
		dim.x = 11 + serial%23
		dim.y = 150 + serial%59
	dim.z = roundf(dim.y * (.594 + .009*(serial%17)))
	if room==0 and n==0: dim = Vector3(40,250,165)
	var tint:int = (serial+cluster*5)%CALF.size()
	# Deluxe runs share tone and tooling across different volumes.
	if cluster%5==2:
		tint = cluster%CALF.size()
		binding = 4
		dim.y = 252
		dim.z = 169
	var motif:int = (v+cluster*11)%16
	var wear:int = (serial*431)%7
	var bookmark:bool = (n+room*11)%13==0
	return {"kind":"book","room":room,"number":index,"title":title,
		"author":Copy.AUTHORS[a],"group":group,"rank":v,"size":dim*.001,
		"year":year,"volume":v+1,"genre":SUBJECT[room],"binding":BINDINGS[binding],
		"detail":"Vol. %d  ·  %s  ·  %d  ·  %s" % [v+1,SUBJECT[room],year,BINDINGS[binding]],
		"damaged":(serial+9)%33==0,"rare":rare,"colour":Color(CALF[tint]),
		"press":binding,"writer":a,"motif":motif,"wear":wear,"bookmark":bookmark}

func _yarn(room:int, n:int) -> Dictionary:
	var v:int = n%7
	var lot:int = n / 7 + room*60
	var f:int = (lot*5+2)%6
	var maker:int = (lot/3+lot*3)%6
	var weight:int = (lot*7+1)%6
	var base_h:float = fposmod((lot%60/2)*.387+room*.146,1.0)
	var h:float = fposmod(base_h+.021*v,1.0)
	var tone := Color.from_hsv(h,.462+.031*(lot%9),.418+.046*v)
	tone = tone.lerp(Color("976f56"),.22)
	var form:int = (v*3+lot)%5
	var radius:float = .092+(n*13+room)%35*.001
	var dims := Vector3(radius,radius,radius)
	match form:
		1: dims = Vector3(.101,.194+.007*(n%7),.099)
		2: dims = Vector3(.103,.228+.004*(n%7),.087)
		3: dims = Vector3(.123,.087,.123)
		4: dims = Vector3(.075,.071,.074)
	var hue_name:String = DYES[int(h*DYES.size())]
	var code:String = "%s %03d" % [DYES[int(base_h*DYES.size())],lot+1]
	var gradient:bool = lot%4==2
	return {"kind":"yarn","room":room,"number":n,"title":hue_name+" "+FORMS[form],"author":Copy.MILLS[maker],
		"group":code,"rank":v,"size":dims,"weight":WEIGHTS[weight],"fibre":FIBRES[f],"lot":lot+1,
		"detail":"%s  ·  %s  ·  Lot %03d  ·  Shade %d" % [FIBRES[f],WEIGHTS[weight],lot+1,v+1],
		"damaged":(n*113+room)%10==6,"rare":lot%17==3,"colour":tone,"form":form,"mill":maker,
		"thread":f,"ply":weight,"gradient":gradient}

func _die(room:int, n:int) -> Dictionary:
	var v:int = n%7
	var run:int = n/7+room*32
	var material:int = run%5
	var mark:int = (run*9+run/16)%16
	var set_name:String = SETS[mark]+" "+CUTS[run/16%16]
	var mm:int = [21,16,18,20,21,24,20][v]
	var shade:Color = Color(DICE_PALETTE[mark])
	if material==2: shade = Color("845234").lightened(.035*(mark%6))
	if material==1: shade = Color("b58e51").lerp(shade,.42)
	return {"kind":"die","room":room,"number":n,"title":set_name+" "+DICE[v],"author":set_name,
		"group":set_name,"rank":v,"size":Vector3.ONE*(mm*.001),"material":STONE[material],"faces":DICE[v],
		"detail":"%s  ·  %d mm  ·  %s" % [DICE[v],mm,STONE[material]],"damaged":false,
		"rare":run%9==2,"colour":shade,"substance":material,"pattern":run%3}

func _shape(it:Dictionary) -> String:
	if it.kind=="book": return "wrap" if it.press==3 else ("marker" if it.bookmark else "case")
	if it.kind=="yarn": return FORMS[it.form]
	return ("resin_" if it.substance==4 else "")+DICE[it.rank]

func _press_info(it:Dictionary) -> Color:
	if it.kind=="book":
		# Keep these bits exclusively in instance data, never in an accession.
		var plate:int = CUTS_BY_ROOM[it.room][(it.number*3+it.motif*4+it.press)%10]
		if it.room==0 and it.number==0: plate=7
		var imprint:int=it.press+it.wear*8+64*int(it.damaged)+128*int(it.rare)+256*int(it.get("repaired",false))
		return Color(it.number if it.number<1440 else it.number+134,it.writer+plate*128,it.motif+it.rank*16,imprint)
	if it.kind=="yarn":
		return Color(it.mill+8*it.lot,it.thread,it.ply,it.form+8*int(it.gradient)+16*int(it.damaged))
	return Color(it.rank,it.substance,it.pattern,0)

func _make_material(kind:String,room:int,resin:bool=false) -> ShaderMaterial:
	var key:String = ("glass" if resin else "die") if kind=="die" else ("%s_%d"%[kind,room])
	if not _materials.has(key):
		var material := ShaderMaterial.new()
		material.shader=load("res://collection/"+kind+".gdshader")
		if resin:
			var clear:=Shader.new()
			clear.code=material.shader.code.replace("shader_type spatial;", "shader_type spatial;\n#define CAST_RESIN 1\nrender_mode blend_mix,depth_prepass_alpha,cull_disabled;")
			material.shader=clear
		if kind!="die": material.set_shader_parameter("letters",load("res://collection/type_%d.png"%room))
		material.set_shader_parameter("sorts",load("res://collection/sorts.png"))
		material.set_shader_parameter("finish",load("res://collection/finish.png"))
		if kind=="book":
			material.set_shader_parameter("relief",load("res://collection/relief.png"))
			material.set_shader_parameter("blocks",load("res://collection/binding_blocks.res"))
			material.set_shader_parameter("stock",load("res://collection/binding_finishes.res"))
		_materials[key]=material
	return _materials[key]

func _new_batch(it:Dictionary,shape:String,count:int) -> MultiMeshInstance3D:
	var mesh_key:=shape.trim_prefix("resin_")
	if not _shapes.has(mesh_key):
		_shapes[mesh_key]=Cut.new().build(mesh_key)
	var node:=MultiMeshInstance3D.new()
	node.name="Folio_"+shape.replace("%","percent")
	node.material_override=_make_material(it.kind,it.room,shape.begins_with("resin_"))
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.use_colors=true
	mm.mesh=_shapes[mesh_key]
	mm.instance_count=count
	mm.visible_instance_count=0
	node.multimesh=mm
	return node

func _update(mm:MultiMesh,i:int,it:Dictionary,xf:Transform3D,bright:bool) -> void:
	mm.set_instance_transform(i,Transform3D(xf.basis.scaled_local(it.size),xf.origin))
	var c:Color=it.colour
	c.a=float(bright)
	mm.set_instance_color(i,c)
	mm.set_instance_custom_data(i,_press_info(it))

func add_item(item:Dictionary,transform_:Transform3D) -> void:
	if not item.has("id"):
		item.id=_next_id
		_next_id-=1
	if _links.has(item.id):
		pose(item,transform_)
		return
	var shape:=_shape(item)
	var key:=shape+str(item.room)
	if not _batches.has(key) or _batches[key].visible_instance_count==_batches[key].instance_count:
		var node:=_new_batch(item,shape,1024 if item.kind=="book" else 128)
		add_child(node)
		_batches[key]=node.multimesh
	var mm:MultiMesh=_batches[key]
	var i:=mm.visible_instance_count
	_links[item.id]=[mm,i]
	_update(mm,i,item,transform_,false)
	mm.visible_instance_count=i+1

func pose(item:Dictionary,xf:Transform3D) -> void:
	if not item.has("id") or not _links.has(item.id):
		add_item(item,xf)
		return
	var pair:Array=_links[item.id]
	_update(pair[0],pair[1],item,xf,_focused.has(item.id))

func hide_item(item:Dictionary) -> void:
	if not item.has("id") or not _links.has(item.id): return
	var pair:Array=_links[item.id]
	var mm:MultiMesh=pair[0]
	var xf:=mm.get_instance_transform(pair[1])
	xf.basis=Basis.IDENTITY.scaled(Vector3.ONE*.000001)
	mm.set_instance_transform(pair[1],xf)
	highlight(item,false)

func highlight(item:Dictionary,on:bool) -> void:
	if not item.has("id") or not _links.has(item.id): return
	var pair:Array=_links[item.id]
	var c:Color=item.colour
	c.a=float(on)
	(pair[0] as MultiMesh).set_instance_color(pair[1],c)
	if on: _focused[item.id]=true
	else: _focused.erase(item.id)

func model(item:Dictionary) -> Node3D:
	var node:=_new_batch(item,_shape(item)+("_held" if item.kind in ["book","yarn"] else ""),1)
	_update(node.multimesh,0,item,Transform3D.IDENTITY,false)
	node.multimesh.visible_instance_count=1
	return node

func populate(decor_runs:Array) -> void:
	if decor_runs.is_empty(): return
	var rng:=RandomNumberGenerator.new()
	rng.seed=9317+_room
	for row in decor_runs:
		var b:=Basis(Vector3.UP,row[1])
		var width:float=row[2]
		var x:float=-width*.5+.006
		var j:=rng.randi_range(0,1439)
		var gap:float=rng.randf_range(-width*.36,width*.33) if rng.randf()<.36 else -width
		while x<width*.5-.013:
			var it:=_book(_room,j%1440)
			var size:Vector3=it.size
			if x+size.x>=width*.5: break
			var p:=Vector3(x+size.x*.5,size.y*.5,.099-size.z*.5+rng.randf_range(-.014,.006))
			if not _batches.has("gallery") or _batches.gallery.visible_instance_count==_batches.gallery.instance_count:
				var node:=_new_batch(it,"gallery",4096)
				add_child(node)
				_batches.gallery=node.multimesh
			var mm:MultiMesh=_batches.gallery
			var slot:=mm.visible_instance_count
			_update(mm,slot,it,Transform3D(b,row[0]+b*p),false)
			mm.visible_instance_count=slot+1
			x+=size.x+.0015
			if x>gap and gap>=-width*.4:
				x+=rng.randf_range(.049,.217)
				gap=-width
			j+=1








## Die collisions share the convex material facets and chamfers of the rendered mesh.
## The mesh has a broad face down at identity. Keep this offset when arranging in trays.
func die_hull(item:Dictionary) -> ConvexPolygonShape3D:
	var key:String=DICE[item.rank]
	if not _die_hulls.has(key):
		if not _shapes.has(key): _shapes[key]=Cut.new().build(key)
		var pts:PackedVector3Array=_shapes[key].surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var unique:Dictionary={}
		for p in pts: unique[p*item.size]=true
		var hull:=ConvexPolygonShape3D.new()
		hull.margin=.000075
		hull.points=PackedVector3Array(unique.keys())
		_die_hulls[key]=hull
	return _die_hulls[key]

func die_rest_height(item:Dictionary) -> float:
	var key:String=DICE[item.rank]
	if not _shapes.has(key): _shapes[key]=Cut.new().build(key)
	return -_shapes[key].get_aabb().position.y*item.size.y

