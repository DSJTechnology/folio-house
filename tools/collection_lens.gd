extends SceneTree
var shelf
var cam:Camera3D
var env:Environment
var stage
func _init() -> void:
	call_deferred("test")

func test() -> void:
	stage=Node3D.new()
	root.add_child(stage)
	shelf=load("res://collection.gd").new()
	stage.add_child(shelf)
	cam=Camera3D.new()
	cam.position=Vector3(0,.22,.873)
	cam.fov=36
	stage.add_child(cam)
	cam.look_at(Vector3(0,.13,0))
	cam.current=true
	env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("a19782")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("edd5ba")
	env.ambient_light_energy=.47
	env.ssao_enabled=true
	env.ssao_radius=.175
	env.ssao_intensity=2.4
	env.tonemap_mode=Environment.TONE_MAPPER_ACES
	cam.environment=env
	var sun:=DirectionalLight3D.new()
	sun.light_energy=1.13
	sun.light_color=Color("fff4df")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=3.
	sun.shadow_bias=.065
	sun.light_angular_distance=.59
	sun.shadow_normal_bias=.52
	stage.add_child(sun)
	sun.position=Vector3(-.8,1,1)
	sun.look_at(Vector3.ZERO)
	var bench:=MeshInstance3D.new()
	bench.mesh=PlaneMesh.new()
	bench.mesh.size=Vector2(8,.650)
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("563834")
	bench.material_override=mat
	stage.add_child(bench)
	var args=OS.get_cmdline_user_args()
	var shot="book" if args.is_empty() else args[0]
	if shot=="keepsakes" or shot=="complete":
		sun.light_energy=1.07
		sun.light_angular_distance=.4
		sun.shadow_bias=.037
		sun.shadow_normal_bias=.44
		sun.shadow_enabled=true
		env.ssao_intensity=.85
		var asset=load("res://keepsakes.gd")
		var before=Time.get_ticks_msec()
		var count=0
		if shot=="keepsakes":
			for r in 8:
				var k=asset.new()
				stage.add_child(k)
				var stand=Transform3D(Basis.IDENTITY,Vector3((r%4-1.5)*.423-.366,.276*(1-r/4),0))
				var row_d={"kind":"book","code":"X %d"%r,"frame":stand,"items":range(20),"capacity":20,"bay":0}
				k.setup([row_d],r)
				k._layout[row_d.code].second=r==1 or r==7
				k.refresh(row_d,.679)
			bench.position=Vector3(0,0,0)
			var raised:=bench.duplicate()
			stage.add_child(raised)
			raised.mesh=BoxMesh.new()
			raised.mesh.size=Vector3(2,.027,.27)
			raised.position=Vector3(0,.2625,0)
			cam.position=Vector3(-.046,.39,1.584)
			cam.look_at(Vector3(-.066,.242,.06))
		else:
			var k=asset.new()
			stage.add_child(k)
			var cases=[]
			for j in 90:
				var stand=Transform3D(Basis.IDENTITY,Vector3((j/6)*1.273,j%6*.35,0))
				cases.append({"kind":"book","code":"X %d"%j,"frame":stand,"items":range(20),"capacity":20,"bay":j/6})
			k.setup(cases,0)
			print("90 bays kit build ms ",Time.get_ticks_msec()-before)
			before=Time.get_ticks_msec()
			for j in 90: k.refresh(cases[j],.661)
			print("90 bays kit dress ms ",Time.get_ticks_msec()-before)
			for j in 90:
				var u=cases[j]
				u.items=[]
				k.refresh(u,0.)
			for key in k._shop:assert(k._shop[key].batch.visible_instance_count==0)
			print("90 bays cleared")
			for j in 6:
				var u=cases[j]
				var xx=-.574
				var n=12 if j==2 else 20
				u.items=range(n)
				for m in n:
					var w=shelf.make("book",0,j*20+m)
					shelf.add_item(w,u.frame.translated_local(Vector3(xx+w.size.x*.5,.5*w.size.y,.167-.5*w.size.z)))
					xx+=w.size.x+.0015
				k.refresh(u,xx+.574)
				var slab=MeshInstance3D.new()
				stage.add_child(slab)
				slab.mesh=BoxMesh.new()
				slab.mesh.size=Vector3(1.21,.03,.42)
				slab.material_override=mat
				slab.position=Vector3(0,.35*j-.015,0)
			var wall=MeshInstance3D.new()
			stage.add_child(wall)
			wall.mesh=BoxMesh.new()
			wall.mesh.size=Vector3(1.215,2.2,.04)
			wall.position=Vector3(0,1,-.18)
			wall.material_override=mat
			cam.position=Vector3(.24,.72,1.22)
			cam.look_at(Vector3(.12,.546,.04))
	if shot=="book":
		for j in range(4):
			var w=shelf.make("book",0,[0,77,220,1399][j])
			shelf.add_item(w,Transform3D(Basis(Vector3.UP,-1.08 if j!=3 else -2.05),Vector3(-.352+j*.23,w.size.y*.5,.043)))
		row(.035,0,.91,-.17)
	if shot=="spines":
		row(-.48,0,1.,0)
		cam.position=Vector3(0,.18,.56)
		cam.look_at(Vector3(0,.115,0))
	if shot=="yarn":
		for j in range(7):
			var k=shelf.make("yarn",2,j)
			shelf.add_item(k,Transform3D(Basis(Vector3.UP,.22-.08*j),Vector3(-.392+j*.128,k.size.y*.5,.035)))
		cam.position=Vector3(0,.31,.86)
		cam.look_at(Vector3(0,.108,0))
	if shot=="label" or shot=="hank":
		for j in 3:
			var k=shelf.make("yarn",0,[2,6,5][j] if shot=="label" else [4,14,8][j])
			var model=shelf.model(k)
			stage.add_child(model)
			model.transform=Transform3D(Basis(Vector3.UP,.12),Vector3((j-1)*.13,.13,.037))
		cam.position=Vector3(0,.169,.451)
		cam.look_at(Vector3(0,.132,.027))
	if shot=="pages":
		for j in 5:
			var k=shelf.make("book",0,[0,96,53,1404,1762][j])
			shelf.add_item(k,Transform3D(Basis(Vector3.UP,PI-.33)*Basis(Vector3.BACK,PI*.5),Vector3((j-2)*.025,.027+j*.056,.03)))
		cam.position=Vector3(.031,.26,.625)
		cam.look_at(Vector3(0,.13,0))
	if shot=="resin":
		var k=shelf.make("die",0,0)
		var model=shelf.model(k)
		stage.add_child(model)
		model.transform=Transform3D(Basis.from_euler(Vector3(0,.12,0)),Vector3(0,.014,0))
		cam.near=.003
		sun.light_energy=.89
		cam.position=Vector3(.013,.033,.045)
		cam.look_at(Vector3(0,.014,0))
		sun.shadow_enabled=false
		env.ssao_radius=.021
	if shot=="dice":
		for r in range(5):
			for j in range(7):
				var k=shelf.make("die",0,j+r*7)
				shelf.add_item(k,Transform3D(Basis.from_euler(Vector3(.22*r,.31*r+.4,0)),Vector3(-.079+j*.026,k.size.y*.5,-.102+r*.026)))
		cam.near=.005
		cam.position=Vector3(.003,.199,.069)
		cam.look_at(Vector3(0,.01,-.054))
		sun.shadow_enabled=false
		env.ssao_radius=.037
	if shot=="stress":
		var then=Time.get_ticks_msec()
		var rows=[]
		for i in range(490): rows.append([Vector3(i%20-9,i/20*.305,-.67),0,.99])
		shelf.populate(rows)
		print("490 decor runs ms ",Time.get_ticks_msec()-then)
		then=Time.get_ticks_msec()
		for i in range(1440):
			var w=shelf.make("book",0,i)
			shelf.add_item(w,Transform3D(Basis.IDENTITY,Vector3(i%40*.06-1.2,i/40*.30,-.22)))
		print("1440 book ms ",Time.get_ticks_msec()-then)
		then=Time.get_ticks_msec()
		for i in range(420):
			var k=shelf.make("yarn",0,i)
			shelf.add_item(k,Transform3D(Basis.IDENTITY,Vector3(i%40*.16-3.2,i/40*.276,.035)))
		print("420 yarn ms ",Time.get_ticks_msec()-then)
		then=Time.get_ticks_msec()
		for i in range(224):
			var k=shelf.make("die",0,i)
			shelf.add_item(k,Transform3D(Basis.IDENTITY,Vector3(i%40*.025-.5,i/40*.031,.325)))
		print("224 dice ms ",Time.get_ticks_msec()-then)
	for j in range(9): await process_frame
	await RenderingServer.frame_post_draw
	print("Metrics ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," prim ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1e6," MB tex")
	var output:=ProjectSettings.globalize_path("res://../art/collection_proofs")
	DirAccess.make_dir_recursive_absolute(output)
	root.get_texture().get_image().save_png(output+"/"+shot+".png")
	quit()
func row(x:float,y:float,len:float,z:float) -> void:
	for j in range(72):
		var w=shelf.make("book",0,j)
		shelf.add_item(w,Transform3D(Basis.IDENTITY,Vector3(x+w.size.x*.5,y+w.size.y*.5,z)))
		x+=w.size.x+.001
		if x>len*.5: return






