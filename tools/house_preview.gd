extends SceneTree
var H = preload("res://house.gd")
func _initialize():
	call_deferred("build")

func build():
	var room := Node3D.new()
	root.add_child(room)
	var building = H.new()
	var args := OS.get_cmdline_user_args()
	var index := int(args[0]) if args.size() else 0
	building.build(room,index)
	var bookstop = load("res://collection.gd").new()
	room.add_child(bookstop)
	bookstop.populate(building.decor_runs)
	var cabinets = load("res://fittings.gd").new()
	room.add_child(cabinets)
	var kinds := []
	var stock = load("res://stock.gd")
	for k in range(3):
		for j in stock.GROUPS[index][k]:kinds.append(["book","yarn","die"][k])
	if kinds.size()>12:
		for i in range(12,kinds.size()):
			var tmp=kinds[i]
			kinds[i]=kinds[i-6]
			kinds[i-6]=tmp
	if index==0:
		for i in range(4):
			var tmp=kinds[2+i]
			kinds[2+i]=kinds[6+i]
			kinds[6+i]=tmp
	cabinets.build(building.bays,kinds)
	var cam := Camera3D.new()
	cam.fov=55.0
	cam.current=true
	room.add_child(cam)
	var shots=[
	[Vector3(-.8,1.65,7.7),Vector3(-2,4,0)],
	[Vector3(-1.3,1.65,3.4),Vector3(7,25,0)],
	[Vector3(-4.9,4.85,-.55),Vector3(-10,-62,0)],
	[Vector3(2,1.65,-6.3),Vector3(0,183,0)],
	[Vector3(-.4,1.65,-5.9),Vector3(-10,0,0)],
	[Vector3(2.17,1.65,5.6),Vector3(4,-34,0)],
	[Vector3(-3.4,1.65,-5.2),Vector3(-9,-145,0)],
	[Vector3(4.583,1.65,-.46),Vector3(-6,-90,0)],
	[Vector3(-4.729,4.85,6.226),Vector3(-4,90,0)],
	[Vector3(3.74,1.65,-1.617),Vector3(-6,-72,0)],
	[Vector3(.193,1.65,-6.591),Vector3(-28,5,0)],
	[Vector3(-4.99,4.85,-2.11),Vector3(-2,90,0)],
	[Vector3(-3.24,4.85,-8.151),Vector3(-6,-105,0)]
	]
	for j in range(1,args.size()):
		var i := int(args[j])
		var serial := i
		if i>=17:
			var light = room.find_children("*","DirectionalLight3D",true,false)[0]
			var pos = [Vector3(-32,-141,0),Vector3(-30,-143,0),Vector3(-34,-144,0),Vector3(-35,-137,0),Vector3(-29,-128,0),Vector3(-30,-147,0)]
			light.rotation_degrees=pos[i-17]
			i=0
		cam.position = shots[i][0]
		cam.rotation_degrees = shots[i][1]
		for k in 14:
			await process_frame
		var frame = root.get_texture().get_image()
		frame.save_png(ProjectSettings.globalize_path("res://../art/house/draft%d-%d.png"%[index,serial]))
	print("Runs ",building.decor_runs.size()," calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," objects ",Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
	quit()
