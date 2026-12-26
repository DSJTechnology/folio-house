extends SceneTree
## Run with godot --headless --path game --script ../tools/collection_audit.gd .
## Audits data and exact runtime geometry. Does not load a save or start a scene.
const Shop = preload("res://collection.gd")
const Cut = preload("res://collection/cut.gd")
var errors:Array=[]
var summary:Array=[]
func check(ok:bool,description:String)->void:
	if not ok:errors.append(description)
func _init() -> void:
	var s=Shop.new()
	var hi=Vector3.ZERO
	var lo=Vector3.ONE
	var limits:=0.
	var covers={}
	var Authors={}
	var all_yarn={}
	for r in 8:
		var books={}
		var groups={}
		var rare:=0
		var damaged:=0
		var worst:=0.
		for batch in 96:
			var total:=0.
			var name_=""
			for j in 20:
				var w=s.make("book",r,batch*20+j)
				if j==0:
					name_=w.group
					check(not groups.has(name_),"duplicate series "+name_)
					groups[name_]=true
				check(w.group==name_ and w.rank==j,"unexpected order "+w.title)
				check(not books.has(w.title),"duplicate title "+w.title)
				check(w==s.make("book",r,batch*20+j),"non-repeatable title "+w.title)
				check(w.size.x>=.010 and w.size.x<=.070 and w.size.y>=.14999 and w.size.y<=.30001,"invalid dimensions "+w.title+" "+str(w.size))
				hi=hi.max(w.size)
				lo=lo.min(w.size)
				Authors[w.author]=true
				books[w.title]=true
				covers[w.binding]=true
				total+=w.size.x+.0015
				rare+=int(w.rare)
				damaged+=int(w.damaged)
			worst=maxf(total,worst)
			check(total<=1.16,"shelf overflow "+name_)
		limits=maxf(limits,worst)
		var yarnsets:Dictionary={}
		var tangles:int=0
		for batch in 60:
			var name_=""
			var span:=0.
			for j in 7:
				var k=s.make("yarn",r,batch*7+j)
				if j==0:
					name_=k.group
					check(not yarnsets.has(name_),"duplicate lot "+name_)
					yarnsets[name_]=true
				check(k==s.make("yarn",r,batch*7+j),"non-repeatable dye lot "+k.title)
				check(k.group==name_ and k.rank==j,"unexpected shade "+k.title)
				check(k.size.x<=.145 and k.size.y<=.27 and k.size.z<=.28,"too big "+k.title)
				check((k.form in [1,2] and k.size.y>=.15) or (k.size.y>=.07 and k.size.y<=.15),"bad yarn scale "+k.title)
				tangles+=int(k.damaged)
				all_yarn[k.colour.to_html()]=true
				span+=k.size.x+.002
			check(span<=1.16,"wool overflow "+name_)
		var diesets={}
		for batch in 32:
			var name_=""
			for j in 7:
				var k=s.make("die",r,batch*7+j)
				if j==0:
					name_=k.group
					check(not diesets.has(name_),"duplicate dice set "+name_)
					diesets[name_]=true
				check(k.group==name_ and k.rank==j,"unexpected die "+k.title)
				check(k.size.x>=.012 and k.size.x<=.025,"nonstandard die "+k.title)
		summary.append("Room %d. %d distinct titles, %d series, %d rare, %d damaged, %.4f m max row, %d lots (%d tangled bundles), %d sets."%[r,books.size(),groups.size(),rare,damaged,worst,yarnsets.size(),tangles,diesets.size()])
	summary.append("Book ranges in millimetres, thickness x height x depth. "+str(lo*1000)+" - "+str(hi*1000)+". Worst row "+str(limits)+" m including 1.5 mm spacing.")
	summary.append("Distinct authors %d  |  Bindings %d  |  Yarn base colours %d"%[Authors.size(),covers.size(),all_yarn.size()])
	for shape in ["case","marker","gallery","wrap","D4","D6","D8","D10","D12","D20","D%","Ball","Skein","Cake","Hank","Remnant","Ball_held","Hank_held"]:
		var cut=Cut.new()
		var model=cut.build(shape)
		var aabb=model.get_aabb()
		var pts=cut.points
		var normals=cut.norms
		var indices=cut.ix
		var missing:int=0
		var inverted:int=0
		var surface_ids={}
		var zones={}
		for i in indices.size()/3:
			var a=indices[i*3]
			var b=indices[i*3+1]
			var c=indices[i*3+2]
			var n=(pts[c]-pts[a]).cross(pts[b]-pts[a])
			if round(cut.tags[a].x)==0.:surface_ids[cut.tags[a].y]=true
			if n.length()<.000000001:missing+=1
			if n.dot(normals[a]+normals[b]+normals[c])<0.:
				inverted+=1
				zones[cut.tags[a].x]=zones.get(cut.tags[a].x,0)+1
		summary.append("%s  |  %d triangles  |  extent %s  |  %d degenerate  |  %d flipped %s  |  %d marks"%[shape,indices.size()/3,aabb.size,missing,inverted,str(zones),surface_ids.size()])
		check(missing==0 and inverted==0,"winding issue "+shape)
		check(aabb.size.x<=1.115 and aabb.size.y<=1.115 and aabb.size.z<=1.115,"bad dimensions "+shape)
		if shape.begins_with("D"):
			var count:int=int(shape.trim_prefix("D")) if shape!="D%" else 10
			check(surface_ids.size()==count,"wrong marking count "+shape)
			check(missing==0 and inverted==0,"die winding "+shape)
	s.free()
	for line in summary:print(line)
	for err in errors.slice(0,40):print("CHECK | ",err)
	print("Data and geometry errors ",errors.size())
	quit(0 if errors.is_empty() else 1)

