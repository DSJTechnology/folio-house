extends RefCounted
## Conservative assessment of whether an accession can still be picked up.
## Uses the fixed room geometry only. A book under another book is still reachable
## after rummaging. Movable equipment can likewise be wheeled out of the way.
## Run in the main thread once the scene has passed its first physics frame.

const STEP := .25
const STAND := 1.65
const LOW := .605
const REACH := 2.25
const LADDER := .93
const RAD := .225
const DIRS := [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]
var _room := -1
var _stock_id := -1
var _stool_fixed := false
var _world:PhysicsDirectSpaceState3D
var _ray := PhysicsRayQueryParameters3D.new()
var _probe := PhysicsShapeQueryParameters3D.new()
var _point := PhysicsPointQueryParameters3D.new()
var _stand := CapsuleShape3D.new()
var _low := CapsuleShape3D.new()
var _views := {}
var _rings:Array[Vector2i] = []

func survey(stock) -> Array[int]:
	var lost:Array[int]=[]
	if not _prepare(stock):return lost
	for id in stock.bodies:
		if stock.moving.has(id):continue
		var it=stock.items[id]
		var rb=stock.bodies[id]
		if it.place!="loose" or not is_instance_valid(rb):continue
		if not rb.freeze and not rb.sleeping:continue
		var xf:Transform3D=rb.global_transform
		if not _inside(xf.origin):
			lost.append(id)
			continue
		if _can_reach(xf.origin):continue
		# A volume may lean behind an edge but still expose a graspable face.
		# Sample just inside each face, then the corners on box-shaped items.
		var exposed:=false
		for axis in 3:
			var v:Vector3=xf.basis[axis]*(it.size[axis]*.46)
			if _can_reach(xf.origin+v) or _can_reach(xf.origin-v):
				exposed=true
				break
		if not exposed and it.kind=="book":
			for j in 8:
				var side := Vector3(1 if j&1 else -1,1 if j&2 else -1,1 if j&4 else -1)
				if _can_reach(xf*(side*it.size*.46)):
					exposed=true
					break
		if not exposed:lost.append(id)
	return lost

func accessible(stock,point:Vector3) -> bool:
	# For a proposed loose drop, not a book already attached to a fitted shelf.
	return _prepare(stock) and _can_reach(point)

func _inside(p:Vector3) -> bool:
	if not p.is_finite() or p.y < 0. or p.y > 3.2+STAND+REACH:return false
	if absf(p.x)<=6.5 and absf(p.z)<=9.5:return true
	match _room:
		3:return p.x>=6.5 and p.x<=11. and p.z>=-4.12 and p.z<=3.28 and p.y<3.77
		4:return absf(p.x)<=2.35 and p.z>=-13. and p.z<=-9.5 and p.y<3.47
		5:return p.x>=-10.9 and p.x<=-6.5 and p.z>=4.42 and p.z<=8.23 and p.y>=3.2 and p.y<6.37
		6:return absf(p.x)<=2.55 and p.z>=-13. and p.z<=-9.5 and p.y<3.856
	return false

func _prepare(stock) -> bool:
	if not is_instance_valid(stock) or not stock.is_inside_tree():return false
	var identity:int=stock.get_instance_id()
	var stool=stock.fit.stool
	var fixed:bool=is_instance_valid(stool) and absf(stool.rotation.z)<.05
	if identity==_stock_id and _room==stock.room and _stool_fixed==fixed and _views.size()>50:return true
	_views.clear()
	_stock_id=identity
	_room=stock.room
	_stool_fixed=fixed
	_world=stock.get_world_3d().direct_space_state
	var exclude:Array[RID]=[]
	if is_instance_valid(stock.fit.cart):exclude.append(stock.fit.cart.get_rid())
	if is_instance_valid(stool) and not fixed:exclude.append(stool.get_rid())
	for query in [_ray,_probe,_point]:
		query.collision_mask=1
		query.exclude=exclude
	_stand.radius=RAD
	_stand.height=STAND+.11
	_low.radius=RAD
	_low.height=LOW+.11
	if _rings.is_empty():
		for x in range(-10,11):
			for z in range(-10,11):
				var offset:=Vector2i(x,z)
				if offset.length_squared()<100:_rings.append(offset)
		_rings.sort_custom(func(a,b):return a.length_squared()<b.length_squared())
	_route()
	# An empty room survey means the space is not ready. Never return every item
	# on a missing import, an incomplete transition or a physics query failure.
	return _views.size()>50

func _clear(p:Vector3,shape:CapsuleShape3D) -> bool:
	_probe.shape=shape
	_probe.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*(shape.height*.5+.003))
	return _world.intersect_shape(_probe,1).is_empty()

func _route():
	# Flood from the south entrance. Keep each crossing at its own height so
	# a rug beneath a walkway cannot be mistaken for the walkway itself.
	var queue:Array[Vector3]=[Vector3(0,0,7.5)]
	var seen:Dictionary={}
	var first:=0
	while first<queue.size():
		var from:=queue[first]
		first+=1
		for dir in DIRS:
			var p:Vector3=from+Vector3(dir.x,0,dir.y)*STEP
			var key:=Vector3i(roundi(p.x/STEP),int(from.y>1.6),roundi(p.z/STEP))
			if seen.has(key):continue
			_ray.from=p+Vector3.UP*.235
			_ray.to=p-Vector3.UP*.235
			var hit:=_world.intersect_ray(_ray)
			# A vertical probe exactly over a box edge may return its side
			# normal. Sample 4 mm farther along the same step at deck seams.
			if not hit.is_empty() and hit.normal.y<.67:
				var margin:=Vector3(dir.x,0,dir.y)*.004
				_ray.from+=margin
				_ray.to+=margin
				hit=_world.intersect_ray(_ray)
			if hit.is_empty() or hit.normal.y<.67:
				# A cell beside a slope can become accessible one step higher up.
				if from.y<.01 or from.y>3.19:seen[key]=true
				continue
			p.y=hit.position.y
			if hit.normal.y<.995:
				# The foot of a rounded capsule rests a little above a ramp.
				p.y+=RAD*(1./hit.normal.y-1.)
			elif absf(p.y)>.003 and absf(p.y-3.2)>.003:
				continue
			key.y=int(p.y>1.6)
			if seen.has(key):continue
			seen[key]=true
			var upright:=_clear(p,_stand)
			if not upright and not _clear(p,_low):
				# At either end of the ramp a vertical ray can hit the flat deck
				# while the front of the round foot has already met the nosing.
				for lift in [.036,.071,.106]:
					if _clear(p+Vector3.UP*lift,_stand):
						p.y+=lift
						upright=true
						break
				if not upright:continue
			var cell:=Vector2i(key.x,key.z)
			if not _views.has(cell):_views[cell]=[]
			var views:Array=_views[cell]
			views.append(p+Vector3.UP*LOW)
			if upright:views.append(p+Vector3.UP*STAND)
			queue.append(p)
	# The player can roll the ladder along the entire west run.
	for j in 40:
		var p:=Vector3(-4.97,LADDER,-5.98+j*STEP)
		var cell:=Vector2i(roundi(p.x/STEP),roundi(p.z/STEP))
		if _views.has(cell) and _clear(p,_stand):_views[cell].append(p+Vector3.UP*STAND)

func _can_reach(p:Vector3) -> bool:
	if not _inside(p):return false
	_point.position=p
	if not _world.intersect_point(_point,1).is_empty():return false
	var key:=Vector2i(roundi(p.x/STEP),roundi(p.z/STEP))
	for offset in _rings:
		var cell:=key+offset
		if not _views.has(cell):continue
		for view in _views[cell]:
			var delta:Vector3=p-view
			if delta.length_squared()>REACH*REACH:continue
			# Match the pitch limits of the first-person camera.
			var lateral:=delta.x*delta.x+delta.z*delta.z
			if lateral<delta.y*delta.y*(.00371 if delta.y>0. else .00083):continue
			_ray.from=view
			_ray.to=p
			if _world.intersect_ray(_ray).is_empty():return true
	return false
