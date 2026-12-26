extends SceneTree
## Isolated dressing review. Frames show the actual rooms, lighting and settled stock
## at player height. No campaign, save data, audio transport or mouse capture.
const H = preload("res://house.gd")
const S = preload("res://stock.gd")
const WORK = "res://../tools/dressing_work/"
var angles=[
	[Vector3(-.8,1.65,7.7),-3.72,0,85], # default entrance
	[Vector3(-.24,1.65,-4.95),-2,0,83], # north window
	[Vector3(-1.,1.65,4.1),5,148,87], # entry returned
	[Vector3(-3.04,1.65,-3.32),9,-143,87], # stair
	[Vector3(1.64,1.65,3.194),18,49,77], # west gallery
	[Vector3(-4.92,4.85,.03),2,-42,89],
	[Vector3(-.59,1.65,-6.501),-17,26,75],
	[Vector3(3.26,1.65,-3.12),-8,-137,78],
	[Vector3(5.152,1.65,-.41),0,-90,79],
	[Vector3(-5.032,4.85,4.776),-4,121,89],
	[Vector3(-4.88,4.85,-6.),1,-45,89],
	[Vector3(-1.306,1.65,-8.69),0,-25,83],
	[Vector3(.707,1.65,4.16),-1,-141,90],
	[Vector3(1.16,1.65,-2.4),16,179,87],
	[Vector3(-4.785,1.65,5.52),-9,130,82],
	[Vector3(-1.22,1.65,1.07),3,11,76],
	[Vector3(-1.21,1.65,5.274),13,-12,85],
	[Vector3(-.347,1.65,2.98),18,8,80],
	[Vector3(-1.12,1.65,-.341),9,-74,80],
	[Vector3(.341,1.65,-2.172),15,-158,85],
	[Vector3(-2.996,1.65,-2.121),-4,-34,85],
	[Vector3(-2.761,1.65,2.818),-21,-121,84],
	[Vector3(2.185,1.65,4.92),10,37,84],
	[Vector3(3.831,1.65,-1.318),14,-28,91],
	[Vector3(1.664,1.65,-5.083),7,38,83],
	[Vector3(.163,1.65,4.512),-3,4,87],
	[Vector3(-1.94,1.65,-.584),10,-26,82],
	[Vector3(.26,1.65,.41),4,170,85],
	[Vector3(1.81,1.65,-1.47),0,142,84]
]
func _initialize():call_deferred("build")
func build():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(WORK))
	var args:=OS.get_cmdline_user_args()
	var suffix:=args[0]
	var indices:=args[1].split(",")
	for q in indices:
		var idx=int(q)
		var scene=Node3D.new()
		root.add_child(scene)
		var house=H.new()
		house.build(scene,idx)
		var current=null
		for node in scene.get_children():
			if node.get_script() and node.get_script().resource_path=="res://house/dressing.gd":current=node
		if suffix=="before" and current!=null:current.free()
		if suffix!="before" and current==null:
			var art=load("res://house/dressing.gd").new()
			scene.add_child(art)
			var t:=Time.get_ticks_usec()
			art.build(house,idx)
			print("Dress ",idx," took ",(Time.get_ticks_usec()-t)*.001," ms")
		var stock=S.new()
		scene.add_child(stock)
		stock.setup(house,idx,null)
		stock.set_physics_process(false)
		var cam=Camera3D.new()
		cam.keep_aspect=Camera3D.KEEP_WIDTH
		cam.near=.017
		cam.far=55.
		scene.add_child(cam)
		cam.current=true
		for j in range(2,args.size()):
			var i=int(args[j])
			var view=angles[i]
			cam.position=view[0]
			cam.rotation_degrees=Vector3(view[1],view[2],0)
			cam.fov=view[3]
			for k in 9:await process_frame
			await RenderingServer.frame_post_draw
			var path=WORK+"%s-%d-%d.jpg"%[suffix,idx,i]
			root.get_texture().get_image().save_jpg(ProjectSettings.globalize_path(path),.957)
			print(path," calls=",int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))," tris=",int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		scene.queue_free()
		await process_frame
		await physics_frame
	quit()
