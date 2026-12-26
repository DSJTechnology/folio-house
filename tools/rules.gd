extends SceneTree
var g
var tally=0
var issues=[]
func _initialize():call_deferred("test")
func test():
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.run_id="rules"
	root.add_child(g)
	for r in 8:
		if r>0:g.load_room(r)
		await physics_frame
		var s=g.stock
		for b in s.anchors.size():
			var row=s.rows[b*6]
			if row.kind=="die":
				if s.index_case(b,2):issues.append("changed fitted case")
				continue
			var src=[]
			for j in 6:src.append_array(s.rows[b*6+j].ids)
			for mode in ([1,2,3,0] if row.kind=="book" else [5,6,0]):
				if not s.index_case(b,mode):issues.append(["cannot index",r,b,mode])
				var changed=[]
				for j in 6:
					var band=s.rows[b*6+j]
					changed.append_array(band.ids)
					var width=0.
					for id in band.ids:
						width+=s.items[id].size.x+.0015
						if s.items[id].slot!=b*6+j:issues.append("wrong band")
					if width>band.width:issues.append(["width",width])
					tally+=1
				if mode==0 and changed!=src:issues.append("Original order not restored")
				changed.sort()
				if src!=changed:issues.append("Missing or duplicated")
		await process_frame
	print("Case index band checks ",tally," failures=",issues.size()," ",issues.slice(0,4))
	g.close_game()
