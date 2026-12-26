"""Editorial studies for Foundry & Field, the in-world binder's workshop.
Requires Pillow, Windows Georgia. Outputs are for review, not runtime imports."""
from pathlib import Path
from math import sin, cos, pi
import sys
sys.path.insert(0,str(Path(__file__).parent/'collection_deps'))
from PIL import Image, ImageDraw, ImageFont
art=Path(__file__).resolve().parent.parent/'art'
paper='#ede5d2'
ink='#312d29'
foil='#f4ce80'
crimson='#8a4131'
fig='#23493b'
im=Image.new('RGB',(1720,980),paper)
d=ImageDraw.Draw(im)
def t(p,txt,s=18,c=ink,style='',anchor='lm'):
 d.text(p,txt,c,font=ImageFont.truetype('georgia'+style+'.ttf',s),anchor=anchor)
def f(x,y,z=1):
 d.line((x-35*z,y+70*z,x+30*z,y-65*z),foil,int(3*z))
 for i in range(16):
  for sign in (-1,1):
   a=x+(i-7)*4*z
   b=y-(i-7)*8*z
   L=z*(1-abs((i-6)/13))*38
   dx=L*sign
   dy=-L*(1-.65*sign)
   d.line((a,b,a+dx,b+dy),foil,2)
   for j in range(8):
    for h in (-1,1):
     r=(8-j)/8*.15*h
     u=a+j/8*dx
     v=b+j/8*dy
     d.line((u,v,u+dx*.18+dy*r,v+dy*.18-dx*r),foil,max(1,int(2*z)))
d.rectangle((35,32,1685,946),outline='#975',width=2)
d.line((71,112,1655,112),ink,1)
t((69,78),'Foundry & Field',44,fig,'i')
t((1650,80),'P L A T E   I      /     T H E   W O R K I N G   C O L L E C T I O N',18,crimson,'','rm')
for x,label in [(71,'01      Bound volumes'),(675,'02      Skeins & balls'),(1261,'03      Numbered dice')]:
 t((x,162),label,28)
 d.line((x,193,x+190,193),crimson,2)
# straight-on master
for x,w,label in [(80,185,'Tidal Atlas'),(284,45,''),(415,166,'Tidal Atlas')]:
 d.rounded_rectangle((x,295,x+w,576),4,fig,'#152c22',2)
 if w>100:
  for a in [8,11]:
   d.rectangle((x+a,295+a,x+w-a,576-a),outline=foil)
  t((x+w/2,346),label,23,foil,'i','mm')
  f(x+w/2,445,.99)
  t((x+w/2,542),'E. M. WEST',14,foil,'','mm')
  d.line((x+16,302,x+16,569),'#182716',3)
  for gap in range(4):
   for end in (1,-1):
    a=x+gap*4+21
    b=(316 if end==1 else 555)
    d.polygon([(a,b),(a,b+end*(14-gap*4)),(a+3,b)],foil)
 else:
  st=Image.new('RGB',(140,22),fig)
  ImageDraw.Draw(st).text((70,11),'Tidal Atlas',foil,font=ImageFont.truetype('georgiai.ttf',19),anchor='mm')
  im.paste(st.transpose(Image.Transpose.ROTATE_270),(x+11,362))
  for y in (306,320,352,514,561):
   d.line((x+1,y,x+w-1,y),foil,2)
   d.line((x+1,y+4,x+w-1,y+4),foil,1)
  t((x+22,538),'I',16,foil,'','mm')
d.polygon([(415,295),(391,275),(391,554),(415,576)],'#203e33','#102f22')
d.polygon([(415,295),(391,275),(556,275),(581,295)],'#dac698',ink)
for y in (315,338,504,528,555): d.line((415,y,393,y-18),foil,2)
# roving
for cx,cy,rx,ry,c in ((810,440,85,136,crimson),(1030,460,116,116,'#335866'),(1194,520,47,56,'#b47d32')):
 d.ellipse((cx-rx,cy-ry,cx+rx,cy+ry),c)
 for angle in [1,-.2,.1,-1.65]:
  for n in range(13):
   k=.17+n*.055
   pts=[]
   for j in range(61):
    a=pi*j/60
    u=.99*cos(a)
    v=k*sin(a)
    pts.append((cx+rx*(u*cos(angle)-v*sin(angle)),cy+ry*(v*cos(angle)+u*sin(angle))))
   d.line(pts,'#191b21',4)
   d.line(pts,c,3)
   d.line([(a+1,b+.5) for a,b in pts],'#d4996c' if cx!=1030 else '#8f9ea5',1)
 if cx==810:
  d.rounded_rectangle((cx-rx,398,cx+rx,482),9,'#f4d9b2',ink)
  d.line((cx-rx,406,cx+rx,406),crimson,2)
  d.line((cx-rx,474,cx+rx,474),crimson,1)
  t((cx,430),'Rosebank',25,crimson,'i','mm')
  t((cx,456),'LAMB  /  DK',13,ink,'','mm')
# Die proof
v=[(1349,337),(1456,278),(1564,337),(1564,470),(1456,534),(1349,470),(1456,357),(1402,443),(1510,443)]
for n,poly in enumerate([(0,1,6),(1,2,6),(2,8,6),(2,3,8),(3,4,8),(4,7,8),(4,5,7),(0,7,5),(0,6,7),(6,8,7)]):
 pts=[v[i] for i in poly]
 d.polygon(pts,['#8fafac','#789296','#3f655e','#335660','#242f3b','#083539','#224d54','#447876','#598988','#4d7873'][n],ink,2)
 t(tuple(sum(col)/3 for col in zip(*pts)),str([7,8,4,11,13,6,2,3,5,20][n]),28 if n==9 else 19,foil,'b','mm')
for x,l in [(81,'250 × 165 × 40 mm     •     Scale 1.12 px/mm'),(672,'135 mm ball     •     201 mm skein'),(1261,'22 mm     •     enlarged proof')]:
 t((x,628),l,17,crimson,'i')
for x,lines in [(81,['Blind-tooled calfskin, foil fern & corner fans','Rounded spine, sewn boards, recessed leaves','Upright, spine to reader.  Lay flat on back board.']),(672,['Worsted wool, silk, linen and cotton','Folded hanks, variegation, printed bands','Wrap at opposing angles.  Keep a free end.']),(1261,['Cast resin, metal, stone & wood','Chamfered edges, inlaid numerals','Centre mark sits clear of bevel.'])]:
 for i,l in enumerate(lines): t((x,699+34*i),l,19)
for i,c in enumerate(['#23493b','#374953','#67333a','#9a5534','#52392d','#b57631','#6b534e','#ecbe6d','#e6d3b0','#191b1e']):
 d.rectangle((82+i*156,834,236+i*156,879),c)
 t((82+i*156,909),c.upper(),16)
im.save(art/'collection_plate.png')
