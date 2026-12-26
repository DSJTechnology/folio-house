extends SceneTree
## Offline art review. Drive the same scene and grip as the game with a private review slot.
var g
var path
var brief:=false

func _initialize():
	call_deferred("begin")

func wait(s=.29):
	await create_timer(s,true,false,true).timeout

func photo(s):
	await wait()
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	assert(im.save_jpg(path+s+".jpg",.97)==OK)

func sample(label):
	if brief:return
	var samples=[]
	for _j in 8:await process_frame
	var t=Time.get_ticks_usec()
	for _j in 65:
		await process_frame
		var a=Time.get_ticks_usec()
		samples.append((a-t)*.001)
		t=a
	samples.sort()
	print(label," frame p50/p95 ms ",samples[32]," / ",samples[61]," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," vram ",int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576))

func turn(x,y,z,s):
	g.spin=Vector3(x,y,z)
	await wait(.14)
	await photo(s)

func put_back():
	if g.examining:g.examine()
	var it=g.held()
	if not it:return
	var ok=g.stock.shelve(it,it.slot,it.xf,0,false)
	assert(ok)
	g.update_grip()

func other_rooms():
	# Check each collection in the original room light with its own title plate.
	for r in range(1,8):
		g.load_room(r)
		await wait(.86)
		for it in g.stock.items:
			if it.kind!="book" or it.damaged:continue
			var art=int(g.stock.art._press_info(it).g/128.)
			if art!=[0,2,11,4,4,3,5,8][r]:continue
			if it.press!=[0,2,1,4,2,2,4,1][r]:continue
			g.pick(it)
			await wait(.2)
			g.examine()
			await turn(.09,.23,-.05,"room"+str(r))
			print("Plate ",art,"  ",it.title," ",it.binding)
			put_back()
			break

func begin():
	var opts=OS.get_cmdline_user_args()
	path=opts[0]+"/"+opts[1]+"-"
	brief=opts.size()>2
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id="print_detail"
	root.add_child(g)
	await wait(1.5)
	if opts.size()>2 and opts[2]=="rooms":
		await other_rooms()
		g.close_game()
		return
	print("Book views ",opts[1]," ",g.stock.items.size()," held status ",g.examining)
	await sample("Entrance")
	g.pick(g.stock.items[0])
	await wait(.43)
	await photo("carry")
	g.examine()
	await photo("inspect")
	await sample("Inspect")
	await turn(.21,.56,-.10,"angle")
	await turn(-.13,PI-.18,.08,"verso")
	await turn(-.35,-1.03,.13,"spine")
	await turn(.49,1.21,-.12,"edges")
	put_back()
	for i in [1,2,3,4,5,6,7,8,9,10,12,14,26,38,42,66,90]:
		if brief and not i in [1,3,4,26]:continue
		var it=g.stock.items[i]
		g.pick(it)
		await wait(.16)
		g.examine()
		await turn(.1,.19,-.04,"b"+str(i))
		if i in [1,3,4,5,26]:await turn(-.1,PI+.22,.05,"v"+str(i))
		print(i,"  ",it.title,"  ",it.binding)
		if it.damaged:
			g.xp[1]=g.GOALS[1]
			g.gear[2]=true
			g.treat(true)
			await wait(1.24)
			await photo("repaired"+str(i))
			assert(it.get("repaired",false))
			g.gear[2]=false
		put_back()
	for i in range(120):
		var it=g.stock.items[i]
		if it.place!="loose":continue
		g.stock.take(it)
		it.damaged=false
		var ok=g.stock.shelve(it,it.slot,it.xf,0,false)
		assert(ok)
	var row=g.stock.rows[3]
	g.body.position=row.frame*Vector3(-.21,.012-row.frame.origin.y,1.37)
	g.pitch=-.05
	g.yaw=PI*.5-.12
	g.body.rotation.y=g.yaw
	g.cam.rotation.x=g.pitch
	await wait(.56)
	await photo("shelf")
	await sample("Shelf")
	g.zoom=true
	await wait(.42)
	await photo("near")
	print("PRINT REVIEW COMPLETE")
	g.close_game()
