extends Node3D
## Nell's optional six pairs. An independent room-2 snapshot lives alongside
## Stock's data. No shelf IDs, campaign totals, key gates or prior saves change.
## The tools are laid on a surface or in a sleeve. Precise sight-tested
## segment picks keep these millimetre-scale implements off the body layers.
const LENGTHS = [.25,.26,.27,.28,.30,.315]
const GAUGES = [3.,3.5,4.,5.,6.,8.]
const WOODS = ["Steel","Bamboo","Rosewood","Copper","Birch","Ebony"]
const CAPS = ["Garnet","Basil","Damson","Cobalt","Honey","Lagoon"]
const WORK = [
	"Fine cuffs for the harbour pilot",
	"Soft gloves for the gardener",
	"Ribbed stockings for the boatmen",
	"Blue scarves for the reading club",
	"Thick socks for the watchman",
	"Woollen throws for the window seats"]
const BUTTONS = [.00580,.00570,.00590,.00570,.00610,.00586]
const KIT = [
	preload("res://needles/0.res"),preload("res://needles/1.res"),
	preload("res://needles/2.res"),preload("res://needles/3.res"),
	preload("res://needles/4.res"),preload("res://needles/5.res")]
const ROLL = preload("res://needles/roll.res")
const HINTS = [
	"Near edge of the north desk","Under the lip of the green chair",
	"By the fern on the north round table","At the east rack nearest the desk",
	"Left side of the north desk","On the runner by the north loom",
	"At the foot of the east loom","Below the south yarn rack",
	"On the boards by the entrance","Beneath the north desk",
	"By the fringe of the north loom","West aisle near the trolley"]
# Horizontal support location and angle. Flat surfaces are the parquet, the
# flax runner, two desks and a round table. Both cap and tip meet the support.
const START = [
	Vector4(2.026,.7802,-5.35,.21),Vector4(-4.23,0,7.245,-.87),
	Vector4(-2.57,.749,-7.313,-.05),Vector4(5.353,0,-3.77,1.34),
	Vector4(1.86,.7802,-5.779,1.62),Vector4(-.615,.0033,-5.095,.431),
	Vector4(4.914,0,3.283,-1.31),Vector4(4.546,0,7.547,-.163),
	Vector4(-.146,0,6.858,.198),Vector4(2.358,0,-5.32,-.275),
	Vector4(-.695,0,-7.123,.117),Vector4(-4.713,0,4.121,-1.347)]
const DESK := Vector3(2.4,.782,-5.534)
const LANDMARKS = {
	"desk":Vector2(2.4,-5.65), "fern table":Vector2(-2.58,-7.58),
	"north loom":Vector2(-.38,-7.90), "east loom":Vector2(5.77,3.53),
	"chair":Vector2(-4.23,7.6), "entry":Vector2(0,9.42),
	"south rack":Vector2(4.5,8.03), "east rack":Vector2(5.84,.05),
	"runner centre":Vector2(0,-.166)}
const PITCH := .086
const RANGE := 2.25
var g
var held_id := -1
var lodged := 0
var loose := []
var tools: Array[MeshInstance3D] = []
var snaps: Array[MeshInstance3D] = []
var roll: MeshInstance3D
var highlight: StandardMaterial3D
var filed_glint: StandardMaterial3D
var cursor: MeshInstance3D
var focus := false
var landing := {}
var transition := 0.0

func _laid(id: int, flat: Vector4) -> Transform3D:
	var pair := id/2
	var radius: float = GAUGES[pair]*.0005
	var cap: float = BUTTONS[pair]
	var dy:float = (cap-radius)/(LENGTHS[pair]-.05)
	var axial := Vector3(cos(flat.w),dy,sin(flat.w)).normalized()
	var cross := axial.cross(Vector3.UP).normalized()
	var centre:float = flat.y+radius+dy*(LENGTHS[pair]*.5-.016)+.00019
	return Transform3D(Basis(cross,axial,cross.cross(axial)),Vector3(flat.x,centre,flat.z))

func _stored(id: int) -> bool:
	return (lodged & (1<<id))!=0

func _x(pair: int) -> float:
	return (pair-2.5)*PITCH

func _home(id: int) -> Transform3D:
	var pair := id/2
	var x := _x(pair)+(-.014 if id%2==0 else .014)
	return roll.transform.translated_local(Vector3(x,.021+LENGTHS[pair]*.5,.0107))

func pairs() -> int:
	var total := 0
	for k in 6:
		if _stored(k*2) and _stored(k*2+1):total+=1
	return total

func snapshot() -> Dictionary:
	return {"pairs":pairs(),"lodged":lodged,"held":held_id,"loose":loose.duplicate()}

func _metal(tint: Color,gloss: float) -> StandardMaterial3D:
	var m:=StandardMaterial3D.new()
	m.metallic=.4
	m.roughness=gloss
	m.albedo_color=tint
	return m

func _model(geo: Mesh) -> MeshInstance3D:
	var obj:=MeshInstance3D.new()
	obj.mesh=geo
	add_child(obj)
	return obj

func setup(game, record: Dictionary = {}):
	g=game
	held_id=int(record.get("held",-1))
	if held_id<0 or held_id>=12:held_id=-1
	lodged=int(record.get("lodged",0))&4095
	if held_id>=0:lodged&=~(1<<held_id)
	var positions=record.get("loose",[])
	highlight=StandardMaterial3D.new()
	highlight.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	highlight.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	highlight.albedo_color=Color(1,.72,.28,.39)
	filed_glint=highlight.duplicate()
	filed_glint.albedo_color=Color(1,.78,.34,.085)
	roll=_model(ROLL)
	roll.name="NellRoll"
	roll.position=DESK
	roll.rotation.x=-.49
	var bead:=SphereMesh.new()
	bead.radius=.0041
	bead.height=.0082
	bead.radial_segments=12
	bead.rings=6
	bead.material=_metal(Color("f0c36f"),.32)
	for id in 12:
		var p=positions[id] if positions is Array and positions.size()==12 else START[id]
		if not p is Vector4 or not p.is_finite():p=START[id]
		loose.append(p)
		var pin:=_model(KIT[id/2])
		pin.name="Needle%d"%id
		pin.transform=_home(id) if _stored(id) else _laid(id,p)
		tools.append(pin)
		var stud:=_model(bead)
		stud.transform=roll.transform.translated_local(Vector3(_x(id/2)+(-.014 if id%2==0 else .014),.034,.022))
		stud.visible=_stored(id)
		snaps.append(stud)
	# An aiming guide in the seam takes the form of a narrow brass stitch.
	var lip:=BoxMesh.new()
	lip.size=Vector3(.071,.0029,.0034)
	var glint:=_metal(Color("f8dc80"),.21)
	glint.emission_enabled=true
	glint.emission=Color("ffd98d")
	glint.emission_energy_multiplier=.78
	lip.material=glint
	cursor=_model(lip)
	cursor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cursor.visible=false
	if held_id>=0:tools[held_id].global_transform=_pose()

func _line(world,from: Vector3,to: Vector3) -> bool:
	var q=PhysicsRayQueryParameters3D.create(from,to,7)
	var hit=world.intersect_ray(q)
	return hit.is_empty() or hit.position.distance_to(to)<.0014

func aim(hit: Dictionary) -> Dictionary:
	if g.passage or g.examining or g.ladder_y>0 or g.held() or g.moving!="" or g.work_timer>0 or g.stock.caddies.carrying!="":return {}
	var eye: Vector3 = g.cam.global_position
	var d: Vector3 = -g.cam.global_basis.z
	var reach := RANGE
	if hit.has("position"):reach=minf(RANGE,eye.distance_to(hit.position)+.069)
	var world=get_world_3d().direct_space_state
	# Intersect the sloping display roll. Aim at either the cloth label or
	# the actual exposed shaft. A wrong sleeve never accepts a needle.
	var o=roll.to_local(eye)
	var v=roll.global_basis.inverse()*d
	if v.z<-.01:
		var length:float=(.017-o.z)/v.z
		var point=o+length*v
		if length>.02 and length<=reach and absf(point.x)<.29 and point.y>-.003 and point.y<.401:
			if _line(world,eye,eye+length*d):
				var lane:=clampi(floori(point.x/PITCH+3),0,5)
				var id:=2*lane+int(point.x>_x(lane))
				if not _stored(id):id=id^1
				return {"tag":"needle","lane":lane,"id":id if _stored(id) else -1}
	if held_id>=0:return {}
	var best:=INF
	var picked:=-1
	for id in 12:
		if _stored(id) or landing.has(id):continue
		var xf:=tools[id].global_transform
		if eye.distance_squared_to(xf.origin)>5.9:continue
		# Closest point on the finite shaft in the plane normal to the ray.
		var rel:=xf.origin-eye
		var edge:=xf.basis.y
		var axis:=edge-d*edge.dot(d)
		var half:float=LENGTHS[id/2]*.5
		var u:=clampf(-axis.dot(rel)/maxf(axis.length_squared(),.000001),-half,half)
		var delta:=rel+u*edge
		var along:=delta.dot(d)
		if along<=.018 or along>reach:continue
		var miss:=(delta-d*along).length()
		var tolerance:=.063 if g.cfg.assist else .013
		if miss<best and miss<=tolerance and _line(world,eye,eye+delta):
			best=miss
			picked=id
	if picked>=0:return {"tag":"needle","lane":-1,"id":picked}
	return {}

func _gauge(pair:int)->String:
	return str(float(GAUGES[pair])).trim_suffix(".0")+" mm"

func _title(pair:int)->String:
	return WOODS[pair]+" needle"

func _where(id:int)->String:
	if loose[id]==START[id]:return HINTS[id]
	var p:Vector4=loose[id]
	if p.y>.5:return "On the north desk"
	# Nell's note becomes the player's own set-down note. Offsets are
	# measured from fixed landmarks, so the trolley cannot invalidate it.
	var closest:=INF
	var bearing:=Vector2.ZERO
	var marker:=""
	for label in LANDMARKS:
		var delta:Vector2=Vector2(p.x,p.z)-LANDMARKS[label]
		if delta.length()<closest:
			bearing=delta
			marker=label
			closest=delta.length()
	if closest<.45:return "Floor by "+marker
	var cardinal=["N","NE","E","SE","S","SW","W","NW"][posmod(roundi(atan2(bearing.x,-bearing.y)*4./PI),8)]
	return "Floor   ·   %.1f m %s of %s"%[closest,cardinal,marker]

func ticket(data:Dictionary) -> bool:
	if g.passage:return false
	var on_tool:bool=g.target.get("tag","")=="needle" and not g.examining
	if held_id<0 and not on_tool:return false
	var pair:=held_id/2
	var key:String=g.key("Use")+"   "
	data.count="%d / 6   ·   Optional needle pairs"%pairs()
	if held_id>=0:
		data.title=_title(pair)
		data.code=_gauge(pair)
		if g.examining:
			data.details=[CAPS[pair]+" enamel   ·   "+String.num(100*LENGTHS[pair],1).trim_suffix(".0")+" cm",WORK[pair],
				"Mate in the roll" if _stored(held_id^1) else "Mate   ·   "+_where(held_id^1)]
			data.action=g.key("Inspect")+"   Close    ·    Mouse   Turn"
			data.hint="Hold right mouse for the maker’s stamp"
			return true
		data.action=g.key("Inspect")+"   Inspect     "+g.key("Set down")+"   Set down"
		data.hint="Needle roll   ·   Desk at the north windows"
		if on_tool and g.target.lane>=0:
			var lane:int=g.target.lane
			data.hint="Sleeve %d   ·   %s   ·   %s"%[lane+1,WOODS[lane],_gauge(lane)]
			if lane==pair:data.action=key+("Complete pair" if _stored(held_id^1) else "Tuck into sleeve")
			else:data.action="Choose the "+_gauge(pair)+" sleeve"
		return true
	var id:int=g.target.id
	var slot:int=g.target.lane
	if slot<0:
		pair=id/2
		data.title=_title(pair)
		data.code=_gauge(pair)
		data.hint=CAPS[pair]+" enamel   ·   Nell’s needle roll"
		data.action=key+"Pick up"
	else:
		data.title=WOODS[slot]+" sleeve"
		data.code=_gauge(slot)
		if id<0:
			data.hint="Six pairs   ·   Find the "+CAPS[slot].to_lower()+" caps"
			data.action=key+"Check Nell’s note"
		else:
			data.hint=("Matching pair" if _stored(id^1) else "Mate   ·   "+_where(id^1))
			data.action=key+"Take needle"
	return true

func input_event(e) -> bool:
	# The normal input map owns look and walk. Guard only the occupied hand.
	if g.passage:return false
	if e is InputEventKey and e.keycode==KEY_4 and e.pressed and not e.echo and not g.examining:
		if held_id>=0:
			g.ui.notify("Set the needle aside before handling the table")
			return true
		if not g.stock.desk.top and g.skilled(6) and g.moving=="" and g.ladder_y<=0:
			# Needles are precise ray targets, so they do not enter the normal
			# trestle shape query. Give every loose tool clear space for its tip.
			var pose:=Transform3D(Basis(Vector3.UP,g.yaw),g.body.position).translated_local(Vector3(0,0,-1.13))
			for j in 12:
				if _stored(j):continue
				var local:=pose.affine_inverse()*_laid(j,loose[j]).origin
				if absf(local.y)<.2 and absf(local.x)<.76 and absf(local.z)<.43:
					g.ui.notify("Move the needle clear of the table legs")
					return true
	if held_id<0:return false
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and g.examining:
		focus=e.pressed
		return true
	if not (e is InputEventKey and e.pressed and not e.echo):return false
	var k=e.keycode
	if k==g.cfg.binds["Inspect"] or (g.examining and k==KEY_ESCAPE):
		_inspect()
		return true
	if k==g.cfg.binds["Set down"]:
		if g.examining:_inspect()
		else:_lay_down()
		return true
	if k==g.cfg.binds["Use"] or k==g.cfg.binds["Crouch"]:return false
	return k in [KEY_3,KEY_TAB,KEY_F,KEY_B,KEY_G,KEY_H,KEY_L,KEY_T,KEY_V,KEY_X]

func _inspect():
	g.examining=not g.examining
	g.spin=Vector3.ZERO
	g.zoom=false
	focus=false
	g.target={}

func use() -> bool:
	if g.passage:return false
	if held_id>=0 and g.examining:
		_inspect()
		return true
	if g.examining or g.moving!="" or g.work_timer>0 or g.stock.caddies.carrying!="":return false
	g.find_target()
	if g.target.get("tag","")!="needle":
		if held_id<0:return false
		g.ui.notify("Aim at the needle roll   ·   "+g.key("Set down")+"   Set down")
		return true
	var lane:int=g.target.lane
	var id:int=g.target.id
	if held_id>=0:
		if lane!=held_id/2:
			g.ui.notify("Match the gauge   ·   "+_gauge(held_id/2))
			return true
		var old=held_id
		lodged|=1<<old
		held_id=-1
		snaps[old].visible=true
		_land(old,_home(old),true)
		if pairs()==6:
			g.ui.notify("Nell’s roll complete   ·   Six pairs reunited")
		elif _stored(old^1):
			g.ui.notify(WOODS[lane]+" pair reunited   ·   %d / 6"%pairs())
		else:g.ui.notify("One in place   ·   "+_where(old^1))
	elif id>=0:
		if landing.has(id):return true
		if g.held():return false
		held_id=id
		lodged&=~(1<<id)
		snaps[id].visible=false
		tools[id].material_overlay=null
		focus=false
		g.zoom=false
		transition=.23
		if lane<0 and not _stored(id^1):
			g.ui.notify("Nell’s needle roll   ·   Find the desk by the north loom")
	else:
		g.ui.notify(_where(2*lane)+"    /    "+_where(2*lane+1))
	g.target={}
	return true

func _safe(id:int, p:Vector3, angle:float) -> bool:
	var query:=PhysicsShapeQueryParameters3D.new()
	query.collision_mask=7
	var hull:=BoxShape3D.new()
	hull.size=Vector3(LENGTHS[id/2]+.018,.042,.031)
	query.shape=hull
	query.transform=Transform3D(Basis(Vector3.UP,-angle),p+.023*Vector3.UP)
	if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():return false
	if p.y>.70:
		var radius:float=LENGTHS[id/2]*.5+.014
		if absf(p.x-2.4)> .774-radius or absf(p.z+5.65)>.418-radius:return false
		if absf(p.x-2.4)<.30+radius and p.z< -5.49+radius and p.z> -5.77-radius:return false
	else:
		# Keep the tool off the architectural perimeter and underfoot of
		# the player, where a wall or tall chair would cover its entire shaft.
		if absf(p.x)>5.48 or absf(p.z)>8.53:return false
		if p.z>7.7 and absf(p.x)<1.65:return false
		if g.stock.desk.top:
			var under:Vector3=g.stock.desk.top.to_local(p)
			if absf(under.x)<.76 and absf(under.z)<.43:return false
		if Vector2(g.body.position.x-p.x,g.body.position.z-p.z).length()<.32:return false
	for j in 12:
		if j!=id and not _stored(j) and tools[j].position.distance_squared_to(p)<.096:return false
	# The prospective centre must be reachable again from this exact stance.
	# Also reserve sight of it from the small-item assist cone in main.gd.
	var eye:Vector3=g.cam.global_position
	var point:=_laid(id,Vector4(p.x,p.y,p.z,angle)).origin
	var axis:Vector3=point-eye
	var dist:=axis.length()
	if dist>RANGE-.03 or dist<.22:return false
	if absf(axis.y)/dist>.999:return false
	if not _line(get_world_3d().direct_space_state,eye,point):return false
	if g.stock.bodies.size()>0:
		axis/=dist
		for uid in g.stock.bodies:
			var item=g.stock.items[uid]
			if item.kind=="book":continue
			var rel:Vector3=item.xf.origin-eye
			var along:=rel.dot(axis)
			if along>.04 and along<dist+.095 and (rel-axis*along).length_squared()<.015625:return false
	return true

func _lay_down():
	if g.target.get("tag","")=="trestle":
		g.ui.notify("Aim at clear floor or the north desk for needles")
		return
	var eye:Vector3=g.cam.global_position
	var d:Vector3=-g.cam.global_basis.z
	var heading:float=atan2(g.cam.global_basis.x.z,g.cam.global_basis.x.x)
	var options:=[]
	var hit=g.cast(RANGE,7)
	if hit and hit.normal.y>.965 and (hit.position.y<.003 or absf(hit.position.y-.78)<.001):
		options.append(hit.position)
	var forward=Vector3(d.x,0,d.z).normalized()
	for dist in [.64,.89,1.12,.43]:
		for offset in [0.,.47,-.47,.83,-.83]:
			options.append(g.body.position*Vector3(1,0,1)+forward.rotated(Vector3.UP,offset)*dist)
	for v in options:
		var p:Vector3=v
		p.y=.7802 if v.y>.7 else (.0034 if absf(p.x)<1.444 and absf(p.z+.166)<5.608 else 0.)
		if not _safe(held_id,p,heading):continue
		var id:=held_id
		held_id=-1
		loose[id]=Vector4(p.x,p.y,p.z,heading)
		_land(id,_laid(id,loose[id]),false)
		g.target={}
		return
	g.ui.notify("Leave a clear space on the floor")

func _land(id:int,dest:Transform3D,filing:bool):
	if g.cfg.reduced_motion:
		tools[id].transform=dest
		return
	landing[id]={"from":tools[id].transform,"to":dest,"filing":filing,"t":0.}

func _pose() -> Transform3D:
	var optical:float=tan(deg_to_rad(g.cam.fov)*.5)
	var length:float=LENGTHS[held_id/2]
	var basis_:Basis
	var p:Vector3
	if g.examining:
		basis_=Basis.from_euler(g.spin)*Basis(Vector3.BACK,(-.09 if focus else -1.22))
		if focus:
			var dist:=maxf(.051,.043/optical)
			p=Vector3(.097*optical*dist,0,-dist)-basis_.y*(length*.5-.010)
		else:
			var dist:=maxf(length*.765,length*.773/optical)
			p=Vector3(.064*optical*dist,.042*optical*dist,-dist)
	else:
		var dist:=maxf(.243,length*1.077/optical)
		basis_=Basis.from_euler(Vector3(-.31,.11,.665))
		p=Vector3(.633*optical*dist,-.27*optical*dist,-dist)
		if g.zoom:p.y-=.32
		if not g.cfg.reduced_motion:
			p.y+=.0027*sin(g.pulse*8.72)+.00063*sin(g.elapsed*2.33)
	return g.cam.global_transform*Transform3D(basis_,p)

func _process(dt):
	if g==null or g.screen!="play" or not is_instance_valid(g.cam):return
	if held_id>=0:
		var goal:=_pose()
		var pin:=tools[held_id]
		var t:=1.-exp(-dt*(18. if transition>0. else 25.))
		transition=maxf(0.,transition-dt)
		pin.global_transform=goal if g.cfg.reduced_motion else pin.global_transform.interpolate_with(goal,t)
	for id in landing.keys():
		var f=landing[id]
		f.t=minf(1.0,f.t+dt/(.4 if f.filing else .251))
		if f.filing:
			var lift:Transform3D=f.to.translated_local(Vector3(0,.164,.013))
			if f.t<.59:tools[id].transform=f.from.interpolate_with(lift,smoothstep(0.,.59,f.t))
			else:tools[id].transform=lift.interpolate_with(f.to,smoothstep(.59,1.,f.t))
		else:tools[id].transform=f.from.interpolate_with(f.to,smoothstep(.0,1.,f.t))
		if f.t>=1.0:
			tools[id].transform=f.to
			landing.erase(id)
	var on_pin:bool=g.target.get("tag","")=="needle" and not g.examining and not g.passage
	var lane:int=g.target.lane if on_pin else -1
	var id:int=g.target.id if on_pin and held_id<0 else -1
	cursor.visible=lane>=0
	if cursor.visible:cursor.transform=roll.transform.translated_local(Vector3(_x(lane),.113,.0273))
	for k in 12:
		if k==id and not landing.has(k):
			var lit:=filed_glint if lane>=0 else highlight
			if tools[k].material_overlay!=lit:tools[k].material_overlay=lit
		elif tools[k].material_overlay:tools[k].material_overlay=null





