"""Folio House · The Link Gallery. Original joinery, hardware, floor and colours.

From the project root use python tools/passage_bake.py, then the Godot command
in passage_pack.gd. Reuses oak grain, carpet, glazing and the lathe/woodwork
procedures in house_bake.py. All dimensions in metres, Y up, north is -Z.
"""
import sys
sys.dont_write_bytecode=True
from contextlib import chdir
from tempfile import TemporaryDirectory
import house_bake as h
from house_bake import *
from house_wings import halo

jade='30584e'
pine='173736'
suede='a66a42'
ivory='f1d7a1'
sienna='7a3724'
mahogany='5e3324'
umber='38231c'
warm='ac784b'
reed='bf8b56'
# Pair of small engraved chapter marks on each door.
chapters=(3,7,8,15,13,6,14,0)
lacquer=('234252','6d3134','476245','603437','3e464f','273b58','534237','154737')
centers=[5.1,1.7,-1.7,-5.1]

def brass_disk(p,rad,thick,c,finish='metal',n=32):
 # Low-cost cylindrical trim. Two flat faces and a separate vertical strip.
 with at(p,pi/2,X):
  theta=np.linspace(0,tau,n+1)
  p=np.stack((np.cos(theta)*rad,np.zeros_like(theta),-np.sin(theta)*rad),axis=-1)
  wall=np.stack((p-Y*(thick*.5),p+Y*(thick*.5)))
  uv=np.stack((p[:,0],p[:,2]),axis=-1)
  skin(wall,c,finish,normal=np.broadcast_to(p/rad,wall.shape))
  cap=np.vstack((np.zeros((1,3)),p))
  tex=np.vstack((np.zeros((1,2)),uv))
  tris=np.array([(0,i+2,i+1) for i in range(n)])
  for s in (-1,1):add(finish,cap+Y*s*(thick*.5),Y*s,tex,tris if s==1 else tris[:,::-1],c)

def scallop(x,y,z,rad,n=10):
 # A carved sunburst, built from shallow curved lancets.
 with at((x,y,z)):
  brass_disk((0,0,0),rad,.016,wood,'wood')
  arch((0,0,.013),rad,.009,.012,brass,'metal',stop=tau)
  for i in range(n):
   with at((0,0,.011),i*tau/n,Z):
    ball((0,rad*.52,0),rad*.15,edge,'wood',8,(.89,2.57,1))
  brass_disk((0,0,.033),rad*.225,.015,brass)
  ball((0,0,.044),rad*.115,gilt,'metal',10)

def engraving(x,y,z,side,design):
 u=(design%4+.012)*.25
 v=(design//4+.012)*.25
 d=.244
 l=side/2
 quad((x-l,y-l,z),(x+l,y-l,z),(x+l,y+l,z),(x-l,y+l,z),gilt,'stamp',uv=[(u,v+d),(u+d,v+d),(u+d,v),(u,v)])

def quadrant(x,y,z,s,t,b=.056):
 with at((x,y,z)):
  beam((0,t*b,0),(s*b,0,0),.009,.006,brass,'metal')
  brass_disk((s*b*.27,t*b*.27,0),.006,.008,gilt,n=10)

def door_pull(s):
 # Turned brass drop handle, keyhole escutcheon and upper & lower rosettes.
 x=s*.062
 box((x,1.061,.13),(.083,.372,.019),brass,'metal',.007)
 frame((x,1.061,.141),.077,.35,ebony,'metal',.004,.003)
 for y in (.881,1.242):
  brass_disk((x,y,.135),.045,.018,brass)
  brass_disk((x,y,.145),.028,.008,black)
  brass_disk((x,y,.152),.017,.008,gilt)
 for y in (.985,1.17):
  brass_disk((x,y,.147),.042,.014,wood)
  brass_disk((x,y,.154),.031,.011,gilt)
  rod((x,y,.15),(x,y,.205),.015,brass,'metal')
  ball((x,y,.211),.026,gilt,'metal',12)
 lathe((x,.985,.212),[(.018,0),(.02,.029),(.014,.036),(.013,.045),(.018,.091),(.014,.136),(.014,.147),(.02,.153),(.018,.185)],brass,'metal',20)
 for y in (1.018,1.128):
  pole((x,y,.212),.009,.019,gilt,'metal')
 brass_disk((x,.824,.133),.028,.02,brass)
 brass_disk((x,.831,.144),.008,.004,umber,'matte')
 box((x,.815,.145),(.009,.023,.003),umber,'plain')
 for y in (.27,1.129,2.018):
  pole((s*.858,y,.116),.139,.0125,brass,'metal')
  for d in (-.071,.071):
   ball((s*.858,y+d,.116),.015,gilt,'metal',8)

def plate(x,y,z,w,d,field):
 # Layered cast brass signage. The key state is applied at runtime.
 box((x,y,z),(w+.042,d+.042,.036),mahogany,'wood',.009)
 box((x,y,z+.016),(w+.018,d+.018,.023),brass,'metal',.006)
 box((x,y,z+.029),(w,d,.012),field,'board',.004)
 frame((x,y,z+.036),w-.025,d-.026,gilt,'metal',.0037,.002)
 for s in [-1,1]:
  for t in [-1,1]:
   ball((x+s*(w*.5-.026),y+t*(d*.5-.026),z+.038),.0058,brass,'metal',8)

def fanlight(i):
 # Fan-shaped bevelled leaded transom, with coloured margin panes.
 a=np.linspace(0,pi,33)
 p=np.stack((np.cos(a)*.883,2.6+np.sin(a)*.718,np.full_like(a,.034)),axis=-1)
 inn=p.copy();inn[:,:2]=(0,2.6)
 skin(np.stack([p,inn]),pine,'board')
 for r0,d,c in [(.93,.159,mahogany),(.878,.031,oak),(.854,.009,gilt),(.997,.027,edge),(.804,.023,brass),(.748,.018,wood),(.257,.031,brass),(.228,.014,edge)]:
  arch((0,2.574,.12),r0,d,{.93:.116,.878:.145,.854:.183,.997:.175}.get(r0,.134),c,'metal' if c in [brass,gilt] else 'wood',h=r0*.788,n=48)
 for j in range(13):
  a=j*pi/12
  beam((.237*cos(a),2.574+.187*sin(a),.118),(.858*cos(a),2.574+.676*sin(a),.118),.015,.078,brass,'metal')
 for j in range(12):
  a=(j+.5)*pi/12
  u,v=cos(a),sin(a)*.788
  with at((.596*u,2.574+.596*v,.138),atan2(v,u),Z):
   p=[(-.212,0,.0),(0,-.047,0),(.137,0,0),(0,.047,0)]
   quad(*p,lacquer[i],'enamel')
   for k in range(4):beam(p[k],p[(k+1)%4],.011,.014,brass,'metal')
   brass_disk((.003,0,.006),.014,.008,gilt,n=10)
 scallop(0,2.584,.108,.154)
 for y,w,d,t,c in [(2.345,2.032,.193,.07,walnut),(2.506,2.191,.226,.099,mahogany),(2.565,2.245,.263,.042,oak),(2.591,2.269,.285,.012,edge)]:
  box((0,y,d*.5),(w,t,d),c,'wood',.004)
 plate(0,2.426,.244,1.851,.236,pine)

def roundel():
 # A railway-style, double-sided chapter number on a cantilevered sign.
 block=mahogany
 box((0,3.65,.051),(.142,.529,.103),wood,'wood',.009)
 for y in [3.47,3.87]:brass_disk((0,y,.115),.051,.057,brass)
 for p,q,r0 in [((0,3.47,.09),(0,3.47,1.048),.021),((0,3.886,.123),(0,3.47,.884),.015),((0,3.47,.116),(0,3.88,.116),.02)]:
  rod(p,q,r0,brass)
 ball((0,3.47,1.052),.041,brass,'metal',12)
 with at((0,3.14,.753),pi/2):
  for dx in [-.148,.148]:
   rod((dx,.156,0),(dx,.33,0),.009,brass)
   ball((dx,.311,0),.026,brass,'metal',10)
  brass_disk((0,0,0),.267,.063,block,'wood',48)
  brass_disk((0,0,0),.26,.086,brass,'metal',48)
  brass_disk((0,0,0),.239,.092,pine,'board',48)
  for s in (-1,1):
   arch((0,0,.047*s),.211,.006,.004,gilt,'metal',n=48,stop=tau)
   for k in (-1,1):
    brass_disk((0,.171*k,.047*s),.012,.007,gilt,n=12)
  ball((0,-.274,0),.026,brass,'metal',10)

def door(i):
 box((0,1.18,.012),(1.762,2.36,.049),umber)
 for s in [-1,1]:
  x=.427*s
  box((x,1.169,.065),(.844,2.321,.098),wood,'wood',.006)
  for y,d in [(.466,.636),(1.059,.36),(1.775,.956)]:
   panel(x,y,.112,.673,d,walnut)
   frame((x,y,.177),.49,d-.18,brass,'metal',.008,.008)
   box((x,y,.147),(.47,d-.196,.034),lacquer[i] if y>1.2 else oak,'wood',.009)
   if y>1.2:
    for b in [-1,1]:
     for t in [-1,1]:quadrant(x+.225*b,y+.366*t,.166,-b,-t)
   if y==1.059:
    scallop(x,y,.188,.06,8)
  box((x,.073,.12),(.752,.105,.014),brass,'metal',.003)
  for k in [-.346,0,.346]:
   for y in [.038,.105]:brass_disk((x+k,y,.13),.004,.008,gilt,n=8)
  door_pull(s)
  # Jamb, inset flutes, capitals.
  for xx,w,d,c in [(.944,.166,.202,wood),(.897,.021,.242,edge),(.867,.023,.189,oak),(.996,.025,.241,oak),(1.029,.025,.224,ebony)]:
   box((s*xx,1.174,d*.5),(w,2.348,d),c,'wood',.004)
  for xx in [.921,.946,.971]:
   pole((s*xx,1.261,.205),1.943,.009,oak,'wood',8)
  for y,d,w,c in [(.09,.18,.202,mahogany),(.202,.036,.223,oak),(.226,.012,.209,edge),(2.265,.057,.196,oak),(2.303,.024,.227,edge)]:
   box((s*.945,y,.121),(w,d,.257),c,'wood',.003)
 brass_disk((-.427,1.798,.171),.207,.016,brass,'metal',48)
 brass_disk((-.427,1.798,.18),.197,.012,lacquer[i],'matte',48)
 engraving(-.427,1.798,.188,.264 if i==3 else .315,chapters[i])
 for y in [1.512,2.08]:
  box((-.427,y,.169),(.352,.005,.005),gilt,'metal')
  with at((-.427,y,.173),pi/4,Z):box((0,0,0),(.022,.022,.006),gilt,'metal')
 plate(.427,1.747,.183,.541,.49,pine)
 box((.427,1.639,.221),(.39,.004,.003),brass,'metal')
 fanlight(i)
 roundel()
 box((0,.004,.148),(1.745,.008,.292),walnut,'wood',.003)
 for z in [.171,.207,.244,.269]:box((0,.008,z),(1.704,.003,.005),brass,'metal')

def oak_pier(x):
 # Tall grooved piers hold the arches. Lamp is set forward of the timber.
 box((x,1.846,.088),(.516,3.699,.176),mahogany,'wood',.014)
 frame((x,1.951,.188),.415,2.964,oak,'wood',.029,.041)
 box((x,1.953,.169),(.342,2.873,.064),jade,'wood',.009)
 for s in (-1,1):
  xx=x+s*.226
  pole((xx,1.847,.192),3.482,.046,oak,'wood',16)
  for y in [.302,.345,3.407,3.467]:
   pole((xx,y,.192),.029,.061,brass,'metal',16)
 for y,t,w,d,c in [(.11,.22,.633,.344,wood),(.23,.049,.685,.372,oak),(.28,.048,.576,.318,reed),(3.518,.062,.588,.337,edge),(3.58,.088,.687,.397,wood),(3.64,.04,.725,.413,reed),(3.688,.069,.774,.445,oak)]:
  box((x,y,d/2),(w,t,d),c,'wood',.006)
 scallop(x,1.16,.203,.105)
 scallop(x,3.108,.203,.118,12)
 solid((x,1.34,.134),(.563,2.68,.268))

def fern_stand(x,k):
 # A matched pair at the middle arch. Lower pots alternate on the outer bays.
 if k==1:
  with at((x,0,.51)):
   lathe((0,0,0),[(.014,.0),(.272,.006),(.283,.045),(.24,.072),(.201,.084),(.188,.14),(.122,.216),(.098,.361),(.104,.536),(.139,.662),(.186,.691),(.208,.819),(.238,.83),(.238,.887),(.198,.911),(.001,.918)],wood,'wood',32)
   for y,r0 in [(.064,.254),(.206,.14),(.659,.143),(.844,.251)]:halo((0,y,0),r0,.012,brass)
   planter((0,.917,0),1.009,c='618548',pot='dcc399',count=19)
   solid((0,.59,0),(.524,1.18,.524))
 else:
  with at((x,0,.508)):
   planter((0,0,0),.931,c='638043',pot='a36442',count=15)
   solid((0,.207,0),(.391,.414,.391))

def wall_light(x):
 # Pleated opal cylinders with curved lamp arms.
 with at((x,2.26,.217)):
  brass_disk((0,0,.008),.119,.041,brass)
  brass_disk((0,0,.039),.093,.042,wood,'wood')
  with at((0,-.07,.151),pi/2):
   arch((0,0,0),.105,.023,.033,brass,'metal',h=.163,n=19,start=pi,stop=2*pi)
  rod((0,-.07,.046),(0,-.07,.256),.016,brass)
  rod((0,-.12,.256),(0,.071,.256),.015,brass)
  pole((0,.118,.256),.235,.08,cream,'light',24)
  for y in [-.013,.241]:
   pole((0,y,.256),.03,.094,brass,'metal',24)
  for y in [-.053,.279]:
   ball((0,y,.256),.043,brass,'metal',14,(1,1.22,1))
  for a in np.linspace(0,tau,7,endpoint=False):
   pole((.082*cos(a),.117,.256+.082*sin(a)),.23,.0037,brass,'metal',6)
  lamp((0,.082,.338),'ffd497',1.43,3.8)

def sides():
 for s in [-1,1]:
  with section('East' if s>0 else 'West'),at((s*3.2,0,0),-s*pi/2):
   wall(-7.2,7.2,4.487,shade='a9af91')
   for k,z in enumerate(centers):
    with section(('East' if s>0 else 'West')+str(k//2)),at((z*s,0,0)):door(k+(4 if s>0 else 0))
   for k,x in enumerate([-6.8,-3.4,0,3.4,6.8]):
    oak_pier(x)
    wall_light(x)
    if k in [1,2,3]:fern_stand(x,k-1)
    for side in [-1,1]:
     if abs(x+side*.5)<7.2:
      p=x+side*.447
      panel(p,.717,.035,.411,1.424,walnut)
      box((p,1.415,.084),(.414,.063,.149),wood,'wood',.006)
      box((p,1.456,.089),(.413,.021,.164),edge,'wood',.004)
      box((p,.081,.064),(.412,.161,.139),oak,'wood',.005)
      for q in [-.121,.121]:
       pole((p+q,2.669,.02),2.397,.012,oak,'wood',8)
   for yy,d,t,c in [(3.756,.241,.079,wood),(3.819,.303,.053,oak),(3.851,.318,.011,gilt),(3.916,.338,.096,mahogany),(4.009,.411,.103,wood)]:
    box((0,yy,d*.5),(14.4,t,d),c,'metal' if c==gilt else 'wood',.004)

def floor():
 # English cross-grained block parquet in alternating six-strip baskets.
 solid((0,-.095,0),(6.47,.19,14.47))
 box((0,-.034,0),(6.4,.062,14.4),umber,'wood')
 tile=.8
 for i in range(8):
  for j in range(18):
   with at(((i-3.5)*tile,-.019,(j-8.5)*tile),(i+j)%2*pi*.5):
    for k in range(6):
     box(((k-2.5)*tile/6,0,0),(tile/6-.0019,.038,tile-.0023),tint('b57b4a',r.uniform(.78,1.075)),'floor',.0018)
 for s in [-1,1]:
  for q,w,c in [(1.304,.012,umber),(1.362,.096,mahogany),(1.416,.012,umber),(1.46,.018,ebony),(2.835,.126,mahogany),(2.742,.032,ebony)]:
   box((q*s,.00069,0),(w,.0013,14.4),c,'floor')
  for q in [1.323,1.397,2.872,2.792]:
   box((q*s,.0015,0),(.006,.0009,14.4),brass,'metal')
  for j in range(8):
   z=1.7*(j-3.5)
   with at((1.36*s,.0017,z),pi*.25):
    box((0,0,0),(.097,.002,.097),brass,'metal')
    box((0,.0007,0),(.071,.0018,.071),jade,'plain')
  carpet(0,2.833*s,2.478,5.377)
 for s in [-1,1]:
  solid((s*3.294,2.67,0),(.192,5.34,14.4))
  solid((0,2.67,s*7.298),(6.5,5.34,.204))

def lantern(z):
 # Suspended brass drum with a turned milk-glass bowl.
 with at((0,3.082,z)):
  pole((0,1.28,0),2.348,.012,brass,'metal')
  for y,r0 in [(2.07,.096),(1.949,.041),(.713,.058),(-.267,.05)]:ball((0,y,0),r0,brass,'metal',14)
  lathe((0,0,0),[(.001,-.222),(.106,-.2),(.266,-.13),(.346,-.061),(.354,.028),(.333,.09),(.121,.154),(.008,.18)],cream,'light',44)
  for y,rad in [(-.223,.083),(-.064,.356),(.045,.365),(.106,.307)]:
   halo((0,y,0),rad,.016,brass)
  for i in range(12):
   a=tau*i/12
   with at((0,0,0),a):
    beam((.361,-.061,0),(.361,.05,0),.018,.016,brass,'metal')
    rod((.354,-.064,0),(.089,-.224,0),.006,brass,'metal',6)
    if not i%3:rod((.009,.72,0),(.361,.024,0),.007,brass)
  lamp((0,-.225,0),'ffe2ac',2.87,5.079)

def roof():
 # Ochre limewash and gilded ribs with deep teal sprung arches.
 arch((0,3.856,0),3.055,.14,14.42,'e4c9a4','stone',h=1.726,n=60)
 for j in range(1,8):
  a=j*pi/8
  sub=a-pi/2
  with at((2.965*cos(a),3.856+1.639*sin(a),0),sub,Z):
   box((0,0,0),(.145,.153,14.36),mahogany,'wood',.011)
   box((0,-.082,0),(.084,.032,14.36),oak,'wood',.005)
   box((0,-.105,0),(.012,.012,14.36),brass,'metal')
 for k in range(-2,3):
  z=3.4*k
  for gap,depth,c in [(0,.273,wood),(-.089,.241,oak),(-.138,.187,jade),(-.214,.194,reed),(-.244,.192,ebony)]:
   arch((0,3.758,z),2.953+gap,.108 if gap==0 else .069,depth,c,h=1.669+gap,n=48)
  for s in [-1,1]:
   for radius in [2.851,2.775]:
    arch((0,3.758,z+.116*s),radius,.018,.008,brass,'metal',h=radius-1.291,n=48)
  for a in [pi*.225,pi*.5,pi*.775]:
   with at((2.659*cos(a),3.758+1.374*sin(a),z),a-pi/2,Z):
    box((0,0,0),(.263,.163,.323),wood,'wood',.009)
    with at((0,-.095,0),pi/2,X):
     scallop(0,0,0,.114)
 for z in (-3.4,0,3.4):lantern(z)

def north_end():
 with at((0,0,-7.2)):
  for x,rad,base,top in [(-1.954,.585,.997,3.226),(0,1.107,.997,3.558),(1.954,.585,.997,3.226)]:
   lancet(x,rad,base,top,5.75,shade='e4cfaf')
  for a,b in [(-3.2,-2.539),(-1.369,-1.107),(1.107,1.369),(2.539,3.2)]:wall(a,b,5.75,'e4cfaf')
  wainscot(-3.2,3.2,.802)
  for s in (-1,1):
   pier(s*1.246,0,.142,3.273,.126)
   # Narrow companions below the side lights
   table((s*1.719,0,.641),.565,.655)
  club((-.021,0,.642),w=1.936,c='774730')
  teacup((1.609,.656,.721))
  readinglamp((1.772,.656,.541),.158)
  planter((-1.711,.656,.629),.735,pot='dbcd9c')
  for s in [-1,1]:
   planter((s*2.354,0,.758),1.166,pot='9c5839',count=17)
   solid((s*2.354,.267,.758),(.466,.534,.466))
  lamp((-.98,1.76,.623),'ffe4b6',1.371,3.35)

def directory():
 with at((0,0,7.2),pi):
  wall(-3.2,3.2,5.736,'c8b99e')
  wainscot(-3.2,3.2,.815)
  # Glazed announcement board like an old station timetable.
  for s in (-1,1):
   with at((1.855*s,0,.019)):
    pier(0,0,0,3.022,.207)
    scallop(0,2.63,.125,.104)
  box((0,1.73,.058),(3.51,1.901,.126),mahogany,'wood',.011)
  box((0,1.73,.117),(3.361,1.704,.065),pine,'board',.007)
  for cut,w,z,c in [(0,.058,.151,oak),(.11,.022,.168,edge),(.185,.014,.16,brass),(.226,.006,.163,gilt)]:
   frame((0,1.73,z),3.526-cut,1.907-cut,c,'metal' if c in [brass,gilt] else 'wood',w,.036)
  for s in (-1,1):
   for q in [-1,1]:quadrant(s*1.612,1.73+q*.795,.162,-s,-q,.115)
   engraving(1.313*s,2.311,.159,.277,0)
   box((s*.795,2.133,.164),(1.423,.01,.009),brass,'metal')
   for j in range(4):
    y=1.226+j*.217
    box((s*.796,y-.098,.161),(1.398,.003,.006),warm,'metal')
    brass_disk((s*.217,y,.161),.071,.01,brass)
    brass_disk((s*.217,y,.167),.064,.011,mahogany,'matte')
  box((0,1.558,.162),(.006,.974,.008),brass,'metal')
  for y,t,s,c in [(.774,.054,.192,wood),(.826,.042,.224,oak),(2.697,.073,.208,wood),(2.76,.039,.232,edge),(2.83,.086,.264,oak)]:
   box((0,y,s*.5),(3.812,t,s),c,'wood',.006)
  clock((0,3.701,.083),.558)
  for s in [-1,1]:
   table((2.297*s,0,.684),.655,.765)
   planter((2.297*s,.766,.684),.967,pot='b4724c')
   with at((s*.744,2.774,.262)):
    for q in [-1,1]:
     rod((q*.248,0,0),(q*.248,0,.233),.012,brass)
    rod((-.344,0,.234),(.344,0,.234),.049,brass)
    rod((-.32,-.036,.227),(.32,-.036,.227),.028,cream,'light')
    lamp((0,-.289,.332),'ffd794',1.071,2.812)

def main():
 setup(8)
 floor()
 sides()
 with section('North'):north_end()
 with section('South'):directory()
 with section('Vault'):roof()
 root=Path.cwd()
 with TemporaryDirectory(dir=root/'tools',prefix='passage_') as scratch:
  with chdir(scratch):
   h.save()
   Path('art/house/hall8.bin').replace(root/'tools/passage.bin')
 print('The Link Gallery · 8 wings,',len(h.meta['colliders']),'solids,',len(h.meta['lights']),'lights')

if __name__=='__main__':main()


