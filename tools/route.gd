extends SceneTree
var g
var out=""
var tag=""
var test=""
var logs=[]
func _initialize():
	call_deferred("run")
func wait_sec(t=.2):
	await create_timer(t,true,false,true).timeout
func key(k,delay=.18,hold=.052):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=true
	Input.parse_input_event(e)
	await wait_sec(hold)
	e=e.duplicate()
	e.pressed=false
	Input.parse_input_event(e)
	await wait_sec(delay)
func look(dx,dy):
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(dx,dy)
	Input.parse_input_event(e)
	await wait_sec(.12)
func shot(label):
	await RenderingServer.frame_post_draw
	var path=out+tag+"-"+label+".jpg"
	root.get_texture().get_image().save_jpg(path,.95)
	var message=label+" | "+str(g.body.position)+" | "+str(g.target)+" | "+str(g.stock.hand)+" | "+str(g.stock.done)+" | "+str(g.stock.moving.size())
	print(message)
	logs.append(message)
func run():
	var args=OS.get_cmdline_user_args()
	out=args[0]+"/"
	tag=args[1]
	test=args[2] if args.size()>2 else ""
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.review_intro=test in ["menu","reload"]
	g.run_id=args[3] if args.size()>3 else tag
	root.add_child(g)
	await wait_sec(1.35)
	if g.review_intro:
		await shot("cover")
		await key(KEY_ENTER,.29)
		await shot("slots")
		await key(KEY_ENTER,.92)
		await shot("entered")
		if test=="reload":
			await key(KEY_J,.55)
			await shot("journal")
			await key(KEY_RIGHT,.38)
			await shot("catalog")
			await key(KEY_J,.32)
			await key(KEY_E,.56)
			await shot("retake")
			await key(KEY_E,.46)
			await shot("refile")
			await key(KEY_ESCAPE,.48)
			await shot("pause")
			save_trace()
			await end_audio()
			quit()
			return
	await shot("start")
	await look(0,260 if test in ["file","menu"] else 295)
	await shot("look")
	await key(KEY_E,.44)
	await look(0,-260 if test in ["file","menu"] else -295)
	await shot("carry")
	await key(KEY_R,.5)
	await shot("inspect")
	await key(KEY_R,.26)
	if test in ["file","menu"]:
		await look(-766,0)
		await key(KEY_W,.29,.85)
		await key(KEY_D,.29,.58)
		await key(KEY_W,.30,.695)
		await key(KEY_D,.32,1.11)
		await shot("case")
		await key(KEY_E,.39)
		await shot("wrong")
		await look(0,338)
		await shot("aim")
		await key(KEY_E,.49)
		await shot("filed")
		await key(KEY_E,.46)
		await shot("retake")
		await key(KEY_E,.45)
		await shot("return")
		if test=="menu":
			await key(KEY_F5,.46)
			await shot("save")
			await key(KEY_J,.52)
			await shot("journal")
			for page in 6:
				await key(KEY_RIGHT,.4)
				await shot("p"+str(page+1))
			await key(KEY_J)
			await key(KEY_P)
			await key(KEY_ESCAPE,.46)
			await shot("pause")
			await key(KEY_ESCAPE)
			await key(KEY_P)
			await shot("back")
		save_trace()
		await end_audio()
		quit()
		return
	await key(KEY_Q,.95)
	await shot("drop")
	await key(KEY_W,.15,.62)
	await shot("walk")
	save_trace()
	await end_audio()
	quit()
func save_trace():
	FileAccess.open(out+tag+"-trace.txt",FileAccess.WRITE).store_string("\n".join(logs))

func end_audio():
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_process(false)
	for child in g.sound.get_children():child.stop()
	await wait_sec(.25)
	if DisplayServer.get_name()=="headless":OS.delay_msec(210)
