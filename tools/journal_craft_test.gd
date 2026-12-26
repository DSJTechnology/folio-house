extends SceneTree
const Stock = preload("res://stock.gd")
const Fit = preload("res://fittings.gd")
const Art = preload("res://collection.gd")
const Craft = preload("res://craft.gd")
var stock
var fit
var art
var craft
var gear=[true,true,true,true,true,true,true,true]
var cam
var grip
func _initialize():
	root.unfocusable=true
	call_deferred("run")

func shot(label):
	await process_frame
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	var file=ProjectSettings.globalize_path("res://../art/journal_craft_"+label+".png")
	im.save_png(file)
	print("wrote: ",label," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
func look(pos,target):
	cam.global_position=fit.bench.to_global(pos)
	cam.look_at(fit.bench.to_global(target))
func items(kinds):
	for c in grip.get_children():c.free()
	stock.hand.clear()
	stock.items.clear()
	for i in kinds.size():
		var item=art.make(kinds[i],0,i)
		stock.hand.append(i)
		stock.items.append(item)
		grip.add_child(art.model(item))
	var item=stock.items[0]
	var d=.45
	var theta=tan(deg_to_rad(float(cam.fov))*.5)
	var turn=-PI/2 if item.kind=="book" else 0.0
	grip.transform=Transform3D(Basis.from_euler(craft.angle(item,gear,kinds.size()))*Basis(Vector3.UP,turn),Vector3(.70*theta*d,-.40*theta*d,-d)+craft.offset(item,gear,kinds.size()))
	craft.held(grip,gear,item,kinds.size())
	craft.inspect(grip,false)
func inspect():
	var item=stock.items[0]
	grip.transform=Transform3D(Basis.from_euler(Vector3(.08,-.07,-.05))*Basis(Vector3.UP,-PI/2 if item.kind=="book" else 0.0),craft.inspect_position(item))
	craft.inspect(grip,true)
func run():
	RenderingServer.set_default_clear_color(Color("5b4432"))
	stock=Stock.new()
	root.add_child(stock)
	fit=Fit.new()
	stock.add_child(fit)
	fit.build([],[])
	art=Art.new()
	stock.add_child(art)
	craft=Craft.new()
	root.add_child(craft)
	craft.setup(fit)
	craft.equip(gear)
	var env=WorldEnvironment.new()
	var world=Environment.new()
	world.background_mode=Environment.BG_COLOR
	world.background_color=Color("575251")
	world.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	world.ambient_light_color=Color("f7e7d8")
	world.ambient_light_energy=0.62
	world.ssao_enabled=true
	env.environment=world
	root.add_child(env)
	var sun=DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation=Vector3(-.84,.5,0)
	sun.shadow_enabled=true
	sun.light_energy=1.2
	cam=Camera3D.new()
	root.add_child(cam)
	cam.fov=85
	cam.keep_aspect=Camera3D.KEEP_WIDTH
	cam.near=.017
	grip=Node3D.new()
	cam.add_child(grip)
	look(Vector3(.13,1.65,1.33),Vector3(0,.75,0))
	await shot("bench")
	look(Vector3(.08,1.372,.518),Vector3(0,.984,0))
	await shot("close")
	look(Vector3(-.02,.465,.897),Vector3(0,.37,0))
	await shot("shelf")
	look(Vector3(-2.5,1.65,1.43),Vector3(-2.5,1.65,-2.29))
	items(["book","book","book","book","book","book","book","book","book"])
	await shot("trayload")
	cam.fov=65
	items(["book","book","book"])
	await shot("tray65")
	cam.fov=85
	items(["yarn","yarn","yarn","yarn","yarn","yarn","yarn"])
	await shot("yarnload")
	inspect()
	await shot("scanner")
	grip.rotate_y(1.31)
	await shot("turning")
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_RIGHT
	e.pressed=true
	Input.parse_input_event(e)
	await process_frame
	await shot("lower")
	if craft.optic.visible:push_error("Loupe not hidden on right click")
	e.pressed=false
	Input.parse_input_event(e)
	await process_frame
	await process_frame
	if not craft.optic.visible:push_error("Loupe not restored")
	craft.treat(grip,true)
	await create_timer(.38).timeout
	await shot("wind")
	await create_timer(1.05).timeout
	items(["book","yarn","die","book","book","yarn"])
	await shot("mixed")
	inspect()
	craft.treat(grip,false)
	await create_timer(.32).timeout
	await shot("mend")
	items(["die","die","die","die","die","die","die"])
	await shot("dice")
	craft.held(grip,gear,null,0)
	assert(craft.models.all(func(v):return v.visible))
	quit()
