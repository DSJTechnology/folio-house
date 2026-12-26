extends Node3D
const Postbox=preload("res://postbox.gd")
const Deeds=preload("res://deeds.gd")
# A letter belongs to its accession even after a case is reindexed. The
# two columns of the save record already remember if it was read or filed.
const MEMORIES=[[0,267,329],[68,873,1105],[8,207,397],[35,287,466],[349,767,1347],[59,782,837],[59,774,911],[192,801,846]]
const PAPERS=preload("res://fragments.gd").TEXT
var deeds=Deeds.new()
var slot=-1
var snapshots={}
var counts=[0,0,0,0,0,0,0,0]
var photo={}
var survey=preload("res://salvage.gd").new()
var checks=[false,false,false,false,false,false,false,false]
var free_play=false
var unlocked=0
var free_available=false
var won=false
var total_play=0.0
var since_save=0.0
var save_thread=Thread.new()
var close_queued=false
var review_intro=false
var descriptions=["","",""]
var tag_notes=[]
var clip=-1
var pending_swap=[]
var needles
var tab_age=-1.0
var tab_choice=0
var tab_back=false
var tab_entries=[]
var salt=0
const Stock=preload("res://stock.gd")
const Book=preload("res://journal.gd")
const House=preload("res://house.gd")
const Sound=preload("res://sound.gd")
var cfg=Book.DEFAULTS.duplicate(true)
var sound
var ui
var scene
var house
var passage
var stock
var body:CharacterBody3D
var cam:Camera3D
var shape:CollisionShape3D
var grip
var craft
var palm
var screen="play"
var room=0
var target={}
var selected=-1
var pitch=-.065
var yaw=0.0
var lowered=false
var examining=false
var zoom=false
var spin=Vector3.ZERO
var step=0.0
var pulse=0.0
var last_hand=-99
var moving=""
var stride=PhysicsShapeQueryParameters3D.new()
var last_focus=-1
var push_hull=BoxShape3D.new()
var wheels_blocked=false
var ladder_y=0.0
var show_hud=true
var elapsed=0.0
var ticks=0.0
var label_row=-1
var home=Vector3(-.8,.01,7.7)
var xp=[0,0,0,0,0,0,0,0]
var gear=[false,false,false,false,false,false,false,false]
var cash=2
var restored=0
var values={}
var work_timer=0.0
var work_id=-1
var bench_action=false
var thread_lead
var active=false
var input_lock=false
var review=false
var run_id=""
var events=[]
func _ready():
	var opt=OS.get_cmdline_user_args()
	if not review and opt.size()>=3 and opt[0]=="--folio-test" and opt[1] in ["route","closeup","journey","first_key","frame","push","labels","bench","film","last","craftplay","weights","actions","porter","carriers","socket","link","stress","replay","reorder","trestle_test","lists","cards","exchange","pairs","visitor","mail","visit_return"]:
		var path="res://checks/"+opt[1]+".gd"
		if ResourceLoader.exists(path):
			process_mode=Node.PROCESS_MODE_DISABLED
			var driver=load(path).new()
			if opt[1] in ["frame","journey","stress"]:get_window().size=Vector2i(1920,1080)
			if opt[1] in ["frame","stress"]:DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			add_child(driver)
			return
	print("Folio House  |  ",Engine.get_version_info().string,"  |  ",RenderingServer.get_video_adapter_name())
	process_mode=Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit=false
	if review:
		deeds.prefix="user://tests/"
		DirAccess.make_dir_recursive_absolute(deeds.prefix)
	if run_id!="":
		deeds.prefix="user://tests/"+run_id+"/"
		DirAccess.make_dir_recursive_absolute(deeds.prefix)
	if not review and DisplayServer.get_name()!="headless":
		var desktop=DisplayServer.screen_get_usable_rect()
		var factor=minf(1.0,minf((desktop.size.x-32.0)/1600,(desktop.size.y-60.0)/900))
		if factor<.999:
			get_window().size=Vector2i(Vector2(1600,900)*factor)
			get_window().position=desktop.position+(desktop.size-get_window().size)/2
	read_profiles()
	sound=Sound.new()
	add_child(sound)
	sound.setup(cfg)
	ui=Book.new()
	add_child(ui)
	ui.command.connect(command)
	load_room(0)
	if review and not review_intro:
		switch_to("play")
	else:switch_to("title")
func load_room(r,snap={}):
	if scene:
		remove_child(scene)
		scene.queue_free()
	room=r
	passage=null
	last_focus=-1
	examining=false
	selected=-1
	moving=""
	ladder_y=0
	lowered=false
	zoom=false
	work_timer=0
	work_id=-1
	bench_action=false
	thread_lead=null
	last_hand=-99
	home=Vector3(-.8,.01,7.7)
	yaw=0
	pitch=-.065
	scene=Node3D.new()
	scene.process_mode=Node.PROCESS_MODE_PAUSABLE
	add_child(scene)
	house=House.new()
	house.build(scene,r)
	sound.acoustics(r,house.hearths)
	stock=Stock.new()
	scene.add_child(stock)
	stock.setup(house,r,sound,snap,salt)
	pending_swap=[]
	clip=snap.get("clip",-1)
	if clip>=stock.rows.size():clip=-1
	craft=preload("res://craft.gd").new()
	scene.add_child(craft)
	craft.setup(stock.fit)
	craft.equip(gear)
	for row in stock.rows:inscribe(row)
	body=CharacterBody3D.new()
	body.collision_layer=8
	body.collision_mask=5
	body.floor_snap_length=.32
	body.floor_max_angle=deg_to_rad(48)
	body.safe_margin=.001
	body.position=home
	shape=CollisionShape3D.new()
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=.225
	shape.shape.height=1.76
	shape.position.y=.88
	body.add_child(shape)
	stride.collision_mask=2
	stride.shape=CapsuleShape3D.new()
	stride.shape.radius=.164
	stride.shape.height=1.17
	scene.add_child(body)
	cam=Camera3D.new()
	cam.position.y=1.65
	cam.near=.017
	cam.far=55
	cam.keep_aspect=Camera3D.KEEP_WIDTH
	cam.fov=cfg.fov
	cam.current=true
	body.add_child(cam)
	cam.rotation.x=pitch
	if snap.has("player"):
		body.position=snap.player
		yaw=snap.yaw
		pitch=snap.pitch
		lowered=snap.crouch
		body.rotation.y=yaw
		cam.rotation.x=pitch
	grip=Node3D.new()
	cam.add_child(grip)
	update_grip()
	needles=null
	if r==2:
		needles=preload("res://needles.gd").new()
		scene.add_child(needles)
		needles.setup(self,snap.get("needles",{}))
	apply()
func switch_to(name_):
	tab_age=-1.0
	tab_entries=[]
	var base={"settings":cfg,"slots":descriptions,"free":free_available,"controls":Deeds.CONTROLS}
	if name_=="journal":
		base.merge(journal_data(),true)
	if name_=="label":
		base.merge({"name":stock.rows[label_row].nick,"code":stock.rows[label_row].code})
	if name_=="ending":base.closing=Deeds.CLOSING
	screen=name_
	ui.visible=show_hud or screen!="play"
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if screen=="play" and not review else Input.MOUSE_MODE_VISIBLE
	ui.show_screen(screen,base)
	if screen=="journal":photograph(false)
	get_tree().paused=screen not in ["play","title"]
	if screen!="play":
		zoom=false
		sound.wheels(Vector3.ZERO,0)
		moving=""
		ui.note_time=0
	else:hud()
func command(action,payload):
	match action:
		"resume":switch_to("play")
		"settings":
			cfg=payload.duplicate(true)
			apply()
			store_options()
		"quit":close_game()
		"turn":sound.play("page")
		"sweep":call_porter()
		"clip":
			clip=payload
			values.erase(Postbox.where(room))
		"follow":
			clip=-1
			values[Postbox.where(room)]=payload
		"new","free","load":
			if active:save_now(true)
			start_profile(payload,action)
		"label":
			var row=stock.rows[label_row]
			row.nick=payload.left(12)
			inscribe(row)
			check_progress()
			switch_to("play")
			sound.play("page")
		"travel":
			if free_play or payload<=unlocked:
				var via=passage!=null
				if not save_now(true):return
				load_room(payload,snapshots.get(payload,{}))
				if via:threshold()
				switch_to("play")
				arrival()
				save_now(true)
		"buy":
			var i=int(payload)
			if not gear[i] and cash>=TOOLS[i][2]:
				cash-=TOOLS[i][2]
				gear[i]=true
				craft.equip(gear)
				if work_timer<=0:update_grip()
				sound.play("open")
				switch_to("journal")
				save_now(true)
		"save":
			switch_to("play")
			save_now(false)
		"title":
			if active and not save_now(true):return
			active=false
			salt=0
			load_room(0)
			switch_to("title")
func apply():
	sound.adjust(cfg)
	if not review:
		var wm=DisplayServer.WINDOW_MODE_FULLSCREEN if cfg.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode()!=wm:DisplayServer.window_set_mode(wm)
	get_viewport().msaa_3d=[0,1,2][cfg.quality]
	get_viewport().scaling_3d_scale=[.7,.85,1.0][cfg.quality]
	var we=scene.get_node_or_null("WorldEnvironment")
	if we:
		we.environment.ssao_enabled=cfg.quality>0
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		close_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_inside_tree() and active and not review and screen=="play":
		switch_to("pause")
func key(n):return OS.get_keycode_string(cfg.binds[n])
func _input(e):
	if screen!="play" or not cam or input_lock:return
	if e is InputEventMouseMotion:
		var d=e.relative*cfg.sensitivity*.00205
		if examining:
			spin.y-=d.x*4
			spin.x=clampf(spin.x-d.y*4,-PI,PI)
		else:
			yaw-=d.x*(.37 if zoom else 1)
			pitch=clampf(pitch-d.y*(-1 if cfg.invert_y else 1)*(.37 if zoom else 1),-1.542,1.51)
			body.rotation.y=yaw
			cam.rotation.x=pitch
		return
	if work_timer>0 and (e is InputEventMouseButton or (e is InputEventKey and e.keycode not in [KEY_ESCAPE,KEY_J,KEY_F5])):return
	if needles and needles.input_event(e):return
	if tab_age>=0:
		if e is InputEventKey and e.keycode==KEY_TAB and not e.pressed:
			choose_from_hand((stock.hand.size()-1 if tab_back else 1) if tab_age<.23 else tab_choice)
			return
		if e is InputEventKey and e.pressed and not e.echo:
			if e.keycode==KEY_ESCAPE:
				tab_age=-1.0
				hud()
				return
			if e.keycode>=KEY_1 and e.keycode<=KEY_9:
				var number=e.keycode-KEY_1
				if number<stock.hand.size():choose_from_hand(number)
				return
			if e.keycode not in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_SHIFT,KEY_CTRL]:return
		if e is InputEventMouseButton and e.pressed:
			if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				tab_age=.25
				tab_choice=posmod(tab_choice+(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1),maxi(1,stock.hand.size()))
				hud()
			if e.button_index==MOUSE_BUTTON_LEFT:choose_from_hand(tab_choice)
			return
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT:zoom=e.pressed
		if not e.pressed:return
		if e.button_index==MOUSE_BUTTON_LEFT:use()
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:cycle(-1)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:cycle(1)
	if not (e is InputEventKey) or not e.pressed or e.echo:return
	var k=e.keycode
	if stock.caddies.carrying!="" and k not in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_ESCAPE,KEY_P,KEY_F5,KEY_J,cfg.binds["Crouch"]]:
		if k in [KEY_F,cfg.binds["Set down"],cfg.binds["Use"]]:stock.caddies.place(self)
		return
	if k==KEY_ESCAPE:
		if examining:examine()
		elif moving!="":moving=""
		elif ladder_y>0:ladder_y=0
		else:switch_to("pause")
	elif k==KEY_J:switch_to("journal")
	elif k==KEY_6 and not passage:
		switch_to("journal")
		if held() and held().id in MEMORIES[room]:ui.info.slip=MEMORIES[room].find(held().id)
		ui._activate("page",7)
	elif k==KEY_5 and not passage:
		switch_to("journal")
		ui.postbox.open(ui)
	elif k==KEY_1 and not passage:
		var s=working_row()
		switch_to("journal")
		ui.shelf_list.open_page(ui,s if s>=0 else clip)
	elif k==KEY_4 and not passage and not examining:stock.desk.unfold(self)
	elif k==KEY_3 and not passage and not examining:swap_address()
	elif k==KEY_2 and not passage:
		pending_swap=[]
		var s=working_row()
		clip=s if s>=0 and s!=clip else -1
		values.erase(Postbox.where(room))
		sound.play("page")
		ui.notify("Pinned    "+stock.rows[clip].code+"   ·   1   View set" if clip>=0 else "Pin removed")
	elif k==cfg.binds["Crouch"]:lowered=not lowered
	elif k==cfg.binds["Inspect"]:examine()
	elif k==cfg.binds["Use"]:use()
	elif k==cfg.binds["Set down"]:drop()
	elif k==KEY_TAB and stock.hand.size()>1:
		tab_age=0.0
		tab_choice=0
		tab_back=e.shift_pressed
		tab_entries=[]
		for id in stock.hand:
			var it=stock.items[id]
			var code=stock.rows[it.slot].code
			var about=it.author+"   ·   "+it.detail
			if it.damaged:about=("Loose spine" if it.kind=="book" else "Tangled")+"   ·   "+about
			tab_entries.append({"name":it.title,"code":code,"hue":it.colour,"about":about,"bad":it.damaged,"kind":it.kind,"slot":it.slot})
	elif k==KEY_F:special()
	elif k==KEY_T:
		if target.get("tag","")=="case" and not examining:stock.caddies.swing()
		else:sort_rule()
	elif k==KEY_P:
		show_hud=not show_hud
		ui.visible=show_hud
	elif k==KEY_G:gather()
	elif k==KEY_SPACE:ladder_y=0
	elif k==KEY_L:edit_label()
	elif k==KEY_H:catalogue_case()
	elif k==KEY_F5:save_now()
	elif k==KEY_Z:zoom=not zoom
	elif k==KEY_B:bundle()
	elif k==KEY_X:shift_hand()
	elif k==KEY_V:rummage()

# Swept shin-to-shoulder volume. Clear low scatter while respecting tall piles.
func step_clear(dt):
	var motion=Vector3(body.velocity.x,0,body.velocity.z)*dt
	if motion.length_squared()<.0000001:return
	var h=clampf(cam.position.y-.27,.364,1.17)
	if absf(h-stride.shape.height)>.005:stride.shape.height=h
	stride.transform=Transform3D(Basis.IDENTITY,body.position+Vector3.UP*(.278+h*.5))
	stride.motion=motion
	var world=get_world_3d().direct_space_state
	var fraction=world.cast_motion(stride)[0]
	if fraction>=.999:return
	var trial=motion.slide(Vector3.RIGHT)
	if absf(motion.x)>absf(motion.z):trial=motion.slide(Vector3.BACK)
	for i in 2:
		stride.motion=trial
		if trial.length_squared()>.0000002 and world.cast_motion(stride)[0]>.999:
			body.velocity.x=trial.x/dt
			body.velocity.z=trial.z/dt
			return
		trial=motion-trial
	body.velocity.x*=maxf(.0,fraction-.035)
	body.velocity.z*=maxf(.0,fraction-.035)
func _physics_process(dt):
	if not cam or screen!="play":return
	var v=Vector3(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),0,float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W))).normalized()
	if examining or work_timer>0:v=Vector3.ZERO
	var weight=0.0
	for id in stock.hand:
		var it=stock.items[id]
		weight+=it.size.x*it.size.y*it.size.z*660 if it.kind=="book" else .08
	weight=minf(.5,weight*.083)
	var speed=(4.48 if Input.is_key_pressed(KEY_SHIFT) else 2.94)*(1-weight)
	if lowered or moving!="" or stock.caddies.carrying!="":speed*=.53
	var dir=body.basis*v*speed
	var start=body.position
	if moving=="ladder":dir=Vector3(0,0,dir.z)
	var accel=dt*(22 if v.length_squared()<.01 else 15)*(1-weight)
	body.velocity.x=move_toward(body.velocity.x,dir.x,accel)
	body.velocity.z=move_toward(body.velocity.z,dir.z,accel)
	body.velocity.y=maxf(-13,body.velocity.y-18*dt)
	if ladder_y>0:
		body.velocity=Vector3.ZERO
		if v.z>0 or absf(v.x)>.5:ladder_y=0
		else:body.position.y=move_toward(body.position.y,ladder_y,dt*1.8)
	else:
		step_clear(dt)
		body.move_and_slide()
	if body.position.y< -1.2:body.position=home
	var crouch=(lowered or Input.is_key_pressed(KEY_CTRL)) and ladder_y<=0
	var new_h=move_toward(cam.position.y,.605 if crouch else 1.65,dt*4.6)
	shape.shape.height=new_h+.11
	shape.position.y=shape.shape.height*.5
	if moving!="":move_equipment(start)
	var walked=start.distance_to(body.position)
	if moving!="":
		var equipment=stock.fit.ladder if moving=="ladder" else stock.fit.cart
		sound.wheels(equipment.position,walked/dt)
	elif sound.rolling.playing:sound.wheels(Vector3.ZERO,0)
	if body.is_on_floor():
		step+=walked
		pulse+=walked
		if step>.72*(.75 if crouch else 1.0):
			step=0
			sound.play("step",body.position,-5 if not crouch else -12)
	cam.position.y=new_h
	cam.h_offset=0 if cfg.reduced_motion else sin(pulse*4.36)*minf(walked*.16,.01)
	find_target()
	if work_timer>0:
		work_timer-=dt
		if work_timer<=0:complete_treatment()
func _process(dt):
	if not cam or screen!="play":return
	if tab_age>=0:tab_age+=dt
	elapsed+=dt
	if active:
		total_play+=dt
		since_save+=dt
		if save_thread.is_started() and not save_thread.is_alive():finish_backup()
		if since_save>55.0:save_now(true,true)
	ticks+=dt
	var lens=cfg.fov*(.39 if zoom and not examining else 1.0)
	if examining and held():lens=54.0 if held().kind=="die" else 85.0
	cam.fov=lerpf(cam.fov,lens,1-exp(-19*dt))
	if stock.caddies.carrying!="":stock.caddies.carry(self,dt)
	if not stock.hand.is_empty() and not bench_action:
		var it=held()
		var transform_=carry_pose(it)
		if not cfg.reduced_motion:
			transform_.origin+=Vector3(cam.h_offset*1.55,sin(pulse*8.72)*.0027+.0014*sin(elapsed*2.33),0)
		if examining:
			transform_=Transform3D(Basis.from_euler(spin)*Basis(Vector3.UP,-PI/2 if it.kind=="book" else 0.0),craft.inspect_position(it))
			if it.kind!="die":
				var vp=get_viewport().get_visible_rect().size
				var f=tan(deg_to_rad(42.5))*minf(.575,vp.y/vp.x)
				var reach=it.size.length()*.5*sqrt(1.0+1.17/(f*f))
				transform_.origin.z=minf(transform_.origin.z,-reach)
		if zoom and not examining:transform_.origin.y-=.23
		if not examining:
			var aim=transform_.origin
			var reach=aim.length()+(.22 if stock.hand.size()>1 else .092)
			var q=PhysicsRayQueryParameters3D.create(cam.global_position,cam.to_global(aim.normalized()*reach),5)
			var block=get_world_3d().direct_space_state.intersect_ray(q)
			if block:
				var ratio=clampf(cam.global_position.distance_to(block.position)/reach,.29,1)
				transform_.origin*=ratio
				transform_.origin.y-=(1-ratio)*.42
				transform_.basis=Basis(Vector3.RIGHT,-.7*(1-ratio))*transform_.basis
		grip.transform=grip.transform.interpolate_with(transform_,clampf(1-exp(-dt*(17 if not cfg.reduced_motion else 48)),0,1))
	if ticks>.055:
		ticks=0
		sound.near(cam.global_position)
		hud()
func carry_pose(it):
	var dist=.45
	var theta=tan(deg_to_rad(float(cfg.fov))*.5)
	var turn=-PI/2 if it.kind=="book" else 0.0
	return Transform3D(Basis.from_euler(craft.angle(it,gear,stock.hand.size()))*Basis(Vector3.UP,turn),Vector3(.70*theta*dist,-.40*theta*dist,-dist)+craft.offset(it,gear,stock.hand.size()))
func held():
	return stock.items[stock.hand[0]] if stock.hand.size() else null
func choose_from_hand(index):
	tab_age=-1.0
	if index>0 and index<stock.hand.size():
		stock.hand=stock.hand.slice(index)+stock.hand.slice(0,index)
		sound.play("page",Vector3.INF,-6)
		update_grip()
		if examining:read_piece(held())
	hud()
func cycle(dir):
	if stock.hand.size()<2 or work_timer>0:return
	if dir==1:stock.hand.push_back(stock.hand.pop_front())
	else:stock.hand.push_front(stock.hand.pop_back())
	sound.play("page",Vector3.INF,-6)
	update_grip()
	if examining:read_piece(held())
func update_grip(start=null):
	grip.set_as_top_level(false)
	for child in grip.get_children():
		grip.remove_child(child)
		child.queue_free()
	var it=held()
	if it==null:
		examining=false
		craft.held(grip,gear,null,0)
		return
	var model=stock.art.model(it)
	grip.add_child(model)
	var p=carry_pose(it)
	grip.transform=p
	if start!=null and not cfg.reduced_motion:
		grip.global_transform=start
	var h=.0
	for j in range(1,stock.hand.size()):
		var other=stock.items[stock.hand[j]]
		var m=stock.art.model(other)
		grip.add_child(m)
		if it.kind=="die" and other.kind=="die":
			m.position=Vector3(((j+1)/2)*.028*(1 if j%2 else -1),0,-.014*(j%3))
		elif it.kind=="book" and other.kind=="book":
			h+=(stock.items[stock.hand[j-1]].size.x+other.size.x)*.5
			m.position=Vector3(-h,0,0)
		else:
			m.position=Vector3(.04*(j%3-1),-.06-.043*floorf(j/3.0),-.03)
	craft.held(grip,gear,it,stock.hand.size())
	if it.kind=="die" and not (gear[4] and stock.hand.size()>1) and not (gear[0] and stock.hand.size()>2):stock.fit.pocket(grip,it)
	craft.inspect(grip,examining)
	spin=Vector3(.04,-.14,-.02)
func cast(length_,mask):
	var o=cam.global_position
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o,o-cam.global_basis.z*length_,mask))
func find_target():
	stock.fit.retract()
	if examining:return
	var hit=cast(2.25,3 if ladder_y>0 else 7)
	var id=-1
	target={}
	var c=hit.get("collider",null)
	if c:
		id=c.get_meta("item",-1)
		var tag=c.get_meta("tag","")
		if tag=="bay":
			var b=c.get_meta("bay")
			var p=c.to_local(hit.position)
			var ix=clampi(floori((p.y-.116)/stock.fit.PITCH),0,5)
			var s=b*6+ix
			target={"tag":tag,"s":s,"x":p.x}
			if stock.rows[s].kind=="die":
				for r in range(b*6,b*6+6):
					var row=stock.rows[r]
					if not row.open:continue
					var eye=row.frame.affine_inverse()*cam.global_position
					var v=row.frame.basis.inverse()*-cam.global_basis.z
					if v.z>-.04:continue
					var q=eye+v*((.319-eye.z)/v.z)
					if q.y>.065 and q.y<.201 and absf(q.x)<.594:
						s=r
						target.s=r
						target.x=q.x
						break
				target.socket=clampi(roundi(target.x/.149)+3,0,6)
			var it=held()
			if it and it.slot==s and not it.damaged:
				if it.kind=="die" and stock.rows[s].open:stock.fit.locate_socket(stock.rows[s],it.rank)
				else:stock.preview(stock.rows[s],it,p.x)
			elif not it and stock.rows[s].items.size():
				id=closest(stock.rows[s])
				if id>=0:target.lift=id
		elif tag=="passage":target={"tag":tag,"wing":c.get_meta("wing")}
		elif not tag.is_empty():target={"tag":tag,"p":hit.position}
		elif hit.position.distance_to(house.door)<1.22:target={"tag":"door"}
	if id==-1 and target.is_empty() and cfg.assist:
		var o=cam.global_position
		var d=-cam.global_basis.z
		var reach=minf(2.18,hit.get("position",o+2.2*d).distance_to(o)+.07)
		var best=.17
		for uid in stock.bodies:
			var it=stock.items[uid]
			if it.kind=="book":continue
			var rel=it.xf.origin-o
			var l=rel.dot(d)
			if l>reach or l<=.05:continue
			var radius=.12 if it.kind=="die" else .094
			var e=(rel-d*l).length()
			if e<radius and e<best:
				id=uid
				best=e
	if id>=0 and not target.has("lift"):target={"tag":"item","id":id}
	if needles and (target.is_empty() or needles.held_id>=0):
		var candidate=needles.aim(hit)
		if not candidate.is_empty():
			id=-1
			target=candidate
	var focus=target.get("s",-1)
	if focus!=last_focus:
		if last_focus!=-1:stock.rows[last_focus].label.modulate=Color("362116")
		if focus!=-1:stock.rows[focus].label.modulate=Color("a72713")
		last_focus=focus
	if id!=selected:
		if selected>=0:stock.art.highlight(stock.items[selected],false)
		if id>=0:stock.art.highlight(stock.items[id],true)
		selected=id
func examine():
	if not held() or work_timer>0:return
	examining=not examining
	craft.inspect(grip,examining)
	spin=Vector3(.08,-.07,-.05)
	var it=held()
	sound.play("page" if it.kind=="book" else it.kind,Vector3.INF,-5)
	if examining:read_piece(it)
	else:update_grip()
func read_piece(it):
	if not it.examined:
		if it.id in MEMORIES[room]:ui.notify("Paper found    ·    6   Read")
		it.examined=true
		practice({"book":0,"yarn":2,"die":4}[it.kind])
func capacity():
	return 3+3*int(skilled(6))+3*int(gear[0])
func pick(it):
	if stock.hand.size()>=capacity():
		ui.notify("Hands full  ·  Set something down first")
		return false
	var start=it.xf
	if selected>=0:
		stock.art.highlight(stock.items[selected],false)
		selected=-1
	stock.take(it)
	if ui.note.begins_with("Look down"):ui.note_time=0
	if not it.handled:
		it.handled=true
		practice(6)
	update_grip(start)
	sound.play("slide" if it.kind=="book" else it.kind,start.origin,-3)
	return true
func drop():
	var it=held()
	if not it or work_timer>0:return
	examining=false
	var ray=cast(1.49,3)
	var point=ray.get("position",cam.global_position-cam.global_basis.z*.88)
	var normal=ray.get("normal",Vector3.ZERO)
	var b=Basis(Vector3.UP,yaw)
	if it.kind=="book":b=b*Basis(Vector3.BACK,PI*.5)
	var extent=it.size.x*.5 if it.kind=="book" else it.size.y*.5
	point+=normal*(extent+.026 if normal.y>.9 else .21)
	stock.release_item(it,Transform3D(b,point),-cam.global_basis.z*(.11 if ray else .7))
	update_grip()
func use():
	if work_timer>0:return
	if needles and needles.use():return
	if stock.caddies.carrying!="":
		stock.caddies.place(self)
		return
	if examining:
		examine()
		return
	if moving!="":
		moving=""
		sound.play("brake")
		return
	find_target()
	var it=held()
	match target.get("tag",""):
		"item":pick(stock.items[target.id])
		"bay":
			var row=stock.rows[target.s]
			if row.kind=="die" and not row.open:
				drawer(row)
				return
			if not it:
				if row.items.size():
					var id=closest(row)
					if id>=0:pick(stock.items[id])
					else:ui.notify("Empty compartment")
				elif row.kind=="die":drawer(row)
				return
			if it.damaged:
				ui.notify("Tangled  ·  Find the winder" if it.kind=="yarn" else "Loose spine  ·  Find the book press")
				return
			if it.kind=="die" and target.s==it.slot and not cfg.assist and target.socket!=it.rank:
				ui.notify("Seat "+it.faces+"   ·   Socket "+str(it.rank+1))
				return
			if stock.shelve(it,target.s,grip.global_transform,target.x):
				ui.notify("Filed   ·   "+it.title+"     "+row.code)
				ui.note_time=1.35
				filed(it)
				update_grip()
			else:
				ui.notify("Try  "+stock.rows[it.slot].code+"   ·   "+stock.rows[it.slot].title)
				grip.position.z+=.04
		"bench":treat()
		"cart":cart_action()
		"trestle":stock.desk.use(self,target.p)
		"case","basket":stock.caddies.use(self,target.tag)
		"ladder":
			if ladder_y>0:ladder_y=0.0
			else:climb()
		"stool":right_stool()
		"door":enter_link()
		"passage":
			if target.wing<=unlocked:
				sound.play("oak",Vector3.INF,-3)
				command("travel",target.wing)
			else:
				sound.play("latch",Vector3.INF,-5)
				ui.notify("Earn this key in "+Deeds.NAMES[target.wing-1])
		_:
			if it:ui.notify(key("Set down")+"   Set down     ·     Aim at a case to file")
func threshold():
	body.position=home
	body.velocity=Vector3.ZERO
	yaw=0
	pitch=-.065
	lowered=false
	body.rotation.y=0
	cam.rotation.x=pitch
	cam.position.y=1.65
func enter_link(resume={}):
	if held():
		ui.notify("Set down the collection before leaving")
		return
	if stock.caddies.carrying!="" or passage:return
	counts[room]=stock.done
	passage=preload("res://passage.gd").new()
	passage.position=Vector3(30,0,0)
	scene.add_child(passage)
	passage.build(unlocked,counts)
	threshold()
	body.position=resume.get("p",Vector3(30,.015,5.5))
	yaw=resume.get("yaw",0.0)
	pitch=resume.get("pitch",.018)
	body.rotation.y=yaw
	cam.rotation.x=pitch
	target={}
	sound.play("oak",Vector3.INF,-3)
	ui.notify("The Link Gallery    ·    "+key("Use")+"   Open a door")
func closest(row):
	var id=row.items[0]
	var d=99.0
	for uid in row.items:
		var x=(row.frame.affine_inverse()*stock.items[uid].xf.origin).x
		if absf(x-target.x)<d:
			id=uid
			d=absf(x-target.x)
	if row.kind=="yarn" and d>.09:return -1
	if row.kind=="die" and not cfg.assist and stock.items[id].rank!=target.socket:return -1
	return id
func swap_address():
	if not gear[5] and not skilled(5):
		ui.notify("Complete three sets or acquire the label press")
		return
	var dest=target.get("s",-1)
	var issue=stock.exchange_issue(clip,dest)
	if issue!="":
		pending_swap=[]
		ui.notify(issue)
		return
	var rows=stock.rows
	var message=rows[clip].code+"   ↔   "+rows[dest].code
	if pending_swap!=[clip,dest] or ui.note_time<=0 or not ui.note.begins_with("Exchange"):
		pending_swap=[clip,dest]
		ui.notify("Exchange    "+message+"     ·     3   Confirm")
		return
	if stock.exchange(clip,dest):
		inscribe(rows[clip])
		inscribe(rows[dest])
		clip=dest
		pending_swap=[]
		check_progress()
		ui.notify(rows[clip].title+"    ·    Now at "+rows[clip].code)
		sound.play("page")
		save_now(true,true)
func working_row():
	if target.has("s") and not examining:return target.s
	if held():return held().slot
	if target.get("tag","")=="item":return stock.items[target.id].slot
	return -1
func clipped_row():
	var row=stock.rows[clip]
	var carried=0
	for id in stock.hand:
		if stock.items[id].slot==clip:carried+=1
	var n=row.items.size()
	var line="Shelf   "+row.code+"   ·   %d / %d"%[n,row.capacity]
	if n==row.capacity:line+="   ·   Full"
	elif carried>0:line+="   ·   %d held"%carried
	elif row.capacity-n==1:
		for id in row.ids:
			if stock.items[id].place!="shelf":
				line+="   ·   "+stock.items[id].title
				break
	return line
func arrangement_name(row):
	if row.kind=="yarn":return ["Shade","Lot","Name","Fibre","Own order","Colour","Fibre"][row.mode]
	return Stock.RULES[row.mode]
func hud():
	var it=held()
	var use_k=key("Use")+"   "
	var inspect_k=key("Inspect")+"  Inspect"
	var data={"title":"","hint":"","action":"","code":"","focus":not target.is_empty(),"count":str(stock.done)+" / "+str(stock.items.size())}
	if passage:
		data.count=str(unlocked+1)+" / 8   ·   Rooms open"
		if target.has("wing"):
			data.title=Deeds.NAMES[target.wing]
			data.hint=str(counts[target.wing])+" / "+str(Stock.total(target.wing))
			data.action=use_k+"Enter" if target.wing<=unlocked else "Locked"
		ui.hud(data)
		return
	if tab_age>=.23 and tab_entries.size()==stock.hand.size() and tab_entries.size()>=2:
		data.tray=tab_entries
		data.choice=tab_choice
		data.aim=target.get("s",-1)
		ui.hud(data)
		return
	if clip>=0 and not examining:
		data.clip=clipped_row()
		data.matching=target.get("s",-1)==clip or (target.get("tag","")=="item" and stock.items[target.id].slot==clip)
	elif not examining:Postbox.annotate(self,data)
	if not free_play and room==unlocked and room<7:
		var goal=Deeds.THRESHOLDS[room]
		data.count=str(stock.done)+" / "+str(goal)+"   ·   Next key" if stock.done<goal else str(stock.done)+"   ·   J   Key task"
	if needles and needles.ticket(data):
		ui.hud(data)
		return
	if it:
		data.title=it.title
		data.code=stock.rows[it.slot].code
		data.action=inspect_k+"     "+key("Set down")+"  Set down"
		data.hint=address(it.slot)
		if stock.hand.size()>1:
			data.hint=address(it.slot)+"   ·   "+str(stock.hand.size())+" held"
			data.action="Tab   Cycle    ·    Hold Tab   Choose"
		if it.damaged:data.hint="Winder needed" if it.kind=="yarn" else "Book press needed"
	if examining and it:
		data.action=key("Inspect")+"   Close"
		data.hint="Move mouse to turn"
		if it.id in MEMORIES[room]:data.action+="    ·    6  Read paper"
		if it.damaged:
			var skill=3 if it.kind=="yarn" else 1
			data.hint="F   Treat   ·   Mouse   Turn" if gear[3 if skill==3 else 2] and skilled(skill) else "Use the bench near the entrance"
		elif it.kind=="yarn" and gear[1]:data.hint="Hold right mouse to lower lens"
		data.details=[it.group,it.author,it.detail,"Torn binding" if it.damaged and it.kind=="book" else ("Tangled" if it.damaged else ("Rare issue" if it.rare else "Sound condition")), "Keep at  "+data.code]
		if it.kind=="die":data.details=[it.detail,"Socket "+str(it.rank+1)+" of 7","Keep at  "+data.code]
		ui.hud(data)
		return
	match target.get("tag",""):
		"item":
			var other=stock.items[target.id]
			if it:
				data.action=inspect_k+"    ·    "+(use_k+"Add "+stock.rows[other.slot].code if stock.hand.size()<capacity() else "Tab   Cycle")
				if not it.damaged:data.hint=address(it.slot)+"   ·   %d / %d held"%[stock.hand.size(),capacity()]
			else:
				data.title=other.title
				data.code=stock.rows[other.slot].code
				data.action=use_k+"Pick up"
				data.hint=ticket_info(other)
		"bay":
			var row=stock.rows[target.s]
			data.title=row.title if row.nick=="" else row.nick
			data.code=row.code
			data.hint=str(row.items.size())+" / "+str(row.capacity)+"    ·    "+("F   Drawer" if row.kind=="die" else ("T   " if skilled(5) or gear[6] else "")+arrangement_name(row))
			if row.kind=="die" and not row.open:data.action=use_k+"Open drawer"
			elif it:
				data.action=use_k+"Shelve" if target.s==it.slot else "Needs   "+stock.rows[it.slot].code
				if target.s==it.slot:
					data.title=it.title
					data.hint=row.title+"   ·   "+str(row.items.size())+" / "+str(row.capacity)
					if it.kind=="die":
						data.hint="Socket "+str(it.rank+1)+" of 7"
						data.action=use_k+"Seat "+it.faces if cfg.assist or target.socket==it.rank else "Aim at "+it.faces
				elif row.bay==stock.rows[it.slot].bay:
					data.hint=("Lower" if target.s>it.slot else "Higher")+"   ·   "+stock.rows[it.slot].title
				else:
					data.hint=address(it.slot)
				if it.damaged:data.action="Treat at workbench"
			elif row.items.size():
				var uid=closest(row)
				data.action=use_k+"Take "+stock.items[uid].title if uid>=0 else "Empty compartment"
			else:data.action="H   Case index" if row.kind!="die" and (gear[5] or skilled(5)) else "Vacant"
			if not it and clip>=0 and clip!=target.s and (gear[5] or skilled(5)) and stock.exchange_issue(clip,target.s)=="":
				data.action="3   Exchange with "+stock.rows[clip].code
		"trestle":stock.desk.describe(self,data,target.p)
		"case","basket":stock.caddies.describe(self,data,target.tag)
		"cart":
			data.title="Sorting trolley"
			data.action=(use_k+"Stow") if it else (use_k+"Take" if stock.cart.size() else "Empty")
			data.hint="%d / 12   ·   F   Push"%stock.cart.size()
		"bench":
			data.title="Binding & winding"
			data.action=use_k+"Treat" if it and it.damaged else "For loose spines & tangles"
		"ladder":
			data.title="Library ladder"
			data.action=use_k+"Climb     F   Roll"
		"stool":
			data.title="Workshop stool"
			data.action=use_k+"Set upright"
		"door":
			data.title="The Link Gallery"
			data.action=use_k+"Leave room" if not it else "Set the collection down first"
	if it and target.is_empty() and not examining and not it.damaged:
		var far=cast(4.65,7)
		var bay=far.get("collider")
		if bay and bay.get_meta("tag","")=="bay":
			var b=bay.get_meta("bay")
			var local=bay.to_local(far.position)
			var rank=clampi(floori((local.y-.116)/stock.fit.PITCH),0,5)
			var focused=stock.rows[b*6+rank]
			if stock.rows[it.slot].bay==b:
				data.action="Step closer    ·    Facing "+focused.code
				if b*6+rank==it.slot:data.hint="Right shelf   ·   Move within reach"
			else:data.action="Facing "+focused.code+"   ·   "+address(it.slot)
	if moving!="":
		data.title="Rolling ladder" if moving=="ladder" else "Sorting trolley"
		data.code=""
		data.hint="Move along the rail" if moving=="ladder" else "%d / 12    ·    Walk to roll"%stock.cart.size()
		if wheels_blocked:data.hint="Path blocked   ·   Back up"
		data.action=use_k+"Release"
	if ladder_y>0:data.hint="Space   Step down"
	if work_timer>0:
		data.title=held().title
		data.action="Winding" if held().kind=="yarn" else "Securing binding"
		data.hint=""
	if not it and target.is_empty() and elapsed<38:
		data.title=Deeds.NAMES[room]
		data.action="WASD   Walk     J   Journal"
		data.hint=key("Crouch")+"   Crouch      Right mouse   Focus"
	if stock.caddies.carrying!="":
		var c=stock.caddies
		data.title=c.NAMES[c.carrying]
		data.hint="Clear floor or tabletop"
		data.action=use_k+"Set down"
		data.code=""
		data.focus=c.spot(self)!=null
	ui.hud(data)


const GOALS=[8,3,6,3,7,3,14,8]
const TRADES=[
	["Library science","Read the spine at a glance. B files a stack from the same run."],
	["Conservation","Repair bindings. Carry a bone folder to mend while inspecting."],
	["Textile knowledge","Identify fibre and ply at a glance. B files related shades."],
	["Winding","Wind tangles with the swift during inspection."],
	["Dice identification","Use G on a die to gather its neighbours with matching marks."],
	["Collection care","Complete sets. Reassign shelf order by title, author or date."],
	["Handling","Lift distinct pieces. Carry six and unfold a table with 4."],
	["Workspace","Use the trolley to sort. X selects the next match at a case."]
]
const TOOLS=[
	["Carrying tray","Support three additional objects.",2],
	["Cloth scanner","See name, fibre, lot and weight on the ticket before picking up.",1],
	["Bone folder","Mend in hand with F after you learn conservation.",2],
	["Swift","Wind in hand with F after you master winding.",2],
	["Sorting board","Gather a whole handful of small dice with G.",1],
	["Label press","L names a shelf. H reassigns a vacant case by author, title, year, colour or fibre.",1],
	["Bookends","Unlock manual placement. Press T to switch ordering.",1],
	["Field case","Lift a close stack of books or yarn with G.",3]
]
func skilled(i):return xp[i]>=GOALS[i]
func practice(i):
	xp[i]+=1
	if xp[i]==GOALS[i]:
		cash+=1
		ui.notify(TRADES[i][0]+"   ·   New technique in journal")
func filed(it):
	if not it.credited:
		it.credited=true
		restored+=1
		if restored==1 and not free_play:
			ui.notify("Filed   ·   "+stock.rows[it.slot].code+"      J   Choose equipment")
		if not it.examined:
			if it.id in MEMORIES[room] and restored>1:ui.notify("Paper found    ·    6   Read")
			it.examined=true
			practice({"book":0,"yarn":2,"die":4}[it.kind])
		if restored%35==0:
			cash+=1
			ui.notify("One supply token   ·   J   Equipment")
	var row=stock.rows[it.slot]
	if row.items.size()==row.capacity:
		if not values.has(row.code+str(room)):
			values[row.code+str(room)]=true
			practice(5)
		ui.notify(row.title+"   ·   Set complete")
	Postbox.update(self,it.id)
	check_progress()
	if stock.done==stock.items.size():finished()
func special():
	if examining:
		treat(true)
		return
	if moving!="":
		moving=""
		return
	match target.get("tag",""):
		"bay":
			var row=stock.rows[target.s]
			if row.kind=="die":drawer(row)
			elif not row.items.is_empty() and closest(row)>=0:pick(stock.items[closest(row)])
		"trestle":stock.desk.use(self,target.p,true)
		"case","basket":stock.caddies.lift(self,target.tag)
		"ladder","cart":
			if ladder_y==0:
				wheels_blocked=false
				moving=target.tag
				sound.play("brake",target.p,-7)
		"bench":treat()
func rail_crosses(row,z):
	return row.frame.origin.x<0 and row.frame.origin.y<2.6 and absf(row.frame.origin.z-z)<.86
func drawer(row):
	if not row.open and rail_crosses(row,stock.fit.ladder.position.z):
		ui.notify("Roll the ladder clear   ·   F at the rail")
		return
	stock.toggle(row)
func move_equipment(start):
	var fit=stock.fit
	var delta=body.position-start
	delta.y=0
	if delta.length_squared()<.0000001:return
	wheels_blocked=false
	if moving=="ladder":
		var z=fit.ladder.position.z+delta.z
		if z< -5.98 or z>3.98:wheels_blocked=true
		for row in stock.rows:
			if row.open and rail_crosses(row,z):wheels_blocked=true
		if not wheels_blocked:fit.ladder.position.z=z
	else:
		var xf=fit.cart.transform.translated(delta)
		push_hull.size=Vector3(1.072,1.018,.51)
		var q=PhysicsShapeQueryParameters3D.new()
		q.shape=push_hull
		q.transform=xf.translated_local(Vector3(-.034,.556,0))
		q.exclude=[fit.cart.get_rid()]
		q.collision_mask=7
		wheels_blocked=body.position.y>.14 or not get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()
		if not wheels_blocked:
			fit.cart.transform=xf
			stock.park_cart()
	if wheels_blocked:
		body.position=start
		body.velocity=Vector3.ZERO
func climb():
	body.position=Vector3(-4.97,.03,stock.fit.ladder.position.z)
	ladder_y=.93
	yaw=PI/2
	pitch=-.51
	body.rotation.y=yaw
	cam.rotation.x=pitch
	sound.play("step")
func cart_action():
	if not held():
		if not stock.cart.is_empty():pick(stock.items[stock.cart.back()])
		else:ui.notify("Store up to twelve pieces here   ·   F   Push")
		return
	if stock.cart.size()>=12:
		ui.notify("Trolley full")
		return
	var it=held()
	stock.cart.append(stock.hand.pop_front())
	it.place="cart"
	if not values.has("cart%d.%d"%[room,it.id]):
		values["cart%d.%d"%[room,it.id]]=true
		practice(7)
	stock.park_cart()
	if room==5:check_progress()
	update_grip()
	sound.play("heavy" if it.kind=="book" else it.kind,stock.fit.cart.position)
func right_stool():
	var stool=stock.fit.stool
	if absf(stool.rotation.z)<.05:return
	stool.position.y=0
	stool.rotation.z=0
	sound.play("heavy",stool.position)
	ui.notify("The workbench is ready")
	check_progress()
func treat(portable=false):
	if work_timer>0:return
	var it=held()
	if not it or not it.damaged:
		ui.notify("For loose bindings and tangled yarn")
		return
	var wool=it.kind=="yarn"
	if portable and not (gear[3 if wool else 2] and skilled(3 if wool else 1)):
		ui.notify("Use the workbench by the entrance")
		return
	work_timer=(1.26 if wool else .88) if portable else (1.54 if wool else 1.28)
	ui.note_time=0
	work_id=it.id
	sound.play("yarn" if wool else "slide")
	if portable:craft.treat(grip,wool)
	else:
		var bench=stock.fit.bench
		var part=stock.fit.spindle if wool else stock.fit.press
		bench_action=true
		for j in range(1,grip.get_child_count()):grip.get_child(j).visible=false
		var tw=bench.create_tween()
		var xf=bench.global_transform
		var up=Basis(Vector3.BACK,PI*.5)
		var p=Vector3(.516,.929+it.size.x*.5,0)
		if wool:p=Vector3(-.441,.964+it.size.x*.5,.202)
		grip.set_as_top_level(true)
		var front=p+Vector3(.02,.056,.36)
		if not cfg.reduced_motion:
			tw.tween_property(grip,"global_transform",xf*Transform3D(up,front),.17).set_trans(Tween.TRANS_SINE)
		tw.tween_property(grip,"global_transform",xf*Transform3D(up,p),.18).set_trans(Tween.TRANS_SINE)
		if wool:
			tw.tween_callback(connect_thread.bind(bench,it,p))
			tw.tween_property(part,"rotation:z",part.rotation.z+TAU*2,.96).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		else:
			tw.tween_property(part,"position:y",.948+it.size.x,.24).set_trans(Tween.TRANS_SINE)
			tw.tween_callback(sound.play.bind("heavy",part.global_position,-4))
			tw.tween_interval(.22)
			tw.tween_property(part,"position:y",1.05,.31)
func connect_thread(bench,it,p):
	thread_lead=Node3D.new()
	bench.add_child(thread_lead)
	var c=CylinderMesh.new()
	c.top_radius=.0022
	c.bottom_radius=.0022
	var a=p+Vector3(.01,0,0)
	var b=Vector3(-.599,1.265,.083)
	c.height=a.distance_to(b)
	var mat=StandardMaterial3D.new()
	mat.albedo_color=it.colour.lightened(.32)
	c.material=mat
	var line=MeshInstance3D.new()
	line.mesh=c
	thread_lead.add_child(line)
	line.position=(a+b)*.5
	line.basis=Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	sound.play("yarn",line.global_position,-1)
func complete_treatment():
	if work_id<0:return
	var it=stock.items[work_id]
	if it.place=="hand" and it.damaged:
		it.damaged=false
		it.repaired=true
		var from=grip.global_transform if bench_action else null
		bench_action=false
		if is_instance_valid(thread_lead):thread_lead.queue_free()
		thread_lead=null
		practice(3 if it.kind=="yarn" else 1)
		update_grip(from)
		sound.play("yarn" if it.kind=="yarn" else "heavy")
		ui.notify("Wound and tied" if it.kind=="yarn" else "Binding secured")
	work_id=-1
	check_progress()
func gather():
	if examining or work_timer>0 or selected<0:return
	var it=stock.items[selected]
	var dice=it.kind=="die"
	if not ((dice and (gear[4] or skilled(4))) or (not dice and gear[7])):
		ui.notify("Equipment and practice   ·   J")
		return
	var list=[]
	for uid in stock.bodies:
		var other=stock.items[uid]
		if it.kind!=other.kind:continue
		var d=it.xf.origin.distance_to(other.xf.origin)
		if d<(.32 if dice else .17) and (other.slot==it.slot or not dice or gear[4]):
			list.append([d,uid])
	list.sort_custom(func(a,b):return a[0]<b[0])
	for p in list:
		if stock.hand.size()>=capacity():break
		pick(stock.items[p[1]])
func bundle():
	if not examining and work_timer<=0 and target.get("tag","")=="trestle":
		stock.desk.use(self,target.p,false,true)
		return
	if examining or work_timer>0 or target.get("tag","")!="bay":return
	var s=target.s
	var row=stock.rows[s]
	if row.kind=="die" and not cfg.assist:
		ui.notify("Aim at the socket and use "+key("Use"))
		return
	if not skilled({"book":0,"yarn":2,"die":4}[row.kind]):
		ui.notify("Practise this collection first   ·   J")
		return
	if row.kind=="die" and not row.open:
		ui.notify("Open the drawer first")
		return
	var n=0
	for id in stock.hand.duplicate():
		var it=stock.items[id]
		if stock.shelve(it,s,grip.global_transform,target.x):
			n+=1
			filed(it)
	if n==0:ui.notify("No ready matches in hand")
	update_grip()
func shift_hand():
	if not skilled(7) or target.get("tag","")!="bay" or examining:return
	for id in stock.hand:
		if stock.items[id].slot==target.s:
			stock.hand.erase(id)
			stock.hand.push_front(id)
			update_grip()
			return
func rummage():
	if examining or selected<0:return
	var rb=stock.bodies[selected]
	stock.release_support(selected)
	rb.freeze=false
	rb.sleeping=false
	stock.moving[selected]=true
	rb.linear_velocity=cam.global_basis.x*.77+Vector3.UP*.25
	sound.play("slide" if stock.items[selected].kind=="book" else stock.items[selected].kind,rb.position)
func catalogue_case():
	if target.get("tag","")!="bay" or examining or moving!="":return
	var r=stock.rows[target.s]
	if r.kind=="die":
		ui.notify("Fitted drawers keep the original sets")
		return
	if not gear[5] and not skilled(5):
		ui.notify("Complete three sets or acquire the label press")
		return
	var modes=[0,1,2,3] if r.kind=="book" else [0,5,6]
	var current=stock.policies.get(r.bay,0)
	var next=modes[(modes.find(current)+1)%modes.size()]
	if not stock.index_case(r.bay,next):
		ui.notify("Empty all six rows before changing the index")
		return
	for j in 6:inscribe(stock.rows[r.bay*6+j])
	sound.play("page")
	var topic=Stock.RULES[next] if next!=0 else ("Series" if r.kind=="book" else "Dye lot")
	ui.notify("Case "+r.code.left(1)+"   ·   "+topic+"   ·   H  Next index")
	check_progress()
func sort_rule():
	if target.get("tag","")!="bay" or examining:return
	var row=stock.rows[target.s]
	if row.kind=="die":return
	var rules=[0]
	if skilled(5):rules.append_array([1,2,3] if row.kind=="book" else [2,5,6])
	if gear[6]:rules.append(4)
	if rules.size()==1:
		ui.notify("Complete three sets or acquire bookends")
		return
	row.mode=rules[(rules.find(row.mode)+1)%rules.size()]
	stock.arrange(row,true)
	ui.notify(row.code+"   ·   "+arrangement_name(row))
	check_progress()
	sound.play("slide")
func edit_label():
	if target.get("tag","")!="bay" or examining:return
	if not gear[5]:
		ui.notify("Acquire the label press   ·   J")
		return
	label_row=target.s
	switch_to("label")



func address(s):
	var row=stock.rows[s]
	var p=cam.to_local(row.frame.origin)
	var dir="" if absf(p.x)<.62 and p.z<0 else ("Behind   ·   " if p.z>absf(p.x) else ("Left   ·   " if p.x<0 else "Right   ·   "))
	return dir+("West gallery" if row.frame.origin.y>2.65 else ("West wall" if row.frame.origin.x<0 else "East wall"))+"   ·   "+row.code


func ticket_info(it):
	if it.kind=="yarn" and (skilled(2) or gear[1]):return it.fibre+"  ·  "+it.weight+"  ·  "+it.group
	if it.kind=="die" and skilled(4):return it.detail
	if it.kind=="book" and skilled(0):return it.author+"  ·  Vol. "+str(it.volume)
	return it.group
func read_profiles():
	var options=deeds.read("keeper.bin")
	cfg.merge(options.get("cfg",{}),true)
	free_available=options.get("free",false)
	for i in 3:
		var rec=deeds.read("folio%d.sav"%i)
		descriptions[i]=rec.get("name","")
func store_options():
	deeds.write("keeper.bin",{"cfg":cfg,"free":free_available})
func start_profile(index,mode):
	finish_backup()
	var d={}
	if mode=="load":
		d=deeds.read("folio%d.sav"%index)
		if d.is_empty() or d.get("version",0)!=1:
			ui.notify("This copy could not be opened")
			return
	slot=index
	free_play=d.get("free",mode=="free")
	salt=d.get("salt",randi_range(1,995000) if free_play else 0)
	snapshots=d.get("rooms",{})
	counts=d.get("counts",[0,0,0,0,0,0,0,0])
	checks=d.get("checks",[false,false,false,false,false,false,false,false])
	won=d.get("won",false)
	values=d.get("values",{})
	total_play=d.get("time",0.0)
	photo=d.get("photo",{})
	gear=d.get("gear",[false,false,false,false,false,false,false,false])
	xp=d.get("xp",[0,0,0,0,0,0,0,0])
	restored=d.get("restored",0)
	cash=d.get("cash",2)
	unlocked=d.get("unlocked",0)
	if free_play:
		unlocked=7
		gear.fill(true)
		if d.is_empty():xp=GOALS.duplicate()
	active=true
	show_hud=true
	elapsed=0.0
	var dest=d.get("room",0)
	load_room(dest,snapshots.get(dest,{}))
	switch_to("play")
	if d.has("link"):enter_link(d.link)
	if mode!="load":save_now(true)
	arrival()
func arrival():
	sound.play("page")
	var dest=room
	elapsed=0
	if not photo.has(room):
		photograph(true)
		await get_tree().create_timer(.66,false).timeout
	if screen!="play" or room!=dest or passage:return
	if stock.done==0 and not held() and body.position.distance_to(home)<.8 and not stock.items.any(func(it):return it.handled):
		ui.notify("Look down at the stack   ·   "+key("Use")+"  Take a book" if room==0 else Deeds.NAMES[room]+"   ·   J  Read Nell’s letter")
func photograph(first):
	if DisplayServer.get_name()=="headless":return
	var here=scene
	var plate=SubViewport.new()
	plate.size=Vector2i(896,504)
	plate.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	plate.world_3d=scene.get_world_3d()
	plate.msaa_3d=Viewport.MSAA_2X
	scene.add_child(plate)
	var lens=Camera3D.new()
	lens.keep_aspect=Camera3D.KEEP_WIDTH
	lens.fov=85
	lens.position=home+Vector3(.20,.0,1.03)
	lens.position.y=1.67
	lens.rotation.x=-.165
	lens.near=1.08
	lens.current=true
	plate.add_child(lens)
	for i in 3:await RenderingServer.frame_post_draw
	if not is_instance_valid(plate):return
	if here==scene:
		var image=plate.get_texture().get_image()
		if image!=null and not image.is_empty():
			if first:photo[room]=image.save_jpg_to_buffer(.93)
			if screen=="journal":
				ui.info["before" if first else "after"]=ImageTexture.create_from_image(image)
				ui.surface.queue_redraw()
	plate.queue_free()

func call_porter():
	if screen!="journal":return
	var lost=survey.survey(stock)
	if lost.is_empty():
		ui.notify("No pieces found behind the fittings")
		return
	# The caretaker works while the room is closed for its inventory.
	var n=0
	for id in lost:
		var it=stock.items[id]
		var rb=stock.bodies[id]
		var p=Vector3(.1+(n%4)*.34,.19+.37*floorf(n/8.),8.55-.35*((n/4)%2))
		var axes=Basis(Vector3.BACK,PI*.5) if it.kind=="book" else Basis.IDENTITY
		rb.freeze=false
		rb.transform=Transform3D(axes,p)
		it.xf=rb.transform
		rb.sleeping=false
		rb.linear_velocity=Vector3.ZERO
		rb.angular_velocity=Vector3.ZERO
		stock.moving[id]=true
		stock.art.pose(it,it.xf)
		stock.rest_mark.erase(id)
		stock.release_support(id)
		n+=1
	sound.play("page")
	ui.info.catalog=deeds.catalog(stock)
	ui._filter()
	ui.notify("Porter’s round   ·   Returned %d to the entrance"%n)
	save_now(true)

func photo_texture(buffer):
	if buffer.is_empty():return null
	var image=Image.new()
	if image.load_jpg_from_buffer(buffer)==OK:return ImageTexture.create_from_image(image)
	return null
func finish_backup():
	if save_thread.is_started() and not save_thread.wait_to_finish():
		ui.notify("Automatic save failed   ·   Check free disk space")
func _exit_tree():
	if save_thread.is_started():save_thread.wait_to_finish()
func save_now(quiet=false,background=false):
	finish_backup()
	if not active or slot<0:return false
	since_save=0
	counts[room]=stock.done
	var state=stock.snapshot()
	state.clip=clip
	if needles:state.needles=needles.snapshot()
	state.player=home if passage else body.position
	state.yaw=.0 if passage else yaw
	state.pitch=-.065 if passage else pitch
	state.crouch=lowered
	snapshots[room]=state
	var total=0
	for n in counts:total+=n
	var description=("%s   ·   %d   ·   %dh %02dm"%["Free play" if free_play else Deeds.NAMES[room], total,int(total_play)/3600,(int(total_play)/60)%60])
	var d={"version":1,"name":description,"counts":counts,"checks":checks,"free":free_play,"salt":salt,"rooms":snapshots,"won":won,"values":values,"time":total_play,"photo":photo,"gear":gear,"xp":xp,"restored":restored,"cash":cash,"unlocked":unlocked,"room":room}
	if passage:d.link={"p":body.position,"yaw":yaw,"pitch":pitch}
	if background:
		# Room snapshots already own their arrays and transforms. Only the live
		# campaign totals can change while the rotating copy is being checked.
		for k in ["checks","counts","gear","values","xp","rooms","photo"]:d[k]=d[k].duplicate()
		if save_thread.start(deeds.write.bind("folio%d.sav"%slot,d))==OK:
			descriptions[slot]=description
			return true
	if not deeds.write("folio%d.sav"%slot,d):
		ui.notify("Save failed   ·   Check free disk space")
		return false
	descriptions[slot]=description
	if not quiet:ui.notify("Journal saved   ·   "+str(slot+1))
	return true
func close_game():
	if close_queued:return
	close_queued=true
	if active:save_now(true)
	for child in sound.get_children():child.stop()
	sound.set_process(false)
	await get_tree().create_timer(.18,true).timeout
	get_tree().quit()

func inscribe(row):
	var words=row.nick
	if words.is_empty() and (stock.policies.get(row.bay,0)!=0 or (stock.custom and row.ids[0]!=row.get("original",row.ids[0]))):
		words=row.title
	if words.is_empty():
		if row.strap:row.strap.visible=false
		return
	if not row.strap:
		var fit=stock.fit
		var trim=Node3D.new()
		row.label.get_parent().add_child(trim)
		trim.position=row.label.position+Vector3(.277,0,0)
		fit.part("brass",Vector3(0,0,-.011),Vector3(.334,.056,.009))
		fit.part("bone",Vector3(0,0,-.005),Vector3(.309,.043,.005))
		for j in [-1,1]:fit.bead("glint",Vector3(.16*j,0,-.006),.007)
		fit.fix(trim)
		row.strap=trim
		row.legend=fit.label(trim,Vector3.ZERO,words,.029)
	row.strap.visible=true
	row.legend.text=words
	row.legend.pixel_size=minf(.029/64,.295/maxf(1.0,row.legend.font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,64).x))
func marks():
	var kinds=[0,0,0]
	var sets=[0,0,0]
	var repairs=0
	var upstairs=0
	var named=0
	var author=false
	var dated=false
	var carted=0
	for row in stock.rows:
		var k=Stock.KINDS.find(row.kind)
		kinds[k]+=row.items.size()
		if row.frame.origin.y>2.68:upstairs+=row.items.size()
		if row.kind=="yarn" and row.nick!="":named+=1
		if row.items.size()==row.capacity:
			sets[k]+=1
			if row.mode==1:author=true
			if row.mode==3:dated=true
	for it in stock.items:
		if it.get("repaired",false):repairs+=1
		if room==5 and values.has("cart%d.%d"%[room,it.id]):carted+=1
	var nsets=sets[0]+sets[1]+sets[2]
	var enough=stock.done>=Deeds.THRESHOLDS[room]
	var extra=[absf(stock.fit.stool.rotation.z)<.05,author,named>0,sets[2]>=4,dated,carted>=6,sets[2]>=6,stock.rows.back().nick!=""][room]
	var passmark=[true,nsets>=1,kinds[1]>=28,kinds[2]>=21,repairs>=2 or not stock.items.any(func(it):return it.damaged and it.kind=="book"),upstairs>=8,nsets>=3,true][room]
	return [enough and passmark,extra,nsets]
func check_progress():
	counts[room]=stock.done
	if free_play:return
	var m=marks()
	if not checks[room] and m[1]:
		checks[room]=true
		cash+=2
		ui.notify("Side project complete   ·   Two supply tokens")
	if unlocked==room and room<7 and (m[0] or stock.done==stock.items.size()):
		unlocked+=1
		ui.notify("Key received   ·   "+Deeds.NAMES[unlocked]+"   ·   J")
		save_now(true)
func finished():
	if not active:return
	if not free_play:
		free_available=true
		store_options()
	ui.notify("Room complete   ·   "+Deeds.NAMES[room])
	var all_done=true
	for i in 8:
		if counts[i]!=Stock.total(i):all_done=false
	if not won and all_done and not free_play:
		won=true
		await get_tree().create_timer(.87,false).timeout
		if active:switch_to("ending")
	save_now(true)
func fragments():
	var result=[]
	for r in 8:
		var leaves=[]
		var records=snapshots.get(r,{}).get("records",[])
		for j in 3:
			var id=MEMORIES[r][j]
			var found=false
			var clue="Visit the room to read the shelf mark."
			if r==room:
				var it=stock.items[id]
				found=it.examined or it.credited
				var bay=stock.rows[it.slot].code
				clue="Look for "+it.title+"   ·   "+bay
			elif records.size()>id:
				found=records[id][3] or records[id][4]
			var slip=PAPERS[r][j]
			leaves.append({"open":found,"title":slip[0] if found else "Missing slip","text":slip[1] if found else clue})
		result.append(leaves)
	return result

func journal_data():
	counts[room]=stock.done
	var list=[]
	var overall=0
	var total=0
	for i in 8:
		overall+=counts[i]
		total+=Stock.total(i)
		var line=Deeds.WORK[i]
		if i<unlocked:line="Key received. Finish the collection in your own time."
		if free_play:line="Open house. Choose the order of your work."
		if counts[i]==Stock.total(i):line="Fully restored. You can still rearrange these shelves."
		line+="\n"+("✓  " if checks[i] else "")+Deeds.EXTRA[i]
		if i==2:
			var pairs=needles.pairs() if needles else snapshots.get(2,{}).get("needles",{}).get("pairs",0)
			line+="\nNeedle pairs   %d / 6    ·    Roll on the north desk"%pairs
		list.append({"name":Deeds.NAMES[i],"done":counts[i],"total":Stock.total(i),"open":i<=unlocked,"letter":Deeds.LETTERS[i],"objective":line,"locked":"Earn this key in "+Deeds.NAMES[maxi(0,i-1)]+". "+Deeds.WORK[maxi(0,i-1)]})
	var skills=[]
	var tools=[]
	for i in 8:
		skills.append({"name":TRADES[i][0],"description":TRADES[i][1],"xp":mini(xp[i],GOALS[i]),"goal":GOALS[i]})
		tools.append({"name":TOOLS[i][0],"description":TOOLS[i][1],"owned":gear[i],"cost":TOOLS[i][2]})
	var stats={"In place":"%d / %d"%[overall,total],"Room sets":str(marks()[2]),"On trolley":str(stock.cart.size()),"Carrying":"%d / %d"%[stock.hand.size(),capacity()],"Tools":str(gear.count(true))+" / 8","Side projects":str(checks.count(true))+" / 8","Time at work":"%dh %02dm"%[int(total_play)/3600,int(total_play)/60%60]}
	if room==2 and needles:stats["Matched needles"]=str(needles.pairs())+" / 6"
	return {"post":Postbox.docket(self),"room":room,"rooms":list,"finds":fragments(),"skills":skills,"tools":tools,"funds":cash,"catalog":deeds.catalog(stock),"lists":ui.shelf_list.sheets(stock),"clip":clip,"before":photo_texture(photo.get(room,PackedByteArray())),"after":null,"stats":stats,"plan":deeds.plan(self),"task":"Link Gallery    ·    Doors 1–8" if passage else ("A–H west wall   ·   M–P upstairs" if stock.fit.bays.size()>12 else "A–H along the west wall")}

