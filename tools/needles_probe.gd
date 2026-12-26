extends SceneTree
## Godot --path game --script ../tools/needles_probe.gd
## Read-only room exercise. Launch with --headless --fixed-fps 60 for the
## ray checks only, or append -- proofs for the rendered detail study.
const Roll=preload("res://needles.gd")
var g
var n
var output=""
var capture=false
var failures=[]
var phases=0
var views=[]
func _initialize():
	call_deferred("run")

func check(ok,note):
	phases+=1
	if not ok:
		failures.append(note)
		print("PROBLEM ",note)

func wait_frames(frames=15):
	for i in frames:await process_frame

func photo(name):
	if not capture:return
	await create_timer(.44).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output+"/"+name+".png")

func pose(eye:Vector3,look:Vector3):
	g.body.position=Vector3(eye.x,.001,eye.z)
	g.body.velocity=Vector3.ZERO
	g.lowered=eye.y<1.
	g.cam.position=Vector3(0,eye.y,0)
	var d=(look-eye).normalized()
	g.pitch=asin(d.y)
	g.yaw=atan2(-d.x,-d.z)
	g.body.rotation.y=g.yaw
	g.cam.rotation.x=g.pitch
	g.find_target()
	g.hud()

func room_setup(k):
	g.load_room(2,{})
	n=g.needles
	await physics_frame
	await physics_frame

func aligned(id,assist):
	var probe=PhysicsShapeQueryParameters3D.new()
	var cap=CapsuleShape3D.new()
	probe.shape=cap
	cap.radius=.225
	probe.collision_mask=5
	var world=g.get_world_3d().direct_space_state
	var pin=n.tools[id]
	var clear=0
	var hit=0
	var poses=[]
	var cfg=g.cfg.assist
	g.cfg.assist=assist
	for height in [1.65,.605]:
		cap.height=height+.11
		if height<.7 and pin.position.y>.6:continue
		for j in 16:
			var a=j*TAU/16
			var radius=.685 if pin.position.y>.65 else .77
			var eye=Vector3(pin.position.x+sin(a)*radius,height,pin.position.z+cos(a)*radius)
			probe.transform=Transform3D(Basis.IDENTITY,Vector3(eye.x,cap.height*.5+.006,eye.z))
			if not world.intersect_shape(probe,1).is_empty():continue
			clear+=1
			pose(eye,pin.position)
			if g.target.get("tag","")=="needle" and g.target.get("id")==id:
				hit+=1
				poses.append(eye)
	g.cfg.assist=cfg
	check(hit>0,"Reach needle "+str(id))
	print(id," centre visible from ",hit,"/",clear," clear poses, assist ",assist," | ",poses[0] if hit else "MISSING")
	return poses

func select_lane(lane):
	var p=n.roll.transform*Vector3(n._x(lane),.092,.024)
	pose(Vector3(2.4,1.65,-4.804),p)
	check(g.target.get("lane",-1)==lane,"Select sleeve "+str(lane)+" actual "+str(g.target))

func use():
	g.use()

func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=true
	g._input(e)
func focus(value):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_RIGHT
	e.pressed=value
	g._input(e)

func run():
	output=ProjectSettings.globalize_path("res://../review/needles")
	DirAccess.make_dir_recursive_absolute(output)
	capture="proofs" in OS.get_cmdline_user_args()
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id="needle_proof"
	root.add_child(g)
	g.sound.adjust(g.cfg.merged({"volume":0.0},true))
	for k in (1 if capture else 4):
		if k>0:
			g.salt=20000*k
			while 1+posmod(hash("%s/2"%g.salt),3)!=k:g.salt+=1
		await room_setup(k)
		print("Dye Loft variant ",k)
		views.clear()
		for i in 12:
			aligned(i,false)
			views.append(aligned(i,true))
		if not capture:
			drop_grid(k)
			desk_interference()
		if not failures.is_empty():continue
		await exercise(k)
	print("CHECKS ",phases," failures ",failures)
	g.sound.set_process(false)
	for s in g.sound.get_children():s.stop()
	await wait_frames(3)
	if not capture:OS.delay_msec(250)
	await wait_frames(3)
	quit(1 if failures else 0)

func exercise(k):
	g.cfg.reduced_motion=not capture
	g.zoom=false
	pose(Vector3(-.8,1.65,7.704),n.tools[8].position)
	await photo("entrance")
	pose(Vector3(-3.91,.605,6.52),n.tools[1].position)
	await photo("chair")
	pose(Vector3(2.4,1.65,-4.806),n.roll.transform*Vector3(0,.166,.02))
	await photo("start")
	g.zoom=true
	await photo("empty")
	g.zoom=false
	select_lane(2)
	use()
	check(n.pairs()==0 and n.held_id<0,"No tool from empty sleeve")
	for id in [8,0,1,2,3,4,5,6,7,9,10,11]:
		var pin=n.tools[id]
		pose(views[id][0],pin.position)
		if id==8:await photo("aim")
		if id==0:await photo("desk")
		use()
		check(n.held_id==id,"Pick "+str(id)+" target "+str(g.target))
		if n.held_id!=id:return
		if id in [8,0,7,11]:
			pose(Vector3(1.181,1.65,-2.451),Vector3(2.4,.983,-5.6))
			if id==8:await photo("carry")
			key(g.cfg.binds["Inspect"])
			check(g.examining,"Examine "+str(id))
			if id==8:await photo("inspect")
			focus(true)
			await photo("cap%d"%id)
			focus(false)
			key(g.cfg.binds["Inspect"])
			check(not g.examining,"Close inspection")
		if id==8:
			pose(Vector3(-.81,1.65,7.66),Vector3(0,0,7.235))
			key(g.cfg.binds["Set down"])
			await wait_frames(3 if not capture else 1)
			await photo("laid")
			check(n.held_id==-1,"Set down")
			pose(Vector3(-.81,1.65,7.66),pin.position)
			use()
			check(n.held_id==id,"Pick after laydown")
		select_lane((id/2+2)%6)
		use()
		check(n.held_id==id,"Refuse wrong gauge")
		select_lane(id/2)
		use()
		check(n.held_id==-1 and n._stored(id),"Sleeve "+str(id))
		if id==1:
			await photo("first")
			var data=n.snapshot()
			var original=n
			g.scene.remove_child(original)
			n=Roll.new()
			g.scene.add_child(n)
			n.setup(g,data)
			g.needles=n
			original.free()
			check(data==n.snapshot(),"Partial restore")
	pose(Vector3(2.4,1.65,-4.512),n.roll.transform*Vector3(0,.196,.018))
	await photo("full")
	g.zoom=true
	if capture:await create_timer(2.).timeout
	await photo("matched")
	g.zoom=false
	check(n.pairs()==6,"All six pairs")
	check(g.stock.items.size()==414 and g.stock.done==0,"Unchanged stock")
	check(g.stock.hand.is_empty(),"No stock in hand")
	select_lane(5)
	use()
	check(n.held_id in [10,11] and n.pairs()==5,"Unfile")
	var record=n.snapshot()
	var spare=Roll.new()
	g.scene.add_child(spare)
	spare.setup(g,record)
	check(record==spare.snapshot(),"Held save")
	spare.free()
	select_lane(5)
	use()
	check(n.pairs()==6,"Refile")
	print("Variant ",k,": ",n.pairs()," pairs · stock ",g.stock.done,"/",g.stock.items.size())

func desk_interference():
	# A folding trestle must not hide a needle or receive it as pad stock.
	var old=g.xp[6]
	g.xp[6]=14
	pose(Vector3(-.146,1.65,7.988),n.tools[8].position)
	key(KEY_4)
	check(not g.stock.desk.top and g.ui.note.contains("needle"),"Block trestle over a needle")
	use()
	check(n.held_id==8,"Pick before folding test")
	key(KEY_4)
	check(not g.stock.desk.top and g.ui.note.contains("aside"),"Keep hands free to fold")
	g.stock.desk.build(Transform3D(Basis.IDENTITY,Vector3(-.146,0,6.858)))
	pose(Vector3(-.146,1.65,7.988),Vector3(-.146,.817,6.858))
	check(g.target.get("tag","")=="trestle","Aim at table")
	key(g.cfg.binds["Set down"])
	check(n.held_id==8 and g.ui.note.contains("floor"),"Cannot set needle on trestle")
	check(not n._safe(8,Vector3(-.146,0,6.858),.0),"Cannot hide needle under trestle")
	g.stock.desk.top.free()
	g.stock.desk.top=null
	g.stock.desk.zones.clear()
	n.held_id=-1
	g.xp[6]=old

func drop_grid(k:int):
	# Sample valid player capsule stances across the room. For each one, lay
	# a needle down and require the player to be able to pick it up again.
	var body=CapsuleShape3D.new()
	body.radius=.225
	var probe=PhysicsShapeQueryParameters3D.new()
	probe.shape=body
	probe.collision_mask=5
	var world=g.get_world_3d().direct_space_state
	var rng=RandomNumberGenerator.new()
	rng.seed=92372+k
	g.cfg.reduced_motion=true
	g.cfg.assist=true
	var tested=0
	var ok=0
	var state=n.snapshot()
	for height in [1.65,.605]:
		body.height=height+.11
		for i in 15:
			for j in 23:
				var eye=Vector3(-5.63+i*.81,height,-8.757+j*.794)
				probe.transform=Transform3D(Basis.IDENTITY,Vector3(eye.x,body.height*.5+.006,eye.z))
				if not world.intersect_shape(probe,1).is_empty():continue
				tested+=1
				var id=rng.randi_range(0,11)
				var heading=rng.randf_range(-PI,PI)
				var target=eye+Vector3(sin(heading),-height,cos(heading))
				n.held_id=id
				pose(eye,target)
				key(g.cfg.binds["Set down"])
				if n.held_id<0:
					var p=n.tools[id].position
					pose(eye,p)
					use()
					var valid=n.held_id==id
					check(valid,"Drop "+str(eye)+" -> "+str(p)+" tag "+str(g.target))
					ok+=int(valid)
				n.held_id=-1
				n.loose[id]=state.loose[id]
				n.tools[id].transform=n._laid(id,n.loose[id])
	check(ok>tested*.72,"Free floor coverage")
	check(n.snapshot()==state,"Grid cleanup")
	print("Drop grid ",k," valid placements recovered ",ok," / ",tested," attempted")



