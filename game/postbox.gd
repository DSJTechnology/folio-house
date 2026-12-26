extends RefCounted
## Visitors' notes are stored against stable accession numbers. Rearrangement
## can change their addresses without losing the original correspondence.
const Letters=preload("res://post.gd")
var visible=false
var choice=0
var entry=0
var showing_reply=false
var watched=-1
var cards=[]
var last_room=-1


static func requests(room):
	return Letters.MAIL[room]
static func where(room):
	return "visitors_%d"%room
static func stamp(room,j):
	return "reply_%d_%d"%[room,j]
static func update(g,id=-1):
	var letters=requests(g.room)
	for i in letters.size():
		var key=stamp(g.room,i)
		if g.values.has(key):continue
		var ids=letters[i].ids
		if id>=0 and id not in ids:continue
		var ready=true
		for k in ids:
			if g.stock.items[k].place!="shelf":
				ready=false
				break
		if ready:
			g.values[key]=true
			if id>=0:g.ui.notify("Reply from "+letters[i]["from"]+"   ·   5   Read")
static func annotate(g,data):
	var k=g.values.get(where(g.room),-1)
	if k<0 or k>=3:return
	var card=requests(g.room)[k]
	var count=0
	data.matching=false
	var tip=""
	for id in card.ids:
		var item=g.stock.items[id]
		if item.place=="shelf":count+=1
		else:
			if item.place=="hand":tip=g.stock.rows[item.slot].code
			if id==g.target.get("id",-1) or item.slot==g.target.get("s",-1):data.matching=true
	if g.held() and g.held().id in card.ids:tip=g.stock.rows[g.held().slot].code
	data.clip="%s    ·    %d / %d"%[card.subject,count,card.ids.size()]
	if tip!="":data.clip+="    ·    "+tip
static func docket(g):
	update(g)
	var letters=requests(g.room).duplicate(true)
	var count=0
	for r in 8:
		for i in 3:
			if g.values.has(stamp(r,i)):count+=1
	for i in 3:
		var n=0
		for id in letters[i].ids:
			if g.stock.items[id].place=="shelf":n+=1
		letters[i].done=n
		letters[i].answered=g.values.has(stamp(g.room,i))
	return {"cards":letters,"watch":g.values.get(where(g.room),-1),"replies":count}
func reset(u):
	visible=false
	if not u.info.has("post"):return
	var rec=u.info.post
	cards=rec.cards
	watched=rec.watch
	if u.info.room!=last_room:
		last_room=u.info.room
		choice=0
	if watched>=0:choice=watched
	entry=0
func turn_to(u,n):
	choice=posmod(n,3)
	entry=0
	var card=cards[choice]
	for i in card.ids.size():
		if not u.info.catalog[card.ids[i]].placed:
			entry=i
			break
	showing_reply=card.answered
	u.command.emit("turn",null)
func open(u):
	if cards.size()!=3:return
	u._page=0
	u._editing=false
	u.shelf_list.visible=false
	visible=true
	turn_to(u,choice)
	u.pick=-1
	u.surface.queue_redraw()
func act(u,id,arg=null):
	match id:
		"post":
			if visible:
				visible=false
				u._turn()
			else:open(u)
		"read":turn_to(u,arg)
		"correspond":
			showing_reply=not showing_reply
			u.command.emit("turn",null)
		"follow":
			watched=-1 if watched==choice else choice
			u.info.post.watch=watched
			u.shelf_list.clipped=-1
			u.info.clip=-1
			u.command.emit("follow",watched)
			u.command.emit("turn",null)
		"accession":
			visible=false
			u._page=1
			u.shelf_list.act(u,"finds",int(arg))
	u.surface.queue_redraw()
func key(u,k):
	match k:
		KEY_DOWN:turn_to(u,choice+1)
		KEY_UP:turn_to(u,choice-1)
		KEY_2:act(u,"follow")
		KEY_TAB:entry=(entry+1)%cards[choice].ids.size()
		KEY_ENTER,KEY_KP_ENTER:act(u,"accession",cards[choice].ids[entry])
		KEY_SPACE:
			if cards[choice].answered:act(u,"correspond")
		_:return false
	return true

func envelope(u,x,y,c,opened):
	u._frame(Rect2(x,y,41,26),c,1.4)
	for j in [0,1]:
		u._line(x+j*41,y,x+20.5,y+15,c,1.4)
		u._line(x+j*41,y+26,x+j*13+15,y+11,c,1.3)
	if opened:
		u._line(x,y,x+20,y-11,c,1.4)
		u._line(x+41,y,x+20,y-11,c,1.4)
	else:
		u.surface.draw_circle(Vector2(x+20,y+15),5,u.RUST)
		u.surface.draw_circle(Vector2(x+20,y+15),3,u.GOLD,false,1,true)

func paint(u):
	u._paper("Correspondence","For opening day",1)
	var L=u.L
	var R=u.R
	var W=u.CW
	var card=cards[choice]
	u._t("Visitors’ post",L,209,W-142,39,u.TEAL,u.display)
	u._stamp("%d / 24"%u.info.post.replies,L+W-118,190,118,37)
	u._t(u.info.rooms[u.info.room].name,L,258,W,24,u.RUST,u.italic)
	for j in 3:
		var m=cards[j]
		var y=324+j*94
		var box=Rect2(L-8,y-39,W+16,86)
		var hot=u._target(box,"read",j)
		if choice==j or hot:u._rect(box,Color("96422220"))
		envelope(u,L+9,y-11,u.TEAL if m.answered else u.RUST,m.answered)
		u._t(m.subject,L+69,y-11,W-146,24,u.TEAL if choice==j else u.INK,u.bold if choice==j else u.roman)
		u._t(m["from"],L+69,y+20,W-129,19,u.DULL,u.italic)
		u._right("%d / %d"%[m.done,m.ids.size()],L+W,y,W-386,17,u.TEAL,u.stamps)
		if j==watched:u._diamond(L+W-32,y+22,5,u.RUST)
		u._line(L,y+46,L+W,y+46)
	u._para_fit("File each piece at its own address to get a reply. These visits are optional.",L,582,W,79,19,u.DULL,u.italic)
	u._side_button("5   Projects",L,678,185,"post")
	u._side_button("2   Unpin" if watched==choice else "2   Pin letter",L+W-206,678,206,"follow")
	u._t(card.subject,R,206,W,32,u.TEAL,u.display)
	u._line(R,238,R+W,238)
	u._t(("REPLY" if showing_reply else "REQUEST")+"    /    "+card["from"].to_upper(),R,263,W,17,u.RUST,u.stamps)
	u._para_fit(card.reply if showing_reply else card.body,R,287,W,132,22,u.INK,u.italic)
	u._line(R,428,R+W,428)
	var ids=card.ids
	for j in ids.size():
		var id=ids[j]
		var item=u.info.catalog[id]
		var y=451+j*35
		var box=Rect2(R-6,y-16,W+10,33)
		if u._target(box,"accession",id) or entry==j:u._rect(box,Color("274d3a1a"))
		if item.placed:u._diamond(R+10,y,5,u.TEAL)
		else:u._frame(Rect2(R+5,y-5,10,10),u.DULL)
		u._t(item.code,R+30,y,63,17,u.RUST,u.stamps)
		u._t(item.name,R+108,y,W-206,19,u.INK,u.roman)
		u._right(item.short,R+W-2,y,96,15,u.TEAL,u.sans)
		u._line(R,y+17,R+W,y+17)
	if card.answered:u._side_button("Original" if showing_reply else "See reply",R+W-149,691,149,"correspond")
	u._t("Tab   Item    ·    Enter   Record",R,706,W-153,17,u.DULL,u.sans)

