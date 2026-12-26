extends "closeup.gd"
func aim_row(n):
	var row=g.stock.rows[n]
	await mark(row.frame*Vector3(.05,.01-row.frame.origin.y,1.31))
	await face(row.frame*Vector3(.005,.139,.22))
	await wait_sec(.22)
func result(cond,title):
	logs.append(("PASS " if cond else "FAIL ")+title)
	print(logs.back())
	if not cond:push_error(title)
func run():
	var args=arguments()
	out=args[0]+"/"
	tag=args[1]
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id=tag
	root.add_child(g)
	g.start_profile(0,"free")
	await wait_sec(.6)
	await aim_row(0)
	await key(KEY_2,.31)
	result(g.clip==0,"pinned A01")
	await aim_row(12)
	await key(KEY_3,.26)
	await shot("different")
	result(g.pending_swap.is_empty() and not g.stock.custom,"refused mismatched type")
	await aim_row(8)
	await key(KEY_3,.27)
	await shot("confirm")
	result(g.stock.items[0].slot==0 and g.pending_swap==[0,8],"awaited confirmation")
	await key(KEY_3,.4)
	await shot("changed")
	result(g.clip==8 and g.stock.items[0].slot==8 and g.stock.items[160].slot==0,"exchanged rows")
	g.pick(g.stock.items[0])
	await wait_sec(.42)
	await shot("ready")
	await key(KEY_E,.55)
	await shot("placed")
	result(g.stock.rows[8].items==[0],"accepted item at new home")
	await aim_row(0)
	await key(KEY_3,.35)
	await shot("occupied")
	result(g.pending_swap.is_empty(),"refused occupied row")
	await key(KEY_F5,.28)
	g.start_profile(0,"load")
	await wait_sec(.4)
	await aim_row(8)
	await key(KEY_1,.5)
	await shot("list")
	await key(KEY_J,.28)
	result(g.stock.items[0].slot==8 and g.stock.rows[8].items==[0] and g.clip==8,"reloaded A01 at B03")
	await key(KEY_E,.44)
	await aim_row(0)
	await key(KEY_3)
	await key(KEY_3,.26)
	await key(KEY_E,.45)
	result(g.stock.rows[0].items==[0] and g.restored==1,"moved home without repeat credit")
	await shot("home")
	var s=g.stock
	for pair in [[23,12],[24,34]]:
		var a=s.rows[pair[0]].ids[0]
		result(s.exchange(pair[0],pair[1]) and s.items[a].slot==pair[1],"nonbook "+str(pair))
	result(s.index_case(2,5),"mixed dye lots ordered")
	result(s.exchange_issue(12,22)!="","custom index protected")
	await key(KEY_F5,.4)
	g.start_profile(0,"load")
	await wait_sec(.6)
	s=g.stock
	var seen={}
	for r in s.rows.size():
		for id in s.rows[r].ids:seen[id]=s.items[id].slot==r
	result(seen.size()==s.items.size() and seen.values().count(false)==0,"all 1608 assignments unique after reload")
	save_trace()
	await end_audio()
	quit()
