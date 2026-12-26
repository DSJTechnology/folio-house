extends RefCounted
## One folding worktop per room. Temporary contents never award filing credit.
const DECK=.817
const SPAN=.383
const CAP={"book":6,"yarn":4,"die":21}
const NUM=["I","II","III"]
var s
var top
var stacks=[[],[],[]]
var zones=[]

func setup(stock,data):
	s=stock
	if not data.has("pose"):return
	stacks=data.stacks.duplicate(true)
	build(data.pose)
func state():
	if not top:return {}
	return {"pose":top.transform,"stacks":stacks.duplicate(true)}
func zone(p):
	return clampi(roundi(top.to_local(p).x/SPAN)+1,0,2)
func space(g,pose):
	if pose.origin.y<.5 and (pose.origin.distance_to(g.home)<.98 or (pose.origin.z>8.60 and absf(pose.origin.x)<1.31)):return false
	var world=g.get_world_3d().direct_space_state
	for i in [-1,1]:
		for j in [-1,1]:
			var a=pose*Vector3(.56*i,.12,.22*j)
			var hit=world.intersect_ray(PhysicsRayQueryParameters3D.create(a,a-Vector3.UP*.2,7))
			if not hit or absf(hit.position.y-pose.origin.y)>.024 or hit.normal.y<.99:return false
	var q=PhysicsShapeQueryParameters3D.new()
	q.shape=BoxShape3D.new()
	q.shape.size=Vector3(1.27,1.29,.639)
	q.transform=pose.translated_local(Vector3.UP*.661)
	q.collision_mask=7
	return world.intersect_shape(q,1).is_empty()
func unfold(g):
	if not g.skilled(6):
		g.ui.notify("Trestle   ·   Handle 14 different pieces first")
		return
	if g.moving!="" or g.ladder_y>0 or not g.body.is_on_floor() or g.work_timer>0:
		g.ui.notify("Stand on a level floor first")
		return
	if top:
		if g.target.get("tag","")!="trestle":
			g.ui.notify("Aim at the table to fold it   ·   J   Floor plan")
			return
		for stack in stacks:
			if not stack.is_empty():
				g.ui.notify("Empty all three pads before folding")
				return
		for uid in s.bodies:
			var q=top.to_local(s.bodies[uid].position)
			if absf(q.x)<.71 and absf(q.z)<.36 and q.y>.799 and q.y<1.24:
				g.ui.notify("Clear the loose pieces before folding")
				return
		s.fx.play("close",top.position,-3)
		top.get_parent().remove_child(top)
		top.queue_free()
		top=null
		zones.clear()
		g.target={}
		return
	var pose=Transform3D(Basis(Vector3.UP,g.yaw),g.body.position).translated_local(Vector3(0,0,-1.13))
	if not space(g,pose):
		g.ui.notify("Trestle needs clear, level floor one pace ahead")
		return
	build(pose)
	s.fx.play("open",top.position,-1)
	g.ui.notify("Each pad holds 6 books, 4 yarns or 21 dice")
func build(pose):
	var f=s.fit
	top=f.solid(pose,Vector3(1.188,.051,.535),Vector3(0,DECK-.026,0),"trestle")
	for d in [-1,1]:
		f.add_solid_part(top,Vector3(d*.466,.383,0),Vector3(.076,.765,.49))
		for e in [-1,1]:
			var x=d*.466+e*.019
			f.part("walnut",Vector3(x,.39,0),Vector3(.037,.862,.046),Vector3(e*.461,0,0))
			f.part("brass",Vector3(x,.044,-e*.171),Vector3(.04,.066,.049),Vector3(e*.461,0,0))
			if d==1:f.part("dark",Vector3(0,.14,-e*.124),Vector3(.935,.036,.032))
			if e==1:f.rod("glint",Vector3(d*.506,.39,0),.052,.007,Vector3(0,0,PI/2))
		f.part("dark",Vector3(0,.742,d*.222),Vector3(1.121,.055,.028))
		f.part("edge",Vector3(0,.785,d*.261),Vector3(1.181,.028,.015))
		f.part("brass",Vector3(0,.796,d*.268),Vector3(1.181,.003,.002))
		f.part("edge",Vector3(d*.58,.828,0),Vector3(.024,.037,.534))
		f.part("edge",Vector3(d*SPAN*.5,.823,0),Vector3(.012,.026,.492))
	f.part("walnut",Vector3(0,.789,0),Vector3(1.184,.052,.531))
	f.part("edge",Vector3(0,.834,-.254),Vector3(1.14,.055,.019))
	for j in 3:
		var x=(j-1)*SPAN
		f.part(["pad","felt","pad"][j],Vector3(x,.816,0),Vector3(.353,.002,.458))
		for d in [-1,1]:
			f.part("brass",Vector3(x+d*.166,.8174,0),Vector3(.0014,.0005,.438))
			f.part("brass",Vector3(x,.8174,d*.219),Vector3(.334,.0005,.0014))
			for e in [-1,1]:
				f.rod("glint",Vector3(x+d*.162,.8175,.214*e),.008,.0006)
		f.part("brass",Vector3(x,.787,.27),Vector3(.107,.036,.004))
		f.part("bone",Vector3(x,.787,.273),Vector3(.081,.027,.003))
		f.label(top,Vector3(x,.787,.275),NUM[j],.022)
		var col=CollisionShape3D.new()
		col.shape=BoxShape3D.new()
		top.add_child(col)
		zones.append(col)
		arrange(j)
	f.fix(top)
func arrange(j,entry=-1,start=Transform3D.IDENTITY):
	var deck=stacks[j]
	var base=(j-1)*SPAN
	var height=0.
	var width=.282
	var depth=.21
	for n in deck.size():
		var it=s.items[deck[n]]
		var local=Transform3D.IDENTITY
		match it.kind:
			"book":
				local.basis=Basis(Vector3.BACK,PI*.5)
				local.origin=Vector3(base,DECK+height+it.size.x*.5,.105-it.size.z*.5)
				height+=it.size.x
			"yarn":
				local.origin=Vector3(base+((n%2)-.5)*.149,DECK+it.size.y*.5,(.5-floorf(n*.5))*.205)
				height=maxf(height,it.size.y)
				depth=.332
			"die":
				local.origin=Vector3(base+(n%7-3)*.042,DECK+s.art.die_rest_height(it),(1-floorf(n/7.))*.071)
				height=.021
		var goal=top.transform*local
		if it.id==entry:
			s.flying[entry]=[start,goal,0.,.23,false]
		elif not s.flying.has(it.id):
			it.xf=goal
			s.art.pose(it,goal)
	var col=zones[j]
	col.disabled=deck.is_empty()
	col.position=Vector3(base,DECK+height*.5,0)
	col.shape.size=Vector3(width,maxf(height,.001),depth)
func remove(id):
	for i in 3:
		if id in stacks[i]:
			stacks[i].erase(id)
			s.release_support(id)
			arrange(i)
			return
func use(g,p,take=false,many=false):
	var j=zone(p)
	var stack=stacks[j]
	var it=g.held()
	if take or not it:
		if not stack.is_empty():g.pick(s.items[stack.back()])
		else:g.ui.notify("Bring a stack here   ·   4   Fold table")
		return
	if not stack.is_empty() and it.kind!=s.items[stack.front()].kind:
		g.ui.notify("Keep one material on each pad")
		return
	if stack.size()>=CAP[it.kind]:
		g.ui.notify("This pad is full")
		return
	var start=g.grip.global_transform
	for id in s.hand.duplicate():
		var obj=s.items[id]
		if obj.kind!=it.kind:continue
		s.hand.erase(id)
		stack.append(id)
		obj.place="desk"
		arrange(j,id,start)
		if not many or stack.size()>=CAP[it.kind]:break
	g.update_grip()
	s.fx.play("slide" if it.kind=="book" else it.kind,top.position,-2)
func describe(g,d,p):
	var j=zone(p)
	var stack=stacks[j]
	var it=g.held()
	var title="Sorting table   "+NUM[j]
	if stack.size():
		var last=s.items[stack.back()]
		title+="   ·   %d / %d"%[stack.size(),CAP[last.kind]]
		d.hint=last.title+"    "+s.rows[last.slot].code
	else:d.hint="Empty pad   ·   4  Fold table" if stacks.all(func(a):return a.is_empty()) else "Empty pad"
	d.title=title
	d.code=""
	if stack.is_empty():
		d.action=g.key("Use")+"  Place   ·   B  Stack" if it else "Bring a piece to sort"
	elif not it:d.action=g.key("Use")+"  Lift top piece"
	else:
		var kind=s.items[stack.back()].kind
		if it.kind!=kind:d.action="Try another pad   ·   F  Lift"
		elif stack.size()>=CAP[kind]:d.action="Pad full   ·   F  Lift"
		else:d.action=g.key("Use")+"  Place   ·   B  Stack   ·   F  Lift"
		if s.hand.size()>=g.capacity():d.action=d.action.replace("   ·   F  Lift","")

