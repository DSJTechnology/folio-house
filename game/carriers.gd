extends RefCounted
## Temporary, visible staging. No practice, credit or shelving on transfer.
const CAP={"basket":3,"case":21}
const NAMES={"basket":"Knitting basket","case":"Velvet case"}
const KIND={"basket":"yarn","case":"die"}
var stock
var shells={}
var loaded={"basket":[],"case":[]}
var carrying=""
var lid
var opened=true
var saved_pose={}
var reach=BoxShape3D.new()

func setup(s,snap):
	stock=s
	var record=snap.get("containers",{})
	loaded=record.get("loaded",loaded).duplicate(true)
	opened=record.get("opened",true)
	carrying=record.get("carrying","")
	for key in ["basket","case"]:
		var willow=key=="basket"
		var p=Vector3(-1.85,0,6.87) if willow else Vector3(.76,0,6.8)
		var xf=Transform3D(Basis(Vector3.UP,-.22 if willow else .12),p)
		var pose=record.get("poses",{}).get(key,xf)
		saved_pose[key]=pose
		var size=Vector3(.399,.21,.28) if willow else Vector3(.3,.071,.178)
		var hull=s.fit.solid(pose,size,Vector3.UP*size.y*.5,key,0 if key==carrying else 1)
		shells[key]=hull
		var model=preload("res://baskets.gd").new()
		hull.add_child(model)
		model.build(willow)
		if willow:
			s.fit.add_solid_part(hull,Vector3(0,.243,-.06),Vector3(.286,.131,.068))
		else:
			lid=model.lid
			if not opened:lid.rotation.x=0
		arrange(key)
func state():
	return {"loaded":loaded.duplicate(true),"opened":opened,"carrying":carrying,"poses":saved_pose.duplicate(true)}
func arrange(key):
	var h=shells[key]
	var foot=INF
	var centre=Vector3.ZERO
	for j in loaded[key].size():
		var it=stock.items[loaded[key][j]]
		var local=Transform3D.IDENTITY
		if key=="basket":
			var q=Vector3(.068 if not j else -.055,it.size.y*.5+.025,.004 if not j else .036)
			if j>=2:
				q=Vector3(centre.x,foot+it.size.x*.5,centre.z)
				if it.size.y>.16:q.x*=.4
				local.basis=Basis(Vector3.BACK,PI/2)
			elif .025+it.size.y<foot:
				foot=.025+it.size.y
				centre=q
			local.origin=q
		else:
			local.origin=Vector3((j%7-3)*.034,.019+stock.art.die_rest_height(it),(j/7-1)*.037)
		it.xf=h.transform*local
		stock.art.pose(it,it.xf)
func swing():
	opened=not opened
	var t=lid.create_tween()
	t.tween_property(lid,"rotation:x",-1.85 if opened else 0.0,.39).set_trans(Tween.TRANS_SINE)
	stock.fx.play("open" if opened else "close",lid.global_position,-5)
func use(g,key):
	var it=g.held()
	var content=loaded[key]
	if key=="case" and not opened:
		swing()
		return
	if it:
		if it.kind!=KIND[key]:
			g.ui.notify("For wool and skeins" if key=="basket" else "For dice only")
			return
		if content.size()>=CAP[key]:
			g.ui.notify("No space left")
			return
		content.append(stock.hand.pop_front())
		it.place=key
		arrange(key)
		stock.fx.play(it.kind,it.xf.origin)
		g.update_grip()
	elif content.size():g.pick(stock.items[content.back()])
	elif key=="case":swing()
	else:g.ui.notify("E   Store yarn     ·     F   Lift basket")
func lift(g,key):
	if g.held() or g.ladder_y>0:
		g.ui.notify("Stand on the floor with both hands free")
		return
	carrying=key
	shells[key].collision_layer=0
	stock.fx.play("slide",shells[key].position,-5)
func carry(g,dt):
	var offset=Vector3(.215,-.25,-.61) if carrying=="basket" else Vector3(.183,-.155,-.51)
	var end=Transform3D(Basis(Vector3.UP,g.yaw),g.cam.to_global(offset))
	end.origin.y=maxf(g.body.position.y+.038,end.origin.y)
	var h=shells[carrying]
	h.transform=h.transform.interpolate_with(end,1-exp(-dt*23))
	arrange(carrying)
func spot(g):
	var hit=g.cast(2.25,7)
	if not hit or hit.normal.y<.985 or hit.collider.get_meta("tag","")!="" or hit.collider.collision_layer!=1:return null
	var p=hit.position+Vector3.UP*.001
	if Vector2(p.x-g.body.position.x,p.z-g.body.position.z).length()<.48:return null
	var b=Basis(Vector3.UP,g.yaw)
	var size=Vector3(.424,.365,.32) if carrying=="basket" else Vector3(.318,.26,.318)
	var q=PhysicsShapeQueryParameters3D.new()
	q.shape=reach
	reach.size=size
	q.transform=Transform3D(b,p+Vector3.UP*(size.y*.5+.004))
	q.collision_mask=7
	var world=stock.get_world_3d().direct_space_state
	if not world.intersect_shape(q,1).is_empty():return null
	for x in [-1,1]:
		for z in [-1,1]:
			var edge=p+b*Vector3(.42*size.x*x,0,.064*z)
			var r=PhysicsRayQueryParameters3D.create(edge+Vector3.UP*.025,edge-Vector3.UP*.025,1)
			if world.intersect_ray(r).is_empty():return null
	return Transform3D(b,p)
func place(g):
	var xf=spot(g)
	if xf==null:
		g.ui.notify("Look at a clear, flat spot within reach")
		return
	var h=shells[carrying]
	h.transform=xf
	h.collision_layer=1
	saved_pose[carrying]=xf
	arrange(carrying)
	carrying=""
	stock.fx.play("heavy",xf.origin,-4)
func describe(g,data,key):
	var total=loaded[key].size()
	var count="%d / %d"%[total,CAP[key]]
	data.title=NAMES[key]
	data.code=count
	data.hint="F   Lift" if not g.held() else ("Yarn only" if key=="basket" else "Dice only")
	if key=="case":data.hint+="     T   Lid"
	if key=="case" and not opened:data.action=g.key("Use")+"   Open"
	elif g.held():data.action=g.key("Use")+"   Store" if g.held().kind==KIND[key] else "Different material"
	elif total:data.action=g.key("Use")+"   Take "+stock.items[loaded[key].back()].title
	else:data.action="Empty"

