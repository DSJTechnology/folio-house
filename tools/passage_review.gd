extends SceneTree
## Run Godot --path game --script ../tools/passage_review.gd -- 0 3
## Arguments: lighting index, highest unlocked door (zero based).
const P = preload("res://passage.gd")
const H = preload("res://house.gd")

func _initialize():
	call_deferred("review")

func review():
	var args = OS.get_cmdline_user_args()
	var scene = Node3D.new()
	root.add_child(scene)
	var hall = H.new()
	hall._lights(scene,int(args[0]) if args else 0)
	var link = P.new()
	scene.add_child(link)
	link.position = Vector3(30,0,0)
	var msec = Time.get_ticks_msec()
	var highest = int(args[1]) if args.size()>1 else 3
	var count=[1608,127,41,12,0,0,0,0]
	for i in 8:
		if i>highest:count[i]=0
	link.build(highest,count)
	print("Gallery build ms ",Time.get_ticks_msec()-msec)
	var cam = Camera3D.new()
	link.add_child(cam)
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.fov = 85
	cam.current = true
	var shots = {
		"start":[Vector3(0,1.65,5.5),Vector3(0,1.65,-7.2)],
		"open":[Vector3(-.185,1.65,2.549),Vector3(-3.2,1.723,1.648)],
		"shut":[Vector3(.001,1.65,3.701),Vector3(3.2,1.659,5.05)],
		"directory":[Vector3(0,1.65,4.91),Vector3(0,1.731,7.2)],
		"north":[Vector3(-.697,1.65,-2.594),Vector3(.01,1.891,-7.2)],
		"vault":[Vector3(-1.336,1.65,5.51),Vector3(.42,3.626,-1.75)],
		"card":[Vector3(-2.271,1.65,-5.194),Vector3(-3.2,1.677,-5.194)],
		"opposite":[Vector3(.817,1.65,-5.531),Vector3(-.379,1.753,7.2)]
	}
	var dest = ProjectSettings.globalize_path("res://../review/passage")
	if args and int(args[0])!=0:dest+="/light"+args[0]
	DirAccess.make_dir_recursive_absolute(dest)
	await physics_frame
	await physics_frame
	var space = scene.get_world_3d().direct_space_state
	for i in 8:
		var side := -1 if i < 4 else 1
		var a = Vector3(30,1.65,P.CENTRES[i%4])
		for y in [.512,1.172,1.65,2.403]:
			var b = Vector3(30+3.21*side,y,P.CENTRES[i%4])
			var hit = space.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1))
			assert(hit and hit.collider.get_meta("tag","")=="passage" and hit.collider.get_meta("wing",-1)==i)
		var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(a,a-Vector3.UP*3,1))
		assert(floor_hit and absf(floor_hit.position.y)<.001)
	print("Passed 32 doorway rays and 8 floor rays")
	var q := PhysicsShapeQueryParameters3D.new()
	var player := CapsuleShape3D.new()
	player.radius=.225
	player.height=1.76
	q.shape=player
	q.collision_mask=1
	var steps=0
	for i in 8:
		var x := -2.665 if i<4 else 2.665
		var dest_z := float(P.CENTRES[i%4])
		for j in 80:
			var p := Vector3(0,.893,lerpf(5.5,dest_z,minf(j/52.,1.)))
			p.x=x*maxf(0.,(j-52)/27.)
			q.transform=Transform3D(Basis.IDENTITY,link.to_global(p))
			assert(space.intersect_shape(q,1).is_empty(),"Blocked path to room "+str(i+1))
			steps+=1
		var a := link.to_global(Vector3(x,1.65,dest_z))
		var b := link.to_global(Vector3(signf(x)*3.2,1.65,dest_z))
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1))
		assert(hit and hit.collider.get_meta("wing",-1)==i)
	print("All eight arrivals clear at full standing height. ",steps," capsule samples and 8 action rays")
	if DisplayServer.get_name()=="headless":
		for k in range(9):
			var stage=P.new()
			scene.add_child(stage)
			var filed=[]
			for i in 8:filed.append(int(P.Stock.total(i)) if i<k else 0)
			stage.build(mini(k,7),filed)
			for i in 8:
				var wing=stage.get_node("Door"+str(i+1))
				var messages=[]
				for child in wing.get_children():
					if child is Label3D:messages.append(child.text)
				assert(P.Deeds.NAMES[i] in messages)
				var expected="RESTORED" if i<k else ("OPEN" if i==k else "LOCKED")
				assert(expected in messages)
				assert("%d of %d filed"%[filed[i],int(P.Stock.total(i))] in messages)
			stage.free()
		print("Verified names, counts, status lettering for all 72 door states")
		quit()
		return
	var images = shots.keys() if args.size()<3 else args.slice(2)
	for shot in images:
		cam.position=shots[shot][0]
		cam.look_at(link.to_global(shots[shot][1]))
		for j in 12:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(dest+"/"+shot+".jpg",.96)
		print(shot,"  ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," draw calls, ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," prims")
	quit()



