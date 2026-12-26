extends Node3D
## Single owner of every accession's place. Ids index the collection in stable
## order, independently of pile layout, catalogue search order or row order.
const GROUPS=[
	[12,2,2],[15,1,0],[1,7,0],[2,1,5],
	[11,1,0],[13,2,1],[6,2,4],[12,2,2]
]
const KINDS=["book","yarn","die"]
const PER=[20,7,7]
const RULES=["Volume","Author","Title","Year","Own order","Colour","Fibre"]
var items=[]
var rows=[]
var art
var desk
var caddies
var bookends
var fit
var policies={}
var custom=false
var room=0
var bodies={}
var moving={}
var hand=[]
var cart=[]
var done=0
var fresh=true
var random=RandomNumberGenerator.new()
var drawer_moves={}
var pile_angle=0.0
var fx
var t0
var flying={}
var installed=false
var baking=false
var settled=false
var idle={}
var rest_mark={}
var stats=[0,0,0]
var last_recovered=""
var mat={}
var recovered=0
var tabled=[]
var anchors
var shade:MultiMesh
static func total(r):
	return (GROUPS[r][0]*20+(GROUPS[r][1]+GROUPS[r][2])*7)*6
func setup(house,idx:int,sound,snap={},salt=0):
	t0=Time.get_ticks_msec()
	room=idx
	fx=sound
	random.seed=107722+room*897+salt
	fresh=snap.is_empty()
	art=preload("res://collection.gd").new()
	add_child(art)
	fit=preload("res://fittings.gd").new()
	add_child(fit)
	anchors=house.bays
	var kinds=[]
	for k in 3:
		for b in GROUPS[room][k]:kinds.append(KINDS[k])
	# Show specialist cases on the main floor and keep books on upper tiers.
	if kinds.size()>12:
		for i in range(12,kinds.size()):
			var tmp=kinds[i]
			kinds[i]=kinds[i-6]
			kinds[i-6]=tmp
	if room==0:
		for j in [0,1,2,3]:
			var tmp=kinds[2+j]
			kinds[2+j]=kinds[6+j]
			kinds[6+j]=tmp
	assert(kinds.size()==anchors.size())
	fit.build(anchors,kinds)
	rows=fit.rows
	for k in KINDS:
		var p=PhysicsMaterial.new()
		p.friction={"book":.77,"yarn":.93,"die":.51}[k]
		p.bounce={"book":.02,"yarn":.12,"die":.42}[k]
		mat[k]=p
	var ords=[0,0,0]
	for s in rows.size():
		var row=rows[s]
		var k=KINDS.find(row.kind)
		row.capacity=PER[k]
		row.ids=[]
		row.original=items.size()
		row.nick=""
		for j in row.capacity:
			var item=art.make(row.kind,room,ords[k])
			ords[k]+=1
			item.id=items.size()
			item.slot=s
			item.place="loose"
			item.xf=Transform3D.IDENTITY
			item.credited=false
			item.examined=false
			item.handled=false
			items.append(item)
			row.ids.append(item.id)
			row.title=item.group
	bookends=preload("res://keepsakes.gd").new()
	add_child(bookends)
	bookends.setup(rows,room)
	art.populate(house.decor_runs)
	if fresh:
		var file="res://layout/room%d.pile"%room
		if salt!=0:
			# Seeded free play picks one of several physical spills per room.
			# The lookup runs only on first entering that room.
			var v=1+posmod(hash("%s/%s"%[salt,room]),3)
			file="res://layout/room%d_v%d.pile"%[room,v]
		if not baking and FileAccess.file_exists(file):
			var f=FileAccess.open(file,FileAccess.READ)
			var xfs=f.get_var()
			if xfs.size()==items.size():
				if salt!=0:exchange_twins(xfs)
				for it in items:it.xf=xfs[it.id]
				settled=true
		if not settled:scatter()
	else:
		restore(snap)
	setup_shadows()
	for it in items:
		shade_item(it)
		art.add_item(it,it.xf)
		if it.place=="loose":
			spawn(it,(fresh and not settled and (it.kind!="book" or it.get("spilled",false))) or snap.get("active",{}).has(it.id))
			if not fresh and snap.get("active",{}).has(it.id):
				var v=snap.active[it.id]
				bodies[it.id].linear_velocity=v[0]
				bodies[it.id].angular_velocity=v[1]
		elif it.place=="hand":art.hide_item(it)
	for row in rows:
		if not row.items.is_empty():arrange(row)
	park_cart()
	caddies=preload("res://carriers.gd").new()
	caddies.setup(self,snap)
	desk=preload("res://trestle.gd").new()
	desk.setup(self,snap.get("desk",{}))
	installed=true
	print("Stock | ",items.size()," items, ",rows.size()," rows | ",Time.get_ticks_msec()-t0," ms")

func exchange_twins(xfs):
	# Exchange accessions with identical dimensions and collision hulls.
	# This changes which set is buried, without shifting any point of support.
	var groups={}
	for it in items:
		if it.id==0:continue
		var shape=it.rank if it.kind=="die" else it.get("form",-1)
		var group=[it.kind,shape,it.size]
		if not groups.has(group):groups[group]=[]
		groups[group].append(it.id)
	for ids in groups.values():
		if ids.size()<2:continue
		var saved=[]
		for id in ids:saved.append(xfs[id])
		permute(saved)
		for n in ids.size():xfs[ids[n]]=saved[n]
func permute(list):
	for i in range(list.size()-1,0,-1):
		var j=random.randi_range(0,i)
		var a=list[j]
		list[j]=list[i]
		list[i]=a
func roll(n:float):
	return random.randf_range(-n,n)
func scatter():
	var books=[]
	var wool=[]
	var dice=[]
	for it in items:
		match it.kind:
			"book":books.append(it.id)
			"yarn":wool.append(it.id)
			"die":dice.append(it.id)
	# Keep a run of related books together under crosswise stacks.
	var by_group=[]
	for i in range(0,books.size(),20):by_group.append(books.slice(i,i+20))
	permute(by_group)
	books=[]
	for g in by_group:
		permute(g)
		books.append_array(g)
	books.erase(0)
	var tower=books.slice(0,24)
	books=books.slice(24)
	tower.append(0)
	stack(tower,Vector3(-.8,0,6.53),-.13)
	# Six crescent-shaped collapses, broken up by rough stacks and skids.
	var clusters=[Vector3(-2.15,0,4.77),Vector3(.83,0,4.42),Vector3(.11,0,2.31),Vector3(-1.62,0,.98),Vector3(1.47,0,-.29),Vector3(-1.43,0,-3.24)]
	var places=[Vector3(-.8,0,6.53)]
	var ix=0
	while not books.is_empty():
		var c=clusters[ix%6]
		var a=random.randf()*TAU
		var dist=0.0
		var p=c
		for attempt in 80:
			dist=random.randf_range(0,.88+attempt*.021)
			a=roll(PI)
			p=c+Vector3(cos(a)*dist,0,sin(a)*dist*.91)
			if absf(p.x)>3.11 or p.z< -5 or p.z>6.13 or (p.z>3.58 and p.x>1.78) or (p.z>4.08 and p.x< -2.79):continue
			var free=true
			for q in places:
				if p.distance_squared_to(q)<.087:
					free=false
					break
			if free:break
		if p.z>3.58 and p.x>1.65:p=Vector3(p.x-.47,0,p.z-1.8)
		places.append(p)
		var count=random.randi_range(1,6)
		if ix<16 or (ix<91 and ix%3==0):
			count=random.randi_range(12,31) if dist<1.15 else random.randi_range(8,18)
		if ix<6:count=31
		if room==0:
			# Broad collapses near the door lead to taller stacks by the stairs.
			if count>9 and p.z>2.2:count=mini(count,11+ix%9)
			elif count>20 and ix%3!=2:count=18+ix%7
		# Smaller annexes have few books. A shelf tipped out in fans and
		# handfuls gives their mixed collections a broken, accessible edge.
		if room in [2,3,6]:
			if ix==0 or (ix%9==4 and room!=2):
				count=random.randi_range(12,20)
			else:
				count=random.randi_range(1,5)
				if ix%6==2:count=8
		stack(books.slice(0,count),p,a if ix%4==0 else roll(1.32))
		books=books.slice(count)
		ix+=1
	var cloths=[Vector3(-2.21,0,5.98),Vector3(.55,0,5.3),Vector3(-3.28,0,1.7),Vector3(1.82,0,-4.07),Vector3(-2.41,0,-4.22)]
	permute(wool)
	for j in wool.size():
		var it=items[wool[j]]
		var a=roll(PI)
		var c=cloths[j%5]
		var pos=c+Vector3(roll(.58)+roll(.22),random.randf_range(.01,.23),roll(.52))
		var b=Basis(Vector3.UP,a)
		if it.size.y>.15:b=b*Basis(Vector3.RIGHT,PI/2)
		it.xf=Transform3D(b,pos+Vector3.UP*(absf((b*it.size).y)*.5+.008))
	permute(dice)
	for j in dice.size():
		var it=items[dice[j]]
		var p=Vector3(-2.07+float(j%28)*.127+roll(.044),it.size.y*.5+.009,-5.32+float(j/28)*.151+roll(.06))
		if j%3!=0:p=Vector3(2.4+roll(.665),.81+it.size.y*.5,-5.67+roll(.294))
		if j%4==0:p=Vector3(roll(.87),p.y,4.76+roll(.79))
		if j%11==0:p=Vector3(2.37+roll(.53),p.y,-5.63+roll(.24))
		it.xf=Transform3D(Basis(Vector3.UP,roll(PI)),p)
func stack(ids,p,angle):
	var h=.003
	var loose=ids.size()<9 and ids.back()!=0
	var tumble=ids.back()!=0 and ids.size()>10 and random.randf()<.56
	if room==0 and ids.size()>8 and ids.back()!=0:
		angle=wrapf(angle,-PI*.5,PI*.5)*.55
	var idx=0
	var x=p.x
	var z=p.z
	for id in ids:
		var it=items[id]
		angle+=roll(.224)
		var b=Basis(Vector3.UP,angle+roll(.21))*Basis(Vector3.BACK,PI*.5)
		if id==0:b=Basis(Vector3.UP,-.06)*Basis(Vector3.BACK,PI*.5)
		if loose or (tumble and idx>floori(.37*ids.size())):
			it.spilled=true
			b=Basis(Vector3.RIGHT,roll(.37) if loose else .12)*b
		idx+=1
		it.xf=Transform3D(b,Vector3(x,h+it.size.x*.5+(.09 if loose else 0.0),z))
		h+=it.size.x+.0001
		x=lerpf(x,p.x,.21)+roll(.013)
		z=lerpf(z,p.z,.21)+roll(.012)

func spawn(it,awake):
	var body=RigidBody3D.new()
	body.collision_layer=2
	body.collision_mask=3
	body.can_sleep=true
	body.transform=it.xf
	body.set_meta("item",it.id)
	body.physics_material_override=mat[it.kind]
	body.linear_damp=.4
	body.angular_damp=1.25
	body.mass=clampf(it.size.x*it.size.y*it.size.z*620,.17,1.6) if it.kind=="book" else (.086 if it.kind=="yarn" else .011)
	body.continuous_cd=it.kind=="die" or awake
	var col=CollisionShape3D.new()
	if it.kind=="yarn" and it.form in [0,4]:
		col.shape=SphereShape3D.new()
		col.shape.radius=it.size.y*.5
		body.angular_damp=3.2
	elif it.kind=="die":
		col.shape=art.die_hull(it)
		body.angular_damp=4.4
	else:
		col.shape=BoxShape3D.new()
		col.shape.size=it.size
		col.shape.margin=.001
	body.add_child(col)
	body.freeze=not awake
	body.sleeping=not awake
	add_child(body)
	bodies[it.id]=body
	body.sleeping_state_changed.connect(wake.bind(it.id))
	if awake:
		moving[it.id]=true
		if installed:
			body.contact_monitor=true
			body.max_contacts_reported=2
			body.body_entered.connect(bump.bind(it.id),CONNECT_ONE_SHOT)
	return body
func bump(_other,id):
	if bodies.has(id):
		var it=items[id]
		fx.play("heavy" if it.kind=="book" else it.kind,bodies[id].position,-3)
func wake(id):
	if bodies.has(id): moving[id]=true
func _physics_process(_delta):
	if not installed:return
	for id in moving.keys():
		if not bodies.has(id):
			moving.erase(id)
			continue
		var rb=bodies[id]
		var it=items[id]
		it.xf=rb.transform
		# Only park an island member after remaining within a few millimetres
		# for a full second. Jolt's relative sleep can otherwise fight tall stacks.
		if not rest_mark.has(id) or rb.position.distance_squared_to(rest_mark[id])>.000036:
			idle[id]=0
			rest_mark[id]=rb.position
		else:
			idle[id]=idle.get(id,0)+1
			if idle[id]>64 and rb.linear_velocity.length()<.16:
				rb.sleeping=true
				rb.freeze=true
				rb.linear_velocity=Vector3.ZERO
				rb.angular_velocity=Vector3.ZERO
		if rb.position.y>-.27 and rb.position.y<.0095 and rb.linear_velocity.y<.04:
			var pos=rb.position
			var bx=rb.basis
			var d=it.size
			var low=(absf(bx.x.y)*d.x+absf(bx.y.y)*d.y+absf(bx.z.y)*d.z)*.50
			if it.kind=="die":
				low=.0
				for v in art.die_hull(it).points:low=maxf(low,-(bx*v).y)
			elif it.kind=="yarn":low=d.z*.5
			if pos.y<low-.0018:
				pos.y=low+.0004
				rb.position=pos
				it.xf=rb.transform
		if rb.position.y<-.27 or absf(rb.position.x)>13 or absf(rb.position.z)>14:
			rb.position=Vector3(.47+roll(.12),.35,7.4)
			rb.linear_velocity=Vector3.ZERO
			last_recovered=it.title
			recovered+=1
		art.pose(it,it.xf)
		shade_item(it)
		if rb.sleeping or rb.freeze:
			rest_mark.erase(id)
			moving.erase(id)
			idle.erase(id)
func take(it):
	var s=it.slot
	if it.place=="loose":
		var rb=bodies[it.id]
		var p=rb.position
		bodies.erase(it.id)
		remove_child(rb)
		rb.queue_free()
		release_support(it.id)
	elif it.place=="shelf":
		rows[s].items.erase(it.id)
		done-=1
		arrange(rows[s],true)
	elif it.place=="desk":desk.remove(it.id)
	elif it.place in ["basket","case"]:
		caddies.loaded[it.place].erase(it.id)
		caddies.arrange(it.place)
	elif it.place=="cart":
		cart.erase(it.id)
		park_cart()
	else:return
	hand.push_front(it.id)
	it.place="hand"
	shade_item(it)
	flying.erase(it.id)
	art.hide_item(it)
func release_item(it,xf,velocity):
	hand.erase(it.id)
	it.xf=xf
	it.place="loose"
	art.pose(it,xf)
	var rb=spawn(it,true)
	rb.linear_velocity=velocity
	rb.angular_velocity=Vector3(roll(.6),roll(.6),roll(.6))*(12 if it.kind=="die" else 1)

func rank_key(it,mode):
	match mode:
		1:return it.author.split(" ")[-1]+", "+it.author
		2:return it.title
		3:return it.get("year",it.rank)
		5:return it.colour.h
		6:return it.fibre+str(it.weight)+str(it.lot)
		_:return it.rank
# Catalogue transfers change future assignments only. A case must be vacant.
func index_case(bay,mode):
	var first=bay*6
	var base=rows[first]
	if base.kind=="die":return false
	var ids=[]
	for i in range(first,first+6):
		if not rows[i].items.is_empty():return false
		ids.append_array(rows[i].ids)
	ids.sort()
	if mode:
		ids.sort_custom(func(a,b):
			var x=rank_key(items[a],mode)
			var y=rank_key(items[b],mode)
			return a<b if x==y else x<y)
	var limit=base.capacity
	for i in 6:
		var used=0.0
		for j in limit:used+=items[ids[i*limit+j]].size.x+.0015
		if used>base.width:return false
	for i in 6:
		var r=rows[first+i]
		r.mode=mode
		r.ids=ids.slice(i*limit,(i+1)*limit)
		for uid in r.ids:items[uid].slot=first+i
		var a=items[r.ids.front()]
		var b=items[r.ids.back()]
		match mode:
			0:r.title=a.group
			1,2:r.title=RULES[mode]+"    "+str(rank_key(a,mode)).left(2)+" – "+str(rank_key(b,mode)).left(2)
			3:r.title=str(a.year)+" – "+str(b.year)
			5:r.title="Colour run  "+str(i+1)
			6:r.title=a.fibre if a.fibre==b.fibre else a.fibre+" / "+b.fibre
	policies[bay]=mode
	return true

func exchange_issue(from,to):
	if from<0 or from>=rows.size():return "Pin a set with 2 first"
	if to<0 or to>=rows.size() or to==from:return "Aim at a different empty row"
	var a=rows[from]
	var b=rows[to]
	if a.kind!=b.kind:return "Both rows must hold the same kind"
	if not a.items.is_empty() or not b.items.is_empty():return "Empty "+a.code+" and "+b.code+" before exchanging"
	if policies.get(a.bay,0)!=0 or policies.get(b.bay,0)!=0:return "H   Return both cases to their original index"
	return ""
func exchange(from,to):
	if exchange_issue(from,to)!="":return false
	var a=rows[from]
	var b=rows[to]
	for attr in ["ids","title","nick","mode"]:
		var v=b[attr]
		b[attr]=a[attr]
		a[attr]=v
	for n in [from,to]:
		for uid in rows[n].ids:items[uid].slot=n
	custom=true
	return true

func arrange(row,animate=false,entering=-1):
	if row.mode!=4:
		row.items.sort_custom(func(a,b):return rank_key(items[a],row.mode)<rank_key(items[b],row.mode))
	var x=-.574
	for j in row.items.size():
		var it=items[row.items[j]]
		var p=Vector3(x+it.size.x*.5,it.size.y*.5,.167-it.size.z*.5)
		x+=it.size.x+.0015
		if it.kind=="yarn":p=Vector3((j-3)*.169,it.size.y*.5,.198-.5*it.size.z)
		if it.kind=="die":p=Vector3((it.rank-3)*.149,.141+art.die_rest_height(it),.009+(.31 if row.open else 0))
		var end=row.frame.translated_local(p)
		if animate:
			flying[it.id]=[it.xf,end,0.0,.49 if entering==it.id else .19,it.id==entering]
		else:
			it.xf=end
			art.pose(it,end)
	bookends.refresh(row,x+.574)
func shelve(it,slot,start,x=0.0,animate=true):
	if it.slot!=slot or it.place!="hand" or it.damaged:return false
	var row=rows[slot]
	if it.kind=="die" and not row.open:return false
	if it.kind=="book":
		var width=it.size.x
		for id in row.items:width+=items[id].size.x+.0015
		if width>row.width:return false
	hand.erase(it.id)
	if row.mode==4:
		var ix=0
		for id in row.items:
			if (row.frame.affine_inverse()*items[id].xf.origin).x<x:ix+=1
		row.items.insert(ix,it.id)
	else:row.items.append(it.id)
	it.place="shelf"
	it.xf=start
	done+=1
	arrange(row,animate,it.id)
	return true
func toggle(row):
	row.open=not row.open
	var goal=row.frame.translated_local(Vector3(0,0,.31 if row.open else 0))
	drawer_moves[row.code]=[row.drawer,row.drawer.transform,goal,0.0]
	arrange(row,true)
	fx.play("open" if row.open else "close",row.frame.origin)
func park_cart():
	var xs=[-.426,-.426]
	for j in cart.size():
		var it=items[cart[j]]
		var line=int(j/6)
		var pos=Vector3(xs[line]+it.size.x*.5,.901-.63*line+it.size.y*.5,0)
		xs[line]+=it.size.x+.004
		it.xf=fit.cart.transform.translated_local(pos)
		art.pose(it,it.xf)
func _process(delta):
	for k in drawer_moves.keys():
		var v=drawer_moves[k]
		v[3]=minf(1,v[3]+delta*3.9)
		v[0].transform=v[1].interpolate_with(v[2],smoothstep(0,1,v[3]))
		if v[3]>=1:drawer_moves.erase(k)
	for id in flying.keys():
		var a=flying[id]
		a[2]=minf(1,a[2]+delta/a[3])
		var it=items[id]
		var t=smoothstep(0,1,a[2])
		it.xf=a[0].interpolate_with(a[1],t)
		if a[4]:
			# Turn to face the row, align the spine, then finish with a short slide.
			var front=rows[it.slot].frame.basis.z
			var prepared=a[1].translated(front*(.237 if it.kind=="book" else .115))
			if a[2]<.66:
				var arc=smoothstep(0,.66,a[2])
				it.xf=a[0].interpolate_with(prepared,arc)
				it.xf.origin+=Vector3.UP*.045*sin(arc*PI)
			else:it.xf=prepared.interpolate_with(a[1],smoothstep(.66,1.,a[2]))
		art.pose(it,it.xf)
		if a[2]>=1:
			if a[4]:fx.play("slide" if it.kind=="book" else it.kind,it.xf.origin,-2)
			flying.erase(id)

func snapshot():
	var records=[]
	var active_set={}
	for uid in moving:
		if bodies.has(uid):active_set[uid]=[bodies[uid].linear_velocity,bodies[uid].angular_velocity]
	for it in items:
		records.append([it.place,bodies[it.id].transform if bodies.has(it.id) else it.xf,it.damaged,it.credited,it.examined,it.handled,it.get("repaired",false)])
	var books=[]
	for row in rows:books.append([row.mode,row.open,row.nick,row.items.duplicate()])
	var catalogue=[]
	if custom:
		for row in rows:catalogue.append([row.ids.duplicate(),row.title])
	return {"catalogue":catalogue,"desk":desk.state(),"containers":caddies.state(),"policies":policies.duplicate(),"active":active_set,"records":records,"rows":books,"hand":hand.duplicate(),"cart":cart.duplicate(),"trolley":fit.cart.transform,"ladder":fit.ladder.transform,"stool":fit.stool.transform}
func restore(snap):
	if snap.get("catalogue",[]).size()==rows.size():
		custom=true
		policies=snap.get("policies",{}).duplicate()
		for s in rows.size():
			var data=snap.catalogue[s]
			rows[s].ids=data[0].duplicate()
			rows[s].title=data[1]
			for uid in rows[s].ids:items[uid].slot=s
	else:
		for bay in snap.get("policies",{}):index_case(bay,snap.policies[bay])
	for it in items:
		var a=snap.records[it.id]
		it.place=a[0]
		it.xf=a[1]
		it.damaged=a[2]
		it.credited=a[3]
		it.examined=a[4]
		it.handled=a[5]
		it.repaired=a[6]
		if it.place=="shelf":done+=1
	for i in rows.size():
		var a=snap.rows[i]
		var row=rows[i]
		row.mode=a[0]
		row.open=a[1]
		row.nick=a[2]
		row.items=a[3].duplicate()
		if row.open:row.drawer.transform=row.frame.translated_local(Vector3(0,0,.31))
	hand=snap.hand.duplicate()
	cart=snap.cart.duplicate()
	fit.cart.transform=snap.trolley
	fit.ladder.transform=snap.ladder
	fit.stool.transform=snap.stool


func preview(row,it,x):
	if row.kind!="book":
		if row.kind=="yarn":
			var idx=0
			for uid in row.items:
				if rank_key(items[uid],row.mode)<rank_key(it,row.mode) if row.mode!=4 else (row.frame.affine_inverse()*items[uid].xf.origin).x<x:idx+=1
			fit.preview(row,(idx-3)*.169,.14)
		else:fit.retract()
		return
	var left=-.574
	for id in row.items:
		var before=(row.frame.affine_inverse()*items[id].xf.origin).x<x if row.mode==4 else rank_key(items[id],row.mode)<rank_key(it,row.mode)
		if before:left+=items[id].size.x+.0015
	fit.preview(row,left+it.size.x*.5,it.size.x+.007)
func release_support(id):
	var p=items[id].xf.origin
	for uid in bodies:
		var b=bodies[uid]
		var d=b.position-p
		if d.y>-.005 and d.y<1.42 and d.x*d.x+d.z*d.z<.0529:
			b.freeze=false
			rest_mark.erase(uid)
			b.sleeping=false
			moving[uid]=true


func setup_shadows():
	# Short contact penumbrae immediately under small floor objects.
	var n=MultiMeshInstance3D.new()
	shade=MultiMesh.new()
	shade.transform_format=MultiMesh.TRANSFORM_3D
	var q=PlaneMesh.new()
	q.size=Vector2.ONE
	var sh=Shader.new()
	sh.code="""shader_type spatial;
	render_mode unshaded,depth_draw_never;
	void fragment(){
		float v=length((UV-.5)*2.);
		ALBEDO=vec3(.009,.003,.001);
		ALPHA=.68*(1.-smoothstep(.26,1.,v));
	}"""
	var m=ShaderMaterial.new()
	m.shader=sh
	q.material=m
	shade.mesh=q
	shade.instance_count=items.size()
	n.multimesh=shade
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
func shade_item(it):
	var p=it.xf.origin
	var scale=Vector3.ONE*.000001
	if it.place=="loose" and p.y<.147:
		if it.kind=="book":scale=Vector3(it.size.y*1.92,1,it.size.z*2.07)
		else:scale=Vector3(it.size.x*1.91,1,maxf(it.size.y,it.size.z)*1.81)
	var ang=atan2(it.xf.basis.z.x,it.xf.basis.z.z)
	p.y=.008
	shade.set_instance_transform(it.id,Transform3D(Basis(Vector3.UP,ang).scaled_local(scale),p))

