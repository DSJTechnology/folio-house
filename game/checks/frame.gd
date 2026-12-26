extends "base.gd"
## Real elapsed frame spans. Leave movie mode and fixed FPS disabled.
var g
var output=[]
func _initialize():call_deferred("run")
func move(key,down):
	var e=InputEventKey.new()
	e.keycode=key
	e.physical_keycode=key
	e.pressed=down
	Input.parse_input_event(e)
func turn(dx,dy):
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(dx,dy)
	Input.parse_input_event(e)
func run():
	var args=arguments()
	var dest=args[0]
	var t=Time.get_ticks_usec()
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id="frame"
	root.add_child(g)
	await RenderingServer.frame_post_draw
	print("BOOT first frame ms ",(Time.get_ticks_usec()-t)/1000.0)
	for i in range(1,args.size()):
		var id=int(args[i])
		var start=Time.get_ticks_usec()
		if g.room!=id or i!=1:g.load_room(id)
		await RenderingServer.frame_post_draw
		var load_time=(Time.get_ticks_usec()-start)/1000.0
		await create_timer(1.25).timeout
		var times=[]
		var clock=Time.get_ticks_usec()
		var frame=clock
		var angle=0.0
		var interacted=false
		var start_walk=false
		var end_walk=false
		var tilt=0.0
		var peak=0
		var prim=0
		var moving=0
		while true:
			await process_frame
			var now=Time.get_ticks_usec()
			var sec=(now-clock)*.000001
			times.append((now-frame)*.001)
			frame=now
			var rot=clampf(sec-2.1,0,4.0)*PI*.50
			var ny=clampf(sec*3,0,1)*.73 if sec<1.6 else .73-.62*clampf((sec-1.6)*3,0,1)
			turn((rot-angle)/.00205,(ny-tilt)/.00205)
			angle=rot
			tilt=ny
			if sec>.65 and not interacted:
				move(KEY_V,true)
				interacted=true
			if sec>1.08 and not start_walk:
				move(KEY_V,false)
				move(KEY_W,true)
				start_walk=true
			if sec>2.35 and not end_walk:
				move(KEY_W,false)
				end_walk=true
			peak=maxi(peak,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			prim=maxi(prim,Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			moving=maxi(moving,g.stock.moving.size())
			if sec>6.3:break
		times.sort()
		var total=0.0
		for sample in times:total+=sample
		var n=times.size()
		var row={"room":id,"reload_ms":load_time,"frames":n,"mean_fps":1000*n/total,"median_ms":times[n/2],"p95_ms":times[int(n*.95)],"p99_ms":times[int(n*.99)],"worst_ms":times.back(),"peak_draws":peak,"peak_primitives":prim,"moving":moving,"video_mb":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0,"static_mb":OS.get_static_memory_usage()/1048576.0,"resolution":str(root.size),"device":RenderingServer.get_video_adapter_name()}
		output.append(row)
		print(JSON.stringify(row))
		FileAccess.open(dest,FileAccess.WRITE).store_string(JSON.stringify(output,"  "))
	g.close_game()

