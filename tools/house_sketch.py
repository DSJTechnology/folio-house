"""Folio House • study of the joinery. Drawn entirely in projection."""
import sys, math, random
sys.path.insert(0,'tools/house_lib')
from PIL import Image, ImageDraw, ImageFont
def C(rgb): return '#'+rgb
ink=C('492e26'); oak=C('814929'); hi=C('b4753d'); dark=C('301b17'); light=C('f6efd6')
brass=C('d5a052'); green=C('355447'); red=C('8e3a2c')
im=Image.new('RGB',(1400,850),C('e9d9ba')); d=ImageDraw.Draw(im)
def text(x,y,line,n=16): d.text((x,y),line,font=ImageFont.truetype("C:/Windows/Fonts/georgia.ttf",n),fill=ink)
def line(p,c=ink,w=1): d.line(p,c,w,joint='curve')
def rect(p,c): d.rectangle(p,c)
def box(x,y,w,h,c,s=0):d.rounded_rectangle((x,y,x+w,y+h),s,fill=c,outline=ink)
def dot(x,y,r,c): d.ellipse((x-r,y-r,x+r,y+r),c,ink)
def arch(x,y,r,h,c):
 d.pieslice((x-r,y-h-r,x+r,y-h+r),180,360,c)
 rect((x-r,y-h,x+r,y),c)
text(50,30,"Folio House   /   North elevation and stair court",31); text(1060,44,"I    •    Walnut, brass, linen & hide")
line((50,81,1350,81),ink,2)
for h in range(10):
 line((60,555-h*47,720,555-h*47),C('cdbd9e')); text(25,546-h*47,str(h))
box(80,228,615,327,C('bf936d'))
for x in [82,602]:
 box(x,236,90,319,oak)
 for y in range(252,520,33):box(x+4,y,82,29,dark)
for x,r,h in [(255,52,218),(385,63,234),(515,52,218)]:
 for j,k in [(11,ink),(8,oak),(6,hi),(3,ink),(0,light)]: arch(x,485,r+j,h,k)
 cy=485-h
 for i in range(1,8):
  a=i*math.pi/8; line((x+r*.42*math.cos(a),cy-r*.42*math.sin(a),x+r*math.cos(a),cy-r*math.sin(a)),ink,2)
 d.arc((x-.42*r,cy-.42*r,x+.42*r,cy+.42*r),180,360,ink,3)
 for j in range(-3,4):line((x+j*r/4,cy,x+j*r/4,485),ink,2+int(j==0)*2)
 for j in range(9):line((x-r,cy+j*h/9,x+r,cy+j*h/9),ink,1+int(j in (0,4))*3)
 box(x-r-5,485,2*r+10,7,oak)
for j,c in [(24,dark),(19,oak),(11,hi),(8,ink)]:
 p=[(385+205*math.cos(i*math.pi/100),330-175*math.sin(i*math.pi/100)) for i in range(101)]
 line(p,c,j)
for x in (169,593):
 box(x,297,16,258,oak); box(x-4,291,24,17,hi); box(x-4,523,24,32,hi)
for x in (78,587):
 box(x,403,110,16,oak)
 for j in range(x+5,x+105,11):
  line((j,355,j,403),ink,3); dot(j,379,4,oak)
 box(x,351,110,6,oak)
for x in (278,488):
 line((x,145,x,294),ink,2); dot(x,308,13,C('ffcc78'));box(x-17,303,34,5,brass);dot(x,323,3,oak)
box(253,550,257,5,red)
text(80,569,"Clear span 8.5 m      /      upper walk 3.2 m      /      plastered timber vault")
text(790,115,"II   •   Fitted brass rail and newel section",22)
for x in range(840,1190,52):
 box(x-6,176,12,174,oak)
 for y,r in [(198,8),(214,11),(229,8),(275,12),(305,6)]:
  dot(x,y,r,hi)
box(784,161,465,17,oak);box(784,159,465,5,hi)
for x in (804,1218):
 box(x-14,158,28,199,oak); box(x-7,169,14,169,dark);box(x-21,147,42,11,hi);dot(x,133,17,oak);dot(x-5,128,6,hi)
for y,h,c in [(347,19,hi),(361,57,oak),(413,9,hi),(423,8,ink)]:box(779,y,475,h,c)
box(794,373,441,30,ink);box(802,378,425,20,oak);line((802,401,1227,401),brass,2)
for x in (1280,1305,1330):
 box(x,345,18,87,oak);line((x+3,347,x+3,430),hi,2)
text(786,455,"Turned spindles   /   recessed panels and continuous bead")
text(790,510,"III   •   Club seating and pendant",22)
for x in (830,1050):
 box(x,729,14,30,ink)
box(815,578,264,138,C('73392e'),33)
for i in range(4):
 for j in range(7):
  x=845+j*30+i%2*15;y=600+i*16;dot(x,y,4,ink);line((x-14,y-8,x,y,x+14,y-8),hi)
box(825,683,240,55,oak,12);box(839,658,210,50,red,22)
for x in (826,1064):
 box(x-20,633,40,95,red,20);dot(x,645,29,C('9f5538'));dot(x,645,21,oak)
 for i in range(12):dot(x+23*math.cos(i*math.pi/6),645+23*math.sin(i*math.pi/6),2,brass)
for x in (1230,):
 line((x,551,x,596),ink,4)
 for i in (-1,0,1): line((x,584,x+i*54,648),ink,2)
 d.ellipse((1171,622,1289,705),C('ffdf95'),ink)
 box(1164,640,132,13,brass,4)
 for i in range(-2,3):line((x+i*22,653,x+i*10,700),oak,2)
 box(x-7,701,14,12,brass,4);dot(x,718,8,oak)
for i,c in enumerate([dark,ink,oak,hi,brass,red,green,light]):
 box(82+i*78,655,68,68,c)
text(82,746,'Material swatches   /   dark inside joints, warm faces, brighter edges')
text(796,779,'Armchair   •   940 × 910 × 920 mm               Milk glass   •   520 mm')
line((50,820,1350,820),ink,2)
im.save('art/house/Joinery.png')

# Multiview studies for the remaining wings. The north elevations above plan thumbnails
# distinguish sightlines, circulation and material families while preserving foot scale.
im=Image.new('RGB',(1480,1010),C('e9d9ba')); d=ImageDraw.Draw(im)
text(42,25,"Folio House   /   The seven wings",33)
text(770,38,"North elevations   •   axis and passage studies   •   1 square floor bay = 1.3 m",15)
line((42,83,1438,83),ink,2)
for j in range(8):
 x=208+j%4*356;y=370+(j//4)*452
 if j==7:
  text(x-115,y-163,'The family resemblance',22)
  for i,(c,t) in enumerate([(oak,'Cased oak'),(light,'Milk glass'),(brass,'Cut brass'),(red,'Tiled limestone'),(green,'Green velvet')]):
   box(x-100,y-110+40*i,31,31,c)
   text(x-54,y-101+40*i,t)
  text(x-107,y+116,"Typical window opening")
  text(x-107,y+141,"2.1–3.3 m between stiles")
  continue
 def path(points,c=ink,w=2):line([(x+u,y-v) for u,v in points],c,w)
 def slab(u,v,b,h,c): box(x+u-b/2,y-v-h,b,h,c)
 def arc(u,w,v,h,c=light):
  arch(x+u,y-v,w+4,h,ink);arch(x+u,y-v,w,h,c)
  for t in (-w*.5,0,w*.5):path([(u+t,v),(u+t,v+h)],ink,1)
  path([(u-w,h+v),(u+w,v+h)],ink,1)
 text(x-145,y-258,['I    /    Fireside','II    /    Conservatory','III    /    Salon','IV    /    Archives','V    /    Observation walk','VI    /    Safe room','VII    /    Long library'][j],23)
 col=[oak,green,red,C('926950'),C('313e57'),C('414347'),C('984838')][j]
 if j==0:
  slab(0,0,290,161,oak)
  for u in (-88,88):arc(u,31,35,78)
  slab(0,0,93,62,hi);slab(0,0,55,40,dark);slab(0,60,101,8,ink)
  for u in range(-18,20,7):dot(x+u,y-11,7,red)
  for u in (-1,1):path([(u*146,153),(0,227)],ink,11)
  for u in (-1,1):path([(u*145,128),(u*65,185)],ink,6)
  path([(-139,146),(139,146)],ink,8)
 elif j==1:
  slab(0,0,290,111,light)
  for i in range(11):
   u=i*29-145;path([(u,0),(u,111),(u*.43,160)],green,4)
  slab(0,151,124,12,green);path([(-145,111),(145,111)],green,7)
  for i in range(15):
   u=128-i*18;path([(u,102),(u,62)],ink,2)
   box(x+u-8,y-73,14,39,[red,brass,green,oak][i%4],6)
  slab(0,19,110,5,ink);slab(0,30,120,4,ink)
 elif j==2:
  slab(0,0,290,107,red)
  for u in (-94,-47,0,47,94):arc(u,17,29,49)
  for i in range(4):
   slab(0,107+i*8,316-i*34,7,oak)
  for u in (-93,93):slab(u,0,20,123,green)
  path([(0,135),(0,79)],ink,4)
  dot(x,y-67,15,brass)
  slab(0,0,21,26,ink);slab(0,26,152,10,green)
 elif j==3:
  slab(0,0,285,123,C('b78464'))
  for u in [-91,0,91]:
   arc(u,39,0,52,hi);arc(u,21,36,23)
  for u in range(-136,140,91):
   slab(u,0,15,62,oak);slab(u,55,23,9,brass)
 elif j==4:
  slab(0,0,270,137,oak)
  arc(0,113,35,59,C('455974'))
  for u in range(-100,101,25):
   path([(u,38),(u,95+math.sqrt(113**2-u*u))],brass,2)
  path([(-145,66),(145,66)],ink,10)
  path([(2,0),(2,45),(-30,104)],ink,6)
  path([(-22,93),(44,124)],brass,9)
 elif j==5:
  slab(0,0,290,135,C('4c514b'))
  for u in [-101,-65,65,101]:
   for i in range(6):slab(u,12+18*i,34,16,brass)
  for rr,c in [(54,ink),(50,brass),(44,C('53584d')),(16,brass)]:dot(x,y-61,rr,c)
  for i in range(8):
   a=i*math.pi/4;path([(0,61),(38*math.sin(a),61+38*math.cos(a))],brass,3)
 else:
  arc(0,121,18,78,light)
  for u in (-99,99):arc(u,21,77,78);slab(u,0,24,96,oak)
  for rr,c in [(60,oak),(54,brass),(51,light),(20,brass),(15,light)]:dot(x,y-149,rr,c)
  for i in range(14):
   a=i*math.pi/7;path([(0,149),(53*math.cos(a),149+53*math.sin(a))],ink,3)
  path([(-145,50),(145,50)],ink,10)
  for u in (-135,135):slab(u,0,22,174,ink)
 path([(-154,0),(151,0)],ink,4)
 # plan inset
 box(x-49,y+15,98,145,light)
 for i in range(8):box(x-48,y+39+10*i,7,10,oak)
 for i in range(4):box(x+40,y+31+10*i,7,10,oak)
 for i in range(5):box(x-19,y+56+12*i,35,10,C('d4b899'))
 if j in [0,4,6]:
  for i in range(17):box(x+27,y+55+i*2,13,2,col)
  if j==4:path([(-40,-48),(41,-48)],col,12)
  else:path([(-40,-144),(41,-144)],col,12)
 if j==1:box(x+22,y+29,24,99,col)
 if j==2:dot(x,y+33,15,col);dot(x+33,y+100,12,col)
 if j==3:
  for xx in (-30,29):
   for yy in (44,88,124):box(x+xx,y+yy,13,6,col)
 if j==5:
  for yy in [48,121]:
   path([(-39,-yy),(-29,-yy)],col,6);path([(39,-yy),(29,-yy)],col,6)
 text(x+66,y+77,['Hammerbeam','Glazed hip','Octagon','Cloister','Lantern','Iron grille','Rose light'][j])
 text(x-149,y+81,'North')
 line((x-75,y+96,x-75,y+18,x-80,y+25),ink,2)
 line((x-75,y+18,x-70,y+25),ink,2)
im.save('art/house/Wings.png')



