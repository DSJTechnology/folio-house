extends "route.gd"
## Continuous first-key input test, fixed 60 Hz. Supply a fresh test tag.
## Reads the live positions, ticket data, target, journal focus and counts
## for steering and assertions. Selection follows a known wool spill. This
## tests interaction, not discovery time or unaided human navigation.
## Never restores a snapshot, writes gameplay state, or sets a camera pose.
var start:int
var completed:=[]
var presses:=0
var turns:=0
var steps:=0.
var failures:=0
var captured:={}
var captures:=false

func elapsed():
	return float(Engine.get_process_frames()-start)/60.

func trace(label):
	var line="%6.2f  %s | %s room=%s player=%s hand=%s filed=%s key=%s %s"%[elapsed(),label,g.screen,g.room,g.body.position,g.stock.hand,g.stock.done,g.unlocked,g.target]
	logs.append(line)
	print(line)

func checkpoint(label):
	if not captures or captured.has(label):return
	captured[label]=true
	await shot(label)

func finish(reason=""):
	if not reason.is_empty():
		failures+=1
		trace("FAIL "+reason+" note="+str(g.ui.note)+" ui="+str([g.ui.sub,g.ui.pick,g.ui._page,g.ui.hits.size()]))
	else:
		trace("PASS first key")
	trace("Totals: %d interactions, %d turns, %.2f m walked, IDs %s"%[presses,turns,steps,completed])
	save_trace()
	await end_audio()
	quit()

func press(k,down):
	var e:=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=down
	Input.parse_input_event(e)

func pan(y,p):
	var delta:=Vector2(wrapf(g.yaw-y,-PI,PI),g.pitch-p)
	var frames:=clampi(ceili(delta.length()*18),9,51)
	for j in frames:
		var v:=smoothstep(0.,1.,(j+1.)/frames)-smoothstep(0.,1.,float(j)/frames)
		var motion:=InputEventMouseMotion.new()
		motion.relative=delta*v/.00205
		motion.screen_relative=motion.relative
		Input.parse_input_event(motion)
		await process_frame
	turns+=1
	await wait_sec(.092)

func aim(at:Vector3):
	var d:Vector3=(at-g.cam.global_position).normalized()
	await pan(atan2(-d.x,-d.z),asin(d.y))

func walk(k,axis,goal):
	# West-facing WASD along the unobstructed strip on the window side of the trolley.
	await pan(PI*.5,-.34)
	var initial:Vector3=g.body.position
	var sign_:int=signf(goal-initial[axis])
	press(k,true)
	for i in 210:
		await process_frame
		var v=absf(g.body.velocity[axis])
		if sign_*(goal-g.body.position[axis])<v*v/43.+.018:break
	press(k,false)
	await wait_sec(.31)
	steps+=g.body.position.distance_to(initial)
	trace("Walk "+OS.get_keycode_string(k)+" to "+str(goal))
	return absf(g.body.position[axis]-goal)<.19

func gather(n:int):
	var s=g.stock
	var options:=[]
	for item in s.items:
		if item.kind!="yarn" or item.damaged or item.place!="loose":continue
		var p:Vector3=item.xf.origin
		if p.distance_to(g.cam.global_position)>2.21:continue
		var d:Vector3=p-g.cam.global_position
		options.append([atan2(-d.x,-d.z),item.id])
	options.sort()
	for pair in options:
		if s.hand.size()>=n:break
		var it=s.items[pair[1]]
		if it.place!="loose":continue
		await aim(it.xf.origin)
		var id=g.target.get("id",-1)
		if id<0 or s.items[id].kind!="yarn" or s.items[id].damaged:continue
		var taken=s.hand.size()
		await key(KEY_E,.33)
		presses+=1
		if s.hand.size()!=taken+1 or not s.hand.has(id):return false
		trace("E pick %d -> %s"%[id,s.rows[s.items[id].slot].code])
		if taken==0 and not completed.size():
			await key(KEY_R,.72)
			await checkpoint("inspection")
			await key(KEY_R,.39)
	await checkpoint("loaded"+str(completed.size()))
	return s.hand.size()==n

func file_all():
	var s=g.stock
	while not s.hand.is_empty():
		var it=g.held()
		var row=s.rows[it.slot]
		await aim(row.frame*Vector3(0,.136,.221))
		if g.target.get("s",-1)!=it.slot:
			trace("missed "+row.code)
			return false
		if s.done==0:await checkpoint("address")
		var prior=s.done
		await key(KEY_E,.54)
		presses+=1
		if s.done!=prior+1 or it.place!="shelf" or not row.items.has(it.id) or not it.credited or completed.has(it.id):return false
		completed.append(it.id)
		trace("E file %d in %s"%[it.id,row.code])
		if s.done<20 and g.unlocked:return false
	return true

func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	captures=DisplayServer.get_name()!="headless"
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.review_intro=true
	g.run_id=tag
	start=Engine.get_process_frames()
	root.add_child(g)
	await wait_sec(1.31)
	trace("Title")
	if g.screen!="title" or g.descriptions[0]!="":return await finish("A fresh test tag is required")
	await checkpoint("title")
	await key(KEY_ENTER,.52)
	if g.ui.sub!="slots":return await finish("New journal menu")
	await key(KEY_ENTER,1.36)
	trace("Volume I")
	if g.screen!="play" or not g.active or g.stock.done!=0 or g.room or g.free_play:return await finish("Begin")
	await key(KEY_J,.44)
	for j in 3:await key(KEY_RIGHT,.32)
	await key(KEY_ENTER,.34)
	await key(KEY_ENTER,.67)
	trace("Acquired tray")
	if not g.gear[0] or g.capacity()!=6 or g.cash!=0:return await finish("Equipment")
	await checkpoint("equipment")
	await key(KEY_J,.39)
	if not await walk(KEY_W,0,-2.5):return await finish("West off entry")
	if not await walk(KEY_D,2,6.49):return await finish("First spill")
	if not await gather(6):return await finish("Entry bundles")
	if not await walk(KEY_W,0,-4.92):return await finish("Past trolley")
	if not await walk(KEY_D,2,0.):return await finish("Wall aisle")
	if not await file_all():return await finish("First load")
	for load_size in [6,8]:
		if not await walk(KEY_S,0,-3.27):return await finish("East to second spill")
		if not await walk(KEY_A,2,1.68):return await finish("South to second spill")
		if not await gather(load_size):return await finish("Second spill")
		if not await walk(KEY_W,0,-4.92):return await finish("Back to aisle")
		if not await walk(KEY_D,2,0.):return await finish("At shelves")
		if not await file_all():return await finish("Filing load")
	if completed.size()!=20 or g.restored!=20 or g.stock.done!=20 or g.unlocked!=1:return await finish("Key award")
	trace("Unlocked "+g.Deeds.NAMES[g.unlocked])
	await checkpoint("key")
	await wait_sec(1.)
	await key(KEY_J,.48)
	await key(KEY_DOWN,.65)
	await checkpoint("next")
	trace("Journal selection "+str(g.ui._room))
	if g.ui._room!=1:return await finish("Room choice")
	await key(KEY_ENTER,1.7)
	if g.screen!="play" or g.room!=1 or g.stock.done!=0 or g.counts[0]!=20 or g.unlocked!=1 or g.restored!=20:return await finish("Travel")
	await checkpoint("arrived")
	await finish()
