extends SceneTree
## Accelerated rules / save test. It does NOT measure human pacing.
## No synthetic credits. Resolve each item through the same storage methods.
var g
var counts={}
var errors=[]
var progress=[]
var routes=[]
var out
var report
var root_start
var photos=false
var keep_last=false
var peak=0
func _initialize():call_deferred("run")
func verify(value,label):
	counts[label]=counts.get(label,0)+1
	if not value:
		if errors.size()<40:push_error("TEST ",label," @ ",g.room)
		errors.append([label,g.room])
func shot(kind):
	if not photos:return
	g.ui.visible=false
	await create_timer(.52).timeout
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	im.save_jpg(out+"/room%d-%s.jpg"%[g.room,kind],.98)
	g.ui.visible=true
func origin_view():
	g.yaw=0
	g.pitch=-.065
	g.body.position=g.home
	g.body.velocity=Vector3.ZERO
	g.body.rotation.y=0
	g.cam.rotation.x=g.pitch
func save_report():
	var results={"checks":counts,"errors":errors,"records":progress,"access":routes,"elapsed":(Time.get_ticks_msec()-root_start)*.001,"xp":g.xp,"unique":g.restored,"keys":g.unlocked,"ending":g.won}
	FileAccess.open(report,FileAccess.WRITE).store_string(JSON.stringify(results,"  "))
func check_view(world,eye,aim):
	# Survey line of sight to the object using architecture and furniture only.
	var ray=PhysicsRayQueryParameters3D.create(eye,aim,1)
	return world.intersect_ray(ray).is_empty()
func access(s):
	var world=g.get_world_3d().direct_space_state
	var stuck=[]
	var blocked=[]
	for it in s.items:
		var p=it.xf.origin
		var found=false
		for v in [Vector3(0,1.38,.32),Vector3(.51,1.44,.31),Vector3(-.41,.71,-.61),Vector3(.71,.73,.27),Vector3(0,.72,-.84),Vector3(0,.78,.76),Vector3(-.86,.78,0),Vector3(.17,1.65,-.77),Vector3(-.48,1.52,.15)]:
			if check_view(world,Vector3(p.x+v.x,v.y,p.z+v.z),p):
				found=true
				break
		if not found:stuck.append([it.id,it.kind,str(p)])
	for r in s.rows.size():
		var row=s.rows[r]
		var found=false
		for dx in [0.0,.43,-.43]:
			var eye=row.frame*Vector3(dx,1.65-fmod(row.frame.origin.y,3.2),1.35)
			if row.frame.origin.y>3.:eye.y=4.85
			var p=row.frame*Vector3(dx,.14,.20)
			var hit=world.intersect_ray(PhysicsRayQueryParameters3D.create(eye,p,1))
			if hit and hit.collider.get_meta("bay",-1)==row.bay:
				found=true
				break
		if not found:blocked.append(r)
	routes.append({"room":g.room,"obscured":stuck,"blocked":blocked})
	print("Sight lines | ",g.room," obscured ",stuck.size()," blocked ",blocked)
func run():
	var args=OS.get_cmdline_user_args()
	out=args[0]
	report=out+"/journey.json"
	root_start=Time.get_ticks_msec()
	var count=int(args[1])
	photos=args.size()>2 and args[2]=="photos"
	keep_last=args.size()>3
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id="mechanics"
	root.add_child(g)
	g.start_profile(0,"new")
	g.sound.adjust(g.cfg.merged({"volume":0.0},true))
	for room in count:
		verify(room==g.room,"Visit unlocked project")
		if room!=g.room:break
		origin_view()
		await physics_frame
		await physics_frame
		await shot("before")
		var s=g.stock
		verify(s.items.size()==s.total(room),"Count matches catalog")
		access(s)
		var start=Time.get_ticks_msec()
		var repairs=0
		var sorted_kinds={"book":0,"yarn":0,"die":0}
		var last=s.items.size()-1
		for n in s.items.size():
			var it=s.items[n]
			var row=s.rows[it.slot]
			var ident=it.id
			s.take(it)
			if not it.handled:
				it.handled=true
				g.practice(6)
			verify(s.hand.size()==1 and s.hand.front()==ident,"Hand identity")
			verify(not s.shelve(it,(it.slot+1)%s.rows.size(),it.xf,0,false),"Reject other row")
			if it.damaged:
				verify(not s.shelve(it,it.slot,it.xf,0,false),"Reject untreated item")
				g.work_id=ident
				g.complete_treatment()
				repairs+=1
			if it.kind=="die" and not row.open:
				verify(not s.shelve(it,it.slot,it.xf,0,false),"Closed drawer rejects die")
				s.toggle(row)
			if n==last and room==7 and keep_last:
				g.save_now(true)
				var copy=g.deeds.read("folio0.sav")
				g.deeds.write("penultimate.sav",copy)
			var ok=s.shelve(it,it.slot,it.xf,0,false)
			verify(ok and s.done==n+1,"Accepted and counted once")
			if ok:
				g.filed(it)
				sorted_kinds[it.kind]+=1
			else:
				print("REJECTED ",it.title," ",row.code)
				break
			if n%210==209:
				await process_frame
		if room==7:await create_timer(1.01).timeout
		verify(room==7 or g.unlocked>room,"Next room earned")
		verify(s.done==s.items.size(),"All stored")
		for row in s.rows:
			verify(row.items.size()==row.capacity,"Row complete")
			var x=-.59
			for id in row.items:
				var it=s.items[id]
				var p=row.frame.affine_inverse()*it.xf.origin
				verify(p.x-it.size.x*.5>x-.002 and p.x+it.size.x*.5<.59,"Fits row without overlap")
				x=p.x+it.size.x*.5
		g.switch_to("play")
		g.update_grip()
		for row in s.rows:
			if row.open:s.toggle(row)
		origin_view()
		await shot("after")
		var record={"room":room,"count":s.items.size(),"done":s.done,"repairs":repairs,"kinds":sorted_kinds,"seconds":(Time.get_ticks_msec()-start)*.001}
		print("PROJECT ",JSON.stringify(record))
		progress.append(record)
		var credit=g.restored
		var first=s.items[0]
		s.take(first)
		verify(s.done==s.items.size()-1,"Can unfile")
		if s.shelve(first,first.slot,first.xf,0,false):g.filed(first)
		verify(g.restored==credit and s.done==s.items.size(),"No repeat payout")
		if room==0:
			for i in 8:g.command("buy",i)
			verify(g.gear.count(true)==8,"Supply purchases")
			g.switch_to("play")
		verify(g.save_now(true),"Save written")
		var d=g.deeds.read("folio0.sav")
		verify(d.get("counts",[]).size()==8 and d.counts[room]==s.done,"Counts persisted")
		save_report()
		if room<count-1:g.command("travel",room+1)
		await process_frame
		await process_frame
	if count==8:
		verify(g.won and g.free_available,"Ending and replay")
		for slips in g.fragments():
			for entry in slips:verify(entry.open,"Found paper")
		g.command("travel",0)
		verify(g.stock.done==g.stock.items.size() and g.stock.hand.is_empty(),"First room intact")
		g.start_profile(0,"load")
		verify(g.won and g.counts==[1608,1842,414,492,1362,1686,972,1608],"Campaign reload")
		g.start_profile(1,"free")
		verify(g.free_play and g.unlocked==7 and g.stock.done==0,"Free play reset")
		g.start_profile(2,"new")
		verify(not g.free_play and g.unlocked==0 and g.stock.done==0,"Clean third slot")
		for slips in g.fragments():
			for entry in slips:verify(not entry.open,"Independent paper")
		g.start_profile(0,"load")
		verify(g.won and g.restored==9984,"Separate save slots")
		for slips in g.fragments():
			for entry in slips:verify(entry.open,"Paper persisted")
	save_report()
	print("COMPLETE ",counts," failures ",errors.size()," elapsed ",Time.get_ticks_msec()-root_start)
	g.close_game()

