extends RefCounted
## The eight keys and the terms of the private bequest.
const NAMES=["Sounding Hall","The Novelist’s Walk","Dye Loft","The Games Room","County Archive","The Observatory","Cabinet of Rarities","Great Reading Room"]
const LETTERS=[
	"Dearest Kit,\nYou hold the deeds now. When the sea came over the quay, the neighbours emptied the lower floor in an hour. We got everything back in the dry. I’m afraid that’s as far as we got.\nWith love, your great-aunt Nell",
	"A small debt to the village. The boatmen used to pass a single novel between six boats. I bought six copies the moment I found out. I kept the paperbacks because their margins are better than most of my hardbacks.",
	"Each winter my sister sent us packets of wool. The wraps with the same colour name need not be from the same vat. If you’ve ever run out halfway down a sleeve, you know why the little number matters.",
	"The Tuesday club meets at seven. The box marked for a new set was never opened. They would sooner search on hands and knees for an old favourite. Look under the table before you move on.",
	"Enclosed is the vestry’s receipt for our deposit. You might think a faded ferry ledger worth very little. There were weeks it was the only list we had of who made it home.",
	"Up on the walk you can see the marker where the old pier ended. That was where your grandfather taught me the stars. We used to bring an almanac up and contrive to stay till breakfast.",
	"The door was fitted for the coin collection. We sold the coins in the second bad winter. What we kept here afterwards was the work of people whose names never made the papers.",
	"I left a space for you at the long table. I hope you’ll make a little more room, in time. There is no settlement or ceremony required. Just draw the curtains back, put the kettle on and open the door."
]
const THRESHOLDS=[20,48,35,35,70,80,84,0]
const WORK=[
	"File 20 objects. Match the ticket to the brass shelf tag. A starts on the west wall. The press and winder are by the entrance.",
	"File 48 objects including one full series. Look for volumes from the same run in neighbouring stacks.",
	"File 35 pieces, including 28 yarn bundles. Wind the tangles at the workbench and group shades by lot.",
	"File 35 pieces including 21 dice. Open the numbered drawers and seat the missing shapes. F closes a drawer.",
	"File 70 pieces and repair two bindings. Use the brass press at the entrance, or a bone folder if trained.",
	"File 80 pieces including 8 gallery books. Take the stairs and cross to the upper cases.",
	"File 84 pieces including three complete sets. Check the collector’s drawers and look beneath the tables.",
	"Reunite every remaining set across all eight rooms. Finish the last shelf to open the house."
]
const EXTRA=[
	"Optional · Set the fallen stool upright.",
	"Optional · Order a full row by author.",
	"Optional · Name a row of wool.",
	"Optional · Reunite four dice sets.",
	"Optional · File a full row by year.",
	"Optional · Use a trolley for six volumes.",
	"Optional · Complete a whole display of dice.",
	"Optional · Write your own label for the last shelf."
]
const CONTROLS=[
	"WASD   Move   ·   Shift   Brisk walk",
	"Mouse   Look or turn an inspected item",
	"Right click   Focus   ·   Z   Toggle focus",
	"Left click   Use   ·   Ctrl   Hold crouch",
	"J   Journal    ·    Esc   Pause or go back",
	"Tab   Cycle or hold   ·   4   Trestle",
	"F   Push cart, roll ladder, slide drawer",
	"Space   Step down from ladder",
	"V   Nudge loose piece aside",
	"T / L   Order or label   ·   H   Case index",
	"G / B   Gather close pieces or file a run",
	"X   Select a match with trolley practice",
	"F5   Save   ·   P   Hide ticket",
	"1 / 2 / 3   Shelf list, pin or exchange"
]
const CLOSING="Saturday, nine o’clock\n\nThe first visitor brought back a book fifty-seven years late. She’d read it every spring, she said, and wanted someone else to have a summer with it.\n\nI stamped the card and put it out on the table.\n\nKit, Keeper of Folio House"
var prefix="user://"
func write(key,data):
	var path=prefix+key
	var f=FileAccess.open(path+".pending",FileAccess.WRITE)
	if f==null:return false
	f.store_pascal_string("Folio House · cabinet 1")
	f.store_var(data,false)
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if not ok or read_one(path+".pending")==null:return false
	var dir=DirAccess.open(prefix)
	if dir.file_exists(key):
		if dir.file_exists(key+".previous"):dir.remove(key+".previous")
		if dir.rename(key,key+".previous")!=OK:return false
	if dir.rename(key+".pending",key)!=OK:
		if dir.file_exists(key+".previous"):dir.rename(key+".previous",key)
		return false
	return true
func read_one(path):
	if not FileAccess.file_exists(path):return null
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()<32 or f.get_length()>128*1024*1024:return null
	if f.get_pascal_string()!="Folio House · cabinet 1":return null
	var v=f.get_var(false)
	return v if v is Dictionary else null
func read(key):
	for suffix in ["",".previous"]:
		var d=read_one(prefix+key+suffix)
		if d!=null:return d
	return {}

static func where(it):
	match it.place:
		"shelf":return "In its case"
		"hand":return "In hand"
		"desk":return "On the folding table"
		"cart":return "On the trolley"
		"basket":return "In the knitting basket"
		"case":return "In the velvet case"
	var p=it.xf.origin
	var side="centre" if absf(p.x)<1.2 else ("west" if p.x<0 else "east")
	var zone="by the entrance" if p.z>3.7 else ("at the far windows" if p.z< -3.7 else "on the main floor")
	if p.y>3.1:zone="on the gallery"
	elif p.y>.74 and p.z< -5:zone="on the reading table"
	return side.capitalize()+"  ·  "+zone

func catalog(stock):
	var all=[]
	for it in stock.items:
		var row=stock.rows[it.slot]
		var details=it.group+"   ·   "+it.author+"\n"+it.detail
		if it.rare:details+="\nCollector’s piece"
		if it.damaged:details+="\n"+("Tangled" if it.kind=="yarn" else "Loose spine")
		details+="\n"+where(it)
		if row.nick!="":details+="\n"+row.nick
		var short={"shelf":"Filed","basket":"Basket","case":"Case","desk":"Trestle","cart":"Trolley","hand":"In hand"}.get(it.place,"Missing")
		if it.damaged:short="Mend" if it.kind=="book" else "Wind"
		all.append({"uid":it.id,"short":short,"slot":it.slot,"kind":it.kind,"name":it.title,"colour":it.colour,"code":row.code,"details":details,"placed":it.place=="shelf"})
	return all

static func point(p):
	return Vector2(p.x+6.5,p.z+9.5)
func plan(g):
	var marks=[]
	var fixtures=[]
	if g.passage:
		for i in 8:
			marks.append({"at":Vector2(.5 if i<4 else 5.9,12.3-(i%4)*3.4),"label":str(i+1)})
		var p=g.body.position-g.passage.position
		return {"size":Vector2(6.4,14.4),"player":Vector2(p.x+3.2,p.z+7.2),"marks":marks,"fixtures":[]}
	for i in g.stock.fit.bays.size():
		var p=g.stock.fit.bays[i].origin
		if p.y>2.8:p.x+=2.7
		else:p.x+=.65 if p.x<0 else -.65
		marks.append({"at":point(p),"label":String.chr(65+i)})
	var fit=g.stock.fit
	if g.stock.desk.top:fixtures.append({"at":point(g.stock.desk.top.position),"size":Vector2(1.18,.54),"label":"Trestle"})
	for v in [[fit.cart.position,Vector2(1,.5),"Cart"],[fit.bench.position,Vector2(1.62,.72),"Press"],[Vector3(2.4,0,-5.65),Vector2(1.55,.84),"Desk"]]:
		fixtures.append({"at":point(v[0]),"size":v[1],"label":v[2]})
	if fit.bays.size()>12:fixtures.append({"at":point(Vector3(4.4,0,1.4)),"size":Vector2(1.76,5.6),"label":"Stairs"})
	return {"size":Vector2(13,19),"player":point(g.body.position),"marks":marks,"fixtures":fixtures}

