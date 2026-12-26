"""Nell's six pairs. Run python tools/needles_build.py from the source root.
The tiny turned shafts use metres, upward from point to cap along local Y.
Run tools/needles_pack.gd in Godot afterwards. No third-party art or type files."""
from pathlib import Path
import sys, math
sys.dont_write_bytecode=True
from functools import lru_cache
from math import pi,sin,cos,tau,sqrt
import house_bake as h
import baskets_bake as b
from house_bake import at,box,skin,lathe,pole,ball,quad,tint,rod,beam,norm,add,rgb,X,Y,Z,np,r
from PIL import Image,ImageDraw,ImageFont
b.out=Path('tools')
# material, shaft colour, enamel, diameter in mm, total length in m
TYPES=[
 ('Steel','d3e0dc','a52439',3,.25),
 ('Bamboo','e3af64','197759',3.5,.26),
 ('Rosewood','b7633f','5d306c',4,.27),
 ('Copper','e3a066','235d94',5,.28),
 ('Birch','efc682','ab621c',6,.30),
 ('Ebony','493027','2a7b80',8,.315)]
BRASS='d6a452'
SUN='f8d584'
DARK='65341c'
CREAM='f4dbaf'
WINE='883341'
GREEN='2a5145'
EDGE='862f1d'

@lru_cache(48)
def font(sz,style=''):
 return ImageFont.truetype('georgia'+style+'.ttf',sz)

def leaf(d,o,angle,length,w,c):
 x,y=o
 f=np.array([cos(angle),sin(angle)])
 s=np.array([-f[1],f[0]])
 pts=[tuple(o+u*length*f+v*w*s) for u,v in [(0,0),(.12,.44),(.45,.62),(.72,.43),(1,0),(.74,-.36),(.46,-.47),(.12,-.23)]]
 d.polygon(pts,c)

def fern(d,p,a,L,c):
 f=np.array([cos(a),sin(a)])
 s=np.array([-f[1],f[0]])
 def stem(t):return np.array(p)+f*t*L+s*sin(pi*t)*L*.042
 d.line([tuple(stem(i/20)) for i in range(21)],c,width=max(1,int(.021*L)),joint='curve')
 for j in range(10):
  t=.094+j*.084
  for sign in (-1,1):leaf(d,stem(t),a+sign*(1.18-.54*t),L*(.115+.13*sin(pi*t)-.05*t),L*.061,c)
 leaf(d,stem(.842),a,L*.16,L*.05,c)

def star(d,o,r,c):
 d.polygon([(o[0]+r*(.34 if i%2 else 1)*cos(pi*i/8),o[1]+r*(.34 if i%2 else 1)*sin(pi*i/8)) for i in range(16)],c)

def cloth():
 # Small unbleached hopsack with fine warp and weft shadows.
 n=384
 rng=np.random.default_rng(28341)
 y,x=np.indices((n,n))
 u=np.sin(tau*(x+rng.normal(0,.062,(n,n)))/6)
 v=np.sin(tau*(y+rng.normal(0,.062,(n,n)))/6)
 a=(1+np.cos(tau*x/12)*np.cos(tau*y/12))*.5
 thread=a*u+(1-a)*v
 cotton=(.89+.109*thread+.037*np.cos(tau*x/6)+rng.normal(0,.019,(n,n)))
 Image.fromarray(np.uint8(np.clip(cotton*253,0,255))).convert("RGB").save('tools/needles_linen.png')

def printwork():
 # The same printed borders distinguish the maker's stamp from the pocket label.
 warm='#f3dfb0'; jade='#21483a'; dark='#31221c'
 labels=Image.new('RGB',(1536,1024),jade)
 proofs=Image.new('RGB',(1200,810),'#182e28')
 p=ImageDraw.Draw(proofs)
 p.text((49,17),"The Dye Loft     /     Nell’s six pairs",font=font(38),fill=warm)
 p.line((50,84,1150,84),'#d5a75f',2)
 d=ImageDraw.Draw(labels)
 for i,(material,c,gem,gauge,m) in enumerate(TYPES):
  x,y=128+i*256,128
  d.rounded_rectangle((x-126,y-126,x+126,y+126),19,fill=warm,outline='#b48951',width=6)
  d.rounded_rectangle((x-114,y-114,x+114,y+114),14,outline='#805330',width=3)
  d.text((x,y-47),str(gauge),font=font(89 if i!=1 else 71,'b'),fill=dark,anchor='mm')
  d.line((x-86,y+15,x+86,y+15),'#9d6235',3)
  d.text((x,y+59),material,font=font(36),fill=jade,anchor='mm')
  for q in (-1,1):
   star(d,(x+q*83,y-28),15,'#'+gem)
  y=384
  d.rectangle((x-128,y-128,x+127,y+127),'#'+gem)
  d.ellipse((x-115,y-115,x+115,y+115),outline='#efc379',width=9)
  d.ellipse((x-99,y-99,x+99,y+99),outline=warm,width=2)
  d.text((x,y-6),str(gauge),anchor='mm',font=font(96 if i!=1 else 76,'b'),fill='#ffeec8')
  star(d,(x,y+69),16,'#fac977')
  y=640
  d.rectangle((x-128,y-128,x+127,y+127),'#'+gem)
  d.ellipse((x-114,y-114,x+114,y+114),outline='#ebc37e',width=5)
  fern(d,(x-62,y+67),-.846,187,warm)
  a=148+i*181
  p.text((a,118),material,fill=warm,font=font(25,'i'),anchor='mm')
  p.text((a,153),'%g mm'%gauge,fill='#c69c69',font=font(22),anchor='mm')
  proofs.paste(labels.crop((x-128,256,x+128,512)).resize((88,88)),(a-44,188))
  p.line((a,279,a,492),'#'+c,int(gauge*2))
  p.line((a,277,a,328),'#d7a158',20)
  p.line((a,288,a,305),'#'+gem,22)
  p.polygon([(a-gauge,492),(a+gauge,492),(a,520)],'#'+c)
  proofs.paste(labels.crop((x-128,0,x+128,256)).resize((122,106)),(a-61,555))
  p.text((a,693),'%g cm'%(m*100),fill=warm,font=font(20),anchor='mm')
 d.rectangle((0,768,1535,1023),jade)
 for i in [9,19]:
  d.rounded_rectangle((i,768+i,1535-i,1023-i),21,outline='#d2995b',width=5 if i==9 else 2)
 for q in [-1,1]:
  x=768+q*618
  fern(d,(x-92,955),-.56,213,warm)
 d.text((768,884),"Nell’s needle roll",font=font(123,'i'),anchor='mm',fill='#ffebbc')
 proofs.paste(labels.crop((0,768,1536,1024)).resize((474,78)),(363,721))
 proofs.save('tools/needles_study.png')
 labels.save('tools/needles_print.png')
 cloth()

def badge(idx,row,rad):
 # Enamel face of a circular maker's stop. Normal +Z.
 a=np.linspace(0,tau,41)
 v=np.stack([rad*np.cos(a),rad*np.sin(a),np.zeros_like(a)],-1)
 uv=np.stack([(idx+.5+.488*np.cos(a))/6,(row+.5-.488*np.sin(a))/4],-1)
 verts=np.vstack([np.zeros((1,3)),v])
 add('print',verts,Z,np.vstack([[(idx+.5)/6,(row+.5)/4],uv]),[(0,j+2,j+1) for j in range(40)],'ffffff')

def tool(i):
 material,c,gem,gauge,L=TYPES[i]
 d=gauge*.0005
 # Hand-polished point, gradual taper and a long parallel gauge.
 mat='alloy' if i in (0,3) else 'timber'
 with at((0,-L/2,0)):
  lathe((0,0,0),[(.00001,0),(.00026,.00008),(.00046,.00034),
    (d*.55,.00564),(d*.89,.0128),(d,.0158),(d,L-.041),(d,L-.032)],c,mat,28)
  # Wound brass and enamel gauge bands on the butt.
  for n in range(2+(i%2)):pole((0,L-.049-n*.0017,0),.00074,d+.000055,BRASS,'gold',28)
  lathe((0,L-.0435,0),[(d,0),(d+.00039,.00042),(d+.00041,.002),(d+.00021,.0021),
    (d+.00019,.005),(d+.00054,.0053),(d+.00067,.009),(.0041,.0106),(.0047,.0108),(.0047,.0112),(.00422,.0126),(.00377,.015),(.00394,.016)],BRASS,'gold',36)
  pole((0,L-.03997,0),.00267,d+.00029,gem,'enamel',28)
  for dy in [.0064,.0082]:
   pole((0,L-.0435+dy,0),.00049,d+.00069,SUN,'gold',28)
  # Six turned profiles inspired by seed pods, bobbins and acorns.
  P=[
   [(.0044,0),(.0053,.0015),(.0058,.0028),(.0048,.0051),(.004,.0065),(.004,.0087)],
   [(.0043,0),(.0046,.002),(.0055,.003),(.0057,.006),(.0052,.007),(.0044,.009)],
   [(.0046,0),(.0058,.002),(.0054,.003),(.0043,.005),(.0042,.006),(.0059,.009)],
   [(.0046,0),(.0056,.0007),(.0056,.0034),(.0039,.005),(.0045,.007),(.0054,.009)],
   [(.0044,0),(.0051,.0013),(.0061,.0042),(.0051,.007),(.0047,.009)],
   [(.005,0),(.0055,.002),(.0051,.003),(.0056,.006),(.00586,.0084),(.0047,.009)]][i]
  lathe((0,L-.028,0),P,gem,'enamel',32)
  pole((0,L-.028,0),.0008,max(d+.0011,.00486),SUN,'gold',28)
  pole((0,L-.0195,0),.0022,.00569,BRASS,'gold',28)
  # A pressed metal rim with contrasting enamel inset on both sides.
  with at((0,L-.0096,0),pi/2,X):
   for s in (-1,1):
    with at((0,0,0),pi if s<0 else 0,Z):
     lathe((0,0,0),[(.0087,0),(.0094,.00026),(.00945,.00074),(.00913,.00107),(.00909,.00235),
      (.00936,.00254),(.00926,.00302),(.00897,.00346),(.0084,.00351),(.00822,.00332),(.00812,.00321),(.0001,.00321)],BRASS,'gold',48)
  for s in (-1,1):
   with at((0,L-.0096,.00325*s),0 if s==1 else pi):
    badge(i,1 if s==1 else 2,.00829)

def running(a,z,u,v):
 # Dashes of flax, attached to a curved seam.
 d=np.linalg.norm(v-u)
 for j in np.arange(.0015,d-.002,.0048):
  p=u+(v-u)*(j/d)
  q=u+(v-u)*((j+.0029)/d)
  beam((p[0],p[1],z),(q[0],q[1],z),.0006,.0004,a,'cord')

def print_rect(x,y,z,w,H,i,row):
 u0=(i+.006)/6 if row==0 else .007
 u1=(i+.994)/6 if row==0 else .993
 a=(row+.015)/4
 d=(row+.985)/4
 quad((x-w/2,y-H/2,z),(x+w/2,y-H/2,z),(x+w/2,y+H/2,z),(x-w/2,y+H/2,z),'ffffff','print',
  uv=[(u0,d),(u1,d),(u1,a),(u0,a)])

def eyelet(p,rad,inner):
 with at(p,pi/2,X):
  pole((0,-.001,0),.002,rad*.873,inner,'cord',20)
  lathe((0,0,0),[(rad,-.002),(rad,.001),(.95*rad,.0018),(.87*rad,.0021),(.69*rad,.0019),(.61*rad,.001),(.6*rad,-.0021)],BRASS,'gold',24)

def roll():
 # Flexible waxed duck edged with calf. Bottom register is Y 0.
 box((0,.200,0),(.564,.398,.010),GREEN,'linen',.004)
 for side in [-1,1]:
  pole((side*.278,.199,0),.397,.0112,'884b30','hide',28)
  pole((side*.271,.199,.0084),.397,.0034,EDGE,'hide',18)
  for y in [.012,.37]:
   pole((side*.278,y,0),.018,.01156,BRASS,'gold',28)
   for d in [-.008,.008]:pole((side*.278,y+d,0),.0013,.01178,SUN,'gold',28)
   eyelet((side*.278,y,.0118),.00491,DARK)
  running(CREAM,.006,np.array([side*.261,.02]),np.array([side*.261,.389]))
 for height in [.007,.392]:
  box((0,height,.0051),(.548,.014,.005),'995231','hide',.0017)
  running(CREAM,.0082,np.array([-.262,height]),np.array([.262,height]))
 # Chestnut panel and embroidered name.
 box((0,.355,.006),(.391,.059,.003),DARK,'hide',.001)
 print_rect(0,.355,.00785,.384,.057,0,3)
 for s in (-1,1):
  with at((s*.221,.359,.008)):
   badge(1,2,.0275)
 # Each double pocket billows slightly between topstitched pleats.
 for i,(_,_,gem,dia,_) in enumerate(TYPES):
  x=(i-2.5)*.086
  u,t=np.meshgrid(np.linspace(-1,1,31),np.linspace(0,1,24))
  cuff=(1-np.abs(u)**4)**.68
  wrinkled=.0011*np.sin(11*u+3*t+1.73*i)+.00043*np.cos(29.7*u+1.95*t)
  bulge=.006+.017*cuff*(.797+.196*np.sin(2.22*t))+.00157*np.cos(2*tau*u)*cuff+wrinkled*(.4+.61*np.abs(u))
  v=np.stack([x+.0429*u,.012+t*(.135+.01*u**2),bulge],-1)
  skin(v,'c38b4c' if i%2==0 else 'd39c60','linen',(.955,1.673))
  # Bound seam at the mouth, complemented by the cap colour.
  b.pipe(v[-1,:,:],.0035,gem,'hide',10)
  b.pipe(v[-1,:,:]-(0,.0064,0),.0013,CREAM,'cord',8)
  for side in [-1,1]:
   u=x+side*.039
   running('f1c57a',.017,np.array([u,.014]),np.array([u,.144]))
   for k in (.063,.101):eyelet((x+.029*side,k,.023),.0032,EDGE)
  # Replaceable linen labels in brass clips, two socket witnesses below.
  box((x,.083,.024),(.059,.051,.006),BRASS,'gold',.0019)
  print_rect(x,.083,.0273,.055,.047,i,0)
  for side in [-1,1]:
   eyelet((x+side*.014,.034,.021),.00652,'462318')
  # A hand-sewn tape holds the pair against the backing.
  u,t=np.meshgrid(np.linspace(-1,1,27),np.linspace(0,1,5))
  z=.006+.0133*(1-abs(u)**3)**.55+.00044*np.sin(3*tau*u)
  v=np.stack([x+.0429*u,.189+.016*t+.0022*u*u,z],-1)
  skin(v,'90502d','hide',(.214,.123))
  b.pipe(v[0,:,:]+(0,.002,0),.00053,BRASS,'cord',6)
  b.pipe(v[-1,:,:]-(0,.002,0),.00053,BRASS,'cord',6)
  eyelet((x-.042,.199,.0075),.0037,DARK)
 for x in [-.278,.278]:
  for d in (-1,1):
   pts=[(x+d*.013*sin(q*pi*2),.261+.014*cos(2*q*pi),.011+.039*sin(q*pi)) for q in np.linspace(0,1,31)]
   b.pipe(pts,.00241,WINE,'hide',9,guide=X,d=.0041)
  ball((x,.262,.031),.0058,WINE,'hide',12)
 # Hinged stained oak easel. Its feet sit squarely on the desk.
 with at((0,0,0),.49,X):
  for s in [-1,1]:
   x=.182*s
   box((x,.006,-.096),(.031,.012,.251),DARK,'timber',.003)
   beam((x,.009,-.008),(x,.293,-.168),.02,.017,'b57b4b','timber',.002)
   beam((x,.012,-.212),(x,.29,-.169),.018,.017,'92522e','timber',.001)
   rod((x-s*.019,.282,-.169),(x+s*.019,.282,-.169),.0064,BRASS,'gold')
  box((0,.007,.019),(.529,.014,.022),'a06438','timber',.002)
  box((0,.016,.027),(.53,.006,.003),SUN,'gold')
  box((0,.273,-.17),(.452,.027,.015),DARK,'timber',.002)

if __name__=='__main__':
 printwork()
 for i in range(6):
  h.setup(i)
  tool(i)
  b.save('needles_%d'%i)
 h.setup(75)
 roll()
 b.save('needles_roll')


