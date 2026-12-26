extends Node3D
## Shelf furniture is derived from the current run, so it cannot duplicate a saved collectible.
## All visible copies of one object share a single draw batch. Empty shelves have no instance.
const Maker=preload("res://collection/objets.gd")
const THEMES=[
	["globe","quill","frame","glass","globe","fern"],
	["quill","fern","frame","chess","quill","vessel"],
	["spool","quill","frame","spool","vessel","fern"],
	["chess","glass","frame","vessel","chess","orbit"],
	["glass","frame","globe","quill","glass","fern"],
	["orbit","frame","glass","globe","orbit","vessel"],
	["vessel","orbit","frame","chess","vessel","globe"],
	["fern","vessel","frame","globe","fern","quill"]]
const PAINT=["174449","9a452c","783638","26503e","383c51","965a34","3a5d61","586337"]
const Meshes=["brace","frame","globe","quill","spool","chess","glass","bulb","orbit","vessel","fern"]
var _shop:Dictionary={}
var _layout:Dictionary={}
var _glides:Dictionary={}
var _room:int=0

func _finish(glass:bool) -> ShaderMaterial:
	var m:=ShaderMaterial.new()
	var original:Shader=load("res://collection/memento.gdshader")
	if glass:
		var crystal:=Shader.new()
		crystal.code=original.code.replace("shader_type spatial;","shader_type spatial;\n#define CRYSTAL_BULB 1")
		m.shader=crystal
	else:m.shader=original
	m.set_shader_parameter("finish",load("res://collection/finish.png"))
	m.set_shader_parameter("maps",load("res://collection/nautical.png"))
	m.set_shader_parameter("plates",load("res://collection/keepsake_prints.png"))
	return m

func setup(rows:Array, room:int=0) -> void:
	set_process(false)
	_room=room
	var total:=0
	for row in rows:
		if row.kind!="book":continue
		var n:int=total+room*11
		var roll:float=fposmod(.137+n*.618033,1.)
		var type:String=THEMES[room][(total+3*int(row.bay)+int(row.bay/2))%6]
		var plate:int=room if n%3!=1 else (n*7+room)%8
		_layout[row.code]={"style":type,"roll":roll,"plate":plate,"second":n%3!=0,"mirror":n%2==0,
			"paint":Color(PAINT[(n*3+int(row.bay))%8]),"x":-1.,"visible":[]}
		total+=1
	if total==0:return
	var glaze:=_finish(false)
	for key in Meshes:
		if key!="bulb" and key!="brace" and not THEMES[room].has(key):continue
		if key=="bulb" and not THEMES[room].has("glass"):continue
		var node:=MultiMeshInstance3D.new()
		node.name="Cabinet_"+key
		node.material_override=_finish(true) if key=="bulb" else glaze
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.use_custom_data=true
		mm.mesh=Maker.new().build(key)
		mm.instance_count=total
		mm.visible_instance_count=0
		node.multimesh=mm
		add_child(node)
		_shop[key]={"batch":mm,"indices":{},"active":[]}

func _display(key:String,code:String,xf:Transform3D) -> void:
	var plan:Dictionary=_layout[code]
	var shop:Dictionary=_shop[key]
	var mm:MultiMesh=shop.batch
	if not shop.indices.has(code):
		shop.indices[code]=shop.active.size()
		shop.active.append(code)
		plan.visible.append(key)
		mm.visible_instance_count=shop.active.size()
	var idx:int=shop.indices[code]
	mm.set_instance_transform(idx,xf)
	mm.set_instance_color(idx,plan.paint)
	mm.set_instance_custom_data(idx,Color(plan.plate,plan.roll,0.,0.))

func _remove(key:String,code:String) -> void:
	var shop:Dictionary=_shop[key]
	var mm:MultiMesh=shop.batch
	var i:int=shop.indices[code]
	var last:int=shop.active.size()-1
	if i!=last:
		var back:String=shop.active[last]
		mm.set_instance_transform(i,mm.get_instance_transform(last))
		mm.set_instance_custom_data(i,mm.get_instance_custom_data(last))
		mm.set_instance_color(i,mm.get_instance_color(last))
		shop.indices[back]=i
		shop.active[i]=back
	shop.indices.erase(code)
	shop.active.pop_back()
	mm.visible_instance_count=last

func _ornament(row:Dictionary,key:String,x:float,yaw:float,scale_:float) -> void:
	var xf:Transform3D=row.frame*Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale_),Vector3(x,0,.042 if key!="frame" else .029))
	_display(key,row.code,xf)
	if key=="glass": _display("bulb",row.code,xf)

func refresh(row:Dictionary,used_width:float) -> void:
	if row.kind!="book" or not _layout.has(row.code):return
	var plan:Dictionary=_layout[row.code]
	for key in plan.visible: _remove(key,row.code)
	plan.visible.clear()
	_glides.erase(row.code)
	if row.items.is_empty() or used_width<.001:
		plan.x=-1.
		return
	var end:float=-.574+used_width
	var from:float=end if plan.x<-.9 else plan.x
	plan.x=end
	_display("brace",row.code,row.frame.translated_local(Vector3(from,.0007,.088)))
	if absf(from-end)>.001:
		_glides[row.code]=[row.frame,from,end,0.]
		set_process(true)
	if row.items.size()!=row.capacity:return
	var start:=end+.084
	var gap:=.571-start
	if gap<.151:return
	var r:float=plan.roll
	var style:String=plan.style
	var factor:float=.896+.154*r
	var span:float=.170 if style=="frame" else .204
	if plan.second and gap>.362 and style!="frame":
		var center:float=(start+.571)*.5
		var left:float=lerpf(start+.091,center-.081,.22)
		var right:float=lerpf(.482,center+.081,.22)
		var primary:float=left if plan.mirror else right
		var secondary:float=right if plan.mirror else left
		_ornament(row,style,primary,(r-.5)*.495,minf(.935,factor))
		_ornament(row,"frame",secondary,.148 if plan.mirror else -.157,.911)
	else:
		var px:float=start+gap*(.42+.16*r)
		_ornament(row,style,px,(r-.5)*.42,minf(factor,gap/span))

func _process(delta:float) -> void:
	for code in _glides.keys():
		var a:Array=_glides[code]
		a[3]=minf(a[3]+delta/.163,1.)
		var x:=lerpf(a[1],a[2],1.-(1.-a[3])*(1.-a[3]))
		_display("brace",code,a[0].translated_local(Vector3(x,.0007,.088)))
		if a[3]>=1.:_glides.erase(code)
	if _glides.is_empty():set_process(false)

