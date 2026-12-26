extends CanvasLayer

## Folio House interface. The house owns profile data, world input and mouse capture.
## The book owns page navigation and only sends actions on a deliberate commit.
signal command(action: String, payload: Variant)

const PLATES = preload("res://journal/plates.png")
const COVER = preload("res://journal/cover.png")
const BOOK = preload("res://journal/book.png")
const TICKET = preload("res://journal/ticket.png")
const FERN = preload("res://journal/fern.png")
const CREST = preload("res://journal/crest.png")
const INK = Color("282a22")
const RUST = Color("862f27")
const TEAL = Color("133c32")
const CREAM = Color("faefcf")
const GOLD = Color("ebc884")
const RULE = Color("6c4e3270")
const DULL = Color("625843")
const L = 218
const R = 806
const CW = 472
const BIND = {"Use": KEY_E, "Crouch": KEY_C, "Inspect": KEY_R, "Set down": KEY_Q}
const RESERVE = [KEY_W,KEY_A,KEY_S,KEY_D,KEY_J,KEY_SHIFT,KEY_CTRL,KEY_TAB,KEY_SPACE,
	KEY_F,KEY_G,KEY_H,KEY_T,KEY_X,KEY_Z,KEY_L,KEY_B,KEY_V,KEY_P,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,
	KEY_F5,KEY_ESCAPE,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_ENTER,KEY_KP_ENTER]
const PAGES = ["Projects","Catalogue","Practice","Equipment","Floor plan","Photographs","Controls","Finds"]
const DEFAULTS = {"fov":85, "sensitivity":1.0, "quality":2, "fullscreen":false, "volume":0.8,
	"music":0.5, "ambience":0.6, "large_text":false, "contrast":false,
	"reduced_motion":false, "invert_y":false, "assist":true, "binds": BIND}
var screen = "play"
var info = {}
var cfg = DEFAULTS.duplicate(true)
var surface: Control
var roman: SystemFont
var italic: SystemFont
var bold: SystemFont
var display: SystemFont
var sans: SystemFont
var stamps: SystemFont
var left_bound = 0.0
var right_bound = 1600.0
var scale_factor = 1.0
var note = ""
var note_time = 0.0
var live = {}
var ticket_t = 0.0
var intro = 0.0
var hits = []
var pick = 0
var keyboard = false
var last_pick = {}
var tally = 0.0
var press_id = ""
var specimen=preload("res://specimen.gd").new()
var postbox=preload("res://postbox.gd").new()
var shelf_list=preload("res://register.gd").new()
var _page = 0
var sub = ""
var _mode = "new"
var slot = -1
var _focus = -1
var _room = -1
var _search = ""
var _label = ""
var _text_selected = false
var _missing = false
var _editing = false
var _rebind = ""
var _filtered = []
var _page_start = 0

func _family(names: PackedStringArray, weight := 400, slant := false) -> SystemFont:
	var face = SystemFont.new()
	face.font_names = names
	face.font_weight = weight
	face.font_italic = slant
	face.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	return face

func _ready():
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	roman = _family(["Georgia","Cambria","Times New Roman"])
	bold = _family(["Georgia","Cambria","Times New Roman"],700)
	italic = _family(["Georgia","Cambria","Times New Roman"],400,true)
	display = _family(["Baskerville Old Face","Palatino Linotype","Georgia"])
	sans = _family(["Segoe UI","Arial"])
	stamps = _family(["Segoe UI","Arial"],650)
	surface = Control.new()
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(surface)
	surface.draw.connect(_paint)
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit():
	var size = get_viewport().get_visible_rect().size
	scale_factor = minf(size.x/1600.0,size.y/900.0)
	surface.scale = Vector2.ONE * scale_factor
	surface.size = Vector2(1600,900)
	surface.position = (size - surface.size*scale_factor) * .5
	left_bound = -surface.position.x/scale_factor
	right_bound = 1600-left_bound
	surface.queue_redraw()

func show_screen(which: String, data: Dictionary):
	if which!="journal":specimen.close()
	var refresh = screen == "journal" and which == "journal"
	screen = which
	info = data
	if data.has("settings"):
		cfg = DEFAULTS.duplicate(true)
		cfg.merge(data.settings, true)
		var keys = BIND.duplicate()
		keys.merge(cfg.binds,true)
		cfg.binds = keys
	if not refresh:
		last_pick.clear()
		pick = maxi(0,int(data.get("room",0))) if which=="journal" else 0
		sub = ""
		_focus = -1
		_room = data.get("room",0)
		_page = 0
		_search = ""
		_missing = false
		_page_start = 0
		_rebind = ""
		_editing = false
		hits.clear()
		press_id = ""
		intro = 0.0
	if which=="label":
		_label=str(data.get("name","")).left(12)
		_text_selected=true
	if which=="journal":
		if not refresh:
			shelf_list.reset(info)
			postbox.reset(self)
		_filter()
	if which != "play":
		live = {}
	if is_instance_valid(surface):
		surface.queue_redraw()

func hud(data: Dictionary):
	if screen != "play" or live == data:
		return
	if live.get("title","") != data.get("title","") and live.get("title","") == "":
		ticket_t = 0.0
	if live.has("count") and live.count!=data.get("count",""):
		if note.begins_with("Try  "):
			note = ""
			note_time = 0.0
		if int(str(data.count).get_slice("/",0))>int(str(live.count).get_slice("/",0)): tally = 1.0
	live = data.duplicate()
	if surface: surface.queue_redraw()

func notify(message: String):
	note = message
	note_time = 3.3
	if surface: surface.queue_redraw()

func _process(dt):
	if tally > 0.0:
		tally = maxf(0.0,tally-dt*1.25)
		surface.queue_redraw()
	if note_time > 0.0:
		note_time -= dt
		surface.queue_redraw()
	if intro < 1.0 or ticket_t < 1.0:
		intro = minf(1.0,intro+dt*5.6)
		ticket_t = minf(1.0,ticket_t+dt*8.5)
		surface.queue_redraw()

func _rect(r: Rect2,c: Color):
	surface.draw_rect(r,c)

func _frame(r: Rect2,c: Color,w := 1.0):
	surface.draw_rect(r,c,false,w,true)

func _line(x, y, u, v, c=RULE, w=1.0):
	surface.draw_line(Vector2(x,y),Vector2(u,v),c,w,true)

func _img(tex,r:Rect2,c=Color.WHITE):
	surface.draw_texture_rect(tex,r,false,c)

func _size(n) -> int:
	return roundi(n * (1.16 if cfg.large_text and n <= 28 else 1.0))

func _strw(s,face,n):
	return face.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n).x

func _ell(s:String,face,px:int,w:float) -> String:
	if w <= 0 or _strw(s,face,px) <= w: return s
	var lo = 0
	var hi = s.length()
	while lo+1 < hi:
		var mid = (lo+hi)>>1
		if _strw(s.left(mid)+"…", face, px) <= w: lo = mid
		else: hi = mid
	return s.left(lo)+"…"

## y denotes the optical center, so small caps align with the body and numbers.
func _t(s, x, y, w, size, col=INK, face=null, align=HORIZONTAL_ALIGNMENT_LEFT, fit=true):
	if not face: face = roman
	var px = _size(size)
	if fit and w>0:
		var sw = _strw(s,face,px)
		if sw>w: px = maxi(roundi(size*.82),floori(px*w/sw))
	var value = _ell(str(s),face,px,w)
	var base = (face.get_ascent(px)-face.get_descent(px))*.5
	surface.draw_string(face,Vector2(x, round(y+base)),value,align,w,px,col)

func _center(s,x,y,w,n,c=INK,f=null):
	_t(s,x-w*.5,y,w,n,c,f,HORIZONTAL_ALIGNMENT_CENTER)

func _right(s,x,y,w,n,c=INK,f=null):
	_t(s,x-w,y,w,n,c,f,HORIZONTAL_ALIGNMENT_RIGHT)

func _paragraph(s, x, y, w, n, high, color=INK, face=null):
	if not face: face = roman
	var px = _size(n)
	if cfg.large_text: high = maxi(high,px+3)
	var lines = []
	for para in str(s).split("\n"):
		var row = ""
		for word in para.split(" ",false):
			if row != "" and _strw(row+" "+word,face,px)>w:
				lines.append(row)
				row = ""
			row += (" " if row!="" else "")+word
		lines.append(row)
	for line in lines:
		_t(line,x,y,w,n,color,face)
		y += high
	return y

func _diamond(x,y,d,c):
	var p = Vector2(x,y)
	surface.draw_colored_polygon(PackedVector2Array([p+Vector2(-d,0),p+Vector2(0,-d),p+Vector2(d,0),p+Vector2(0,d)]),c)

func _stamp(label,x,y,w,h,col=RUST):
	_frame(Rect2(x,y,w,h),col,1.7)
	_frame(Rect2(x+2,y+2,w-4,h-4),Color(col,.47),.8)
	_center(label,x+w*.5,y+h*.5-1,w-9,19,col,stamps)

func _paint():
	hits.clear()
	if screen == "play":
		_play()
	else:
		_rect(Rect2(-5000,-5000,11600,10900),Color("140e0a35") if screen=="title" else Color("160f0c87"))
		var dy = _lift()
		surface.draw_set_transform(Vector2(0,dy))
		if screen=="label":
			_label_card()
		elif sub in ["settings","controls","credits","license"] or screen in ["journal","ending"]:
			_spread()
		elif sub in ["slots","confirm"]:
			_slots()
		else:
			_cover()
		surface.draw_set_transform(Vector2.ZERO)
	if keyboard and screen!="play" and screen!="label" and note_time<=0:
		var line = "↑ ↓   Choose       Enter   Select"
		if screen=="journal": line="← →   Pages       "+line
		elif sub=="settings": line="← →   Adjust       "+line
		if screen!="title" or sub!="": line+="       Esc   Back"
		if screen=="journal" and _page==1 and shelf_list.visible:line="↑ ↓   Shelf      Tab   Filter      Space   Leaf      2   Pin      J   Back"
		if screen=="journal" and _page==0 and postbox.visible:line="↑ ↓   Letter       2   Pin       Space   Reply       J   Back"
		if _editing: line="Type to find       Enter   Finish       Backspace   Remove"
		if _rebind!="": line="Press a free letter       Esc   Cancel"
		var width = _strw(line,stamps,_size(16))+44
		_rect(Rect2(1482-width,847,width,39),Color("12291fea"))
		_center(line,1482-width*.5,866,width-8,16,CREAM,stamps)
	if note_time>0.0 and note!="":
		var f = 1.0 if cfg.reduced_motion else minf(1.0,note_time*5)
		var w = minf(1280,_strw(note,roman,_size(21))+72)
		var y = 851 if screen!="play" else 60
		_rect(Rect2(800-w*.5,y-24,w,48),Color(TEAL,.97*f))
		_line(810-w*.5,y-21,790+w*.5,y-21,Color(GOLD,.68*f))
		_line(810-w*.5,y+21,790+w*.5,y+21,Color(GOLD,.68*f))
		_center(note,800,y,w-28,21,Color(CREAM,f))

func _play():
	if live.is_empty(): return
	if live.has("tray"):
		shelf_list.paint_tray(self,live)
		return
	var s = 1.18 if cfg.large_text else 1.0
	var title = str(live.get("title",""))
	var action = str(live.get("action",""))
	var code = str(live.get("code",""))
	var hint = str(live.get("hint",""))
	var count = str(live.get("count",""))
	var details = live.get("details",[])
	if title!="" or action!="" or hint!="":
		var chip = clampf(_strw(code,stamps,_size(19))+24,60,166) if code!="" else 0.0
		var w = clampf(maxf(maxf(_strw(title,bold,_size(21))+chip+68,_strw(action,roman,_size(20))+64),_strw(hint,sans,_size(18))+64),264*s,520*s)
		for line in details:
			w = maxf(w,minf(551*s,_strw(line,sans,_size(18))+58))
		var h = (89 + (26 if hint!="" else 0)+details.size()*28)*s
		var dy = 0.0 if cfg.reduced_motion else pow(1.0-ticket_t,3)*14.0
		var x = left_bound+20
		var y = 880-h+dy
		var r = Rect2(x,y,w,h)
		_draw_ticket(r.grow(1.5),Color("190c05aa"))
		_draw_ticket(r)
		var indent = x+35
		if code!="": _stamp(code,x+w-chip-11,y+12*s,chip,30*s)
		_t(title,indent,y+26*s,x+w-chip-indent-20,21,Color("1e1710"),bold)
		var ty = y+54*s
		for line in details:
			_t(line,indent,ty,x+w-indent-14,18,INK,sans)
			ty += 28*s
		_line(indent-12,ty-8*s,x+w-10,ty-8*s,DULL)
		_t(action,indent,ty+9*s,x+w-indent-18,20,INK,roman)
		if hint!="": _t(hint,indent,ty+34*s,x+w-indent-15,18,TEAL,stamps)
	if count!="":
		var w = clampf(_strw(count,roman,_size(19))+51,105,430)
		var x = right_bound-w-26
		_rect(Rect2(x,0,w,42*s),Color("122a20ec").lerp(Color("775118"),tally))
		_line(x+3,0,x+3,39*s,GOLD,.85)
		_line(x+3,39*s,x+w-3,39*s,GOLD,.85)
		_line(x+w-3,39*s,x+w-3,0,GOLD,.85)
		_center(count,x+w*.5,19*s,w-21,19,CREAM)
	if live.has("clip"):
		var cw=minf(505*s,_strw(live.clip,stamps,_size(17))+59)
		var x=right_bound-cw-26
		var y=49*s
		var rect=Rect2(x,y,cw,36*s)
		_rect(rect,Color("efdeb6fa") if live.matching else Color("2c3029eb"))
		_frame(rect.grow(-2),RUST if live.matching else GOLD,.8)
		_diamond(x+18,y+18*s,5,RUST if live.matching else GOLD)
		_t(live.clip,x+36,y+18*s,cw-48,17,RUST if live.matching else CREAM,stamps)
	if details.size():return
	var pos = Vector2(800,450)
	var d = (3.9 if live.get("focus",false) else 2.6)*s
	if cfg.contrast: d += 1.65
	surface.draw_circle(pos,d+1.45,Color("1f160ebe"),true,-1,true)
	surface.draw_circle(pos,d,Color.WHITE if cfg.contrast else CREAM,true,-1,true)
	if live.get("focus",false):
		surface.draw_arc(pos,d+4,0,TAU,32,Color("251709a6"),2.5,true)
		surface.draw_arc(pos,d+4,0,TAU,32,Color("fbe3b8ee"),1.25,true)

func _filter():
	_filtered.clear()
	var query = _search.strip_edges().to_lower().replace(" ","")
	for item in info.get("catalog",[]):
		if _missing and item.get("placed",false): continue
		if query!="" and not (str(item.get("name",""))+" "+str(item.get("code",""))+" "+str(item.get("details",""))).to_lower().replace(" ","").contains(query): continue
		_filtered.append(item)


func _target(r: Rect2, id: String, arg = null) -> bool:
	var focus = pick == hits.size()
	hits.append({"r":r,"id":id,"arg":arg,"key":id+"#"+str(arg)})
	return focus

func _elem(label, x, y, w, id, arg=null, size=22, dark=false):
	var hot = _target(Rect2(x,y-20,w,40),id,arg)
	var color = (CREAM if hot else GOLD) if dark else (RUST if hot else TEAL)
	if hot:
		var len = minf(_strw(label,roman,_size(size)),w-38.0)*.5+14
		_diamond(x+w*.5-len,y,3.4,color)
		_diamond(x+w*.5+len,y,3.4,color)
	_center(label,x+w*.5,y,w-38,size,color,roman)

func _side_button(label, x, y, w, id, arg=null):
	var hot = _target(Rect2(x,y-19,w,38),id,arg)
	if hot: _rect(Rect2(x,y-17,w,34),RUST)
	else: _frame(Rect2(x,y-17,w,34),TEAL,1)
	_center(label,x+w*.5,y,w-10,17,CREAM if hot else TEAL,stamps)

func _plate(index:int,x,y,w):
	var h = w*176.0/280.0
	var source = Rect2((index%4)*560+2,(index/4)*352+2,556,348)
	surface.draw_texture_rect_region(PLATES,Rect2(x-w*.5,y-h*.5,w,h),source)

func _cover():
	_img(COVER,Rect2(85,60,540,800))
	_center("Folio House",366,393,378,75,Color("150f0b"),display)
	_center("Folio House",366,391,378,75,CREAM,display)
	var tag = "R E S T O R A T I O N     J O U R N A L" if screen=="title" else "W O R K     S U S P E N D E D"
	_center(tag,366,438,366,16,GOLD,stamps)
	if screen=="title":
		var loaded = false
		for entry in info.get("slots",[]):
			if str(entry)!="": loaded=true
		var y = 500 if loaded else 521
		if loaded:
			_elem("Open a journal",192,y,348,"slots","load",25,true)
			y += 44
		_elem("Begin restoration",192,y,348,"slots","new",25,true)
		if info.get("free",false):
			_elem("Free play",192,y+44,348,"slots","free",24,true)
		else:
			_center("Free play  ·  Restore one room",366,y+44,310,17,Color("c2bda5"),sans)
		_elem("Settings",192,y+88,348,"sub","settings",23,true)
		_elem("Credits",192,y+132,348,"sub","credits",23,true)
		_elem("Quit",192,y+176,348,"quit",null,23,true)
	else:
		_elem("Resume",192,491,348,"resume",null,23,true)
		_elem("Save journal",192,531,348,"save",null,23,true)
		_elem("Open a journal",192,571,348,"slots","load",23,true)
		_elem("Settings",192,611,348,"sub","settings",23,true)
		_elem("Controls",192,651,348,"sub","controls",23,true)
		_elem("Title page",192,691,348,"title",null,23,true)
		_elem("Quit",192,731,348,"quit",null,23,true)

func _paper(page_left, page_right, number=0):
	_img(BOOK,Rect2(110,52,1280,810))
	_t(page_left.to_upper(),L,139,CW,17,RUST,stamps)
	_right(page_right.to_upper(),R+CW,139,CW,17,RUST,stamps)
	for x in [L,R]:
		_line(x,161,x+CW,161,RUST,.95)
		_line(x,164,x+CW,164,Color(RUST,.4),.85)
		_diamond(x if x==L else x+CW,162.5,3.75,RUST)
		_line(x,721,x+CW,721,RULE)
		if number>0:
			_center(str(number*2-1 if x==L else number*2),x+CW/2,746,80,17,INK,italic)
	_center("F O L I O     H O U S E",L+CW-105,139,210,13,DULL,stamps)
	_center("R E S T O R A T I O N",R+105,139,210,13,DULL,stamps)

func _slots():
	var entries = info.get("slots",["","",""])
	var mode_label = {"new":"Begin restoration","free":"Free play","load":"Open a journal"}[_mode]
	_paper("The estate","Journals")
	_t(mode_label,L,223,CW,43,TEAL,display)
	if sub=="confirm":
		_t("Replace journal %d?"%(slot+1),L,308,CW,30,RUST,roman)
		_paragraph(str(entries[slot]),L,375,CW,22,29,INK,italic)
		_paragraph("All progress in this journal will be lost. The other volumes will stay as they are.",L,480,CW,21,31)
		_side_button("Keep journal",L,613,211,"back")
		_side_button("Replace it",L+240,613,220,"commit",slot)
	else:
		var note_text = {"new":"Choose a volume for your work at the house.","free":"Choose a volume for an open estate.","load":"Select a volume to return to the house."}[_mode]
		_paragraph(note_text,L,289,CW,20,29)
		for i in range(3):
			var y = 391+i*108
			var empty = entries.size()<=i or str(entries[i])==""
			var possible = not empty or _mode!="load"
			var hot = possible and _target(Rect2(L-10,y-40,CW+20,88),"slot",i)
			if hot: _rect(Rect2(L-9,y-38,CW+18,83),Color("8736201a"))
			_t("Volume  "+["I","II","III"][i],L,y-16,CW,24,RUST if hot else TEAL,bold)
			_t("Unused" if empty else str(entries[i]),L,y+19,CW-15,20,DULL if empty else INK,sans)
			_line(L,y+47,L+CW,y+47)
			if possible: _right("›",L+CW-3,y-12,32,34,RUST if hot else TEAL,bold)
		if _mode=="load" and not entries.any(func(v):return str(v)!=""):
			_t("No journal has been started yet.",L,681,CW,19,RUST,italic)
	_img(CREST,Rect2(R+116,217,244,244),TEAL)
	_center("Ex Libris",R+CW/2,538,CW,54,TEAL,display)
	_center("T H E     F O L I O     E S T A T E",R+CW/2,593,CW,18,RUST,stamps)
	_elem("Back",L-25,747,120,"back",null,19)

func _tabs():
	for i in PAGES.size():
		var y = 165+i*76
		var selected = _page == i
		var width = 174 if selected else 162
		var hot = _target(Rect2(1332,y,width,60),"page",i)
		var r = Rect2(1331 if selected else 1334,y,width,58)
		_rect(r.grow(2),Color("210f07a1"))
		var color = RUST if selected else (TEAL if hot else Color("ddbc80"))
		_rect(r,color)
		_frame(r.grow(-4),Color(GOLD,.8) if selected or hot else RULE,1)
		_frame(r.grow(-6),Color(GOLD,.45) if selected or hot else RULE,.7)
		_center(PAGES[i],r.get_center().x,y+28,width-18,18,CREAM if selected or hot else INK,stamps)
		if selected: _diamond(1332,y+28,6,GOLD)

func _spread():
	if sub=="settings":
		_settings()
	elif sub=="license":
		_license()
	elif sub=="credits":
		_credits()
	elif sub=="controls":
		_controls()
	elif screen=="ending":
		_ending()
	else:
		match _page:
			0:
				if postbox.visible:postbox.paint(self)
				else:_projects()
			1:
				if shelf_list.visible:shelf_list.paint(self)
				else:_catalogue()
			2: _training(false)
			3: _training(true)
			4: _map()
			5: _photos()
			6: _controls()
			7: _finds()
		_tabs()
	if screen!="ending":
		_elem("Close" if screen=="journal" else "Back",L-22,747,126,"back",null,19)
		if screen=="journal":
			_right("J   /   Esc",R+CW,747,128,17,DULL,stamps)

func _value(key: String):
	var v = cfg[key]
	match key:
		"quality": return ["Low","Medium","High"][int(v)]
		"fov": return "%d°"%roundi(v)
		"sensitivity": return "%.1f×"%v
		"music","volume","ambience": return "%d%%"%roundi(v*100)
		_: return "On" if v else "Off"

func _row(label, key, x, y):
	_t(label,x,y,CW-180,20,INK)
	if cfg[key] is bool:
		_side_button(_value(key),x+CW-151,y,150,"set",[key,1])
	else:
		_side_button("−",x+CW-151,y,36,"set",[key,-1])
		_center(_value(key),x+CW-75,y,73,18,TEAL,stamps)
		_side_button("+",x+CW-36,y,36,"set",[key,1])
	_line(x,y+25,x+CW,y+25)

func _settings():
	_paper("Settings","Preferences")
	_t("View & motion",L,214,CW,40,TEAL,display)
	_row("Field of view","fov",L,279)
	_row("Sensitivity","sensitivity",L,338)
	_row("Detail","quality",L,397)
	_row("Full screen","fullscreen",L,456)
	_row("Invert vertical look","invert_y",L,515)
	_row("Reduced motion","reduced_motion",L,574)
	_side_button("Key bindings",L,663,218,"sub","controls")
	_side_button("Restore defaults",L+248,663,222,"reset")
	_t("Sound",R,214,CW,40,TEAL,display)
	_row("Master","volume",R,279)
	_row("Ambience","ambience",R,338)
	_row("Music","music",R,397)
	_t("Accessibility",R,467,CW,40,TEAL,display)
	_row("Larger text","large_text",R,525)
	_row("High contrast reticle","contrast",R,586)
	_row("Aim assistance","assist",R,647)

func _change(a):
	var key = a[0]
	var delta = int(a[1])
	match key:
		"quality": cfg[key] = clampi(int(cfg[key])+delta,0,2)
		"fov": cfg[key] = clampi(int(cfg[key])+5*delta,65,110)
		"sensitivity": cfg[key] = clampf(snappedf(float(cfg[key])+.1*delta,.1),.1,3.0)
		"music","ambience","volume": cfg[key] = clampf(snappedf(float(cfg[key])+.1*delta,.1),0.0,1.0)
		_: cfg[key] = not bool(cfg[key])
	command.emit("settings",cfg.duplicate(true))
	surface.queue_redraw()

func _controls():
	_paper("Controls","At the house",7 if screen=="journal" else 0)
	_t("In your hands",L,218,CW,40,TEAL,display)
	_paragraph("Select an action, then press its new letter key.",L,278,CW,19,26,DULL)
	var i = 0
	for key in BIND:
		var y = 364+i*62
		_t(key,L,y,CW-160,22,INK)
		var label = OS.get_keycode_string(int(cfg.binds[key]))
		_side_button("Press key" if _rebind==key else label,L+CW-152,y,151,"bind",key)
		_line(L,y+29,L+CW,y+29)
		i+=1
	if _rebind!="":
		_t("Esc to cancel.",L,624,CW,19,RUST,italic)
	else:
		_side_button("Default keys",L,638,201,"reset_bind")
	_t("Moving about",R,218,CW,40,TEAL,display)
	var rows = info.get("controls",["WASD   Walk","Mouse   Look","J   Restoration journal","Esc   Pause"])
	i=0
	for row in rows:
		var inc = minf(41,425.0/maxi(1,rows.size()))
		var y = 274+i*inc
		var text = str(row).replace("\t","   ").strip_edges()
		var parts = text.split("  ",false,1)
		if parts.size()==2:
			_t(parts[0].strip_edges(),R,y,152,minf(19,inc*.73),TEAL,stamps)
			_t(parts[1].strip_edges(),R+160,y,CW-160,minf(19,inc*.73),INK,sans)
		else: _t(text,R,y,CW,minf(19,inc*.73),INK,sans)
		_line(R,y+inc*.5,R+CW,y+inc*.5)
		i+=1

func _credits():
	_paper("Imprint","The first edition")
	_img(CREST,Rect2(L+110,224,252,252),TEAL)
	_center("Folio House",L+CW/2,548,CW,56,TEAL,display)
	_center("A   R E S T O R A T I O N   J O U R N A L",L+CW/2,602,CW,15,RUST,stamps)
	_t("Colophon",R,222,CW,42,TEAL,display)
	_paragraph("The books, tools and furnishings were made for this house. Its journal bears a fern over an open volume.",R,294,CW,22,32)
	_paragraph("Music and sound design were created with Sound. The house runs on Godot Engine.",R,446,CW,21,31)
	_side_button("Godot Engine license",R,562,273,"sub","license")
	_t("Thank you for looking after the collection.",R,640,CW,20,RUST,italic)

func _ending():
	_paper("In good keeping","An open house")
	_img(CREST,Rect2(L+92,218,288,288),TEAL)
	_center("The house restored",L+CW/2,581,CW,44,TEAL,display)
	_center("E I G H T   R O O M S    ·    O N E   H O M E",L+CW/2,638,CW,15,RUST,stamps)
	_t("One last note",R,229,CW,44,TEAL,display)
	_para_fit(info.get("closing","The shelves stand full again. A reader can find a familiar spine, or happen upon the book beside it. That was always the point of keeping this house.\n\nNext time someone asks whether they may borrow a volume, I hope you say yes."),R,275,CW,328,23,INK,italic)
	_side_button("Stay here",R,654,207,"resume")
	_side_button("Title page",R+240,654,220,"title")

var came_from_settings = false

func _lift():
	return 0.0 if cfg.reduced_motion else pow(1.0-intro,3)*26.0

func _turn():
	intro = .2
	hits.clear()
	press_id = ""
	pick = last_pick.get(sub,0) if sub!="" else last_pick.get("",0)
	if screen=="journal": pick=(_room if _page in [0,7] else 0) if keyboard else -1
	_editing = false
	_rebind = ""
	command.emit("turn",null)
	surface.queue_redraw()

func _back():
	if _rebind!="":
		_rebind=""
	elif _editing:
		_editing=false
	elif sub=="license":
		sub="credits"
		_turn()
	elif sub=="confirm":
		sub="slots"
		_turn()
	elif sub!="":
		sub="settings" if sub=="controls" and came_from_settings else ""
		came_from_settings=false
		_turn()
	elif screen!="title":
		command.emit("resume",null)
	surface.queue_redraw()

func _activate(id,arg):
	if id in ["sub","slots","slot"]: last_pick[sub] = maxi(0,pick)
	match id:
		"sub":
			came_from_settings = sub=="settings"
			sub=arg
			_turn()
		"slots":
			sub="slots"
			_mode=arg
			_turn()
		"slot":
			slot=arg
			var entries = info.get("slots",["","",""])
			if _mode!="load" and arg<entries.size() and str(entries[arg])!="":
				sub="confirm"
				_turn()
			else:
				command.emit(_mode,slot)
		"commit": command.emit(_mode,slot)
		"set": _change(arg)
		"reset":
			cfg=DEFAULTS.duplicate(true)
			command.emit("settings",cfg.duplicate(true))
		"save_label":
			command.emit("label",_label.strip_edges())
		"blank":
			_label=""
			_text_selected=false
		"bind":
			_rebind=arg
		"reset_bind":
			cfg.binds=BIND.duplicate()
			command.emit("settings",cfg.duplicate(true))
		"post","read","accession","follow","correspond":
			postbox.act(self,id,arg)
		"rows","index","finds","flag","group","select","page_items","next_rows":
			if id=="flag":postbox.watched=-1
			shelf_list.act(self,id,arg)
		"page":
			postbox.visible=false
			shelf_list.visible=false
			_page=arg
			_focus=-1
			_turn()
		"room","finds_room":
			_room=arg
			command.emit("turn",null)
		"focus": _focus=arg
		"entry": _focus=arg
		"filter":
			_missing=not _missing
			_focus=-1
			_page_start=0
			_filter()
		"edit": _editing=true
		"clear":
			_search=""
			_editing=true
			_rebuild()
		"leaf":
			_page_start=maxi(0,_page_start+arg)
			_focus=-1
			command.emit("turn",null)
		"back": _back()
		_: command.emit(id,arg)
	surface.queue_redraw()

func _locate(position):
	var pt = (position-surface.position)/scale_factor - Vector2(0,_lift())
	for i in hits.size():
		if hits[i].r.has_point(pt): return i
	return -1

func _assign(k):
	if k==KEY_ESCAPE:
		_rebind=""
		return
	if k in RESERVE or k<KEY_A or k>KEY_Z:
		notify("That key is reserved. Choose a free letter.")
		return
	for key in cfg.binds:
		if key!=_rebind and int(cfg.binds[key])==k:
			cfg.binds[key]=cfg.binds[_rebind]
			break
	cfg.binds[_rebind]=k
	note_time=0.0
	_rebind=""
	command.emit("settings",cfg.duplicate(true))

func _rebuild():
	_page_start=0
	_focus=-1
	_filter()

func _input(event):
	if screen=="play": return
	if not event is InputEventKey and not event is InputEventMouse: return
	get_viewport().set_input_as_handled()
	if event is InputEventMouseMotion:
		if keyboard: surface.queue_redraw()
		keyboard=false
		var hovered = _locate(event.position)
		if hovered!=pick:
			pick=hovered
			surface.queue_redraw()
		return
	if event is InputEventMouseButton:
		keyboard=false
		pick=_locate(event.position)
		if event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
			_back()
			return
		if event.pressed and screen=="journal" and _page==1:
			if shelf_list.visible and event.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
				shelf_list.act(self,"next_rows",1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
				return
			if event.button_index==MOUSE_BUTTON_WHEEL_DOWN and _page_start+7<_filtered.size():
				_activate("leaf",7)
			if event.button_index==MOUSE_BUTTON_WHEEL_UP and _page_start>0:
				_activate("leaf",-7)
		if event.button_index!=MOUSE_BUTTON_LEFT: return
		var hit = hits[pick] if pick>=0 and pick<hits.size() else {}
		if event.pressed:
			press_id=hit.get("key","")
			if hit.get("id","")!="edit": _editing=false
			_rebind=""
		elif press_id!="" and press_id==hit.get("key",""):
			press_id=""
			_activate(hit.id,hit.arg)
		surface.queue_redraw()
		return
	if not event.pressed: return
	keyboard=true
	var k = event.keycode
	if event.echo and k not in [KEY_UP,KEY_DOWN,KEY_BACKSPACE]: return
	if screen=="label":
		if k==KEY_ESCAPE: _back()
		elif k in [KEY_ENTER,KEY_KP_ENTER]: command.emit("label",_label.strip_edges())
		elif event.ctrl_pressed and k==KEY_A: _text_selected=true
		elif k==KEY_BACKSPACE or k==KEY_DELETE:
			_label="" if _text_selected else _label.left(maxi(0,_label.length()-1))
			_text_selected=false
		elif k in [KEY_RIGHT,KEY_END]: _text_selected=false
		elif event.unicode>=32 and not event.ctrl_pressed and not event.alt_pressed:
			if _text_selected: _label=""
			if _label.length()<12: _label+=String.chr(event.unicode)
			_text_selected=false
	elif _rebind!="":
		_assign(k)
	elif _editing:
		if k in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE,KEY_TAB]:
			_editing=false
		elif k==KEY_BACKSPACE:
			_search=_search.left(maxi(0,_search.length()-1))
			_rebuild()
		elif event.unicode>=32 and _search.length()<52:
			_search+=String.chr(event.unicode)
			_rebuild()
	elif screen=="journal" and k==KEY_5:postbox.act(self,"post")
	elif screen=="journal" and _page==0 and postbox.visible and postbox.key(self,k):pass
	elif screen=="journal" and k==KEY_1:
		postbox.visible=false
		if _page==1 and shelf_list.visible:shelf_list.act(self,"index")
		else:shelf_list.open_page(self,shelf_list.clipped)
	elif screen=="journal" and _page==1 and shelf_list.visible and shelf_list.key(self,k):pass
	elif k==KEY_ESCAPE or (screen=="journal" and k==KEY_J):
		_back()
	elif sub=="settings" and k in [KEY_LEFT,KEY_RIGHT] and pick>=0 and pick<hits.size() and hits[pick].id=="set":
		_change([hits[pick].arg[0],1 if k==KEY_RIGHT else -1])
	elif screen=="journal" and k in [KEY_LEFT,KEY_RIGHT]:
		_activate("page",posmod(_page+(-1 if k==KEY_LEFT else 1),PAGES.size()))
	elif screen=="journal" and _page==1 and k in [KEY_SLASH,KEY_F]:
		_editing=true
	elif hits.size()>0:
		if k in [KEY_UP,KEY_DOWN,KEY_TAB]:
			var direction = -1 if k==KEY_UP or (k==KEY_TAB and event.shift_pressed) else 1
			if pick<0: pick = 0 if direction>0 else hits.size()-1
			else: pick = posmod(pick+direction,hits.size())
			if hits[pick].id in ["focus","entry"]: _focus=hits[pick].arg
			if hits[pick].id in ["room","finds_room"]: _room=hits[pick].arg
		elif k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			var ix = clampi(pick,0,hits.size()-1)
			if screen=="journal" and _page==3 and hits[ix].id=="focus":
				_focus=hits[ix].arg
				for i in hits.size():
					if hits[i].id=="buy" and hits[i].arg==_focus: pick=i
			elif hits[ix].id=="room" and info.rooms[hits[ix].arg].get("open",false):
				if hits[ix].arg!=info.room: _activate("travel",hits[ix].arg)
				else: _activate("resume",null)
			else: _activate(hits[ix].id,hits[ix].arg)
	surface.queue_redraw()

func _projects():
	_paper("Work in hand","Correspondence",1)
	_t("Restoration journal",L,210,CW,39,TEAL,display)
	var rooms = info.get("rooms",[])
	if rooms.size()==0: return
	_room=clampi(_room,0,rooms.size()-1)
	var at = info.get("room",0)
	for i in rooms.size():
		var row = rooms[i]
		var y = 277+i*51
		var hot = _target(Rect2(L-8,y-23,CW+16,46),"room",i)
		var opened = row.get("open",false)
		if i==_room: _rect(Rect2(L-8,y-22,CW+16,44),Color("72312020"))
		var selected = i==at
		if selected: _diamond(L+9,y,6,RUST)
		elif not opened: _frame(Rect2(L+4,y-5,10,10),DULL)
		else: surface.draw_circle(Vector2(L+9,y),5,TEAL,false,1.4,true)
		_t(row.name,L+29,y,CW-163,21,RUST if hot else (INK if opened else DULL),bold if selected else roman)
		var count = "%d / %d"%[row.done,row.total] if opened else "Closed"
		_right(count,L+CW-5,y,125,18,TEAL if opened else DULL,stamps if opened else italic)
		_line(L,y+25,L+CW,y+25)
	_t("◆   You are here",L,690,202,17,RUST,sans)
	if info.has("post"):_side_button("5   Visitors’ post",L+CW-215,668,215,"post")
	var row=rooms[_room]
	_t(row.name,R,210,CW,37,TEAL,display)
	if row.get("open",false):
		_para_fit(row.get("letter",""),R,258,CW,202,21,INK,italic)
		_t("RESTORATION NOTES",R,498,CW,16,RUST,stamps)
		_line(R,515,R+CW,515)
		_para_fit(row.get("objective",""),R,534,CW,85,20,INK,roman)
		if _room!=at: _side_button("Visit this room",R,667,221,"travel",_room)
		else:
			_side_button("View catalogue",R,667,222,"page",1)
			_side_button("Floor plan",R+247,667,224,"page",4)
	else:
		_img(FERN,Rect2(R+87,280,300,225),Color(TEAL,.78))
		_center("Still under wraps",R+CW/2,550,CW,28,TEAL,italic)
		_para_fit(row.get("locked","Finish the preceding work to open this room."),R,604,CW,81,20,INK,roman)

func _para_fit(value,x,y,w,h,n,c,f):
	for i in range(n,12,-1):
		var px = _size(i)
		var measure = f.get_multiline_string_size(str(value),HORIZONTAL_ALIGNMENT_LEFT,w,px)
		var line_h = f.get_height(px)
		var count = maxi(1,ceili(measure.y/line_h))
		if count*(line_h+2)<=h or i==13:
			surface.draw_multiline_string(f,Vector2(x,y+f.get_ascent(px)),str(value),HORIZONTAL_ALIGNMENT_LEFT,w,px,floori(h/line_h),c)
			return

func _finds():
	_paper("Found in the collection","House papers",8)
	var files=info.get("finds",[])
	if files.is_empty():return
	_room=clampi(_room,0,7)
	var count=0
	_t("Loose papers",L,211,CW-126,39,TEAL,display)
	for i in 8:
		var amount=0
		for item in files[i]:
			if item.open:amount+=1
		count+=amount
		var y=277+i*45
		var hot=_target(Rect2(L-7,y-21,CW+14,42),"finds_room",i)
		if i==_room:_rect(Rect2(L-7,y-21,CW+14,42),Color("8335221b"))
		if amount==3:_diamond(L+9,y,5,TEAL)
		else:_frame(Rect2(L+4,y-5,10,10),DULL,1)
		_t(info.rooms[i].name,L+29,y,CW-110,21,RUST if hot else INK,bold if i==_room else roman)
		_right("%d / 3"%amount,L+CW-6,y,78,18,TEAL,stamps)
		_line(L,y+22,L+CW,y+22)
	_stamp("%d / 24"%count,L+CW-110,192,108,37)
	_para_fit("Examine or file the piece named on a missing slip. Each find stays here when you move the piece.",L,640,CW,75,19,DULL,italic)
	_t(info.rooms[_room].name,R,209,CW,33,TEAL,display)
	for j in 3:
		var slip=files[_room][j]
		var y=251+j*154
		var current=info.room==_room and j==info.get("slip",-1)
		var fg=INK if slip.open else DULL
		_rect(Rect2(R+2,y+3,CW,139),Color("45281121"))
		_rect(Rect2(R,y,CW,139),Color("faf1d9") if slip.open else Color("ebdec1"))
		_frame(Rect2(R+4,y+4,CW-8,131),RUST if current else RULE,1.4 if current else .85)
		if current:_diamond(R-9,y+32,6,RUST)
		_t(slip.title,R+18,y+28,CW-82,21,RUST if slip.open else DULL,bold)
		_right("%02d"%(_room*3+j+1),R+CW-21,y+29,45,15,RUST,stamps)
		_line(R+17,y+45,R+CW-18,y+45)
		_para_fit(slip.text,R+18,y+54,CW-36,78,20,fg,roman if slip.open else italic)

func _catalogue():
	_paper("Catalogue","Accession record",2)
	_t("Collection index",L,210,CW-185,36,TEAL,display)
	_side_button("1   Sets & series",L+CW-169,210,169,"rows",info.get("clip",-1))
	var edit = Rect2(L,252,CW-55,43)
	var active = _target(edit,"edit")
	_rect(edit,Color("fffcdf60"))
	_frame(edit,RUST if active or _editing else RULE,2 if _editing else 1)
	var query = _search if _search!="" or _editing else "Find by name or code…"
	_t(query+("│" if _editing else ""),L+14,273,CW-85,20,INK if _editing else DULL,sans)
	_side_button("×",L+CW-43,273,43,"clear")
	var hot = _target(Rect2(L,306,CW,39),"filter")
	_frame(Rect2(L+2,316,17,17),RUST if hot else TEAL,1.5)
	if _missing: _diamond(L+10,324,6,TEAL)
	_t("Only items out of place",L+32,323,CW-127,18,RUST if hot else TEAL,sans)
	_right(str(_filtered.size()),L+CW,323,86,17,TEAL,stamps)
	if _filtered.is_empty():
		_t("No matching records.",L,415,CW,24,DULL,italic)
		_img(FERN,Rect2(R+76,277,320,240),Color(TEAL,.72))
		return
	if _focus<0 or _focus>=_filtered.size(): _focus = _page_start
	for j in 7:
		var i = _page_start+j
		if i>=_filtered.size(): break
		var item = _filtered[i]
		var y = 370+j*41
		hot=_target(Rect2(L-6,y-20,CW+12,39),"entry",i)
		if _focus==i: _rect(Rect2(L-6,y-19,CW+12,38),Color("72312020"))
		if item.get("placed",false): _diamond(L+7,y,5,TEAL)
		_t(item.name,L+24,y,CW-142,19,RUST if hot else INK,roman)
		_right(item.get("code",""),L+CW-3,y,108,17,TEAL,stamps)
		_line(L,y+20,L+CW,y+20)
	if _page_start>0: _side_button("Previous",L,673,134,"leaf",-7)
	if _page_start+7<_filtered.size(): _side_button("Next",L+CW-134,673,134,"leaf",7)
	_center("%d / %d"%[1+floori(_page_start/7.0),ceili(_filtered.size()/7.0)],L+CW/2,673,150,18,DULL,sans)
	var item = _filtered[_focus]
	_t(item.get("name",""),R,222,CW,32,TEAL,display)
	var index={"book":8,"yarn":9,"die":10}.get(item.get("kind","book"),8)
	var live_plate=specimen.paint(self,item)
	if live_plate:_img(live_plate,Rect2(R+CW*.5-147,242,294,196))
	else:_plate(index,R+CW*.5,336,270)
	_stamp(item.get("code",""),R,444,149,44)
	_right("On display" if item.get("placed",false) else "Out of place",R+CW,466,CW-156,20,RUST,italic)
	if item.get("colour") is Color:
		var swatch = Rect2(R+172,453,46,26)
		_rect(swatch,item.colour)
		_frame(swatch.grow(2),INK)
	_para_fit(item.get("details",""),R,504,CW,147,21,INK,roman)
	if item.has("slot"):_side_button("View this set",R,684,178,"rows",item.slot)

func _training(shop):
	_paper("Equipment" if shop else "Apprenticeship","Order book" if shop else "Field notes",4 if shop else 3)
	var entries = info.get("tools" if shop else "skills",[])
	_t("Workshop" if shop else "Practice",L,209,CW,40,TEAL,display)
	if entries.is_empty(): return
	_focus=clampi(_focus,0,entries.size()-1)
	for i in entries.size():
		var row = entries[i]
		var y = 277+i*51
		var hot=_target(Rect2(L-7,y-24,CW+14,47),"focus",i)
		if i==_focus:
			_rect(Rect2(L-7,y-22,CW+14,44),Color("72312020"))
			_diamond(L+8,y,5,RUST)
		_t(row.name,L+23,y,CW-147,20,RUST if hot else INK,roman)
		var value = ("Owned" if row.get("owned",false) else str(row.get("cost",0))) if shop else "%d / %d"%[row.get("xp",0),row.get("goal",0)]
		_right(value,L+CW-4,y,117,18,TEAL,stamps)
		_line(L,y+25,L+CW,y+25)
	var row=entries[_focus]
	_t(row.name,R,215,CW,37,TEAL,display)
	_plate(_focus if shop else [8,2,9,3,10,11,0,7][_focus],R+CW*.5,343,303)
	_para_fit(row.get("description",""),R,451,CW,134,21,INK,roman)
	if shop:
		_t("Supply tokens",L,688,CW-147,18,DULL,italic)
		_right(str(info.get("funds",0)),L+CW-4,688,117,20,RUST,bold)
		if row.get("owned",false):
			_stamp("IN USE",R,638,124,39)
		elif info.get("funds",0)>=row.get("cost",0):
			_side_button("Acquire  ·  "+str(row.cost),R,652,226,"buy",_focus)
		else:
			_t("Save another %d to acquire this."%(row.cost-info.get("funds",0)),R,651,CW,20,RUST,italic)
	else:
		var goal = row.get("goal",0)
		var xp = row.get("xp",0)
		_line(R,610,R+CW,610)
		_t("Learned" if xp>=goal else "%d more to go"%(goal-xp),R,648,CW,22,TEAL,italic)

func _map():
	_paper("Floor plan","Estate records",5)
	var plan = info.get("plan",{})
	var rooms = info.get("rooms",[])
	var room_name = rooms[info.room].name if not rooms.is_empty() else "Current room"
	_t(room_name,L,212,CW,37,TEAL,display)
	var size = plan.get("size",Vector2(10,10))
	var factor = minf(419/maxf(.1,size.x),363/maxf(.1,size.y))
	var span = size*factor
	var origin = Vector2(L+CW/2.0,445)-span*.5
	_rect(Rect2(origin,span),Color("efe5cf99"))
	for i in range(1,ceili(size.x)):
		var x = origin.x+i*factor
		_line(x,origin.y,x,origin.y+span.y,Color("866d4b35"))
	for i in range(1,ceili(size.y)):
		var y = origin.y+i*factor
		_line(origin.x,y,origin.x+span.x,y,Color("866d4b35"))
	_frame(Rect2(origin,span),TEAL,3)
	_frame(Rect2(origin,span).grow(5),TEAL,1)
	for fixture in plan.get("fixtures",[]):
		var mid=origin+fixture.at*factor
		var dims=fixture.size*factor
		var footprint=Rect2(mid-dims*.5,dims)
		_rect(footprint,Color("c9ad776d"))
		_frame(footprint,DULL,1.1)
		if str(fixture.get("label",""))!="":
			_center(fixture.label,mid.x,mid.y,maxf(60.0,dims.x),14,TEAL,stamps)
	for mark in plan.get("marks",[]):
		var p = origin+mark.at*factor
		var mark_box=Rect2(p-Vector2(13,11),Vector2(26,22))
		_rect(mark_box,Color("eedcb8"))
		_frame(mark_box,RULE,.8)
		_center(mark.label,p.x,p.y,43,16,TEAL,stamps)
	var player = origin+plan.get("player",size*.5)*factor
	surface.draw_circle(player,9,RUST,true,-1,true)
	surface.draw_circle(player,11,RUST,false,1.4,true)
	_t("●   You",L,684,128,17,RUST,stamps)
	_side_button("Porter’s sweep",L+CW-245,684,245,"sweep",null)
	_t("House statistics",R,212,CW,37,TEAL,display)
	var stats = info.get("stats",{})
	var i = 0
	for stat in stats:
		var y = 281+i*minf(54,389.0/maxi(1,stats.size()))
		_t(stat,R,y,CW-157,20,INK)
		_right(str(stats[stat]),R+CW,y,151,20,TEAL,stamps)
		_line(R,y+23,R+CW,y+23)
		i+=1
	_t(info.get("task",""),R,680,CW,19,DULL,italic)

func _photos():
	_paper("Photographs","Restoration record",6)
	for x in [L,R]:
		var image = info.get("before" if x==L else "after")
		_t("On arrival" if x==L else "As it stands",x,223,CW,38,TEAL,display)
		if image!=null and image is Texture2D:
			var extent = image.get_size()
			var scale_to = minf(CW/extent.x,305.0/extent.y)
			var shape = Rect2(Vector2(x+CW*.5,439)-extent*scale_to*.5,extent*scale_to)
			_rect(shape.grow(12),Color("38261560"))
			_rect(shape.grow(10),Color("fff8db"))
			_img(image,shape)
			for side in [-1,1]:
				var pos = shape.get_center()+shape.size*.5*side
				surface.draw_colored_polygon(PackedVector2Array([pos+Vector2(-12,29)*side,pos+Vector2(29,-12)*side,pos+Vector2(28,28)*side]),Color("574632"))
		else:
			_img(FERN,Rect2(x+116,320,240,180),Color(TEAL,.66))
			_center("Awaiting photograph",x+CW/2,568,CW,22,DULL,italic)
	var rooms=info.get("rooms",[])
	if not rooms.is_empty():
		var room=rooms[info.room]
		_t(room.name,L,648,CW,23,INK,italic)
		_t("%d of %d in place"%[room.done,room.total],R,648,CW,23,INK,italic)
func _draw_ticket(area: Rect2, tint=Color.WHITE):
	# Nine-slice corners and a separate centre slice keep the punch round on tall records.
	var rx = [0,30,307,322]
	var ry = [0,14,37,61,84,98]
	var w = area.size.x
	var h = area.size.y
	var dx = [0,30,w-15,w]
	var dy = [0,14,round(h/2)-12,round(h/2)+12,h-14,h]
	for j in 5:
		for i in 3:
			var src = Rect2(rx[i]*3,ry[j]*3,3*(rx[i+1]-rx[i]),3*(ry[j+1]-ry[j]))
			var dst = Rect2(area.position+Vector2(dx[i],dy[j]),Vector2(dx[i+1]-dx[i],dy[j+1]-dy[j]))
			surface.draw_texture_rect_region(TICKET,dst,src,tint)

func _label_card():
	_draw_ticket(Rect2(484,296,632,308),Color("2316059e"))
	_draw_ticket(Rect2(484,289,632,308))
	_t("Shelf label",543,350,355,39,TEAL,display)
	_stamp(str(info.get("code","")),929,329,144,46)
	_line(530,392,1070,392,DULL)
	if _text_selected and _label!="": _rect(Rect2(540,415,_strw(_label,bold,_size(30))+11,47),Color("86442031"))
	_t(_label+("" if _text_selected and _label!="" else "│"),545,438,410,30,INK,bold)
	_right("%d / 12"%_label.length(),1068,438,112,18,DULL,sans)
	_line(530,478,1070,478,DULL)
	_side_button("Enter   Save",535,532,175,"save_label")
	_side_button("Clear",732,532,126,"blank")
	_side_button("Esc   Cancel",882,532,181,"back")

func _license():
	_paper("Godot Engine","License")
	var license = Engine.get_license_text()
	var paras = license.split("\n\n",false)
	var midpoint = ceili(paras.size()*.5)
	var a = "\n\n".join(paras.slice(0,midpoint))
	var b = "\n\n".join(paras.slice(midpoint))
	_para_fit(a,L,192,CW,512,19,INK,sans)
	_para_fit(b,R,192,CW,512,19,INK,sans)
