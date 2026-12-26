extends SceneTree
## Run with --headless --path game --script ../tools/salvage_check.gd
## Uses production fixtures and .pile data but no user profile or saves.
var failures:=0
var points:=0
var loose:=0
var probe:=preload("res://salvage.gd").new()
var sound
func _initialize():call_deferred("run")
func expect(stock,p:Vector3,expected:bool,why:String):
	points+=1
	var actual:=probe.accessible(stock,p)
	if actual!=expected:
		failures+=1
		print("FAILED ",stock.room," ",why," at ",p," expected ",expected," got ",actual)

func enclosure(scene,s):
	# A disjoint island of clear floor should not count as a pickup route.
	var centre:=Vector3(-1.5,0,-3)
	var point:=centre+Vector3.UP*.15
	expect(s,point,true,"before enclosure")
	var walls:=StaticBody3D.new()
	walls.collision_layer=1
	walls.position=centre
	for i in range(4):
		var wall:=CollisionShape3D.new()
		var shape:=BoxShape3D.new()
		shape.size=Vector3(2.05,2.2,.05)
		wall.shape=shape
		wall.rotation.y=i*PI*.5
		wall.position=wall.basis*Vector3(0,1.1,1.)
		walls.add_child(wall)
	scene.add_child(walls)
	await physics_frame
	probe=preload("res://salvage.gd").new()
	expect(s,point,false,"enclosed floor patch")
	probe._point.position=point
	if not probe._world.intersect_point(probe._point,1).is_empty():
		print("FAILED control point obstructed in enclosure")
		failures+=1

func run():
	sound=preload("res://sound.gd").new()
	root.add_child(sound)
	for i in range(8):
		var scene:=Node3D.new()
		root.add_child(scene)
		var house=preload("res://house.gd").new()
		house.build(scene,i)
		var s=preload("res://stock.gd").new()
		scene.add_child(s)
		s.setup(house,i,sound)
		await physics_frame
		await physics_frame
		var stamp:=Time.get_ticks_usec()
		var initial:=probe.survey(s)
		var first:=Time.get_ticks_usec()-stamp
		stamp=Time.get_ticks_usec()
		var repeated:=probe.survey(s)
		var again:=Time.get_ticks_usec()-stamp
		print("SURVEY room=",i," items=",s.bodies.size()," cells=",probe._views.size()," first_ms=",first*.001," cached_ms=",again*.001," flagged=",initial)
		if not initial.is_empty() or initial!=repeated:failures+=1
		for id in s.bodies:
			if s.items[id].place=="loose" and not s.moving.has(id) and (s.bodies[id].freeze or s.bodies[id].sleeping):loose+=1
			else:
				print("FAILED not a settled starting item ",id)
				failures+=1
		for id in initial: print("CHECK ",s.items[id].kind," id=",id," at ",s.bodies[id].position)
		expect(s,Vector3(0,.023,1.),true,"ordinary floor")
		for row in s.rows:
			for x in [-.558,0.,.558]:
				expect(s,row.frame*Vector3(x,.13,.236),true,"row "+row.code)
		expect(s,Vector3(0,4.,0),false,"out of reach at centre")
		expect(s,Vector3(-3.53,.864,4.89),true,"movable trolley")
		expect(s,Vector3(-5.625,1.26,-4.55),true,"movable ladder")
		expect(s,Vector3(2.61,.18,4.45),true,"can right stool")
		expect(s,Vector3(2.4,.792,-5.65),true,"table top")
		expect(s,Vector3(2.4,.008,-5.65),true,"under the table")
		expect(s,Vector3(2.4,.754,-5.65),false,"inside the table")
		expect(s,Vector3(1.733,.15,-5.317),false,"inside a table leg")
		expect(s,Vector3(-6.25,1.33,-2.27),false,"clipped inside permanent case")
		expect(s,Vector3(-5.98,.09,-2.27),true,"case front")
		expect(s,Vector3(2.42,.942,5.42),true,"press top")
		expect(s,Vector3(2.42,.04,5.42),false,"inside bench plinth")
		expect(s,Vector3(2.42,.237,5.42),true,"beneath bench")
		expect(s,Vector3(2.42,-.23,5.42),false,"below floor")
		expect(s,Vector3(0,1.3,10.1),false,"through south wall")
		expect(s,Vector3(0,8.4,1),false,"roof")
		expect(s,Vector3(0,.45,-11.17),i in [4,6],"north annex")
		expect(s,Vector3(8.42,.036,-.38),i==3,"east annex")
		expect(s,Vector3(-8.08,3.26,6.26),i==5,"gallery annex")
		if i in [0,1,5,7]:
			expect(s,Vector3(-5.24,3.213,-1.18),true,"west gallery")
			expect(s,Vector3(-5.24,.019,-1.18),true,"beneath gallery")
			expect(s,Vector3(-5.24,3.056,-1.18),false,"embedded in mezzanine")
			var stair_z:=1.2 if i==1 else 1.4
			expect(s,Vector3(4.415,1.739,stair_z),true,"on stair ramp")
			expect(s,Vector3(4.415,.31,stair_z),false,"inside stair")
			expect(s,Vector3(-5.24,6.84,-1.18),true,"high gallery")
		else:
			expect(s,Vector3(-5.24,4.11,-1.18),true,"requires ladder")
			expect(s,Vector3(-5.24,4.11,6.21),false,"past ladder rail")
		s.fit.stool.position.y=0
		s.fit.stool.rotation.z=0
		await physics_frame
		expect(s,Vector3(2.83,.18,4.45),false,"inside upright stool")
		expect(s,Vector3(2.61,.18,4.45),true,"beside upright stool")
		expect(s,Vector3(2.83,.48,4.45),true,"on stool")
		if not probe.survey(s).is_empty():
			print("FAILED stock after righting stool ",i," ",probe.survey(s))
			failures+=1
		# User-initiated sweep must not sweep hands, shelves, cart, moving bodies or a
		# partly visible book. This test modifies only its isolated in-memory store.
		for id in range(7):
			s.bodies[id].position=Vector3(0,-.411,0)
		s.items[1].place="shelf"
		s.items[2].place="hand"
		s.items[3].place="cart"
		s.moving[4]=true
		s.bodies[5].position=Vector3(2.4,.754,-5.65)
		s.bodies[5].basis=Basis.IDENTITY
		s.bodies[6].position=Vector3(-6.25,.76,1.)
		var expected:Array[int]=[0,6]
		for id in initial:
			if id>=7:expected.append(id)
		var found:=probe.survey(s)
		if found!=expected:
			print("FAILED sentinel detection ",i," expected ",expected," got ",found)
			failures+=1
		s.installed=false
		if i==0:await enclosure(scene,s)
		scene.queue_free()
		await physics_frame
	print("SALVAGE FAILURES ",failures," / ",points," reachability probes, ",loose," starting items, 8 sentinel scenarios")
	quit(1 if failures else 0)
