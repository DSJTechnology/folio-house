extends SceneTree
## Renders the actual journal on a private review profile. Does not start a volume.
var g
var ui
var specimen
var output
var failures=0
var seen={}
var samples=[]
var captures=0
var quick=false

func _initialize():
	var args=OS.get_cmdline_user_args()
	output=args[0]+"/specimen-"
	quick=args.has("quick")
	call_deferred("run")

func check(ok,label):
	if not ok:
		failures+=1
		print("FAIL  ",label)
	else:print("PASS  ",label)

func draw(frames=1):
	for i in frames: await RenderingServer.frame_post_draw

func press(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=true
	Input.parse_input_event(e)
	e=e.duplicate()
	e.pressed=false
	Input.parse_input_event(e)
	await draw(3)

func portrait():
	var size=root.get_visible_rect().size
	var factor=minf(size.x/1600.,size.y/900.)
	var p=(size-Vector2(1600,900)*factor)*.5+Vector2(895,242)*factor
	return root.get_texture().get_image().get_region(Rect2i(Vector2i(p),Vector2i(Vector2(294,196)*factor)))

func photo(label):
	var size=root.get_visible_rect().size
	var path=output
	if size!=Vector2(1600,900):
		if label not in ["western","die5","yarn2"]:return
		path+=str(int(size.x))+"x"+str(int(size.y))+"-"
	path+=label+".jpg"
	var err=root.get_texture().get_image().save_jpg(path,.96)
	if err!=OK:check(false,"write "+label)
	captures+=1

func one(index,label,capture=true):
	await process_frame
	ui._page_start=int(index/7)*7
	ui._activate("entry",index)
	await draw()
	var item=ui._filtered[index]
	if not is_instance_valid(specimen._view):
		check(false,"Preview present for "+label)
		return
	var first=portrait().get_data()
	var id=specimen._id
	var current=specimen._model.get_instance_id()
	var tex=specimen._view.get_texture().get_image()
	var content=tex.get_used_rect()
	var frame=Rect2i(Vector2i.ZERO,tex.get_size()).grow(-6)
	if not frame.encloses(content) or content.size.y<tex.get_height()*.59:
		check(false,"bounds "+str(content)+" "+label)
	if id!=item.uid: check(false,"wrong accession "+str(id)+" expected "+str(item.uid))
	if capture:photo(label)
	ui.surface.queue_redraw()
	await draw(2)
	if portrait().get_data()!=first:check(false,"same first frame "+label)
	if current!=specimen._model.get_instance_id():check(false,"unchanged focus replaced "+label)
	var fingerprint=hash(tex.get_data())
	if seen.has(id) and seen[id]!=fingerprint:check(false,"return to "+label)
	seen[id]=fingerprint
	samples.append(content.size.y)
	print("portrait ",item.uid,"  ",item.name,"  ",content,"  ",fingerprint)

func run():
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id="specimen_review"
	root.add_child(g)
	print("Window size ",root.get_visible_rect().size)
	ui=g.ui
	specimen=ui.specimen
	await create_timer(.8,true).timeout
	await press(KEY_J)
	await press(KEY_RIGHT)
	await create_timer(.45,true).timeout
	check(ui._page==1 and g.screen=="journal" and paused,"catalogue visible in paused room")
	if not is_instance_valid(specimen._view):
		check(false,"mounted viewport")
		g.close_game()
		return
	check(specimen._view.world_3d!=g.get_world_3d(),"separate world")
	check(is_equal_approx(float(specimen._view.size.x)/specimen._view.size.y,294./196.),"uniform aspect")
	await one(0,"atlas")
	await one(90,"western")
	await one(12,"repair")
	var wool=[]
	var dice=[]
	for j in ui._filtered.size():
		match ui._filtered[j].kind:
			"yarn":wool.append(j)
			"die":dice.append(j)
	for k in 5:
		var idx=wool[k]
		var it=g.stock.items[ui._filtered[idx].uid]
		await one(idx,"yarn"+str(it.form))
	for k in 7:await one(dice[k],"die"+str(k))
	if not quick:
		for k in 5:await one(dice[7*k+5],"finish"+str(k))
	# If the portrait is redrawn on hover or idle these changes leak into the texture.
	var before=specimen._view.get_texture().get_image().get_data()
	var ref_id=specimen._model.get_instance_id()
	for n in 15:
		ui.surface.queue_redraw()
		await draw()
	check(specimen._model.get_instance_id()==ref_id,"repeated paints retain model")
	specimen._model.visible=false
	await draw(4)
	check(before==specimen._view.get_texture().get_image().get_data(),"no idle rendering over four frames")
	specimen._model.visible=true
	# Change the selection every rendered frame. Revisit each type without a redraw gap.
	var sequence=[0,wool[1],dice[0],90,dice[6],wool[0],12,90,0]
	var good=true
	for v in sequence:
		await process_frame
		ui._page_start=int(v/7)*7
		ui._activate("entry",v)
		await draw()
		var target=ui._filtered[v].uid
		if specimen._id!=target or hash(specimen._view.get_texture().get_image().get_data())!=seen[target]:
			good=false
	check(good,"rapid book, yarn, die changes match stable portraits on first frame")
	await press(KEY_1)
	check(ui.shelf_list.visible,"sets submenu")
	await press(KEY_1)
	check(not ui.shelf_list.visible,"return to catalogue")
	await press(KEY_RIGHT)
	check(ui._page==2,"practice instead of catalogue")
	await press(KEY_LEFT)
	check(ui._page==1,"return from practice")
	# The whole journal lifts by 26 pixels on a page turn. Check the selected
	# texture immediately, then compare the composited pixels once the paper rests.
	check(specimen._id==0 and hash(specimen._view.get_texture().get_image().get_data())==seen[0],"first portrait after practice")
	await create_timer(.22,true).timeout
	await one(0,"again",false)
	ui._search="this term matches no book"
	ui._rebuild()
	ui.surface.queue_redraw()
	await draw(3)
	check(ui._filtered.is_empty(),"empty search")
	ui._search=""
	ui._rebuild()
	ui.surface.queue_redraw()
	await draw(3)
	await one(90,"restored",false)
	var old=weakref(specimen._view)
	await press(KEY_J)
	await draw(3)
	check(g.screen=="play" and not old.get_ref() and not specimen._view,"journal close releases viewport")
	await press(KEY_J)
	await process_frame
	ui._activate("page",1)
	await draw()
	check(is_instance_valid(specimen._view) and hash(specimen._view.get_texture().get_image().get_data())==seen[0],"correct first frame when mounted")
	await create_timer(.23,true).timeout
	await one(0,"reopened",false)
	check(is_instance_valid(specimen._view) and specimen._id==0,"new viewport after reopen")
	await press(KEY_J)
	print("CHECKS FINISHED ",failures," failures, ",captures," screenshots, ",seen.size()," unique models. Texture height ",samples.min()," to ",samples.max())
	if failures:
		quit(1)
	else:g.close_game()
