extends SceneTree
# Architecture-only regression. Same capsule, speed, slope limits and acceleration as player.
var H = preload("res://house.gd")
func _initialize():
	call_deferred("build")
func build():
	for arg in OS.get_cmdline_user_args():
		var i := int(arg)
		var room := Node3D.new()
		root.add_child(room)
		var hall = H.new()
		hall.build(room,i)
		var cabinets = load("res://fittings.gd").new()
		room.add_child(cabinets)
		var kinds := []
		for j in hall.bays.size():kinds.append("book")
		cabinets.build(hall.bays,kinds)
		var body=CharacterBody3D.new()
		body.collision_layer=8
		body.collision_mask=1
		body.floor_snap_length=.32
		body.floor_max_angle=deg_to_rad(48)
		body.safe_margin=.001
		body.position=Vector3(4.425,.01,6.03)
		var shape=CollisionShape3D.new()
		shape.shape=CapsuleShape3D.new()
		shape.shape.radius=.225
		shape.shape.height=1.76
		shape.position.y=.88
		body.add_child(shape)
		room.add_child(body)
		await physics_frame
		await physics_frame
		var route=[Vector2(4.425,-2.1),Vector2(5.74,-2.1),Vector2(5.74,7.91),Vector2(-5.05,7.91),Vector2(-5.05,-2.73),Vector2(-5.05,7.91),Vector2(5.74,7.91),Vector2(5.74,-2.1),Vector2(4.425,-2.1),Vector2(4.425,6.03)]
		if i==1:
			body.position = Vector3(4.425,.01,-5.57)
			route=[Vector2(4.425,2.31),Vector2(4.427,5.797),Vector2(-5.016,5.797),Vector2(-5.016,-2.795),Vector2(-5.016,5.797),Vector2(4.427,5.797),Vector2(4.425,-5.57)]
		if i==3:
			body.position=Vector3(3.37,.01,-.42)
			route=[Vector2(8.73,-.42),Vector2(3.37,-.42)]
		if i in [4,6]:
			body.position=Vector3(0,.01,-6.21)
			route=[Vector2(0,-11.1),Vector2(0,-6.21)]
		if i in [5,7]:
			route=[Vector2(4.425,-2.1),Vector2(4.425,-7.986),Vector2(-5.02,-7.986),Vector2(-5.02,-2.73)]
			if i==5:route.append_array([Vector2(-5.02,6.33),Vector2(-8.297,6.33),Vector2(-5.02,6.33)])
			route.append_array([Vector2(-5.02,-7.986),Vector2(4.425,-7.986),Vector2(4.425,6.03)])
		for point in route:
			var step=0
			body.velocity = Vector3.ZERO
			while step<420:
				var delta = (point-Vector2(body.position.x,body.position.z))
				if delta.length() < .045:break
				var dir=delta.normalized()*minf(2.94,delta.length()*8)
				body.velocity.x=move_toward(body.velocity.x,dir.x,.25)
				body.velocity.z=move_toward(body.velocity.z,dir.y,.25)
				body.velocity.y=maxf(-13,body.velocity.y-18/60.)
				body.move_and_slide()
				step+=1
				await physics_frame
			print("hall ",i," target ",point," reached ",body.position," steps ",step)
			if step>=420:
				print("BLOCKED")
				break
		room.queue_free()
		await physics_frame
	quit()
