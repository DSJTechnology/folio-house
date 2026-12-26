extends SceneTree
## Material and silhouette checks in the same lighting as the settlement.
func _initialize():call_deferred("run")
func samples(basket,casket):
	# Optional still-life dressing only. No loose contents are part of either
	# mesh and the gameplay scene uses the actual physics bodies from stock.
	var yarn:=preload("res://collection.gd").new()
	var dice:=preload("res://collection.gd").new()
	basket.add_child(yarn)
	casket.add_child(dice)
	for sample in [[14,-.046,-.036,.0,-.061],[22,.067,-.034,.0,.094],[3,-.08,.044,.0,0.],[8,.0,.056,.0,0.],[18,.08,.044,.0,0.],[0,-.061,.046,.074,0.],[25,.048,.055,.072,0.]]:
		var item=yarn.make("yarn",2,sample[0])
		var angle:=Basis(Vector3.FORWARD,sample[4])*Basis(Vector3.UP,sample[1]*5)
		var p=Vector3(sample[1],.024+sample[3]+item.size.y*.5,sample[2])
		yarn.add_item(item,Transform3D(angle,p))
	for i in 21:
		var die=dice.make("die",3,i+28)
		var p=Vector3((i%7-3)*.034,.019+dice.die_rest_height(die),(i/7-1)*.037)
		dice.add_item(die,Transform3D(Basis(Vector3.UP,sin(4*i)),p))
func run():
	var args:=OS.get_cmdline_user_args()
	var room:=int(args[0]) if args.size()>0 else 0
	var scene:=Node3D.new()
	root.add_child(scene)
	var h=preload("res://house.gd").new()
	h.build(scene,room)
	var basket=preload("res://baskets.gd").new()
	var casket=preload("res://baskets.gd").new()
	scene.add_child(basket)
	scene.add_child(casket)
	basket.build()
	casket.build(false)
	var cam:=Camera3D.new()
	scene.add_child(cam)
	cam.current=true
	cam.near=.007
	var shots=[
		["pair",Vector3(.16,.39,.87),Vector3(0,.13,0),32],
		["willow",Vector3(-.064,.264,.47),Vector3(-.202,.175,0),49],
		["case",Vector3(.075,.28,.341),Vector3(.226,.094,-.032),44],
		["back",Vector3(.43,.46,-.72),Vector3(.016,.13,0),40],
		["aerial",Vector3(.032,.69,.182),Vector3(.006,.04,0),40],
		["closed",Vector3(.493,.22,.329),Vector3(.23,.049,0),33],
		["floor",Vector3(.15,.605,.594),Vector3(0,.09,0),40],
		["carpet",Vector3(-.32,.605,.656),Vector3(-.004,.109,0),46],
		["sample",Vector3(.032,.578,.39),Vector3(.006,.07,0),46],
		["sample2",Vector3(-.36,.605,.539),Vector3(-.003,.13,0),45],
		["sample3",Vector3(.253,.348,.208),Vector3(.23,.092,-.011),45],
	]
	for shot in shots:
		if args.size()>1 and not shot[0].begins_with("sample"):continue
		if shot[0]=="sample":samples(basket,casket)
		var anchor:=Vector3(2.4,.78,-5.65)
		if shot[0]=="floor":anchor=Vector3(-2.78,.002,1.23)
		if shot[0]=="carpet":anchor=Vector3(.7,.006,-1.1)
		if shot[0]=="sample2":anchor=Vector3(-2.62,.004,.08)
		casket.lid.rotation.x=0.0 if shot[0]=="closed" else casket.OPEN_ANGLE
		basket.position=anchor+Vector3(-.201,0,0)
		casket.position=anchor+Vector3(.23,0,0)
		cam.position=anchor+shot[1]
		cam.look_at(anchor+shot[2])
		cam.fov=shot[3]
		for i in 9:await process_frame
		await RenderingServer.frame_post_draw
		var frame=root.get_texture().get_image()
		frame.save_png(ProjectSettings.globalize_path("res://../art/baskets/%s-%s.png"%[room,shot[0]]))
		print(room," ",shot[0]," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	quit()
