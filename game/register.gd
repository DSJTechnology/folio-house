extends RefCounted
## The bookbinder's shelf list is a second view of the same entries as
## the catalogue. It remembers one address per room, never a world marker.
const LIMIT=8
const LEAF=10
var visible=false
var filter=0
var showing=0
var selected=-1
var leaf=0
var rows=[]
var files=[]
var clipped=-1
var order=[]
var trial=false

func reset(doc):
	visible=false
	filter=0
	leaf=0
	selected=-1
	rows=doc.get("lists",[])
	files=doc.get("catalog",[])
	clipped=doc.get("clip",-1)
	order.clear()

static func sheets(s):
	var entries=[]
	for i in s.rows.size():
		var row=s.rows[i]
		var ids=row.ids.duplicate()
		if row.mode==4:
			ids=row.items.duplicate()
			for id in row.ids:
				if id not in row.items:ids.append(id)
		else:
			ids.sort_custom(func(a,b):return s.rank_key(s.items[a],row.mode)<s.rank_key(s.items[b],row.mode))
		var pos=row.items.size()
		var carrying=0
		for id in ids:
			if s.items[id].place=="hand":carrying+=1
		var title=row.title if row.nick=="" else row.nick
		entries.append({"slot":i,"title":title,"code":row.code,"ids":ids,"placed":pos,"held":carrying,"kind":row.kind,"need":ids.size()-pos})
	return entries

func open_page(u,slot=-1):
	if rows.is_empty():return
	u._page=1
	u._editing=false
	visible=true
	filter=0
	select_items(slot)
	u._turn()
	u.pick=-1

func select_items(slot=-1):
	order.clear()
	leaf=0
	for row in rows:
		if filter==1 and row.held==0:continue
		if filter==2 and (not row.placed or not row.need):continue
		if filter==3 and row.need>0:continue
		order.append(row.slot)
	if filter==0 or filter==2:
		order.sort_custom(func(a,b):
			var ra=rows[a]
			var rb=rows[b]
			var na=ra.need if ra.placed>0 and ra.need else (200 if not ra.need else 100)
			var nb=rb.need if rb.placed>0 and rb.need else (200 if not rb.need else 100)
			if na==nb:return a<b
			return na<nb)
	selected=slot if slot in order else (order[0] if order.size() else -1)
	showing=(maxi(0,order.find(selected))/LIMIT)*LIMIT
	seek_gap()

func seek_gap():
	leaf=0
	if selected<0:return
	var ids=rows[selected].ids
	for j in ids.size():
		if not files[ids[j]].placed:
			leaf=(j/LEAF)*LEAF
			return

func act(u,id,arg=null):
	match id:
		"rows":
			open_page(u,arg)
			return
		"index":
			visible=false
			u._turn()
			return
		"flag":
			if selected<0:return
			clipped=-1 if clipped==selected else selected
			u.command.emit("clip",clipped)
			u.info.clip=clipped
		"finds":
			if arg<0 or arg>=files.size():return
			u._search=""
			u._missing=false
			u._rebuild()
			u._page_start=arg/7*7
			u._focus=arg
			visible=false
			u._turn()
			return
		"group":
			filter=int(arg)
			select_items()
		"select":
			selected=int(arg)
			seek_gap()
		"next_rows":
			if order.is_empty():return
			showing=clampi(showing+int(arg)*LIMIT,0,((order.size()-1)/LIMIT)*LIMIT)
			selected=order[showing]
			seek_gap()
		"page_items":leaf=LEAF if leaf==0 else 0
		"step":
			if order.is_empty():return
			var j=posmod(order.find(selected)+int(arg),order.size())
			showing=j/LIMIT*LIMIT
			selected=order[j]
			seek_gap()
	u.command.emit("turn",null)
	u.surface.queue_redraw()

func key(u,k):
	match k:
		KEY_UP:act(u,"step",-1)
		KEY_DOWN:act(u,"step",1)
		KEY_PAGEUP:act(u,"next_rows",-1)
		KEY_PAGEDOWN:act(u,"next_rows",1)
		KEY_TAB:act(u,"group",(filter+1)%4)
		KEY_SPACE:
			if selected>=0 and rows[selected].ids.size()>LEAF:act(u,"page_items")
		KEY_ENTER,KEY_KP_ENTER,KEY_2:act(u,"flag")
		KEY_F,KEY_SLASH:
			act(u,"index")
			u._editing=true
		_:return false
	return true

func paint(u):
	var L=u.L
	var R=u.R
	var CW=u.CW
	u._paper("Reading room    /    Shelf list","Contents by address",2)
	u._t("Sets & series",L,210,CW-164,38,u.TEAL,u.display)
	u._side_button("1   Catalogue",L+CW-153,213,153,"index")
	var groups=["All","Carried","Started","Full"]
	for i in 4:
		var x=L+120*i
		var hot=u._target(Rect2(x,249,111,40),"group",i)
		if i==filter:u._rect(Rect2(x,249,111,40),u.TEAL)
		else:u._frame(Rect2(x,249,111,40),u.RUST if hot else u.RULE)
		u._center(groups[i],x+55,269,105,17,u.CREAM if i==filter else (u.RUST if hot else u.INK),u.stamps)
	if order.size()==0:
		u._para_fit(["No rows to show.","Pick up a book, bundle or die to see its set here.","File one piece to start a set. Finished sets appear under Full.","Fill any row or drawer to see it here."][filter],L,345,CW,140,24,u.DULL,u.italic)
		u._img(u.FERN,Rect2(R+76,277,320,240),Color(u.TEAL,.72))
		return
	for j in range(showing,mini(showing+LIMIT,order.size())):
		var m=rows[order[j]]
		var y=321+(j-showing)*44
		var box=Rect2(L-5,y-20,CW+10,41)
		var hot=u._target(box,"select",m.slot)
		if m.slot==selected:u._rect(box,Color("73352121"))
		if m.slot==clipped:u._diamond(L+4,y,5,u.RUST)
		u._t(m.code,L+17,y,61,17,u.RUST if hot else u.TEAL,u.stamps)
		u._t(m.title,L+87,y,CW-166,20,u.RUST if hot else u.INK,u.bold if selected==m.slot else u.roman)
		u._right("%d/%d"%[m.placed,m.ids.size()],L+CW-4,y,78,17,u.RUST if m.need==1 else u.TEAL,u.stamps)
		u._line(L,y+21,L+CW,y+21)
	if showing>0:u._side_button("Previous",L,684,129,"next_rows",-1)
	if showing+LIMIT<order.size():u._side_button("Next",L+CW-129,684,129,"next_rows",1)
	u._center("%d / %d"%[1+showing/LIMIT,ceili(float(order.size())/LIMIT)],L+CW*.5,684,170,18,u.DULL,u.sans)
	var row=rows[selected]
	u._stamp(row.code,R,188,100,39)
	u._t(row.title,R+119,207,CW-119,29,u.TEAL,u.display)
	var status="Complete" if row.need==0 else ("%d to file"%row.need)
	if row.held>0:status+="    ·    %d in hand"%row.held
	u._t(status,R,263,CW-150,20,u.RUST,u.italic)
	if row.ids.size()>LEAF:u._side_button("Back 1–10" if leaf else "Next 11–20",R+CW-130,264,130,"page_items")
	for j in range(leaf,mini(leaf+LEAF,row.ids.size())):
		var item=files[row.ids[j]]
		var y=313+(j-leaf)*34
		var hot=u._target(Rect2(R-4,y-15,CW+8,31),"finds",row.ids[j])
		if hot:u._rect(Rect2(R-4,y-15,CW+8,31),Color("72312023"))
		var chip=Rect2(R+3,y-8,14,16)
		u._rect(chip,item.colour)
		u._frame(chip,u.DULL,.8)
		var tone=u.DULL if item.placed else u.INK
		u._t(item.name,R+29,y,CW-179,18,u.RUST if hot else tone,u.roman)
		u._right(item.get("short",""),R+CW-1,y,143,16,u.TEAL if item.placed else u.RUST,u.stamps)
		u._line(R,y+17,R+CW,y+17)
	u._side_button("Unpin" if clipped==selected else "Pin this set",R,684,178,"flag")
	u._right("Select a piece for details",R+CW,684,CW-185,16,u.DULL,u.italic)

func paint_tray(u,state):
	var stock=state.tray
	var choice=state.choice
	var front=stock[choice]
	var big=u.cfg.large_text
	var step=minf(195.,1456./stock.size())
	var span=step*stock.size()
	var left=800-span*.5
	var top=620 if not big else 590
	var width=clampf(span,784,1490)
	u._rect(Rect2(800-width*.5-8,top-97,width+16,83),Color("122922f5"))
	u._frame(Rect2(800-width*.5-4,top-93,width+8,75),u.GOLD,1)
	u._center(front.name+"    ·    "+front.code,800,top-75,width-48,23,u.CREAM,u.bold)
	u._center(front.about,800,top-42,width-48,18,u.GOLD,u.roman)
	for j in stock.size():
		var item=stock[j]
		var select=j==choice
		var x=left+j*step
		var w=step-6.
		var y=top+(0 if select or u.cfg.reduced_motion else 15)
		var r=Rect2(x,y,w,183 if big else 169)
		u._rect(r.grow(2),Color("1d130dd6"))
		u._rect(r,Color("faf0d4") if select else Color("e9dab6"))
		u._frame(r.grow(-5),u.RUST if select else u.RULE,1.8 if select else 1)
		u._rect(Rect2(x+8,y+8,w-16,7),item.hue)
		u._t(str(j+1),x+16,y+34,30,18,u.INK,u.stamps)
		if item.bad:u._right("!",x+w-16,y+33,22,20,u.RUST,u.bold)
		if state.aim==item.slot:u._diamond(x+w-25,y+35,6,u.TEAL)
		u._plate({"book":8,"yarn":9,"die":10}[item.kind],x+w*.5,y+61,110)
		u._center(item.name,x+w*.5,y+108,w-18,17,u.INK,u.roman)
		u._stamp(item.code,x+w*.5-42,y+(130 if big else 123),84,34,u.TEAL if item.slot==state.aim else u.RUST)
	var y=top+(225 if big else 206)
	u._rect(Rect2(475,y-19,650,40),Color("122922f4"))
	u._center("1–%d   Pick     ·     Wheel   Select     ·     Release Tab   Take     ·     Esc   Cancel"%stock.size(),800,y,631,16,u.CREAM,u.stamps)
