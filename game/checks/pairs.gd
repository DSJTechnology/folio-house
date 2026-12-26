extends "closeup.gd"
## Dye Loft mechanic replay. The driver places the player in clear stances
## between interactions. E, R, Q, crouch, mouse and F5 use live input.
## Editor --path game --script ../tools/pairs.gd -- OUT TAG
## Export -- --folio-test pairs TAG
const STANCES=[
	Vector2(2.026,-4.665),Vector2(-3.91,6.52),
	Vector2(-2.57,-6.628),Vector2(5.353,-3.),
	Vector2(2.122,-6.412),Vector2(-.615,-4.325),
	Vector2(4.914,4.053),Vector2(5.316,7.547),
	Vector2(-.146,7.628),Vector2(2.358,-4.55),
	Vector2(-.695,-6.353),Vector2(-4.713,4.891)]
var issues=0
var checks=0
var pins

func require(ok,label):
	checks+=1
	var message=("PASS  " if ok else "FAIL  ")+label
	if not ok:issues+=1
	logs.append(message)
	print(message)

func stamp(down):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_RIGHT
	e.pressed=down
	Input.parse_input_event(e)
	await wait_sec(.36)

func desk():
	await mark(Vector3(2.4,.01,-4.507))

func sleeve(pair):
	var point=pins.roll.to_global(Vector3((pair-2.5)*.086,.087,.021))
	await face(point)
	require(g.target.get("lane",-1)==pair,"Aim at sleeve "+str(pair+1))

func reload_pairs():
	var state=pins.snapshot()
	await key(KEY_F5,.21)
	var saved=g.deeds.read("folio0.sav")
	require(saved.get("rooms",{}).get(2,{}).get("needles",{})==state,"Needle record in slot one")
	g.start_profile(0,"load")
	await wait_sec(.39)
	pins=g.needles
	require(pins and pins.snapshot()==state,"Reload preserved hand, roll and floor")

func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	g.start_profile(0,"new")
	# Isolate an unlocked campaign Dye Loft from any existing profile.
	g.unlocked=2
	g.command("travel",2)
	await wait_sec(.84)
	pins=g.needles
	require(pins and pins.pairs()==0,"Empty kit in a fresh Dye Loft")
	await desk()
	await sleeve(0)
	await key(KEY_E)
	await shot("note")
	var original=g.stock.done
	for id in [8,9,0,1,2,3,4,5,6,7,10,11]:
		var here=STANCES[id]
		await mark(Vector3(here.x,.01,here.y))
		if id==1:await key(KEY_C,.32)
		await face(pins.tools[id].global_position)
		require(g.target.get("tag","")=="needle" and g.target.id==id,"Aim at tool "+str(id))
		if id==1:await shot("chair")
		if id==8:await shot("parquet")
		await key(KEY_E,.23)
		require(pins.held_id==id,"Pick "+str(id))
		if pins.held_id!=id:
			await shot("unexpected")
			break
		if id==1:await key(KEY_C,.32)
		if id==8:
			await face(Vector3(-.8,.01,7.2))
			await key(KEY_Q,.42)
			require(pins.held_id<0,"Set down")
			await reload_pairs()
			await face(pins.tools[id].global_position)
			await key(KEY_E,.31)
			require(pins.held_id==id,"Pick up after setting down and reloading")
			await mark(Vector3(1.181,.01,-2.451))
			await face(Vector3(2.4,.983,-5.6))
			await shot("carry")
			await key(KEY_R,.41)
			require(g.examining,"Open inspection")
			await shot("inspect")
			await stamp(true)
			require(pins.focus,"Read stamp")
			await shot("stamp")
			await stamp(false)
			await look(294.,18.)
			require(absf(g.spin.y)>1.,"Turn the tool")
			await shot("reverse")
			await key(KEY_R,.28)
			require(not g.examining,"Close inspection")
		if id==4:await reload_pairs()
		await desk()
		if id==8:
			await sleeve(2)
			await key(KEY_E)
			require(pins.held_id==id,"Reject a wrong sleeve")
			await shot("gauge")
		await sleeve(id/2)
		await key(KEY_E,.48)
		require(pins.held_id<0 and pins.lodged & (1<<id),"File "+str(id))
		if id%2:
			require(pins.pairs()==[9,1,3,5,7,11].find(id)+1,"Match "+pins.WOODS[id/2])
			if id==9:await shot("paired")
		if id==3:await reload_pairs()
	require(pins.pairs()==6,"Complete six pairs")
	if pins.pairs()==6:
		await face(pins.roll.to_global(Vector3(0,.197,.016)))
		await shot("complete")
		await key(KEY_Z,2.2)
		await shot("close")
		await key(KEY_Z,.3)
		await sleeve(5)
		await key(KEY_E)
		require(pins.held_id in [10,11] and pins.pairs()==5,"Take a filed needle")
		await key(KEY_E,.55)
		require(pins.pairs()==6,"Reunite after removal")
		await reload_pairs()
		require(pins.pairs()==6,"Full kit persisted")
		await shot("reload")
	require(g.stock.done==original and g.stock.hand.is_empty(),"Main collection unchanged")
	var summary="PAIR CHECKS %d  FAILURES %d"%[checks,issues]
	print(summary)
	logs.append(summary)
	save_trace()
	await end_audio()
	quit()

