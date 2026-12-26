extends SceneTree
const Shop=preload("res://collection.gd")
func _init():call_deferred("test")
func test():
	var shelf=Shop.new()
	root.add_child(shelf)
	var table:=StaticBody3D.new()
	root.add_child(table)
	var deck:=CollisionShape3D.new()
	deck.shape=BoxShape3D.new()
	deck.shape.size=Vector3(4,.1,4)
	table.add_child(deck)
	table.position.y=-.05
	var records=[]
	for j in 35:
		var die=shelf.make("die",0,j)
		var rb:=RigidBody3D.new()
		rb.mass=.011
		rb.continuous_cd=true
		rb.angular_damp=4.4
		var col:=CollisionShape3D.new()
		col.shape=shelf.die_hull(die)
		rb.add_child(col)
		root.add_child(rb)
		rb.position=Vector3((j%7)*.154-.45,.306+.083*(j%5),j/7*.136-.32)
		rb.rotation=Vector3(j*.74,j*.92,j*.298)
		rb.angular_velocity=Vector3(5,-8,11)
		records.append([die,col,rb])
		if j<7:
			print("%s hull, %d points, flat rest offset %.3f mm, bevel margin %.3f mm"%[die.faces,col.shape.points.size(),shelf.die_rest_height(die)*1000,col.shape.margin*1000])
	for j in 360:await physics_frame
	var missing:=0
	var asleep:=0
	var min_y:=1.
	var max_y:=-1.
	for row in records:
		var rb:RigidBody3D=row[2]
		var level:=1.
		for p in row[1].shape.points: level=minf(level,(rb.global_transform*p).y)
		min_y=minf(min_y,level)
		max_y=maxf(max_y,level)
		asleep+=int(rb.sleeping)
		if level<-.004 or level>.003:
			missing+=1
			print("Poor settle ",row[0].faces," y ",level)
	print("35 dice tested, 360 physics frames. %d sleeping. %d outside settle tolerance. Lowest / highest contact point %.3f mm / %.3f mm."%[asleep,missing,min_y*1000,max_y*1000])
	quit(1 if missing else 0)

