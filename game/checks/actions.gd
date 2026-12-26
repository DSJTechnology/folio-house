extends "base.gd"
## End-to-end keyboard and mouse exercise. Position shortcuts only move the
## player. All changes to the collection happen in response to game inputs.
var g
var s
var world
var start
var total=0
var errors=[]
var raw_keys=0
var raw_looks=0
var meters=0.
var probe=PhysicsShapeQueryParameters3D.new()
var shins=PhysicsShapeQueryParameters3D.new()
var stats={}
var rings=[]

var pose_total=0
var max_range=0.
var limits=[1608,1842,414,492,1362,1686,972,1608]

func _initialize():
	call_deferred("run")

func stamp():
	return "%.3fs"%((Time.get_ticks_msec()-start)*.001)

func error(note):
	errors.append(note)
	print(stamp()," ERROR room ",g.room, " @ ",s.done," ",note," | target ",g.target," | screen ",g.screen)
	return false

func press(k,down,u=0):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.unicode=u
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	if down:raw_keys+=1

func tap(k,u=0):
	press(k,true,u)
	press(k,false)

func aim(point):
	var d=(point-g.cam.global_position).normalized()
	var dx=wrapf(g.yaw-atan2(-d.x,-d.z),-PI,PI)
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(dx,g.pitch-asin(d.y))/(g.cfg.sensitivity*.00205)
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	raw_looks+=1

func pose(p):
	g.body.position=p
	g.body.velocity=Vector3.ZERO
	pose_total+=1

func frames(n):
	for i in n:await process_frame

func space(p):
	# Check the body against solid fixtures and the game's shin-to-shoulder
	# clearance against tall stacks. Low books can be stepped over.
	probe.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*g.shape.position.y)
	if not world.intersect_shape(probe,1).is_empty():return false
	shins.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*(.278+shins.shape.height*.5))
	if not world.intersect_shape(shins,1).is_empty():return false
	var floor_cast=PhysicsRayQueryParameters3D.create(p+Vector3.UP*.01,p-Vector3.UP*.09,1)
	return not world.intersect_ray(floor_cast).is_empty()

func walk(dest):
	var from=g.body.position
	aim(Vector3(dest.x,g.cam.global_position.y,dest.y))
	press(KEY_W,true)
	for step in 320:
		if Vector2(g.body.position.x,g.body.position.z).distance_to(dest)<.14:break
		await process_frame
	press(KEY_W,false)
	await frames(12)
	var reached=g.body.position
	meters+=reached.distance_to(from)
	if Vector2(reached.x,reached.z).distance_to(dest)>.23:
		return error("walk failed from %s to %s reached %s"%[from,dest,reached])
	return true

func stairs():
	var backwards=(g.room==1)
	pose(Vector3(4.425,.012,-2.2 if backwards else 4.8))
	await frames(4)
	var p=Vector2(4.425,4.64 if backwards else -2.1)
	if not await walk(p):return false
	if absf(g.body.position.y-3.2)>.05:return error("wrong stair height "+str(g.body.position))
	print(stamp()," STAIRS room ",g.room," reached ",g.body.position)
	stats.stairs=1
	return true

func park_ladder():
	var rail=s.fit.ladder
	# Check a drawer blocked by the original ladder before rolling it away.
	var obstructed=null
	for row in s.rows:
		if row.kind=="die" and g.rail_crosses(row,rail.position.z):
			obstructed=row
			break
	if obstructed:
		if not shelf_aim(obstructed,.47):return error("cannot aim beside ladder")
		tap(KEY_E)
		if obstructed.open or not g.ui.note.begins_with("Roll the ladder"):return error("drawer should be locked")
		print(stamp()," INTERLOCK ",obstructed.code," correctly blocked")
		stats.interlock=1
	pose(Vector3(-4.59,.02,rail.position.z+.41))
	aim(rail.position+Vector3(.34,1.1,0))
	await frames(3)
	tap(KEY_F)
	if g.moving!="ladder":return error("ladder handle")
	aim(g.cam.global_position+Vector3.FORWARD)
	var south=s.rows[42].kind=="die"
	var direction=KEY_S if south else KEY_W
	press(direction,true)
	for i in 365:
		if (south and rail.position.z>3.15) or (not south and rail.position.z< -5.86):break
		await process_frame
	press(direction,false)
	tap(KEY_E)
	await frames(12)
	if (south and rail.position.z<3.0) or (not south and rail.position.z> -5.7) or g.moving!="":return error("ladder parked "+str(rail.position))
	stats.rail=snappedf(rail.position.z,.001)
	return true

func shelf_aim(row,x=0.):
	var y=3.2 if row.frame.origin.y>3 else 0.
	for offset in [x,.38,-.38,.5,-.5]:
		for reach in [1.18,.86,1.47]:
			var p=row.frame*Vector3(offset,y+.018-row.frame.origin.y,reach)
			if not space(p):
				continue
			pose(p)
			aim(row.frame*Vector3(offset,.14,.22))
			var hit=g.cast(2.25,7)
			if hit and hit.collider.get_meta("bay",-1)==row.bay:
				var ix=clampi(floori((hit.collider.to_local(hit.position).y-.116)/s.fit.PITCH),0,5)
				if ix+6*row.bay==s.rows.find(row):return true
	return false

func find_exposed(it,thorough):
	var target=s.bodies[it.id].position
	var count=rings.size() if thorough else 12
	for i in count:
		var p=Vector3(target.x,.018,target.z)+rings[i]
		var eye=p+Vector3.UP*g.cam.position.y
		var d=eye.distance_to(target)
		if d>2.228 or d<.10:continue
		var ray=PhysicsRayQueryParameters3D.create(eye,target,7)
		var hit=world.intersect_ray(ray)
		if not hit or hit.collider.get_meta("item",-1)!=it.id or not space(p):continue
		pose(p)
		aim(target)
		# Confirm visibility again after applying the actual mouse motion.
		hit=g.cast(2.25,7)
		if not hit or hit.collider.get_meta("item",-1)!=it.id:continue
		max_range=maxf(max_range,d)
		return true
	return false

func mend(it):
	var b=s.fit.bench.transform
	pose(b*Vector3(.1,.015,1.17))
	aim(b*Vector3(0,.803,.12))
	tap(KEY_E)
	if g.work_id!=it.id or not g.bench_action:return error("bench "+str(it.id))
	for frame in 110:
		if g.work_id<0:break
		await process_frame
	if it.damaged or not it.get("repaired",false):return error("repair "+str(it.id))
	stats["repair_"+it.kind]+=1
	return true

func buy(index):
	var funds=g.cash
	tap(KEY_J)
	await frames(2)
	for direction in 3:
		tap(KEY_RIGHT)
		await frames(2)
	for i in index:tap(KEY_DOWN)
	await frames(2)
	tap(KEY_ENTER)
	tap(KEY_ENTER)
	await frames(2)
	tap(KEY_J)
	if g.screen!="play" or not g.gear[index] or funds-g.cash!=g.TOOLS[index][2]:
		return error("purchase failed "+g.TOOLS[index][0])
	print(stamp()," EQUIPMENT ",g.TOOLS[index][0]," funds ",funds," -> ",g.cash," capacity ",g.capacity())
	return true

func side_project():
	if g.room==0:
		pose(s.fit.stool.position+Vector3(.13,-.17,-.85))
		aim(s.fit.stool.transform*Vector3(0,.228,0))
		tap(KEY_E)
		if not g.checks[g.room]:return error("stool")
	if g.room==2 or g.room==7:
		var row=s.rows[6] if g.room==2 else s.rows.back()
		if not shelf_aim(row):return error("label target")
		await frames(2)
		tap(KEY_L)
		if g.screen!="label":return error("label command")
		for c in "Port":tap(c.to_upper().unicode_at(0),c.unicode_at(0))
		tap(KEY_ENTER)
		if row.nick!="Port" or not g.checks[g.room]:return error("label entry "+row.nick)
	return true

func use_cart(it):
	var t=s.fit.cart.transform
	pose(t*Vector3(-.25,.019,.99))
	aim(t*Vector3(.11,.87,0))
	tap(KEY_E)
	if s.cart!=[it.id] or it.place!="cart":return error("store on trolley")
	tap(KEY_E)
	if not s.cart.is_empty() or s.hand!=[it.id]:return error("retrieve from trolley")
	stats.trolley+=1
	return true

func selection():
	# Retake two volumes at their physical spine positions. Change selection
	# twice, then return both. Neither may award extra credits.
	var row=s.rows.front()
	var ids=row.items.slice(2,4)
	var before=s.done
	for id in ids:
		var it=s.items[id]
		var x=(row.frame.affine_inverse()*it.xf.origin).x
		if not shelf_aim(row,x):return error("retake target")
		await frames(2)
		tap(KEY_F)
		if s.hand[0]!=id:return error("wrong spine selected")
		await frames(14)
	if s.done!=before-2:return error("retake count")
	tap(KEY_TAB)
	if s.hand.front()!=ids.front():return error("cycle selection")
	tap(KEY_TAB)
	if s.hand.front()!=ids.back():return error("cycle back")
	tap(KEY_B)
	if not s.hand.is_empty() or s.done!=before or g.restored!=total:
		return error("refile credit or batch")
	stats.refiles=2
	return true

func stop_audio():
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_process(false)
	for p in g.sound.get_children():
		p.stop()
		p.queue_free()
	await frames(3)
	# In headless fixed-FPS mode a second of simulation can pass before
	# the real-time audio thread has had time to release the last voices.
	OS.delay_msec(235)
	await frames(3)

func place(it):
	var n=s.done
	var row=s.rows[it.slot]
	tap(KEY_E)
	if s.hand!=[it.id] or it.place!="hand" or s.bodies.has(it.id):
		return error("pickup "+str(it.id)+" got "+str(s.hand))
	if n==0:
		tap(KEY_R)
		if not g.examining:return error("inspection")
		tap(KEY_R)
		var other=s.rows[1 if it.slot==0 else 0]
		if not shelf_aim(other):return error("wrong-row test aim "+other.code)
		tap(KEY_E)
		if s.done!=n or s.hand!=[it.id]:return error("wrong row accepted")
		stats.wrong=1
	if g.room==5 and it.kind=="book" and stats.trolley<8:
		if not use_cart(it):return false
	if it.damaged:
		if not shelf_aim(row):return error("damaged shelf aim")
		tap(KEY_E)
		if s.hand!=[it.id] or s.done!=n:return error("untreated accepted")
		if not await mend(it):return false
	if not shelf_aim(row):return error("target "+row.code+" blocked")
	if it.kind=="die":
		if row.open:return error("unexpected open drawer "+row.code)
		tap(KEY_E)
		if not row.open or s.hand!=[it.id] or s.done!=n:
			return error("drawer open "+row.code+" "+g.ui.note)
		stats.opened+=1
	var before=g.unlocked
	tap(KEY_E)
	if s.done!=n+1 or g.restored!=total+1 or not s.hand.is_empty() or it.place!="shelf" or not it.credited or not row.items.has(it.id):
		return error("filing "+str(it.id)+" at "+row.code+" "+g.ui.note)
	total+=1
	stats[it.kind]+=1
	if row.frame.origin.y>3:stats.gallery+=1
	if before!=g.unlocked:
		if not g.marks()[0] or g.unlocked!=g.room+1:return error("early key")
		stats.key_at=s.done
		print(stamp()," KEY ",g.room," -> ",g.unlocked," at ",n+1," marks ",g.marks()," stats ",stats)
	if it.kind=="die":
		tap(KEY_F)
		if row.open:return error("cannot close "+row.code)
	if g.room==0 and total==1:
		if not await buy(0):return false
		if g.capacity()!=6:return error("tray capacity")
	if g.room==0 and total==455:
		for tool in range(1,8):
			if not await buy(tool):return false
	if s.done%250==0:print(stamp()," room ",g.room," ",s.done,"/",s.items.size()," total ",total)
	return true

func order():
	if not g.skilled(5):return error("missing collection care")
	var row=s.rows.front()
	if not shelf_aim(row):return error("order aim")
	await frames(2)
	var wanted=3 if g.room==4 else 1
	for j in wanted:tap(KEY_T)
	if row.mode!=wanted:return error("order mode "+str(row.mode))
	var prev=null
	for id in row.items:
		var value=s.rank_key(s.items[id],wanted)
		if prev!=null and value<prev:return error("order mismatch")
		prev=value
	stats.ordered=row.code+" "+g.arrangement_name(row)
	return true

func room_test():
	stats={"book":0,"yarn":0,"die":0,"repair_book":0,"repair_yarn":0,"opened":0,"gallery":0,"interlock":0,"stairs":0,"key_at":0,"wrong":0,"trolley":0,"refiles":0}
	var room_start=Time.get_ticks_msec()
	s=g.stock
	world=g.get_world_3d().direct_space_state
	probe.shape=g.shape.shape
	shins.shape=g.stride.shape
	await frames(4)
	print(stamp()," ENTER ",g.room," ",g.Deeds.NAMES[g.room]," total ",s.items.size())
	if s.items.size()!=limits[g.room] or s.done!=0:return error("opening count")
	if not await side_project():return false
	if not await park_ladder():return false
	if g.room in [0,1,5,7] and not await stairs():return false
	var pending=s.items.duplicate()
	var rounds=0
	while pending.size():
		rounds+=1
		pending.sort_custom(func(a,b):return a.xf.origin.y>b.xf.origin.y)
		var left=[]
		for it in pending:
			if not find_exposed(it,rounds>1):
				left.append(it)
				continue
			if not await place(it):return false
			await process_frame
		print(stamp()," PASS ",rounds," room ",g.room," remaining ",left.size())
		if left.size()==pending.size() and rounds>2:
			if not g.lowered:
				tap(KEY_C)
				await frames(21)
			else:
				for it in left.slice(0,12):print("STUCK ",it.id," ",it.kind," ",it.xf.origin)
				return error("no visible route for "+str(left.size()))
		pending=left
		if pending.size():await frames(36)
	if g.lowered:
		tap(KEY_C)
		await frames(21)
	if g.room!=7:
		await frames(21)
		if not await selection():return false
	if not await order():return false
	if not g.checks[g.room]:return error("side project")
	stats.side=g.checks[g.room]
	await frames(34)  # .49 s placement + four frames at 60 Hz
	for row in s.rows:
		if row.items.size()!=row.capacity or row.open:return error("incomplete "+row.code)
	if not s.hand.is_empty() or not s.bodies.is_empty() or s.done!=limits[g.room] or not s.flying.is_empty():return error("inventory")
	if g.room!=7 and stats.key_at==0:return error("no next key")
	stats.seconds=snappedf((Time.get_ticks_msec()-room_start)*.001,.001)
	stats.total=s.done
	stats.room=g.room
	stats.recovered=s.recovered
	stats.replies=g.Postbox.docket(g).replies
	if stats.replies!=(g.room+1)*3:return error("post not answered")
	print(stamp()," COMPLETE ",JSON.stringify(stats))
	return true

func run():
	start=Time.get_ticks_msec()
	for r in [.43,.84,1.21,.23,1.42,.66,1.72,1.94,.14]:
		for j in 6 if r in [.43,.84] else 16:
			rings.append(Vector3.BACK.rotated(Vector3.UP,TAU*j/(6 if r in [.43,.84] else 16))*r)
	probe.collision_mask=5
	shins.collision_mask=2
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id="actions"
	root.add_child(g)
	g.start_profile(0,"new")
	g.sound.adjust(g.cfg.merged({"volume":0.0},true))
	for room in 8:
		if room!=g.room:
			error("travel")
			break
		if not await room_test():break
		if g.room<7:
			tap(KEY_F5)
			tap(KEY_J)
			await frames(3)
			tap(KEY_DOWN)
			tap(KEY_ENTER)
	if errors.is_empty():
		await frames(62)
		if g.screen!="ending" or not g.won or not g.free_available or total!=9984:error("ending")
		else:
			print(stamp()," ENDING ",g.counts," unique ",g.restored)
			g.start_profile(0,"load")
			await frames(4)
			if g.Postbox.docket(g).replies!=24:error("missing saved letters")
			if not g.won or g.counts!=limits or g.restored!=total or g.stock.done!=limits.back() or g.checks.count(true)!=8 or g.gear.count(true)!=8:error("reload")
			else:print(stamp()," RELOAD ",g.counts," unique ",g.restored," side projects ",g.checks.count(true)," equipment ",g.gear.count(true)," practice ",g.xp)
	print(stamp()," RESULT placements ",total," failed ",errors.size()," frames ",Engine.get_physics_frames()," keys ",raw_keys," mouse ",raw_looks," poses ",pose_total," furthest pickup ",max_range," stair travel ",meters)
	await stop_audio()
	g.close_game()



