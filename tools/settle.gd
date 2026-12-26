extends SceneTree
## Run headless with --fixed-fps 60. No edits to saves or editor preferences.
func _initialize():
	call_deferred("run")
func run():
	var args=OS.get_cmdline_user_args()
	for arg in args:
		var r=int(arg)
		var scene=Node3D.new()
		root.add_child(scene)
		var house=load("res://house.gd").new()
		house.build(scene,r)
		var s=load("res://stock.gd").new()
		scene.add_child(s)
		s.baking=true
		s.setup(house,r,null)
		var trace=[]
		for j in 2340:
			await physics_frame
			if j%60==59:trace.append(s.moving.size())
			if j>=970 and j%30==0:
				var quiet=true
				for uid in s.moving:
					var rb=s.bodies[uid]
					if rb.linear_velocity.length()>.029 or rb.angular_velocity.length()>.4:
						quiet=false
						break
				if quiet:break
			if j>=480 and s.moving.is_empty():break
		var xfs=[]
		var elevated=0
		var floor_n=0
		var unresolved=0
		for it in s.items:
			var body=s.bodies[it.id]
			if not body.freeze and not body.sleeping and body.linear_velocity.length()>.07:unresolved+=1
			xfs.append(body.transform)
			if body.position.y>.66:elevated+=1
			if body.position.y<.1:floor_n+=1
		var f=FileAccess.open("res://layout/room%d.pile"%r,FileAccess.WRITE)
		f.store_var(xfs)
		f.close()
		print("ROOM ",r," count ",xfs.size()," >66cm ",elevated," below 10cm ",floor_n," moving >.07 ",unresolved," tracking ",trace," recovered ",s.recovered," opener ",xfs[0].origin)
		scene.queue_free()
		await process_frame
		await process_frame
	quit()
