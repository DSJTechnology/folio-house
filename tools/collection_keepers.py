"""Original shelf studies and engraving masks. No downloaded source or font embedding."""
from collection_print import *
gilt='#bf8737'
edge='#efd591'
brass='#825321'
ink='#34201b'
dark='#233433'
navy='#184752'
rust='#963f2e'
cream='#edd49d'
leaf='#476347'
blue='#53837a'
def map_draft():
 m=Image.new('L',(2048,1024))
 d=ImageDraw.Draw(m)
 rng=random.Random(140)
 # Illustrated atlas projection for a 13 cm diameter desktop globe.
 coast=[
 [(-166,66),(-163,57),(-150,61),(-138,57),(-124,49),(-124,39),(-117,30),(-108,22),(-102,18),(-89,15),(-84,9),(-76,8),(-84,17),(-87,21),(-95,19),(-97,26),(-89,30),(-81,25),(-82,32),(-73,42),(-62,45),(-53,51),(-62,54),(-67,61),(-76,64),(-80,54),(-92,57),(-93,65),(-104,70),(-133,68),(-154,71),(-169,68)],
 [(-80,8),(-66,11),(-48,4),(-43,0),(-34,-8),(-39,-17),(-43,-24),(-52,-31),(-57,-38),(-63,-42),(-65,-50),(-70,-54),(-75,-52),(-73,-43),(-70,-34),(-70,-19),(-82,-7)],
 [(-16,33),(-7,36),(10,37),(22,32),(32,31),(43,10),(52,11),(42,0),(39,-12),(32,-24),(20,-35),(13,-32),(11,-15),(7,-3),(10,4),(-3,5),(-14,11),(-18,21)],
 [(-8,36),(-8,43),(-2,46),(-6,49),(8,53),(11,55),(5,57),(11,61),(19,70),(37,66),(34,58),(56,65),(80,72),(111,73),(121,70),(143,71),(166,67),(176,63),(163,54),(161,60),(143,56),(139,45),(130,43),(127,33),(120,38),(120,24),(109,16),(105,5),(97,12),(94,23),(87,21),(76,8),(71,21),(62,25),(56,27),(51,20),(46,15),(39,20),(34,31),(24,39),(14,45),(18,39),(7,44),(1,38)],
 [(113,-21),(124,-15),(138,-17),(142,-10),(151,-24),(153,-31),(145,-39),(134,-33),(117,-35)],
 [(-7,50),(-4,58),(0,57),(1,52)],
 [(-59,82),(-64,75),(-51,66),(-46,61),(-30,69),(-18,76),(-22,83)],
 [(48,-13),(44,-24),(48,-24),(51,-15)],[(137,31),(146,45),(142,34)],
 [(99,5),(108,1),(118,-4),(131,-3),(138,-6),(115,-8),(105,-6)],
 [(169,-45),(177,-38),(174,-44),(167,-48)],
 [(-82,75),(-68,76),(-64,69),(-83,70)], [(-107,77),(-99,70),(-92,72),(-95,79)]]
 for poly in coast:
  p=[]
  for j,(u,v) in enumerate(poly):
   w,t=poly[j-1]
   n=max(2,int(2*max(abs(u-w),abs(v-t))))
   for q in range(n):
    lon=w+(u-w)*q/n+rng.uniform(-.65,.65)
    lat=t+(v-t)*q/n+rng.uniform(-.5,.5)
    p.append(((lon+180)*2048/360,(90-lat)*1024/180))
  d.polygon(p,143)
  d.line(p,245,width=3)
  for i in range(0,len(p),6):
   x,y=p[i];d.line((x,y,x+4,y+12),222,width=2)
 for x in range(2048):
  y=950+int(sin(x*.029)*22.+rng.random()*13.)
  d.line((x,y,x,1024),157)
 for i in range(3000):
  x=rng.randrange(2048);y=rng.randrange(1024)
  if m.getpixel((x,y))>100:d.line((x-4,y+6,x,y,x+4,y+6),119,1)
 m.resize((1024,512),Image.Resampling.LANCZOS).save(res/'nautical.png')
 return m

def frameprints():
 sheet=Image.new('RGB',(2048,1280))
 for n in range(8):
  tile=Image.new('RGB',(512,640),'#e9d6a9')
  d=ImageDraw.Draw(tile)
  for inset in [12,18,30]:d.rectangle([inset,inset,511-inset,639-inset],outline=brass,width=2)
  d.text((256,73),'PLATE  '+['I','II','III','IV','V','VI','VII','VIII'][n],anchor='mm',font=font(26),fill=brass)
  d.line((80,105,432,105),brass,2)
  d.line((80,535,432,535),brass,2)
  title=['At the Cape','The conservatory','Summer flax','Table studies','West stairs','Transit of Venus','The arboretum','Woodland moths'][n]
  d.text((256,564),title,anchor='mm',font=font(34,'i'),fill=ink)
  paper=['#314952','#434637','#7a3335','#633f30','#88462b','#28383f','#b87941','#375647'][n]
  d.ellipse((58,121,454,517),paper)
  for e in [0,6,14]: d.ellipse((58+e,121+e,454-e,517-e),outline=edge,width=2)
  d.rectangle((250,106,262,113),brass)
  mask=relief([3,8,0,15,13,6,4,11][n]).resize((338,338),Image.Resampling.LANCZOS)
  tile.paste('#f8dfa7',(87,149,425,487),mask)
  sheet.paste(tile,((n%4)*512,(n//4)*640))
 sheet.save(res/'keepsake_prints.png')
 return sheet

def study():
 plate=Image.new('RGB',(1960,1010),'#ede4cc')
 d=ImageDraw.Draw(plate)
 def t(x,y,title,size=22,style='',c=ink): d.text((x,y),title,font=font(size,style),fill=c,anchor='lm')
 def box(x,y,w,h,c): d.rectangle((x,y,x+w,y+h),c)
 def disk(x,y,r,c,ed=brass):d.ellipse((x-r,y-r,x+r,y+r),c,ed,3)
 def bar(x,y,u,v,c=gilt,w=7):d.line((x,y,u,v),c,w)
 def base(x,y,s=1):
  box(x-66*s,y-9,132*s,9,ink)
  box(x-57*s,y-14,114*s,6,gilt)
  box(x-45*s,y-22,90*s,9,brass)
  d.polygon([(x-44*s,y-22),(x-12*s,y-42),(x+12*s,y-42),(x+44*s,y-22)],fill=dark)
  box(x-16*s,y-52,32*s,10,gilt)
  box(x-7*s,y-77,14*s,25,brass)
 def leafshape(x,y,u,v,w,c):
  a=atan2(v-y,u-x)
  d.polygon([(x,y),((x+u)*.5-w*sin(a),(y+v)*.5+w*cos(a)),(u,v),((x+u)*.5+w*sin(a),(y+v)*.5-w*cos(a))],fill=c)
  bar(x,y,u,v,edge,1)
 d.rectangle((28,24,1932,984),outline=brass,width=2)
 t(64,72,'Objects in the margins',41,'i',dark)
 t(1334,73,'S H E L F   T R E A S U R E S      /      P L A T E   I I',19,'',brass)
 bar(62,112,1898,112,brass,2)
 for h in (434,868):bar(64,h,1890,h,brass,2)
 for j,x in enumerate([200,548,893,1243,1593]):
  y=434
  title=['Bookend  •  cast brass','Atlas  •  212 mm','Inkwell  •  242 mm','Sewing  •  183 mm','King & pawn  •  148 mm'][j]
  t(x-130,y+36,title,20,'i',rust)
  if j==0:
   for delta in (-83,32):
    u=x+delta
    box(u,y-168,13,161,dark);box(u,y-160,5,144,gilt)
    box(u-4,y-10,95,10,ink);box(u-1,y-13,90,5,gilt)
    for i in range(63):disk(u+12+int(59*(i/62)**2),y-138+2*i,4,gilt)
    for i in range(3):disk(u+25+i*11,y-41-i*7,18-i*4,ink,gilt)
    disk(u+5,y-173,11,gilt)
   d.polygon([(x+29,263),(x+102,213),(x+114,213),(x+44,263)],gilt)
   d.polygon([(x+44,263),(x+114,213),(x+114,361),(x+44,416)],brass)
  if j==1:
   base(x,y)
   disk(x,y-152,87,None,gilt);disk(x,y-152,72,navy)
   mask=map_draft().crop((744,167,1412,834)).resize((117,117))
   plate.paste(edge,(x-59,y-211,x+58,y-94),mask)
   bar(x-40,y-64,x+40,y-240,edge,4)
   d.ellipse((x-92,y-166,x+92,y-138),None,gilt,5)
  if j==2:
   box(x-83,y-12,170,12,gilt)
   d.rounded_rectangle((x-50,y-72,x+52,y-12),21,fill=navy)
   box(x-23,y-84,46,16,gilt)
   bar(x,y-82,x+91,y-260,brass,3)
   for i in range(32):
    u=x+27+i*2;v=y-137-i*4
    for side in [-1,1]:bar(u,v,u+int(35*sin(i*.1))*side,v-25+11*side,leaf,3)
  if j==3:
   box(x-66,y-11,132,11,dark)
   box(x-66,y-150,132,11,dark)
   for k in range(30):bar(x-49,y-15-k*4,x+49,y-17-k*4,rust if k%3 else gilt,4)
   for h in (-32,42):
    bar(x+h*.1,y-144,x+h,y-210);disk(x+h,y-210,8,navy)
  if j==4:
   bar(x-97,y-10,x+96,y-10,ink,20)
   base(x-24,y-18)
   box(x-38,y-125,28,48,cream)
   box(x-48,y-126,48,9,gilt)
   disk(x-24,y-144,19,cream)
   bar(x-24,y-161,x-24,y-194);bar(x-36,y-180,x-12,y-180)
   base(x+56,y-18,.46);disk(x+56,y-98,19,dark)
 for j,x in enumerate([200,548,893,1243,1593]):
  y=868
  t(x-130,y+35,['Minute glass  •  200 mm','Armillary  •  211 mm','Cloisonné  •  177 mm','Specimen  •  239 mm','Print frame  •  161 mm'][j],20,'i',rust)
  if j==0:
   for h in [0,-201]: box(x-76,y+h-18,152,18,dark);box(x-78,y+h-16,156,4,gilt)
   for u in (-64,64):bar(x+u,y-18,x+u,y-201,gilt,8)
   for q in (-1,1):
    d.polygon([(x,y-110),(x-45,y-110+q*84),(x+45,y-110+q*84)],cream,brass,4)
   d.polygon([(x,y-74),(x-43,y-27),(x+43,y-27)],gilt)
  if j==1:
   base(x,y)
   disk(x,y-151,90,None,gilt)
   for w,h in [(76,82),(49,84),(86,30),(82,48)]:d.ellipse((x-w,y-151-h,x+w,y-151+h),None,gilt,5)
   bar(x-83,y-97,x+83,y-206,brass,5)
   disk(x,y-151,23,navy);disk(x+65,y-182,10,rust)
  if j==2:
   base(x,y,.81)
   for q in (-1,1):disk(x+64*q,y-130,33,None,gilt)
   disk(x,y-104,67,navy);box(x-39,y-191,78,57,navy);box(x-48,y-202,96,12,gilt)
   for i in range(11):leafshape(x-50+i*10,y-78,x-44+i*10,y-122,4,gilt)
  if j==3:
   for i in range(14):
    a=pi*i/13
    u=x+int(116*cos(a));v=y-126-int(133*sin(a))
    bar(x,y-92,u,v,leaf,2)
    leafshape((x+u)*.5,(y-92+v)*.5,u,v,13,blue if i%3 else leaf)
   d.polygon([(x-60,y-102),(x+60,y-102),(x+40,y),(x-40,y)],rust)
   box(x-69,y-122,138,24,gilt)
  if j==4:
   for i in (0,1):
    u=x-107+i*146
    v=y-214+i*41
    box(u,v,142,181,dark);box(u+5,v+8,132,165,gilt)
    plate.paste(frameprints().crop((i*512,0,(i+1)*512,640)).resize((116,145)),(u+12,v+16))
 t(67,953,'Single matched set per room.  Turned profiles, recessed feet & cast mounts.  Support is 78 mm wide, 151 mm high and 142 mm deep.',20,'',dark)
 plate.save(root/'art'/'collection_keepers.png')
if __name__=='__main__':study()
