extends RefCounted
## A small, unpaused portrait studio owned by the open journal. Nothing is removed
## from the collection. The portrait uses the same mesh and print as inspection.
const SIZE := Vector2i(588,392)
var _view: SubViewport
var _camera: Camera3D
var _model: MultiMeshInstance3D
var _shadow: Sprite3D
var _catalogue := 0
var _id := -1
var _condition := 0
var _dice := {}

func _lamp(direction: Vector3, colour: Color, power: float):
	var lamp := DirectionalLight3D.new()
	lamp.light_color = colour
	lamp.light_energy = power
	lamp.light_specular = .42
	lamp.basis = Basis.looking_at(-direction.normalized())
	_view.add_child(lamp)

func _mount(ui: CanvasLayer):
	_view = SubViewport.new()
	_view.name = "AccessionPortrait"
	_view.size = SIZE
	_view.world_3d = World3D.new()
	_view.transparent_bg = true
	_view.gui_disable_input = true
	_view.process_mode = Node.PROCESS_MODE_ALWAYS
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_view.msaa_3d = Viewport.MSAA_4X
	_view.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	ui.add_child(_view)
	_camera = Camera3D.new()
	_camera.position.z = 1.
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_camera.environment = Environment.new()
	_camera.environment.background_mode = Environment.BG_COLOR
	_camera.environment.background_color = Color.TRANSPARENT
	_camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_camera.environment.ambient_light_color = Color("ffeccd")
	_camera.environment.ambient_light_energy = .31
	_view.add_child(_camera)
	_camera.current = true
	_lamp(Vector3(-.7,.86,.94), Color("fff4e2"), 1.28)
	_lamp(Vector3(.84,.12,.8), Color("fbeddb"), .31)
	_lamp(Vector3(.32,.67,-.55), Color("ffdfac"), 1.14)
	# Soft contact on the page, centred under the object without a rectangular card.
	var pool := GradientTexture2D.new()
	pool.width = 192
	pool.height = 192
	pool.fill = GradientTexture2D.FILL_RADIAL
	pool.fill_from = Vector2(.5,.5)
	pool.fill_to = Vector2(1.,.5)
	pool.gradient = Gradient.new()
	pool.gradient.offsets = PackedFloat32Array([0,.38,1.])
	pool.gradient.colors = PackedColorArray([Color("372310cb"),Color("432b1988"),Color("50331d00")])
	_shadow = Sprite3D.new()
	_shadow.pixel_size = 1./192.
	_shadow.texture = pool
	_view.add_child(_shadow)

func _pose(it: Dictionary) -> Basis:
	match it.kind:
		"book": return Basis.from_euler(Vector3(.146,.361,-.038))*Basis(Vector3.UP,-PI/2)
		"yarn":
			var long = it.form==1 or it.form==2
			return Basis.from_euler(Vector3(.18 if long else .32,.057,-.38 if long else -.106))
		_:
			if not _dice.has(it.rank): _compose_die(it)
			return _dice[it.rank][0]

func _compose_die(it: Dictionary):
	# Turn a real numbered face towards the reader using its own print axes. For
	# the percentile die 21 indexes the double zero in the game's numeral sheet.
	var arrays := _model.multimesh.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var tags: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var number: int = [4,6,8,0,12,20,21][it.rank]
	var turn := Basis.from_euler(Vector3(.43,-.57,-.055))
	for i in tags.size()-2:
		if tags[i].x>.5 or roundi(tags[i].y)!=number:continue
		var a := uv[i+1]-uv[i]
		var b := uv[i+2]-uv[i]
		var right := ((points[i+1]-points[i])*b.y-(points[i+2]-points[i])*a.y).normalized()*signf(a.cross(b))
		var out := normals[i].normalized()
		var up := out.cross(right).normalized()
		var pose := Basis(right,up,out).orthonormalized().transposed()
		var tilt := Vector3(.15,-.24,-.052)
		if it.rank==0:tilt=Vector3(.14,-.56,-.11)
		if it.rank==1:tilt=Vector3(.42,-.58,-.03)
		turn=Basis.from_euler(tilt)*pose
		break
	# Project actual vertices, since the bounding box overstates the size of
	# faceted cuts. Dimensions and lettering are fixed for all copies of a cut.
	var xf := Transform3D(turn,Vector3.ZERO)*_model.multimesh.get_instance_transform(0)
	var fit := AABB(xf*points[0],Vector3.ZERO)
	for p in points: fit = fit.expand(xf*p)
	_dice[it.rank] = [turn,fit]

func _bounds(it: Dictionary) -> AABB:
	var xf := _model.transform * _model.multimesh.get_instance_transform(0)
	if it.kind=="die":
		return _dice[it.rank][1]
	if it.kind=="yarn" and it.form in [0,4]:
		return AABB(-it.size*.5,it.size)
	return xf * _model.multimesh.mesh.get_aabb()

func paint(ui: CanvasLayer, item: Dictionary) -> Texture2D:
	var house = ui.get_parent()
	var uid := int(item.get("uid",-1))
	if uid<0 or not is_instance_valid(house) or not house.get("stock"): return null
	var stock = house.stock
	if uid>=stock.items.size(): return null
	var it: Dictionary = stock.items[uid]
	var condition := int(it.damaged)+2*int(it.get("repaired",false))
	if is_instance_valid(_view) and _catalogue==stock.get_instance_id() and _id==uid and _condition==condition:
		return _view.get_texture()
	if not is_instance_valid(_view): _mount(ui)
	if is_instance_valid(_model):
		_view.remove_child(_model)
		_model.queue_free()
	_model = stock.art.model(it)
	_model.basis = _pose(it)
	_view.add_child(_model)
	var bounds := _bounds(it)
	var h := maxf(bounds.size.y,bounds.size.x/1.5)
	var fill := .855 if it.kind=="die" else .9
	_camera.set_orthogonal(h/fill,.01,3.)
	_model.position = -bounds.get_center()+Vector3.UP*.014*h
	var base := .116 if it.kind=="yarn" and it.form in [1,2,3] else .041
	_shadow.position = Vector3(.042*bounds.size.x,_model.position.y+bounds.position.y+base*h,-.35)
	_shadow.scale = Vector3(bounds.size.x*1.32,.153*h,1.)
	_id = uid
	_catalogue = stock.get_instance_id()
	_condition = condition
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	return _view.get_texture()

func close():
	if is_instance_valid(_view):
		_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_view.queue_free()
	_view = null
	_model = null
	_shadow = null
	_camera = null
	_catalogue = 0
	_id = -1
	_dice.clear()
