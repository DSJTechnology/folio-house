extends Node3D
## Eight original workshop instruments. Positions use the actual workbench
## surface. Draws are shared mesh instances without additional rigid bodies.
const SOURCE = preload("res://journal/craft.scn")
const NAMES = ["Tray","Scanner","Folder","Swift","Board","Press","Ends","Case"]
const PLACES = [
	Vector3(-.427,.203,.037), Vector3(-.159,.8955,.068),
	Vector3(-.083,.895,.228), Vector3(.121,.895,-.128),
	Vector3(.159,.895,.114), Vector3(-.155,.895,-.101),
	Vector3(-.016,.203,.107), Vector3(.412,.201,.056)]
const TURN = [0.0,.32,-.085,-.16,-.04,.036,.16,-.042]
var models=[]
var loupe=ShaderMaterial.new()
var stock
var owned=[]
var tray_slot=-1
var current=null
var optic
var transient
var timer:Tween
var treating=-1

func setup(fit):
	stock=fit.get_parent()
	loupe.shader=preload("res://journal/loupe.gdshader")
	var originals=SOURCE.instantiate()
	fit.bench.add_child(originals)
	originals.get_node("Arms").reparent(originals.get_node("Swift"),false)
	for i in NAMES.size():
		var obj=originals.get_node(NAMES[i])
		obj.position=PLACES[i]
		obj.rotation.y=TURN[i]
		obj.visible=false
		obj.visibility_range_end=10.5 if i in [1,2] else 18.0
		obj.visibility_range_end_margin=1.0
		models.append(obj)

func equip(gear:Array):
	owned=gear
	_refresh()

func _refresh():
	for i in models.size():
		models[i].visible=i<owned.size() and owned[i] and i!=tray_slot and i!=treating and not (i==1 and is_instance_valid(optic))

func _clone(i):
	var obj=models[i].duplicate()
	obj.transform=Transform3D.IDENTITY
	obj.visible=true
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in obj.get_children():
		if child is GeometryInstance3D:
			child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return obj

func _dice(first,n):
	if not first or first.kind!="die":return false
	for i in mini(n,stock.hand.size()):
		if stock.items[stock.hand[i]].kind!="die":return false
	return true

func offset(first,gear:Array,n:int):
	if not first or n<2 or gear.size()<5:return Vector3.ZERO
	if gear[4] and _dice(first,n):return Vector3(-.148,.016,-.052)
	if gear[0] and n>=3:
		return Vector3(-.109,.026,-.244 if first.kind=="book" else -.18)
	return Vector3.ZERO

func held(parent:Node3D, gear:Array, item, hand_count:int):
	current=item
	owned=gear
	tray_slot=-1
	_clear_optic()
	_clear_action()
	if current and hand_count>=2 and gear.size()>=5:
		var count=mini(hand_count,mini(parent.get_child_count(),stock.hand.size()))
		if gear[4] and _dice(item,hand_count):
			_dice_board(parent,count)
		elif gear[0] and hand_count>=3:
			_carry(parent,item,count)
	_refresh()

func _dice_board(parent,count):
	# Seven positions across, three velvet rows. Start in the fourth well
	# so the die selected for inspection is never obscured by the rim.
	tray_slot=4
	var tray=_clone(4)
	parent.add_child(tray)
	tray.position=Vector3(0,-.0085-current.size.y*.5,-.039)
	var columns=[0,-1,1,-2,2,-3,3]
	for i in count:
		var it=stock.items[stock.hand[i]]
		parent.get_child(i).transform=Transform3D(Basis(Vector3.UP,.14*sin(i)),tray.position+Vector3(columns[i%7]*.031,.0085+it.size.y*.5,.039-(i/7)*.039))

func _carry(parent,first,count):
	# Place the selected object first. Empty footprints are preferred.
	# The relative transform preserves the selected volume's grip origin.
	tray_slot=0
	var tray=_clone(0)
	parent.add_child(tray)
	var f=stock.fit
	var ticket=stock.rows[first.slot].code
	f.label(tray,Vector3(0,.021,.1622),ticket,.013)
	var undo=Basis(Vector3.UP,PI*.5) if first.kind=="book" else Basis.IDENTITY
	var laid=[]
	var xs=[0.0]
	var zs=[0.0]
	var origin=Vector3.ZERO
	for i in count:
		var it=stock.items[stock.hand[i]]
		if i==0 and first.kind=="die":
			# Brass pedestal at the forward rim keeps small polyhedra visible.
			var centre=Vector3(-.061,.012,.111)
			f.rod("dark",centre+Vector3.UP*.017,.041,.034)
			f.rod("brass",centre+Vector3.UP*.034,.053,.005)
			f.rod("felt",centre+Vector3.UP*.0367,.044,.001)
			f.fix(tray)
			origin=centre+Vector3.UP*(.0372+stock.art.die_rest_height(it))
			tray.transform=Transform3D(Basis.IDENTITY,-origin)
			laid.append([Rect2(.106,.001,.055,.056),.08])
			zs.append(.058)
			xs.append(.162)
			continue
		var book=it.kind=="book"
		var w=(it.size.z if book else it.size.x)+.003
		var d=(it.size.x if book else it.size.z)+.003
		var best=INF
		var cell=Rect2()
		var floor_height=0.0
		for x in xs:
			if x+w>.389:continue
			for z in zs:
				if z+d>.279:continue
				var box=Rect2(x,z,w,d)
				var base=0.0
				for other in laid:
					if other[0].intersects(box):
						base=maxf(base,other[1])
				var score=base*100+z+x*.44
				if score<best:
					best=score
					cell=box
					floor_height=base
		xs.append(cell.end.x+.0003)
		zs.append(cell.end.y+.0003)
		laid.append([cell,floor_height+it.size.y])
		var q=Vector3(cell.get_center().x-.1945,.012+floor_height+it.size.y*.5,.1395-cell.get_center().y)
		if i==0:
			origin=q
			tray.transform=Transform3D(undo,undo*(-origin))
		var turn=Basis(Vector3.UP,-PI*.5) if book else Basis.IDENTITY
		parent.get_child(i).transform=Transform3D(undo*turn,undo*(q-origin))

func _clear_optic():
	if is_instance_valid(optic):
		optic.visible=false
		optic.queue_free()
	optic=null

func _clear_action():
	if timer and timer.is_valid(): timer.kill()
	if is_instance_valid(transient):
		transient.visible=false
		transient.queue_free()
	transient=null
	treating=-1

func inspect(parent:Node3D,active:bool):
	_clear_optic()
	for i in range(1,parent.get_child_count()):
		parent.get_child(i).visible=not active
	if active and current and current.kind=="yarn" and owned.size()>1 and owned[1]:
		optic=_clone(1)
		parent.get_parent().add_child(optic)
		optic.basis=Basis(Vector3.BACK,-.48)*Basis(Vector3.RIGHT,PI*.5)
		optic.position=Vector3(.014,-.003,-.138)-optic.basis*Vector3(-.061,.01,0)
		for i in optic.mesh.get_surface_count():
			if optic.mesh.surface_get_material(i).resource_name=="Glass":
				optic.set_surface_override_material(i,loupe)
	_refresh()

func treat(parent:Node3D,wool:bool):
	_clear_action()
	_clear_optic()
	treating=3 if wool else 2
	transient=_clone(treating)
	parent.get_parent().add_child(transient)
	_refresh()
	timer=create_tween()
	if wool:
		transient.position=Vector3(.352,-.48,-.54)
		timer.tween_property(transient,"position:y",-.213,.2).set_trans(Tween.TRANS_SINE)
		timer.parallel().tween_property(transient.get_node("Arms"),"rotation:y",TAU*2.2,1.15).set_trans(Tween.TRANS_SINE)
		timer.tween_property(transient,"position:y",-.5,.1)
	else:
		transient.position=Vector3(.22,-.14,-.236)
		transient.rotation=Vector3(PI*.33,.45,-.77)
		timer.tween_property(transient,"position",Vector3(.074,.024,-.22),.18).set_trans(Tween.TRANS_SINE)
		timer.tween_property(transient,"position:y",-.135,.51).set_trans(Tween.TRANS_SINE)
		timer.tween_property(transient,"position:x",.318,.17)
	timer.tween_callback(_finish_action)

func _finish_action():
	_clear_action()
	_refresh()
func angle(first,gear:Array,n:int):
	if first and n>1 and gear.size()>=5:
		if gear[4] and _dice(first,n): return Vector3(.39,-.07,-.07)
		if gear[0] and n>=3:return Vector3(.26 if first.kind=="die" else .10,-.19,-.079)
	return Vector3(-.15,-.31,-.145)
func inspect_position(item):
	if item.kind=="yarn" and owned.size()>1 and owned[1]:
		# Leave a finger's clearance between the lens and the largest turned hank.
		return Vector3(.025,0,-maxf(.246,.15+item.size.length()*.5))
	if item.kind=="die":return Vector3(0,0,-.062)
	return Vector3(.025,0,-maxf(.062,item.size.y*1.44))
func _process(_delta):
	# Hold the normal focus button to compare bare fibres with the loupe view.
	if is_instance_valid(optic):
		optic.visible=not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
