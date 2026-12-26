extends SceneTree
## From FolioHouse with game/ imported, run the console editor with
## --headless --fixed-fps 60 --path game --script ../tools/mail_audit.gd
## Generates review/letters11.txt. It never opens a keeper's save.
const Post = preload("res://post.gd")
const House = preload("res://house.gd")
const Stock = preload("res://stock.gd")
const Deeds = preload("res://deeds.gd")
# The room, title and collection identities used while writing each note.
# Hold an independent copy so a future procedural change fails the review.
const EXPECTED = [
	[
		"15|Lightship Charts|A 01|Vol. 16  ·  Maritime  ·  1938  ·  Calfskin|Field Voyages",
		"514|Lighthouse Drawings|G 06|Vol. 7  ·  Maritime  ·  1876  ·  Morocco|East Sound",
		"660|Estuary Birds|I 01|Vol. 13  ·  Maritime  ·  1871  ·  Morocco|West Field Notes",
		"1200|Island Birds|M 04|Vol. 13  ·  Maritime  ·  1942  ·  Morocco|Crown Field Notes",
		"516|Coastal Birds|G 06|Vol. 9  ·  Maritime  ·  1911  ·  Morocco|East Sound",
		"247|Rose Skein|C 02|Cotton  ·  DK  ·  Lot 002  ·  Shade 1|Rose 002",
		"248|Rose Remnant|C 02|Cotton  ·  DK  ·  Lot 002  ·  Shade 2|Rose 002",
		"249|Rose Hank|C 02|Cotton  ·  DK  ·  Lot 002  ·  Shade 3|Rose 002",
		"250|Henna Ball|C 02|Cotton  ·  DK  ·  Lot 002  ·  Shade 4|Rose 002",
		"251|Henna Cake|C 02|Cotton  ·  DK  ·  Lot 002  ·  Shade 5|Rose 002",
		"252|Henna Skein|C 02|Cotton  ·  DK  ·  Lot 002  ·  Shade 6|Rose 002",
		"253|Copper Remnant|C 02|Cotton  ·  DK  ·  Lot 002  ·  Shade 7|Rose 002"
	],
	[
		"1|Winter Station|A 01|Vol. 2  ·  Literature  ·  1932  ·  Morocco|Field Novellas",
		"432|Last House|D 04|Vol. 13  ·  Literature  ·  1871  ·  Bookcloth|West Mysteries",
		"1336|Last Voyage|L 05|Vol. 15  ·  Literature  ·  1890  ·  Bookcloth|Swan Short Fiction",
		"6|Twilight Theatre|A 01|Vol. 7  ·  Literature  ·  1865  ·  Morocco|Field Novellas",
		"467|Wooden Door|D 06|Vol. 8  ·  Literature  ·  1840  ·  Bookcloth|West Letters",
		"980|Broken Bell|I 02|Vol. 1  ·  Literature  ·  1914  ·  Dust jacket|Crown Serials",
		"1115|Berry Ball|J 06|Linen  ·  Lace  ·  Lot 066  ·  Shade 1|Berry 066",
		"1116|Berry Cake|J 06|Linen  ·  Lace  ·  Lot 066  ·  Shade 2|Berry 066",
		"1117|Peony Skein|J 06|Linen  ·  Lace  ·  Lot 066  ·  Shade 3|Berry 066",
		"1118|Peony Remnant|J 06|Linen  ·  Lace  ·  Lot 066  ·  Shade 4|Berry 066",
		"1119|Rose Hank|J 06|Linen  ·  Lace  ·  Lot 066  ·  Shade 5|Berry 066",
		"1120|Rose Ball|J 06|Linen  ·  Lace  ·  Lot 066  ·  Shade 6|Berry 066",
		"1121|Rose Cake|J 06|Linen  ·  Lace  ·  Lot 066  ·  Shade 7|Berry 066"
	],
	[
		"18|Winter Patterns|A 01|Vol. 19  ·  Textiles  ·  1852  ·  Bookcloth|Field Warp & Weft",
		"347|Lagoon Skein|G 03|Wool  ·  Aran  ·  Lot 153  ·  Shade 4|Tide 153",
		"352|Lagoon Skein|G 04|Blend  ·  Bulky  ·  Lot 154  ·  Shade 2|Tide 154",
		"3|Handloom Drawings|A 01|Vol. 4  ·  Textiles  ·  1975  ·  Calfskin|Field Warp & Weft",
		"43|Loom Charts|A 03|Vol. 4  ·  Textiles  ·  1877  ·  Morocco|Field Dyes",
		"100|Weft Manual|A 06|Vol. 1  ·  Textiles  ·  1832  ·  Morocco|Field Weaving",
		"386|Lapis Cake|H 03|Wool  ·  Aran  ·  Lot 159  ·  Shade 1|Lapis 159",
		"387|Lapis Skein|H 03|Wool  ·  Aran  ·  Lot 159  ·  Shade 2|Lapis 159",
		"388|Iris Remnant|H 03|Wool  ·  Aran  ·  Lot 159  ·  Shade 3|Lapis 159",
		"389|Iris Hank|H 03|Wool  ·  Aran  ·  Lot 159  ·  Shade 4|Lapis 159",
		"390|Violet Ball|H 03|Wool  ·  Aran  ·  Lot 159  ·  Shade 5|Lapis 159",
		"391|Violet Cake|H 03|Wool  ·  Aran  ·  Lot 159  ·  Shade 6|Lapis 159",
		"392|Violet Skein|H 03|Wool  ·  Aran  ·  Lot 159  ·  Shade 7|Lapis 159"
	],
	[
		"19|Junior Tactics|A 01|Vol. 20  ·  Games  ·  1955  ·  Morocco|Field Card Tables",
		"63|Saturday Puzzles|A 04|Vol. 4  ·  Games  ·  1836  ·  Bookcloth|Field Numbers",
		"96|Players’ Rules|A 05|Vol. 17  ·  Games  ·  1861  ·  Bookcloth|Field Logic",
		"283|Smelter House D6|D 01|D6  ·  16 mm  ·  Brass|Smelter House",
		"297|Ink House D6|D 03|D6  ·  16 mm  ·  Agate|Ink House",
		"304|Harrier House D6|D 04|D6  ·  16 mm  ·  Clear resin|Harrier House",
		"311|Forge House D6|D 05|D6  ·  16 mm  ·  Cast resin|Forge House",
		"289|Finch House D4|D 02|D4  ·  21 mm  ·  Fruitwood|Finch House",
		"290|Finch House D6|D 02|D6  ·  16 mm  ·  Fruitwood|Finch House",
		"291|Finch House D8|D 02|D8  ·  18 mm  ·  Fruitwood|Finch House",
		"292|Finch House D10|D 02|D10  ·  20 mm  ·  Fruitwood|Finch House",
		"293|Finch House D12|D 02|D12  ·  21 mm  ·  Fruitwood|Finch House",
		"294|Finch House D20|D 02|D20  ·  24 mm  ·  Fruitwood|Finch House",
		"295|Finch House D%|D 02|D%  ·  20 mm  ·  Fruitwood|Finch House"
	],
	[
		"243|Port Ledgers|C 01|Vol. 4  ·  History  ·  1868  ·  Bookcloth|East Records",
		"158|Parish Registers|B 02|Vol. 19  ·  History  ·  1835  ·  Bookcloth|Field Maps",
		"564|Census Records|E 05|Vol. 5  ·  History  ·  1876  ·  Bookcloth|North County Rolls",
		"555|Railway Plans|E 04|Vol. 16  ·  History  ·  1886  ·  Bookcloth|North Deeds",
		"1023|Estate Plans|I 04|Vol. 4  ·  History  ·  1970  ·  Paperback|Crown Registers",
		"1224|Village Maps|K 02|Vol. 5  ·  History  ·  1885  ·  Morocco|First Maps",
		"1355|Fern Ball|L 06|Linen  ·  Lace  ·  Lot 246  ·  Shade 1|Fern 246",
		"1356|Fern Cake|L 06|Linen  ·  Lace  ·  Lot 246  ·  Shade 2|Fern 246",
		"1357|Pine Skein|L 06|Linen  ·  Lace  ·  Lot 246  ·  Shade 3|Fern 246",
		"1358|Pine Remnant|L 06|Linen  ·  Lace  ·  Lot 246  ·  Shade 4|Fern 246",
		"1359|Pine Hank|L 06|Linen  ·  Lace  ·  Lot 246  ·  Shade 5|Fern 246",
		"1360|Tide Ball|L 06|Linen  ·  Lace  ·  Lot 246  ·  Shade 6|Fern 246",
		"1361|Tide Cake|L 06|Linen  ·  Lace  ·  Lot 246  ·  Shade 7|Fern 246"
	],
	[
		"5|Morning Tables|A 01|Vol. 6  ·  Astronomy  ·  1957  ·  Dust jacket|Field Night Sky",
		"689|Horizon Tables|F 05|Vol. 10  ·  Astronomy  ·  1910  ·  Morocco|North Moon",
		"1000|Nautical Almanac|K 02|Vol. 15  ·  Astronomy  ·  1867  ·  Bookcloth|South Moon",
		"1461|Lunar Sketches|O 01|Vol. 16  ·  Astronomy  ·  1919  ·  Dust jacket|Swan Stars",
		"1524|Lunar Photographs|O 04|Vol. 19  ·  Astronomy  ·  1980  ·  Morocco|Swan Observations",
		"931|Winter View D4|J 02|D4  ·  21 mm  ·  Brass|Winter View",
		"932|Winter View D6|J 02|D6  ·  16 mm  ·  Brass|Winter View",
		"933|Winter View D8|J 02|D8  ·  18 mm  ·  Brass|Winter View",
		"934|Winter View D10|J 02|D10  ·  20 mm  ·  Brass|Winter View",
		"935|Winter View D12|J 02|D12  ·  21 mm  ·  Brass|Winter View",
		"936|Winter View D20|J 02|D20  ·  24 mm  ·  Brass|Winter View",
		"937|Winter View D%|J 02|D%  ·  20 mm  ·  Brass|Winter View"
	],
	[
		"419|County Furniture|D 03|Vol. 20  ·  Arts  ·  1851  ·  Morocco|West Etchings",
		"430|Brass Medallions|D 04|Vol. 11  ·  Arts  ·  1876  ·  Bookcloth|West Miniatures",
		"683|Silver Catalogue|F 05|Vol. 4  ·  Arts  ·  1890  ·  Morocco|North Facsimiles",
		"92|Maritime Watercolours|A 05|Vol. 13  ·  Arts  ·  1970  ·  Morocco|Field Plates",
		"308|Village Watercolours|C 04|Vol. 9  ·  Arts  ·  1980  ·  Morocco|East Oddments",
		"804|Dahlia Wood D4|I 01|D4  ·  21 mm  ·  Fruitwood|Dahlia Wood",
		"805|Dahlia Wood D6|I 01|D6  ·  16 mm  ·  Fruitwood|Dahlia Wood",
		"806|Dahlia Wood D8|I 01|D8  ·  18 mm  ·  Fruitwood|Dahlia Wood",
		"807|Dahlia Wood D10|I 01|D10  ·  20 mm  ·  Fruitwood|Dahlia Wood",
		"808|Dahlia Wood D12|I 01|D12  ·  21 mm  ·  Fruitwood|Dahlia Wood",
		"809|Dahlia Wood D20|I 01|D20  ·  24 mm  ·  Fruitwood|Dahlia Wood",
		"810|Dahlia Wood D%|I 01|D%  ·  20 mm  ·  Fruitwood|Dahlia Wood"
	],
	[
		"5|River Paths|A 01|Vol. 6  ·  Nature  ·  1973  ·  Morocco|Field Botany",
		"385|Village Walks|D 02|Vol. 6  ·  Nature  ·  1894  ·  Bookcloth|West Geography",
		"1489|Shore Walks|P 01|Vol. 2  ·  Nature  ·  1921  ·  Calfskin|Swan Field Guides",
		"590|Country Ballads|E 06|Vol. 11  ·  Nature  ·  1879  ·  Bookcloth|North Travel",
		"662|Seaside Ballads|F 04|Vol. 3  ·  Nature  ·  1852  ·  Morocco|North Anthologies",
		"1175|Harbour Poems|M 03|Vol. 8  ·  Nature  ·  1959  ·  Paperback|Crown Nature",
		"804|Sable Bridge D4|I 01|D4  ·  21 mm  ·  Clear resin|Sable Bridge",
		"805|Sable Bridge D6|I 01|D6  ·  16 mm  ·  Clear resin|Sable Bridge",
		"806|Sable Bridge D8|I 01|D8  ·  18 mm  ·  Clear resin|Sable Bridge",
		"807|Sable Bridge D10|I 01|D10  ·  20 mm  ·  Clear resin|Sable Bridge",
		"808|Sable Bridge D12|I 01|D12  ·  21 mm  ·  Clear resin|Sable Bridge",
		"809|Sable Bridge D20|I 01|D20  ·  24 mm  ·  Clear resin|Sable Bridge",
		"810|Sable Bridge D%|I 01|D%  ·  20 mm  ·  Clear resin|Sable Bridge"
	]
]
var log_file: FileAccess
var errors=[]
var checks=0
var requests=0
var works=0
var spills=0

func _initialize():
	call_deferred("run")

func check(valid:bool,problem:String):
	checks+=1
	if not valid:
		errors.append(problem)
		log_file.store_line("FAIL    "+problem)

func seed_for(r:int,variant:int)->int:
	if variant==0:return 0
	var salt=17001+variant*1000+r
	while 1+posmod(hash("%s/%s"%[salt,r]),3)!=variant:salt+=1
	return salt

func check_prose(letter:Dictionary):
	var subject=letter.subject
	requests+=1
	check(not letter["from"].is_empty(),subject+" sender")
	check(subject.length()>0 and subject.length()<27,subject+" heading length")
	for key in ["body","reply"]:
		var size=letter[key].length()
		check(size>=80 and size<=165,"%s %s length %d"%[subject,key,size])
	var size=letter.ids.size()
	check((size>=2 and size<=5) or size==7,subject+" accession count")
	log_file.store_line("")
	log_file.store_line("    %s   ·   %s   [%d / %d / %d characters]"%[subject,letter["from"],subject.length(),letter.body.length(),letter.reply.length()])
	log_file.store_line("    "+letter.body)
	log_file.store_line("    "+letter.reply)

func check_room(r:int,variant:int):
	var scene=Node3D.new()
	root.add_child(scene)
	var home=House.new()
	home.build(scene,r)
	var stock=Stock.new()
	scene.add_child(stock)
	var salt=seed_for(r,variant)
	stock.setup(home,r,null,{},salt)
	spills+=1
	var label="%s, variant %d"%[Deeds.NAMES[r],variant]
	check(stock.settled,label+" settled layout")
	check(stock.items.size()==Stock.total(r),label+" stock size")
	check(Post.MAIL[r].size()==3,label+" three letters")
	var seen={}
	var runs=0
	var actual=[]
	var spots=[]
	for letter in Post.MAIL[r]:
		if variant==0:check_prose(letter)
		var destinations={}
		var story=label+" · "+letter.subject
		for id in letter.ids:
			if variant==0:works+=1
			check(id>0 and id<stock.items.size(),story+" invalid or reserved ID "+str(id))
			check(not seen.has(id),story+" repeated ID "+str(id))
			seen[id]=true
			if id<=0 or id>=stock.items.size():continue
			var item=stock.items[id]
			var row=stock.rows[item.slot]
			var identity="%s|%s|%s|%s|%s"%[item.id,item.title,row.code,item.detail,item.group]
			actual.append(identity)
			check(id==item.id and id in row.ids,story+" row membership "+str(id))
			check(item.place=="loose" and id in stock.bodies and item.xf.is_finite(),story+" physical placement "+str(id))
			destinations[item.slot]=true
			spots.append(item.xf.origin)
			if variant==0:
				log_file.store_line("        %4d    %s    %s    ·    %s    ·    %s    ·    %s"%[id,row.code,item.title,item.group,item.author,item.detail])
		if letter.ids.size()==7:
			runs+=1
			check(destinations.size()==1,story+" one complete lot")
			if destinations.size()==1:
				var row=stock.rows[destinations.keys()[0]]
				check(row.capacity==7 and row.ids==letter.ids,story+" full lot match")
		else:
			check(destinations.size()==letter.ids.size(),story+" all requests on different rows")
	check(runs==1,label+" one full request")
	check(actual==EXPECTED[r],label+" title, row, detail and group match the authored records")
	var source="Campaign" if variant==0 else "Free play %d, salt %d"%[variant,salt]
	log_file.store_line("    %s    ·    %d IDs    ·    Layout fingerprint %d    ·    %s"%[source,seen.size(),hash(spots),"Verified" if actual==EXPECTED[r] else "Mismatch"])
	scene.free()
	return hash(spots)

func run():
	log_file=FileAccess.open("res://../review/letters11.txt",FileAccess.WRITE)
	if not log_file:
		push_error("Could not write review/letters11.txt")
		quit(1)
		return
	log_file.store_line("FOLIO HOUSE 1.1    ·    SATURDAY’S POST")
	log_file.store_line("Godot "+str(Engine.get_version_info().string)+"    ·    Live room stock, all campaign and alternate pile layouts")
	log_file.store_line("Text counts are subject, request and reply. Rows report original shelf addresses before player changes.")
	log_file.store_line("Room IDs start at zero. Each third request is a complete seven-piece lot. Accession 0 is reserved.")
	check(Post.MAIL.size()==8,"eight room records")
	for r in 8:
		log_file.store_line("\n"+str(r+1)+"    "+Deeds.NAMES[r].to_upper())
		var layouts={}
		for variant in 4:
			var fingerprint=check_room(r,variant)
			check(not layouts.has(fingerprint),Deeds.NAMES[r]+" duplicate spill")
			layouts[fingerprint]=true
			await process_frame
	var results="Letters %d    ·    Distinct requested pieces %d    ·    Room layouts %d    ·    Checks %d    ·    Failures %d"%[requests,works,spills,checks,errors.size()]
	log_file.store_line("\n"+results)
	log_file.close()
	print(results)
	quit(0 if errors.is_empty() else 1)

