extends SceneTree
## Free-play starting poses. Run with --headless --fixed-fps 60 --path game
## --script ../tools/free_layouts.gd -- 0 1 2 3 4 5 6 7
## Room indices are optional. Use "verify" before the indices to check the
## serialized poses in the production collision scene without rewriting them.
const House = preload("res://house.gd")
const Stock = preload("res://stock.gd")
const Survey = preload("res://salvage.gd")
const OFFSETS = [
	Vector3(0,1.38,.32),Vector3(.51,1.44,.31),Vector3(-.41,.71,-.61),
	Vector3(.71,.73,.27),Vector3(0,.72,-.84),Vector3(0,.78,.76),
	Vector3(-.86,.78,0),Vector3(.17,1.65,-.77),Vector3(-.48,1.52,.15)]
const SPEED = .025
const ANGULAR = .4
const LIMIT = 3060
const TRIES = 12
# Start with the accepted seeds from the packaged build. Retry failed
# settlements from fresh positive seeds without touching other variants.
const SALTS=[
	[11137,12171,13103],[21120,22103,23188],[31603,32603,33603],[41103,42103,43103],
	[51103,52103,53120],[61103,62120,63137],[71103,72103,73103],[81103,82103,83120]]
var started := 0
var failures := 0
var accepted := 0
var inspected := 0
var highest := 0.0
var verifying := false

func _initialize():
	call_deferred("run")

func read_poses(path):
	var source := FileAccess.open(path,FileAccess.READ)
	if not source:return []
	var poses = source.get_var()
	source.close()
	return poses if poses is Array else []

func run():
	started = Time.get_ticks_msec()
	var args = Array(OS.get_cmdline_user_args())
	if args.size() and args[0]=="verify":
		verifying = true
		args.pop_front()
	if args.is_empty():args=range(8)
	for arg in args:
		var room := int(arg)
		assert(room>=0 and room<8)
		var references := [read_poses("res://layout/room%d.pile"%room)]
		for serial in range(1,4):
			var path := "res://layout/room%d_v%d.pile"%[room,serial]
			var valid := false
			for attempt in (1 if verifying else TRIES):
				var salt := int(SALTS[room][serial-1])+attempt*17
				var poses = await bake(room,serial,salt,references,path)
				if poses.size():
					references.append(poses)
					accepted+=1
					valid=true
					break
			if not valid:
				failures+=1
				push_error("Variant failed all attempts: "+path)
	print("SUMMARY ",("VERIFY" if verifying else "BAKE")," passed=",accepted," failed=",failures," items=",inspected," max_speed_mps=%.6f wall_seconds=%.2f"%[highest,(Time.get_ticks_msec()-started)*.001])
	quit(0 if failures==0 else 1)

func rates(s):
	var top:=Vector2.ZERO
	for id in s.moving:
		var b=s.bodies[id]
		if not b.freeze and not b.sleeping:
			top.x=maxf(top.x,b.linear_velocity.length())
			top.y=maxf(top.y,b.angular_velocity.length())
	return top

func bake(room,serial,salt,references,path):
	var start:=Time.get_ticks_msec()
	var scene=Node3D.new()
	root.add_child(scene)
	var house=House.new()
	house.build(scene,room)
	var s=Stock.new()
	scene.add_child(s)
	var steps:=0
	var moving_at_start:=0
	var damped:=0
	if verifying:
		var saved=read_poses(path)
		if saved.size()!=Stock.total(room):
			scene.free()
			return []
		# Exercise the production path including swaps among identically
		# shaped objects. Each saved transform must survive exactly once.
		while 1+posmod(hash("%s/%s"%[salt,room]),3)!=serial:salt+=1
		s.setup(house,room,null,{},salt)
		moving_at_start=s.moving.size()
		var locations:={}
		for pose in saved:locations[pose]=locations.get(pose,0)+1
		for it in s.items:locations[it.xf]=locations.get(it.xf,0)-1
		if not s.settled or moving_at_start!=0 or locations.values().any(func(n):return n!=0):
			push_error("Live free play failed to adopt the stored poses from "+path)
			scene.free()
			return []
		await physics_frame
		await physics_frame
	else:
		s.baking=true
		s.setup(house,room,null,{},salt)
		moving_at_start=s.moving.size()
		var quiet:=0
		for j in LIMIT:
			await physics_frame
			steps=j+1
			# The high-density Dye Loft has a few persistent slow rolls. Add
			# rolling resistance to those yarn bodies after 20 simulated seconds.
			# This only affects the bake and still uses Jolt contacts.
			if steps==1200 and room==2:
				for id in s.moving:
					var body=s.bodies[id]
					if s.items[id].kind=="yarn" and body.linear_velocity.length()<.19:
						body.angular_damp=17.0
						body.linear_damp=4.0
						damped+=1
			if steps<480:continue
			if s.moving.is_empty():break
			if steps<960 or steps%15!=0:continue
			var speed=rates(s)
			quiet = quiet+1 if speed.x<SPEED and speed.y<ANGULAR else 0
			if quiet>=5:break
	var poses:=[]
	var kinds={"book":0,"yarn":0,"die":0}
	var rejected:=[]
	var top:=Vector2.ZERO
	var world=scene.get_world_3d().direct_space_state
	var ray:=PhysicsRayQueryParameters3D.new()
	ray.collision_mask=1
	for it in s.items:
		var b=s.bodies[it.id]
		var p:Vector3=b.position
		poses.append(b.transform)
		kinds[it.kind]+=1
		if not p.is_finite() or not b.basis.is_finite() or p.y<0 or absf(b.basis.determinant()-1.0)>.001:
			rejected.append("invalid %s %d"%[it.kind,it.id])
		if not b.freeze and not b.sleeping:
			top.x=maxf(top.x,b.linear_velocity.length())
			top.y=maxf(top.y,b.angular_velocity.length())
		# Same world-layer sight lines as journey.gd. Neighbours may need
		# moving first, but a permanent wall cannot cover every approach.
		ray.to=p
		var seen:=false
		for v in OFFSETS:
			ray.from=Vector3(p.x+v.x,v.y,p.z+v.z)
			if world.intersect_ray(ray).is_empty():
				seen=true
				break
		if not seen:rejected.append("obscured %s %d %s"%[it.kind,it.id,p])
	var route=Survey.new()
	if not route.accessible(s,Vector3(0,.023,1)):rejected.append("approach grid invalid")
	# The live survey skips moving objects. Verify every last one as it
	# will be loaded, at rest, before accepting any pose in this variant.
	s.installed=false
	for id in s.moving:
		s.bodies[id].freeze=true
	s.moving.clear()
	var lost=route.survey(s)
	if lost.size():rejected.append("unreachable "+str(lost.slice(0,12)))
	for row in s.rows:
		var seen:=false
		for dx in [0.0,.43,-.43]:
			ray.from=row.frame*Vector3(dx,1.65-fmod(row.frame.origin.y,3.2),1.35)
			if row.frame.origin.y>3.:ray.from.y=4.85
			ray.to=row.frame*Vector3(dx,.14,.20)
			var hit=world.intersect_ray(ray)
			if hit and hit.collider.get_meta("bay",-1)==row.bay:
				seen=true
				break
		if not seen:rejected.append("row "+row.code)
	if top.x>=SPEED or top.y>=ANGULAR:
		rejected.append("velocity")
		for id in s.bodies:
			var b=s.bodies[id]
			if b.linear_velocity.length()>=SPEED or b.angular_velocity.length()>=ANGULAR:
				rejected.append("active %s %d %s"%[s.items[id].kind,id,b.position])
				break
	var changed:=poses.size()
	for reference in references:
		if reference.size()!=poses.size():
			rejected.append("reference length")
			continue
		var different:=0
		for id in poses.size():
			if poses[id].origin.distance_squared_to(reference[id].origin)>.01:different+=1
		changed=mini(changed,different)
	if changed<poses.size()*.67:rejected.append("similar to prior layout")
	if rejected.is_empty() and not verifying:
		var out=FileAccess.open(path,FileAccess.WRITE)
		if out:
			out.store_var(poses)
			out.close()
			if read_poses(path)!=poses:rejected.append("readback mismatch")
		else:rejected.append("write failed")
	var ok:=rejected.is_empty()
	var label:="VERIFY" if verifying else ("BAKE" if ok else "RETRY")
	print(label," room=",room," variant=",serial," salt=",salt,
		" frames=",steps," initial_active=",moving_at_start," book=",kinds.book," yarn=",kinds.yarn,
		" die=",kinds.die," rows=",s.rows.size()," changed=",changed," recovered=",s.recovered," damped=",damped,
		" max_mps=%.6f max_rad_s=%.5f seconds=%.2f "%[top.x,top.y,(Time.get_ticks_msec()-start)*.001],
		("PASS" if ok else str(rejected.slice(0,8))))
	if ok:
		inspected+=poses.size()
		highest=maxf(highest,top.x)
	scene.queue_free()
	await process_frame
	await process_frame
	return poses if ok else []

