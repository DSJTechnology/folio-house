extends SceneTree
# Measure capsule clearance from every interactive bay and rung approach.
func _initialize():
	call_deferred("run")
func run():
	var total=0
	for i in 8:
		var interior:=Node3D.new()
		root.add_child(interior)
		var house=preload("res://house.gd").new()
		house.build(interior,i)
		var fit=preload("res://fittings.gd").new()
		interior.add_child(fit)
		var kinds=[]
		for j in house.bays.size():kinds.append("book")
		fit.build(house.bays,kinds)
		await physics_frame
		await physics_frame
		var world=interior.get_world_3d().direct_space_state
		var q:=PhysicsShapeQueryParameters3D.new()
		q.collision_mask=1
		var capsule:=CapsuleShape3D.new()
		capsule.radius=.225
		capsule.height=1.76
		q.shape=capsule
		var checks=0
		var failures=0
		for j in fit.bays.size():
			var mount=fit.bays[j]
			for u in [-.445,0.,.445]:
				for d in [.86,1.19,1.38]:
					var pos=mount*Vector3(u,.885,d)
					q.transform=Transform3D(Basis.IDENTITY,pos)
					if world.intersect_shape(q,1).size()>0:
						print("Bay obstruction ",i," ",j," at ",pos)
						failures+=1
					checks+=1
		for j in 101:
			q.transform=Transform3D(Basis.IDENTITY,Vector3(-4.97,1.818,-5.98+j*.0996))
			if world.intersect_shape(q,1).size()>0:
				print("Top of ladder obstruction ",i," at ",q.transform.origin)
				failures+=1
			checks+=1
		print("Room ",i," / ",checks," approach points / ",failures," overlapping")
		total+=failures
		interior.queue_free()
		await physics_frame
	print("Total overlapping ",total)
	quit(1 if total else 0)
