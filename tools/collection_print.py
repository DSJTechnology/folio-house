"""Build the Foundry & Field letterpress masks. Original drawings, type compositions and copy.
Run from any directory with Pillow, NumPy and Georgia on a Windows art workstation.
No fonts are embedded or copied to the build. Run Godot --editor --import afterwards."""
from pathlib import Path
from functools import lru_cache
from math import pi, sin, cos, sqrt, atan2
import json, random, sys
sys.path.insert(0,str(Path(__file__).parent/'collection_deps'))
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps
import numpy as np
root=Path(__file__).resolve().parent.parent
res=root/'game'/'collection'
# Prefixes describe a distinct collection. Mixed verse and field notes are bound in series of twenty.
rooms=[
 ("Tidal Outer Inshore Sailors’ Coastal Windward Atlantic Island Channel Offshore Inland Reef Northern Harbour Sounding Oceanic Migrant Lightship Pilot Delta Passage Steam Western Southern Salt Coral Sound Tidewater Fishermen’s Offshore Windlass Barque Estuary Seaward Deepwater Mariner’s Lighthouse Dockside Pacific Polar".replace("Offshore Windlass","Wharf Windlass"),
  "Atlas Logs Routes Charts Papers Almanac Currents Notes Journals Survey Life Weather Birds Signals Records Topography Diaries History Gazette Soundings Studies Memoirs Winds Landfalls Voyages Tales Drawings Maps Compendium Stories Navigation Monograph Gazetteer Sketches Letters Portraits",
  "Voyages|Sea Birds|Shipping|Coastlines|Lighthouses|Seamanship|Field Notes|Ferry Records|The Sound"),
 ("October Paper Lantern Winter Last First Quiet Hidden Silent Broken Orchard Midnight Crimson Evening Amber Lost Roman Wooden Crimson Velvet Railway Garden Twilight Autumn Hollow Golden Brass Marble Summer Glass Lonely Silver Secret Painted April Sunday Scarlet Empty Black Blue".replace("Roman Wooden Crimson","Roman Wooden Ivory"),
  "House Hours Steps Bay Journal Crown City Door Sea Circle Stranger Gate Light Lake Voyage Bridge Bell Orchard Harbour Valley Promise Gallery River Window Room Dream Shore Guest Garden Station Theatre Forest Letter Tower Palace Song",
  "Novellas|Short Fiction|Plays|Mysteries|Serials|Letters|Translations|Poetry|Theatre"),
 ("Indigo Madder Jacquard Loom Master Pattern Lapland Textile Weavers’ Estate Cottage Handloom Brocade Tapestry Cotton Dyeworks Needlework Garden Folklore Warp Weft Knitters’ Sampler Silk Spindle Colour Natural County Winter Workshop Regency Fairisle Provincial Village Wool Printed Linen Lace Modern Cloth",
  "Atlas Diagrams Motifs Records Almanac Directory Compendium Examples Papers Profiles Histories Studies Sketches Design Methods Drawings Register Notebook Patterns Lessons Manual Samplers Colours Charts Traditions Catalogue Letters Guide Journals Notes Essays Companion Handbook Reader Plates Album",
  "Warp & Weft|Tailoring|Dyes|Stitches|Knitting|Weaving|Needles|Needlework|Patterns"),
 ("Club Domino Evening Salon Tournament Players’ Family Board Garden School Puzzle Royal Village Championship Casual National Continental Festival Holiday Winter Summer Card Parlour Strategy Logic Games League Friday Table Courtyard Team County Junior Sunday London Port Dining Senior Circle Saturday",
  "Almanac Gambits Table Directory Record Openings Statistics Rounds Studies Scoring Matches Tactics Rules Results Champions Manual Papers History Diary Traditions Riddles Strategy Charts Tables Records Classics Journal Puzzles Notebook Letters Finals Sketchbook Problems Rankings Memories Review",
  "Card Tables|Puzzles|Boards|Numbers|Logic|Matches|Rules|Dice|Chess"),
 ("Manor Parish Merchant Township Port City Commonwealth Guild Crown Abbey Market Victorian County Estate College River Court Border Village District Medieval Chamber Society Municipal War Restoration Census Castle Family Household Council Company Railway Regency Civic Canal Palace Union Imperial Factory",
  "Maps Documents Charters Plans Papers Gazette Survey Atlas Accounts Sketches Registers Gazetteer Records Almanac Portraits Annals Reports Roll Archives Laws Chronology Letters Histories Photographs Notices Seals Customs Ledgers Deeds Notes Correspondence Journals Inventory Memoranda Drawings Calendar",
  "Deeds|County Rolls|Town Plans|Records|Old Letters|Personal Papers|Registers|Maps|Local History"),
 ("Lunar Solar Stellar Winter Summer Observatory Nautical Northern Southern Equatorial Planetary Aurora Astronomical Country Polar Twilight Field Celestial Eclipse Morning Evening Sidereal Horizon Sky Night Cosmic Telescope Seasonal Orbit Transit Optical Monthly Annual Meridian Weather Midnight Constellation Autumn Spring Zodiac",
  "Atlas Tables Almanac Studies Charts Calculations Photographs Papers Drawings Journal Record Manuals Illustrations Plates Diagrams Sketches Report Guide Letters Surveys Instruments Observations Notes Diary Maps Geometry Models Catalogue Spectra Calendar Review Companion Data Reader Measurements Handbook",
  "Night Sky|Optics|Planets|Stars|Instruments|Weather|Observations|The Moon|Stellar Maps"),
 ("Collector’s Antique Levantine Provincial Estate Centennial Imperial Gilded Dutch Italian French Roman Village London Baltic Oriental Western Regency Northern Renaissance Venetian Parisian Alpine Colonial Garden English Court Spanish Seaside Salon Maritime Antiquarian Palace Royal County Private Brass Library Ivory Silver",
  "Enamels Woodcuts Atlas Manuscripts Watercolours Maps Volumes Catalogue Plates Gems Porcelain Drawings Watches Gardens Medallions Cameos Folios Stamps Binding Furniture Collection Prints Studies Ceramics Album Antiquities Tapestries Textiles Silverware Miniatures Portraits Engravings Letters Curiosities Sketches Designs",
  "Private Press|Bindings|Etchings|Miniatures|Plates|Portraits|Oddments|Facsimiles|Editions"),
 ("Island Autumn Valley Winter Hillside Country Hill Garden Coastal Woodland Northern Pastoral Forest Rural Highland County Summer Provincial City River Border Lake Estate Spring Countryside Village Meadow Shore Southern Marsh Park Lowland Harbour Mountain Canal Alpine Westland Inland Castle Seaside",
  "Atlas Paths Gardens Journeys Gazette Walks Sketches Poems Letters Album Ballads Flowers Journal Stories Notes Companion Herbs Homes Animals Almanac Studies Drawings Gazetteer Birds Wildlife Histories Castles Chronicles Lectures Plants Strolls Portraits Inns Diaries Travels Guide",
  "Botany|Geography|Travel|Field Guides|Memoirs|Nature|Anthologies|Architecture|Paintings")]
families='West Penrose Pym Blunt Taverner Finch Rivera Bell Murdoch Barlow Sterne Moody Lang Atwood Hu Morton Day Fox Yew Kirby Sato Rios Salt King Gale Cole Keane Lloyd Archer Walsh Banks Davies Chao Pike Selby Langley Patel North Atkinson Longshore Waite Archer Field Todd Sanz Martin Armitage Fraser Rose Lin Foster Headley Hawes Moss Brewer Birch Evans Hamilton Doyle Soto Wright Song Reeve Smart'.replace('Waite Archer','Waite Potter').split()
given=['E. M.','Clara','James','Eloise','W. J.','Roland','Lillian','Ada','Nathan','F. B.','Anna','H. D.','Max','Peter','Evelyn','Lucy','June','Heath','Ian','Diana','Robert','Frida','Sam','Janice','Lucien','Flora','A. D.','Dorian','Jean','Irene','Henri','Ethel']
authors=[given[(i+int(i/64)*17)%32]+' '+families[(i*13)%64] for i in range(128)]
publishers=['Rosebank','Vellum Mill','Hearthside','Kit & Kin','Grey Rock','Firth Wool']
editions=['Field','East','West','North','South','Crown','First','Swan','Rose','Lime','Hill']
extra = [
'Pelagic Nearshore Baltic Northward Equatorial Nautical Westernmost Southernmost Windborne Trawler Deck Inlandward Eastern Harbourmaster’s',
'Midsummer Violet Lanternlight Linen Faraway Private Old Tarnished Faded Second Distant Narrow Amberwood Sepia',
'Needle Winding Rustic Carding Workshop-printed Colourwork Raglan Linenwork Tartan Fibre Loomwork Fabric Embroidery Silver',
'Coastal Invitational Harbour Midseason Regional Combined Autumn Countywide Cross-country Wooden Amateur Athletic Outdoor Lakeside',
'Foundry Rural Maritime Colonial Bridge Countywide Botanical Valley Senate Chamberlain’s Volunteer State Judicial Monastic',
'Aerial Alpine Remote Zenith Galaxy Maritime Meridianal Countrywide Equinox Yearly Evening-star Noonday Variable Planetarium',
'Carved Lacquered Enamelled Damascene Export Trade Eastland Continental Flemish Iberian Rural Seventeenth-century Baltic-sea Capital',
'Autumnal Gardeners’ Hilltop Lowlands Farmland Woodland-edge Summerhouse Coastal-hill Highwater Northland Haven Downs Wild Maritime']
@lru_cache(maxsize=24)
def font(n,style=''):
 return ImageFont.truetype('georgia'+style+'.ttf',n)
def label(txt,size,style='',span=.94,cap=0.80):
 w,h=size
 f=font(max(24,int(h*1.25)),style)
 a,b,c,e=f.getbbox(txt)
 width,height=max(1,c-a),max(1,e-b)
 tile=Image.new('L',(width+4,height+6))
 ImageDraw.Draw(tile).text((2-a,3-b),txt,255,font=f)
 s=min(w*span/tile.width,h*cap/tile.height)
 out=Image.new('L',size)
 tile=tile.resize((max(1,int(tile.width*s)),max(1,int(tile.height*s))),Image.Resampling.LANCZOS)
 out.paste(tile,((w-tile.width)//2,(h-tile.height)//2))
 return out
def textplates():
 globals_=[]
 for r,(prefixes,nouns,groups) in enumerate(rooms):
  p=prefixes.split()+extra[r].split(); q=nouns.split()
  assert len(p)==54 and len(q)==36 and len(set(p))==54 and len(set(q))==36,(r,len(p),len(q),len(set(p)),len(set(q)))
  groupnames=[(e+' '+x.removeprefix("The ")).replace("Field Field ", "Coastal Field ") for e in editions for x in groups.split('|')]
  titles=['%s %s'%(p[(n*137%1440)//36],q[(n*137)%36]) for n in range(1440)]
  ext=['%s %s'%(p[40+(n*137%480)//36],q[(n*137%480)%36]) for n in range(480)]
  assert len(set(titles+ext))==1920
  sheet=Image.new('L',(5120,48*129))
  for j,s in enumerate(titles+authors+publishers+ext):
   style=('i' if j//20%3==0 else '' if j//20%3==1 else 'b') if j<1440 or j>=1574 else ''
   if j>=1440 and j<1568: s=s.upper()
   if 1568<=j<1574: style='i'
   sheet.paste(label(s,(320,48),style),((j%16)*320,(j//16)*48))
  sheet.save(res/('type_%d.png'%r),compress_level=3)
  globals_.append([p,q,groupnames])
 (res/'copy.gd').write_text('# Generated from the original editorial lists in tools/collection_print.py\nextends RefCounted\nconst ROOMS = '+json.dumps(globals_,ensure_ascii=False)+'\nconst AUTHORS = '+json.dumps(authors)+'\nconst MILLS = '+json.dumps(publishers)+'\n',encoding='utf8')
if __name__=='__main__' and ('text' in sys.argv or len(sys.argv)==1): textplates()
# Sixteen original relief cuts. Calligraphy sits on a 500-unit square.
def relief(i):
 tile=Image.new('L',(1024,1024)); d=ImageDraw.Draw(tile)
 def pair(p): return (int(12+p[0]*2),int(12+p[1]*2))
 def path(pts,w=3,c=255): d.line(list(map(pair,pts)),c,width=max(1,int(w*2)),joint='curve')
 def poly(pts,c=255): d.polygon(list(map(pair,pts)),c)
 def oval(x,y,a,b,w=2,c=255,fill=None): d.ellipse([pair((x-a,y-b)),pair((x+a,y+b))],outline=c,fill=fill,width=round(w*2))
 def ring(x,y,r,w=2,c=255,fill=None): oval(x,y,r,r,w,c,fill)
 def dot(x,y,r,c=255): ring(x,y,r,1,c,c)
 def ray(a,r,x=250,y=250): return x+cos(a)*r,y+sin(a)*r
 def leaf(base,tip,w):
  x,y=base; u,v=tip; t=atan2(v-y,u-x)
  b=(x*.55+u*.45,y*.55+v*.45)
  l=ray(t+pi/2,w,*b); r=ray(t-pi/2,w*.64,*b)
  def curve(c): return [((1-f)**2*x+2*f*(1-f)*c[0]+f*f*u,(1-f)**2*y+2*f*(1-f)*c[1]+f*f*v) for f in np.linspace(0,1,16)]
  poly(curve(l)+curve(r)[::-1]); path([base,(u*.8+x*.2,v*.8+y*.2)],1,0)
 def fern(x,y,a,l,n):
  path([ray(a,l*j/n,x,y) for j in range(n+1)],4)
  for j in range(n):
   u,v=ray(a,l*j/n,x,y)
   for side in (-1,1):
    h=j/n
    b=a+side*1.05*(1-.55*h)
    length=l*(.17+.09*sin((h+.1)*pi)-.14*h)
    path([(u,v),ray(b,length,u,v)],2.8)
    for k in range(1,int(length/6)):
     b0=ray(b,k*6,u,v)
     for f in (-1,1):
      leaf(b0,ray(b+.65*f,(1-k*3/length)*18,*b0),7)
 def star(x,y,r,n=4):
  poly([ray(j*pi/n,r*(.24 if j%2 else 1),x,y) for j in range(n*2)])
 def wave(start,end,y):
  for m in range(3): path([(x,y+sin(x*.095)*4+9*m) for x in np.linspace(start+10*m,end-10*m,60)],3-m*.6)
 rng=random.Random(511+i)
 if i==0: fern(97,463,-1.001,498,19)
 if i==1:
  for r in (177,183,188,203,207,131,126): ring(250,250,r)
  for j in range(120): path([ray(j*pi/60,190),ray(j*pi/60,201 if j%5==0 else 196)],2)
  for j in range(16):
   a=j*pi/8
   pts=[ray(a-.20,70),ray(a,230 if j%4==0 else 172 if j%2==0 else 114),ray(a+.2,70)]
   poly([*pts,(250,250)])
   poly([ray(a+.19,65),ray(a,206 if j%4==0 else 164 if j%2==0 else 100),(250,250)],0)
   path([ray(a+.196,93),ray(a+.196,145)],2); dot(*ray(a+.196,153),5)
  ring(250,250,35,3,255,0); star(250,250,25)
 if i==2:
  for m in range(23):
   a=m/22
   p=[(251+192*cos(j*.16+1.7)*a,210+j*8) for j in range(30)]
   path(p,2) if False else None
   path([(250+200*f*sin((a-.5)*pi*.83),420-335*f+112*f*(2*a-1)**2) for f in np.linspace(0,1,40)],4 if m%2==0 else 2)
  for m in range(8):
   path([(250+201*sin((a-.5)*pi*.83)*(1-m/16),411-335*(1-m/16)+104*(2*a-1)**2+5*cos(a*22*pi)) for a in np.linspace(0,1,160)],3 if m<3 else 1.5)
  for s in (-1,1):
   path([(250,420),(250+150*s,435),(250+106*s,344)],4)
   leaf((250,421),(250+147*s,432),25)
 if i==3:
  poly([(117,360),(470,342),(382,402),(184,402)])
  for n in [364,374,384]: path([(150,n),(426,n-6)],4,0)
  for x,h,w in [(170,125,115),(322,56,140)]:
   path([(x,h-20),(x,360)],7)
   poly([(x,h-16),(x-62,h+4),(x,h+12)])
   for u in range(3):
    p=[(x-4,h+23+(320-h-23)*u/3),(x-4,h+17+(320-h-23)*(u+1)/3),(x-w+10-u*9,h+21+(320-h-23)*(u+1)/3),(x-w+25-u*9,h+27+(320-h-23)*u/3)]
    poly(p)
    for z in [10,16,23,34]: path([(p[3][0]+z,p[3][1]),(p[2][0]+z,p[2][1])],2,0)
   path([(x,h),(461,342)],2)
  for s in [16,40,65]: path([(323,101+s*1.5),(454-s*.4,329),(329,320)],4)
  wave(29,475,429)
 if i==4:
  for x,y,h in [(214,434,330),(265,450,213),(220,426,275)]:
   sign=-1 if h==275 else 1
   curve=[(x+sign*.22*h*sin(f*3),y-h*f) for f in np.linspace(0,1,10)]
   path(curve,5)
   for j,b in enumerate(curve[2:8]):
    leaf(b,(b[0]+(-1)**j*(124-j*4),b[1]-57),48)
   bx,by=curve[-1]
   for j in range(7):
    a=j*2*pi/7; leaf((bx,by),ray(a,h*.19,bx,by),h*.11)
   dot(bx,by,13); dot(bx,by,7,0)
 if i==5:
  for x,y,r,n in [(195,228,150,15),(370,380,87,10),(365,85,55,8)]:
   for R in [.85,.72,.25,.14]: ring(x,y,R*r,4)
   for j in range(n):
    a=2*j*pi/n
    poly([ray(a+ang,r*s,x,y) for ang,s in [(-.13,.84),(-.066,1),(.066,1),(.13,.84)]])
    if j%2==0: path([ray(a,.25*r,x,y),ray(a,.72*r,x,y)],8)
 if i==6:
  for x,y in [(250,250)]:
   for n in range(5):
    ang=n*pi/5
    path([(x+218*cos(a)*cos(ang)+61*sin(a)*sin(ang),y+218*cos(a)*sin(ang)-61*sin(a)*cos(ang)) for a in np.linspace(0,2*pi,201)],2)
    dot(*ray(ang,218),8)
   ring(x,y,73,4,255,0); dot(228,234,48); dot(245,218,44,0); star(271,265,22)
 if i==7:
  for s in [1,-1]:
   poly([(246 if s==-1 else 254,103),(250+s*169,65),(250+s*202,365),(250+s*6,427)])
   for j in range(30):
    path([(250+s*20,126+j*9),(250+s*(153+j*.78),92+j*8)],2,0)
   path([(250,440),(250+s*218,377),(250+s*183,86)],4)
 if i==8:
  for x,y,r in [(250,216,141),(119,319,53),(381,319,53)]:
   for j in range(9):
    a=j*pi*2/9
    leaf((x,y),ray(a,r,x,y),r*.46)
   ring(x,y,r*.22,3,255,0); dot(x,y,r*.12)
  for s in [1,-1]:
   path([(250,449),(250+s*118,192),(250+s*132,100)],4)
   for j in range(4):
    b=(250+s*j*29,449-j*64)
    leaf(b,(250+s*(140+j*18),424-j*56),39)
 if i==9:
  for j in range(42):
   a=j*pi/21
   path([ray(a,130),ray(a,210 if j%2 else 182)],3)
   if j%2: dot(*ray(a,224),4)
  ring(250,250,116,6); dot(250,250,100); dot(222,224,84,0)
  star(210,219,60,5)
 if i==10:
  for h in range(32):
   path([(45,430-h*4),(129,271-h*3),(228,360-h*4),(365,258-h*5),(478,430-h*4)],2.5)
  dot(161,150,47)
  for j in range(12):
   path([(43+j*4,448+j*3.5),(474-j*4,448+j*3.5)],1.5)
 if i==11:
  for s in [-1,1]:
   for k in [0,1]:
    a=-.73+1.41*k
    v=[]
    for b in range(18):
     q=pi*b/9
     t=95*cos(q)+112
     w=(68-k*12)*sin(q)
     x=250+s*(t*cos(a)-w*sin(a)); y=250+(t*sin(a)+w*cos(a))
     v.append((x,y))
     path([(250,250),(x,y)],3)
     if b%2==1: dot(x,y,5)
    path(v+[v[0]],6)
   leaf((250,198),(250+s*61,108),9)
  oval(250,250,12,87,2,255,255)
 if i==12:
  ring(250,250,177,5); ring(250,250,188)
  for n in range(10):
   x,y=ray(n*pi/5,113)
   ring(x,y,60,4); star(*ray(n*pi/5,214),20)
  for n in range(10):
   leaf((250,250),ray(n*pi/5,148),45)
  dot(250,250,19)
 if i==13:
  for x,h,w in [(121,218,44),(189,153,56),(265,116,81),(344,216,43)]:
   poly([(x,400),(x+w,400),(x+w,h),(x,h)])
   poly([(x-10,h),(x+w+10,h),(x+w*.5,h-1.3*w)])
   for m in range(h+14,390,36):
    for a in range(x+9,x+w-7,14):
     path([(a,m),(a,m+22)],6,0)
  wave(45,461,418)
 if i==14:
  for y in [98,390]:
   oval(250,y,145,21,4); oval(250,y,144,15,3)
  for s in (-1,1):
   path([(250+s*133,98),(250+s*133,390)],11)
   for i in range(5):
    path([(250+s*102,105),(250+s*(96-i*5),173),(250,243),(250+s*(86-i*7),312),(250+s*101,389)],3)
  poly([(250,309),(165,376),(335,376)]); dot(250,281,6)
 if i==15:
  for x,y,h,v in [(12,12,1,1),(488,12,-1,1),(488,488,-1,-1),(12,488,1,-1)]:
   path([(x+208*h,y),(x,y),(x,y+208*v)],7)
   for j in range(3):
    w=193-j*49
    a=22+j*12
    leaf((x+19*h,y+19*v),(x+w*h,y+a*v),21)
    leaf((x+19*h,y+19*v),(x+a*h,y+w*v),21)
   dot(x+52*h,y+52*v,13)
   leaf((x+65*h,y+65*v),(x+142*h,y+142*v),41)
   star(x+172*h,y+172*v,24)
  star(250,250,117,8)
 return tile.resize((512,512),Image.Resampling.LANCZOS)
def figures():
 sheet=Image.new('L',(2048,2048))
 for i in range(16):
  sheet.paste(relief(i),((i%4)*512,i//4*512))
 sheet.save(res/'relief.png')
 sheet=Image.new('L',(1536,1536))
 roman='I II III IV V VI VII VIII IX X XI XII XIII XIV XV XVI XVII XVIII XIX XX'.split()
 marks=[str(j) for j in range(21)]+['00']+[str(j*10) for j in range(1,10)]+['•']+roman+['WOOL','COTTON','ACRYLIC','LINEN','MOHAIR','BLEND','LACE','SPORT','DK','ARAN','BULKY','4 PLY']
 for i,m in enumerate(marks):
  tile=label(m,(192,192),'b' if i<32 else '')
  d=ImageDraw.Draw(tile)
  if i in (6,9): d.ellipse((139,148,158,167),fill=255)
  sheet.paste(tile,((i%8)*192,(i//8)*192))
 sheet.save(res/'sorts.png')
def grain():
 rng=np.random.default_rng(1845)
 def noise(n):
  field=rng.standard_normal((n,n))
  plane=Image.fromarray(np.pad(field.astype(np.float32),1,mode='wrap'))
  return np.asarray(plane.resize((1024,1024),Image.Resampling.BICUBIC,box=(1,1,n+1,n+1)))
 y,x=np.mgrid[0:1024,0:1024]*pi*2
 cloud=noise(4)*.58+noise(8)*.44+noise(16)*.48+noise(32)*.34+noise(64)*.29+noise(128)*.24
 wood=noise(512)*.37+noise(218)*.53+noise(1024)*.33+noise(84)*.25
 weave=np.sin(x/8+.355*noise(46))*np.sin(y/8+.354*noise(54))*.83+np.sin(x/4)*.44+np.sin(y/4)*.43+noise(921)*.27
 Image.fromarray(np.uint8(np.clip(128+49*np.dstack((cloud,wood,weave)),0,255))).save(res/'finish.png')
if __name__=='__main__' and ('art' in sys.argv or len(sys.argv)==1): figures(); grain()

