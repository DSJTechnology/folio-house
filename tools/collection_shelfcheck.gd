extends SceneTree
const Shop=preload("res://collection.gd")
const Keep=preload("res://keepsakes.gd")
func _init(): call_deferred("check")
func check():
	var s=Shop.new()
	var errors:=0
	for r in 8:
		var a=Keep.new()
		root.add_child(a)
		var rows=[]
		for j in range(96):rows.append({"kind":"book","capacity":20,"code":str(j),"bay":j/6,"frame":Transform3D.IDENTITY,"items":range(20)})
		var t=Time.get_ticks_msec()
		a.setup(rows,r)
		var setup=Time.get_ticks_msec()-t
		var sizes=[]
		var n:=0
		for j in 96:
			var width:=0.
			for k in 20:
				var w=s.make("book",r,j*20+k)
				width+=w.size.x+.0015
			sizes.append(width)
		t=Time.get_ticks_msec()
		for j in 96:a.refresh(rows[j],sizes[j])
		var draw=Time.get_ticks_msec()-t
		for row in rows:
			var placed=[]
			for key in a._layout[row.code].visible:
				var shop=a._shop[key]
				var i=shop.indices[row.code]
				var xf=shop.batch.get_instance_transform(i)
				var box=xf*shop.batch.mesh.get_aabb()
				if box.position.x<-.574+sizes[int(row.code)]-.001 or box.end.x>.59 or box.position.y<-.0025 or box.end.y>.31 or box.position.z<-.15 or box.end.z>.195:
					print("Out of range ",r," ",row.code," ",key," ",box)
					errors+=1
				if key=="bulb": continue
				for prev in placed:
					var intersection=prev.intersection(box)
					if intersection.size.x>.009 and intersection.size.z>.009:
						print("In contact ",r," ",row.code," ",key," ",intersection.size)
						errors+=1
				placed.append(box)
				n+=1
		for j in range(96):
			var u=rows[(j*91)%96]
			u.items=[]
			a.refresh(u,0)
		for key in a._shop:
			if a._shop[key].batch.visible_instance_count!=0:errors+=1
		print("Room ",r,". Kit setup ",setup," ms, 96 rows dressed ",draw," ms, ",n," ornaments and supports. Removed all.")
		a.free()
	s.free()
	print("Clearance or removal issues ",errors)
	quit(1 if errors else 0)

