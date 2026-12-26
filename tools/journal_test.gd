extends SceneTree
const Journal = preload("res://journal.gd")
var ui
var data = {"room":0, "rooms":[],"tools":[],"skills":[],"catalog":[],"stats":{"Books shelved":12,"Dye lots reunited":3,"Full dice sets":5,"Journeys":6}, "funds":8,
	"slots":["Sounding Hall  ·  201 of 711  ·  27 minutes","",""], "plan":{"size":Vector2(12,16),"player":Vector2(4,9),"marks":[{"label":"1-A","at":Vector2(1,3)},{"label":"1-B","at":Vector2(11,6)}]}}
var commands = []
const Main = preload("res://main.gd")
const Deeds = preload("res://deeds.gd")

func _initialize():
	root.unfocusable=true
	call_deferred("run")

func shot(label):
	ui.intro=1.0
	ui.ticket_t=1.0
	ui.surface.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var im=root.get_texture().get_image()
	var file= ProjectSettings.globalize_path("res://../art/journal_play_"+label+".png")
	im.save_png(file)
	print("wrote: ",label)

func key(k, u=0):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.unicode=u
	ev.pressed=true
	Input.parse_input_event(ev)
	await process_frame
	ev.pressed=false
	Input.parse_input_event(ev)
	await process_frame

func down(pt):
	var ev=InputEventMouseButton.new()
	ev.position=pt*ui.scale_factor+ui.surface.position
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.pressed=true
	Input.parse_input_event(ev)
	await process_frame
	ev.pressed=false
	Input.parse_input_event(ev)
	await process_frame

func run():
	RenderingServer.set_default_clear_color(Color("5b4432"))
	ui=Journal.new()
	root.add_child(ui)
	ui.command.connect(func(a,p): commands.append([a,p]);print("signal ",a," ",p))
	for i in 8:
		data.rooms.append({"name":["Sounding Hall","The Novelist’s Walk","Dye Loft","The Games Room","County Archive","The Observatory","Cabinet of Rarities","Great Reading Room"][i],
			"done":19,"total":800,"open":i<2,"letter":"The west door was the first to give way. We tried to pull the trays out before the worst of it came across the lawn.\n\nThe plumber has seen to the windows. When you have a spare hour, will you see to the books?\n\nWith affection, Ada",
			"objective":"Return every volume to its assigned shelf. The loose dice belong in the chest by the fireplace."})
		data.tools.append({"name":Main.TOOLS[i][0],"description":Main.TOOLS[i][1],"owned":i==2,"cost":Main.TOOLS[i][2]})
		data.skills.append({"name":Main.TRADES[i][0],"description":Main.TRADES[i][1],"xp":2,"goal":Main.GOALS[i]})
	for i in 600:
		data.catalog.append({"name":"Tidal Atlas "+str(i+1),"details":"Field Voyages  ·  E. M. West\nVol. 1  ·  Maritime  ·  1829  ·  Calfskin\nNeeds repair\nLast seen near the entrance","kind":["book","yarn","die"][i%3],"colour":Color("294d45"),"code":"A 03","placed":i%2==0})
	ui.show_screen("title",data)
	data.controls=["WASD   Walk","Mouse   Look","Shift   Walk faster","Right mouse   Focus","J   Journal","P   Hide HUD","Esc   Pause","F   Context action","G   Gather","T   Order","X   Match","B   Shelf run","V   Rummage","L   Label","F5   Save","Z   Zoom"]
	data.controls=Deeds.CONTROLS
	data.closing=Deeds.CLOSING
	for i in 8:
		data.rooms[i].letter=Deeds.LETTERS[i]
		data.rooms[i].objective=Deeds.WORK[i]+"\n✓  "+Deeds.EXTRA[i]
		data.rooms[i].locked="Earn this key in "+Deeds.NAMES[maxi(0,i-1)]+". "+Deeds.WORK[maxi(0,i-1)]
	var bays=[]
	for i in 8: bays.append(Transform3D(Basis.IDENTITY,Vector3(-6.25,0,3.25-1.3*i)))
	for i in 4: bays.append(Transform3D(Basis.IDENTITY,Vector3(6.25,0,-6.65+1.3*i)))
	for i in 4: bays.append(Transform3D(Basis.IDENTITY,Vector3(-6.25,3.2,.65-1.3*i)))
	var fit={"bays":bays,"bench":{"position":Vector3(2.42,0,5.42)},"cart":{"position":Vector3(-3.53,0,4.89)}}
	data.plan=Deeds.new().plan({"stock":{"fit":fit},"body":{"position":Vector3(-.8,0,7.7)}})
	data.stats={"In place":"41 / 9600","Room sets":"3","On trolley":"2","Carrying":"1/3","Tools":"2/8","Side projects":"0 / 8","Time at work":"8h 23m"}
	data.task="A–H west wall   ·   M–P upstairs"
	await shot("title")
	ui._activate("sub","credits")
	await shot("credits")
	ui._activate("sub","license")
	print("LICENSE: ",Engine.get_license_text())
	await shot("license")
	await key(KEY_ESCAPE)
	await key(KEY_ESCAPE)
	ui.show_screen("label",{"name":"Existing","code":"B 03"})
	await key(KEY_S,83)
	await key(KEY_E,101)
	await key(KEY_A,97)
	await shot("label")
	await key(KEY_ENTER)
	ui.show_screen("title",data)
	await process_frame
	await key(KEY_DOWN)
	await key(KEY_ENTER)
	await shot("slots")
	await key(KEY_ENTER)
	await shot("confirm")
	await key(KEY_ENTER)
	assert(ui.sub=="slots")
	await key(KEY_DOWN)
	await key(KEY_ENTER)
	assert(commands.back()[0]=="new" and commands.back()[1]==1)
	ui.show_screen("pause",data)
	await shot("pause")
	await down(Vector2(360,610))
	await shot("settings")
	await down(Vector2(327,660))
	await shot("controls")
	await down(Vector2(617,367))
	await key(KEY_W)
	await key(KEY_M)
	await key(KEY_ESCAPE)
	await key(KEY_ESCAPE)
	print("bind: ",ui.cfg.binds.Use," sub: ",ui.sub)
	ui.note=""
	ui.show_screen("journal",data)
	await shot("projects")
	ui._room=2
	await shot("locked")
	ui._room=0
	await key(KEY_DOWN)
	await key(KEY_ENTER)
	assert(commands.back()[0]=="travel" and commands.back()[1]==1)
	await key(KEY_UP)
	await key(KEY_RIGHT)
	await shot("catalogue")
	await key(KEY_F)
	await key(KEY_Q,113)
	await shot("empty")
	await key(KEY_BACKSPACE)
	await key(KEY_ENTER)
	await down(Vector2(267,324))
	await down(Vector2(623,674))
	print("filter: ",ui._filtered.size()," page: ",ui._page_start)
	await key(KEY_RIGHT)
	await shot("practice")
	await key(KEY_RIGHT)
	await shot("shop")
	await key(KEY_DOWN)
	await key(KEY_DOWN)
	await shot("tool2")
	await key(KEY_UP)
	await key(KEY_UP)
	await down(Vector2(940,651))
	await key(KEY_RIGHT)
	await shot("map")
	ui.show_screen("ending",data)
	await shot("ending")
	ui.show_screen("play",{})
	ui.notify("Try  A 01")
	ui.hud({"title":"Tidal Atlas","code":"A 03","action":"E   |   Shelve","count":"12 / 712","hint":"","focus":true})
	await shot("hud")
	ui.hud({"title":"Tidal Atlas","code":"A 01","action":"R   Close","count":"13 / 712","hint":"Move mouse to turn","focus":false,"details":["Field Voyages","E. M. West","Vol. 1  ·  Maritime  ·  1829  ·  Calfskin","Sound condition","Keep at A 01"]})
	await shot("inspect")
	assert(ui.note=="")
	ui.hud({"title":"Tidal Atlas of the Provinces of the East","code":"C 024","action":"E   |   Shelve","count":"12 / 712","hint":"R   Inspect     Q   Set down","focus":true,"details":["Somerset Papers, 1914","Natural Sciences","Burgundy buckram, gilt spine.","Repair before shelving.","Signed on the flyleaf.","Tidal Atlas, volume 9."]})
	await shot("hud_more")
	root.size=Vector2i(1280,720)
	ui.show_screen("journal",data)
	ui.cfg.large_text=true
	await shot("large")
	await key(KEY_RIGHT)
	await shot("largecat")
	quit()
