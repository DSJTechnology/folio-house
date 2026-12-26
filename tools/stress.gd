extends "route.gd"
func timeline(t,secs):
	var samples=[]
	var max_awake=0
	var slow=0
	var worst=-1
	var marker=Time.get_ticks_usec()
	var frame=marker
	var i=0
	var delays=[]
	while true:
		await process_frame
		var now=Time.get_ticks_usec()
		var pos=(now-marker)/1000000.
		var delta=(now-frame)*.001
		samples.append(delta)
		if delta>16.67:
			slow+=1
			if delays.size()<6:delays.append([pos,delta])
		frame=now
		i+=1
		max_awake=maxi(max_awake,g.stock.moving.size())
		if pos>secs:break
	samples.sort()
	var n=samples.size()
	var m={"label":t,"frames":n,"avg_fps":n*1000000./(frame-marker),"peak_active":max_awake,"p50":samples[n/2],"p95":samples[int(.95*n)],"p99":samples[int(.99*n)],"worst":samples.back(),"over_budget":slow,"hitches":delays}
	logs.append(m)
	print(m)
func run():
	var args=OS.get_cmdline_user_args()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	await wait_sec(.83)
	var d=g.Deeds.new()
	d.prefix="user://tests/mechanics/"
	var almost=d.read("penultimate.sav")
	if not almost.is_empty():
		g.deeds.write("folio0.sav",almost)
		g.start_profile(0,"load")
		await wait_sec(.9)
		g.since_save=54.01
		await timeline("Eight rooms with autosave",2.15)
		await shot("progress")
		g.finish_backup()
		var reloaded=g.deeds.read("folio0.sav")
		logs.append({"resumed":reloaded.counts,"time":reloaded.time,"pending":g.save_thread.is_started()})
		var times=[]
		for j in 5:
			var t=Time.get_ticks_usec()
			g.save_now(true)
			times.append((Time.get_ticks_usec()-t)*.001)
			await wait_sec(.2)
		logs.append({"save_request_ms":times})
	g.start_profile(2,"free")
	await wait_sec(.07)
	g.salt=62831
	g.load_room(1)
	g.switch_to("play")
	await RenderingServer.frame_post_draw
	await timeline("Fresh 1842 / settle",6.)
	await shot("settled")
	await timeline("Six seconds later",2.)
	FileAccess.open(out+tag+".json",FileAccess.WRITE).store_string(JSON.stringify(logs,"  "))
	await end_audio()
	quit()
