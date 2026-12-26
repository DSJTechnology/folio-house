"""Folio House / seven wings. Run from project root using python tools/house_wings.py 1 2 ... 7.
See house_bake.py for shared original joinery and controls."""
import house_bake as h
from house_bake import *

sage='73907f';jade='35675e';navy='23364b';slate='4c565b';pale='e4cfac'
def halo(p,radius,t,c,mat='metal',sides=40):
 # Closed horizontal torus
 a,b=np.meshgrid(np.linspace(0,tau,sides+1),np.linspace(0,tau,9))
 v=np.stack([np.cos(a)*(radius+t*np.cos(b)),t*np.sin(b),-np.sin(a)*(radius+t*np.cos(b))],axis=-1)
 skin(v+p,c,mat,(radius*tau,t*tau))
def mantel(p=(0,0,-9.5),yaw=0,height=3.6,stone='d4b88c'):
 with section('Hearth'),at(p,yaw):
  box((0,height*.5,.115),(2.32,height,.23),stone,'stone',.011)
  box((0,height*.5+.83,.225),(2.516,height-1.66,.24),stone,'stone',.016)
  solid((0,.85,.362),(2.51,1.7,.724))
  box((0,.041,.44),(2.83,.082,1.12),'685852','stone',.01,True)
  box((0,.577,.247),(1.7,1.12,.081),'151313','stone')
  for i in range(7):
   for j in range(5):
    box(((j-2)*.33+(i%2)*.164,i*.117+.153,.295),(.322,.108,.047),tint('513323',r.uniform(.5,1.2)),'stone',.004)
  for s in (-1,1):
   box((.911*s,.68,.473),(.39,1.36,.406),stone,'stone',.014)
   box((1.079*s,.661,.41),(.36,1.32,.669),stone,'stone',.014)
   for depth in [.015,.055]:
    frame((1.075*s,.656,.747+depth),.29-depth,1.03-depth,wood,'stone',.018,.031)
   box((1.075*s,.154,.489),(.446,.217,.608),'9a795d','stone',.008)
   box((.743*s,.595,.567),(.109,1.19,.353),ebony,'metal',.007)
   for t in [-.108,-.054,0,.054,.108]:
    pole((1.075*s+t,.715,.802),.98,.021,pale,'stone')
   sphere=.582*s
   pole((sphere,.293,.734),.452,.026,black,'metal')
   ball((sphere,.561,.734),.062,brass,'metal')
  box((0,1.257,.461),(2.56,.31,.621),stone,'stone',.016)
  box((0,1.074,.57),(1.63,.093,.297),black,'metal',.011)
  frame((0,1.247,.781),1.43,.197,walnut,'stone',.016,.046)
  for i in range(4):
   box((0,1.421+.059*i,.422),(2.54+.058*i,.071,.852+.04*i),[wood,edge,ebony,oak][i],'wood',.014)
  for ix in np.linspace(-.52,.52,11):
   rod((ix,.195,.301),(ix,.19,.671),.014,black)
   rod((ix,.19,.671),(ix,.367,.714),.014,black)
  for y,z in [(.194,.707),(.336,.742),(.15,.474)]:
   rod((-.59,y,z),(.59,y,z),.022,black)
  for i in range(34):
   ball((r.uniform(-.48,.48),r.uniform(.101,.213),r.uniform(.401,.69)),r.uniform(.031,.085),'ef4004','coal' if i%4 else 'stone',7)
  for a,b,d in [((-.52,.241,.589),(.45,.26,.621),.083),((-.45,.241,.428),(.21,.238,.397),.079),((-.05,.337,.507),(.42,.347,.538),.087)]:
   rod(a,b,d,'341b11','wood')
  h.meta['fires'].append([*(h.M@[0,.229,.50]+h.T).tolist(),yaw])
  if height>=3.09:
   frame((0,2.478,.378),1.78,1.491,walnut,'wood',.124,.085)
   frame((0,2.478,.405),1.568,1.343,brass,'metal',.041,.067)
   box((0,2.478,.374),(1.55,1.31,.029),jade,'matte')
   clock((0,2.478,.407),.51)
  for s in [-1,1]:
   with at((1.091*s,1.637,.554)):
    lathe((0,0,0),[(.01,0),(.087,0),(.071,.025),(.046,.044),(.024,.131),(.018,.362),(.051,.389),(.043,.412)],brass,'metal')
    ball((0,.427,0),.045,brass,'metal')
def chandelier(x,y,z,attach=6.,rad=.61,count=8):
 with section('Fittings'),at((x,y,z)):
  rod((0,.15,0),(0,attach-y,0),.017,brass)
  for elev,w in [(.277,.072),(.609,.047),(attach-y-.09,.103)]:
   pole((0,elev,0),.091,w,brass,'metal')
  for q in [-.029,0,.029]:
   halo((0,q,0),rad,.023,brass if q else black)
  lathe((0,0,0),[(.002,-.318),(.072,-.249),(.043,-.221),(.061,-.104),(.132,0),(.073,.15),(.025,.262)],brass,'metal',28)
  for j in range(count):
   with at((0,0,0),j*tau/count):
    if j%2==0:rod((0,.674,0),(rad,.04,0),.009,brass)
    rod((0,-.083,0),(rad,-.019,0),.016,brass)
    rod((rad,.012,0),(rad+.09,.145,0),.016,brass)
    lathe((rad+.09,.116,0),[(.022,0),(.061,.038),(.058,.119),(.08,.183),(.019,.191)],cream,'light',16)
    pole((rad+.09,.16,0),.013,.064,brass,'metal')
    pole((rad+.09,.3,0),.014,.082,brass,'metal')
    ball((rad,-.072,0),.044,brass,'metal')
  lamp((0,-.36,0),'ffce86',5.05,7.5)
def southwall(height):
 entrance()
 with at((0,0,9.5),pi):
  for s in [-1,1]:
   case_run(s*4.03-2.06,s*4.03+2.06,0,7,3)
   if height>3.35:
    cornice(s*4.03-2.06,s*4.03+2.06,2.686)
  if height>3.75:clock((0,3.169,.066),.361)
def ground_west(height,shade,window=True):
 with at((-6.5,0,0),pi/2):
  if window:
   wall(-9.5,-7.64,height,shade)
   lancet(-6.08,1.56,1.16,height-1.82,height,shade)
   wall(-4.52,9.5,height,shade)
   wainscot(-7.64,-4.52,.946)
   case_run(-9.48,-7.784,0,7,1)
  else:
   wall(-9.5,9.5,height,shade)
   case_run(-9.48,-4.08,0,7,4)
  cornice(-3.95,6.016,2.568)
  case_run(6.064,9.48,0,7,3)
  for x in [-3.85,-1.26,1.356,3.92,5.98]:
   sconce((x,3.11,.072))
def east_cases(height,shade):
 with at((6.5,0,0),-pi/2):
  wall(-9.5,9.5,height,shade)
  case_run(-9.43,-7.32,0,7,2)
  cornice(-7.31,-2.03,2.568)
  for x in [-7.24,-4.68,-2.07]:sconce((x,3.125,.105))
  case_run(-1.93,9.47,0,7,8)
def reading_corner(p,yaw=0,color='7c4137'):
 with at(p,yaw):
  club((-.59,0,0),.45,c=color)
  table((.258,0,.184),.546,.561)
  readinglamp((.303,.564,.076),.166)
  teacup((.117,.564,.245))
def trailing(p,yaw=0,s=1.34):
 with at(p,yaw):
  box((0,.087,0),(.48,.174,.2),wood,'wood',.009)
  box((0,.156,0),(.506,.04,.225),oak,'wood',.005)
  vine((0,.18,.056),s)
  planter((0,.153,0),.57,c='72923e',count=9)
def fire_nave():
 parquet()
 for c in [-2.1,1.67]:carpet(c,-.268,1.957,10.534,.004)
 # Reverse stair and move the south return into the great room. This produces
 # a book-lined river of light as the reader emerges from under the bridge.
 with at((8.85,0,2.60),pi):
  stairs()
 with section('Gallery'):
  mezz(-6.5,-4.16,-9.5,9.5)
  mezz(-4.16,3.55,4.71,9.5)
  mezz(3.55,6.5,4.0,9.5)
  for x in [-4.294,3.55]:
   for z in [5.01,6.61]:
    pier(x,0,z,3.116,.214)
    solid((x,1.51,z),(.26,3.021,.26))
  fascia((-4.16,3.2,-9.47),(-4.16,3.2,4.71))
  fascia((3.55,3.2,4.),(3.55,3.2,4.71))
  fascia((-4.16,3.2,4.71),(3.55,3.2,4.71))
  reading_corner((.487,3.2,8.235),pi+.224)
  carpet((.23),7.545,1.52,3.013,3.205,pi*.5)
  fascia((5.30,3.2,4.0),(6.5,3.2,4.0))
  for z in [-6.23,-2.16,1.75,6.8]:sconce((-5.1,2.724,z),True)
  for x in [-2.56,0,2.47]:sconce((x,2.724,5.764),True)
  for x in [-4.16]:
   for z in [-8.7,-1.3,2.45]:
    pier(x,0,z,3.142,.18)
    solid((x,1.52,z),(.208,3.04,.21))
  # East wall is clear above the stair and fitted to the full height.
 with section('EastLoft'):
  with at((6.5,0,0),-pi/2):
   box((-2.743,3.046,.193),(13.412,.31,.393),walnut,'wood',.012)
   for y in (2.901,3.141,3.192):
    box((-2.743,y,.229),(13.412,.028,.477),edge,'wood',.006)
   for x in np.arange(-9.217,4.012,.376):
    box((x,3.043,.209),(.315,.139,.406),wood,'wood',.007)
   for x in [-8.433,-1.033,.974,2.788]:
    beam((x,2.711,.093),(x,2.914,.442),.066,.058,oak)
   for z in [-7.15,-4.65,-2.09]:
    sconce((z,2.994,.198))
   case_run(-1.989,4.284,0,7,6)
  with at((0,0,-9.5)):
   box((5.16,2.929,.196),(1.802,.551,.391),walnut,'wood')
   cornice(4.261,6.059,2.676)
   box((5.16,3.143,.195),(1.83,.067,.432),oak,'wood',.011)
 sidewalls();entrance()
 study_table()
 with section('Nave'):
  with at((0,0,-9.5)):
   wall(-6.5,-3.61,9.71,'d8aa85')
   wall(-1.65,1.65,9.71,'d8aa85')
   wall(3.61,6.5,9.71,'d8aa85')
   for s in [-1,1]:
    lancet(s*2.63,.98,1.07,5.74,9.71,'d8aa85',walnut,'ffbd8a')
    wainscot(2.63*s-1.007,2.63*s+1.007,.884)
  mantel(height=9.37,stone='af9772')
  for x in [-1.,1.]:
   pier(x*1.26,0,-9.246,8.51,.257)
   sconce((x*.92,3.492,-9.078))
   sconce((x*.92,5.884,-9.078))
   for j in range(4):
    box((0,3.63+j*.082,-9.321),(2.61+j*.078,.081,.617),walnut,'wood',.008)
  # Five hammerbeam frames above the gallery, gabled walnut roof deck.
  for s in [-1,1]:
   with at((s*3.298,8.317,0),-s*.374,Z):
    box((0,0,0),(7.12,.116,19.29),'bb8250')
    for x in np.linspace(-3.49,3.49,17):
     box((x,-.104,0),(.09,.118,19.12),oak,'wood',.004)
  for z in np.linspace(-8.76,8.77,5):
   beam((-6.46,6.82,z),(6.46,6.82,z),.231,.176,ebony,bevel=.018)
   box((0,8.07,z),(.188,2.652,.192),walnut,'wood',.012)
   ball((0,6.609,z),.15,edge)
   for s in [-1,1]:
    if s<0 or z>4.:pier(4.063*s,3.2,z,3.64,.218,wood)
    else:
     beam((5.97,5.47,z),(4.027,6.91,z),.163,.115,oak)
     box((4.04,6.8,z),(.34,.372,.346),walnut,'wood',.012)
    beam((6.52*s,6.87,z),(0,9.406,z),.233,.221,wood,bevel=.015)
    if s<0 or z>4.:beam((4.05*s,5.106,z),(2.217*s,6.84,z),.144,.191,walnut,bevel=.011)
    beam((2.31*s,6.827,z),(0,9.101,z),.115,.146,oak,bevel=.006)
    rod((2.13*s,6.97,z),(2.13*s,8.62,z),.034,brass)
    box((4.05*s,7.24,z),(.153,.884,.158),wood)
    pole((4.03*s,5.35,z),.028,.178,brass,'metal')
  for x in [-4.14,3.5]:
   for z in [4.37] if x>0 else [-6.61,1.88]:
    trailing((x,4.172,z),-pi*.5 if x>0 else pi*.5)
  for z in [-4.39,0]:
   chandelier(0,4.247,z,6.709,.81,10)
  carpet(.0,-7.351,1.929,5.21,.004,pi/2)
  club((-1.9,0,-7.41),1.217,c='5e4031')
  club((1.9,0,-7.41),-1.217,c='425647')
  for s in [-1,1]:
   planter((3.41*s,0,-8.84),1.17,c='5a7434')
   table((s*1.48,0,-8.413),.58,.493)
  teacup((1.44,.495,-8.321))
  reading_corner((5.326,0,7.77),pi+.72)
  globe((-5.34,0,6.488))
  table((-5.204,0,4.693),.755,.9)
  planter((-5.204,.902,4.693),.893)
  frame((0,5.46,-9.078),1.75,2.08,edge,'wood',.088,.047)
  box((0,5.46,-9.105),(1.717,2.037,.035),jade,'matte')
  rose((0,5.46,-9.065),.721)


def rose(p,rad,c=brass):
 with at(p):
  arch((0,0,0),rad,.024,.03,c,'metal',start=0,stop=tau,n=56)
  arch((0,0,0),rad*.85,.015,.026,c,'metal',start=0,stop=tau,n=56)
  for i in range(16):
   angle=i*pi*.125
   length=rad*(1 if i%4==0 else .759 if i%2==0 else .505)
   with at((0,0,0),angle,Z):
    # Embossed rays
    for s in [-1,1]:
     u=rad*.098*s
     tri=[(0,0,.034),(u,rad*.167,.005),(0,length,.005)]
     if s<0:tri=tri[::-1]
     normal=norm(np.cross(np.array(tri[1])-tri[0],np.array(tri[2])-tri[0]))
     add('metal',tri,normal,[(0,0),(1,0),(.5,1)],[[0,2,1]],c if s==1 else edge)
  ball((0,0,.035),.071,brass,'metal')
def run():
 for index in map(int,sys.argv[1:]):
  setup(index)
  scenes={0:room_zero,1:fire_nave,2:glasshouse,3:salon,4:archives,5:observatory,6:vault,7:long_hall}
  scenes[index]()
  save()

def rack(p,yaw,length=3.):
 # Hanging hanks on bronze rails. Loops and turnings, dyed tapes and shade cards.
 with at(p,yaw):
  for s in [-1,1]:
   x=length*.5*s
   box((x,.972,0),(.077,1.944,.077),oak,'wood',.008)
   box((x,.043,0),(.157,.086,.462),walnut,'wood',.008)
   ball((x,1.959,0),.057,brass,'metal')
  box((0,.212,0),(length,.169,.29),sage,'wood',.014)
  solid((0,.893,0),(length+.095,1.786,.36))
  colors=['74334b','923854','c4646a','ed9066','d5ab60','e9cf8b','8f9c54','587053','307162','437a80','375878','243c53','6d5678','886080']
  for j in range(3):
   height=1.779-.49*j
   rod((-length*.5,height,0),(length*.5,height,0),.018,brass)
   n=int(length/.136)
   for i in range(n):
    x=-length*.5+(i+.5)*length/n
    c=colors[int(i*len(colors)/n)] if j!=1 else colors[-1-int(i*len(colors)/n)]
    col=tint(c,[1.,.74,1.2][j])
    ln=r.uniform(.128,.176)
    with at((x,height,0),r.uniform(-.08,.08),Z):
     # A tapered braided loop.
     for side in [-1,1]:
      a,b=np.meshgrid(np.linspace(0,tau,9),np.linspace(0,tau,39))
      rad=.032+.004*np.cos(b*4)
      v=np.stack([side*.021+rad*np.sin(a)+.006*np.cos(5*b),-ln*.99+(ln+.026*np.cos(a))*np.cos(b),(.035+.024*np.cos(a))*np.sin(b)+.006*np.sin(5*b)],axis=-1)
      waist=.777+.223*np.abs(np.cos(b))
      v[:,:,0]*=waist
      v[:,:,2]*=waist
      skin(v,tint(col,r.uniform(.86,1.075)),'flax',(.5,1.4),True)
     pole((0,-ln*.97,0),.052,.069,'f3e7c8','matte',20)
     pole((0,-ln*.97+.015,0),.004,.071,slate,'matte',20)
     pole((0,-ln*.97-.015,0),.003,.071,'845131','matte',20)
     ball((0,-ln*.97,.069),.011,brass,'metal',8)
def loom(p,yaw):
 with at(p,yaw):
  solid((0,.744,0),(1.88,1.494,.8))
  for s in [-1,1]:
   for d in [-1,1]:
    box((s*.893,.93,d*.348),(.076,1.86,.076),oak,'wood',.007)
   box((s*.893,.864,0),(.097,.17,.984),edge,'wood',.007)
   box((s*.893,1.85,0),(.097,.124,.784),oak,'wood',.009)
   pole((s*.893,1.952,0),.201,.027,walnut)
  for y,z in [(.85,.452),(1.89,0),(.87,-.447)]:
   rod((-1.023,y,z),(1.023,y,z),.042,walnut,'wood',16)
   rod((-.803,y,z),(.803,y,z),.062,pale,'hide',24)
  for i in range(101):
   x=(i-50)*.0155
   rod((x,1.912,.057),(x,1.19,.387),.002,cream,'matte',5)
  for i in range(11):
   x=(i-5)*.139; col=[jade,cream,'54847c',brass][i%4]
   quad((x-.0696,.816,.53),(x+.0696,.816,.53),(x+.0696,1.21,.406),(x-.0696,1.21,.406),col,'hide')
   quad((x-.0696,.303,.518),(x+.0696,.303,.518),(x+.0696,.816,.53),(x-.0696,.816,.53),col,'hide')
  for y in [.351,.389,.412,.604,.629,.698,.733,.811]:
   box((0,y,.534),(1.533,.017,.01),wine if y<.6 else edge,'hide')
  for j in range(65):
   x=(j-32)*.023
   rod((x,.304,.518),(x,.223,.519),.0049,cream,'matte',5)
  for y in [1.198,1.263]:box((0,y,.389),(1.814,.031,.056),oak,'wood',.006)
def glasshouse():
 parquet();study_table()
 with section('Garden'):
  # Pale cast iron columns and a continuous ridged glass roof.
  H=4.62
  southwall(H)
  ground_west(H,'b6cab0')
  with at((0,0,-9.5)):
   for i in range(5):
    x=i*2.53-5.06
    wall(x-1.274,x-1.064,H,sage)
    lancet(x,1.064,.876,3.295,H,sage,jade)
    wall(x+1.064,x+1.273,H,sage)
   wainscot(-6.5,6.5,.691)
   for s in [-1,1]:wall(s*6.403-.112,s*6.403+.112,H,sage)
  with at((6.5,0,0),-pi/2):
   edges=np.linspace(-9.5,9.5,8)
   for a,b in zip(edges[:-1],edges[1:]):
    x=(a+b)*.5
    wall(a,x-1.17,H,sage)
    lancet(x,1.17,1.23,3.201,H,sage,jade)
    wall(x+1.17,b,H,sage)
   wainscot(-9.5,9.5,1.042)
  for s in [-1,1]:
   quad((0,6.472,-9.5),(s*6.5,H,-9.5),(s*6.5,H,9.5),(0,6.472,9.5),'c7e4ed','sky',(1,1))
   for u in np.linspace(0,1,9):
    box((s*6.5*u,6.423-u*(6.472-H),0),(.056,.07,19.04),jade,'metal',.005)
   for k in range(6):
    z=-9.35+3.754*k
    beam((s*6.5,H,z),(0,6.427,z),.116,.111,jade,'metal',.009)
    beam((s*5.986,H-.03,z),(0,5.481,z),.058,.056,jade,'metal',.008)
    box((0,4.54,z),(13.,.071,.061),jade,'metal')
    if s==1:
     pole((0,5.44,z),1.968,.046,brass,'metal')
    if s==1 and k in (1,2,3,4):
     x=3.842
     pole((x,2.548,z),5.13,.075,jade,'metal',20)
     solid((x,2.1,z),(.198,4.2,.198))
     for y in [.145,.312,3.62,4.38,4.66]:
      pole((x,y,z),.066,.108,brass)
     beam((x,3.52,z),(x-1.29,4.54,z),.057,.069,jade,'metal')
     beam((x,3.52,z),(x+1.29,4.54,z),.057,.069,jade,'metal')
     box((x,.148,z),(.235,.296,.236),walnut,'wood',.011)
    for u in [.225,.452,.683,.917]:
     pole((s*u*6.407,4.57+.903*(1-u),z),1.75*(1-u),.012,brass,'metal')
  for s in [-1,1]:
   if s>0:continue
   # North fanlight.
   quad((-6.5,H,-9.5),(6.5,H,-9.5),(.003,6.47,-9.5),(-.003,6.47,-9.5),'a6cfd7','sky',(1,1))
  for z in [-6.31,-1.17,4.71]:pendant(-.13,z,3.27,6.341)
  trailing((3.79,3.71,-1.84),-pi*.5,.92)
  trailing((3.79,3.71,1.898),-pi*.5,.92)
  lamp((0,3.35,-6.62),'ffeed7',3.11,6.7)
  lamp((-2.4,3.43,.12),'eeffff',2.64,6.7)
  lamp((4.27,3.37,.21),'eeffff',3.11,6.7)
  rack((5.84,0,-3.58),-pi*.5,2.88)
  rack((5.84,0,.049),-pi*.5,2.92)
  loom((5.771,0,3.533),-pi*.5)
  loom((-.383,0,-7.896),.039)
  table((-2.582,0,-7.577),.82,.749)
  planter((-2.582,.75,-7.577),1.05,pot='729785')
  for x in [-4.381,4.35]:
   planter((x,0,-8.517),1.337,pot='c1996a')
   table((x-.016,0,-6.949),.609,.56)
   planter((x-.016,.561,-6.949),.923)
  rack((2.733,0,-8.832),0,2.429)
  rack((4.496,0,8.032),pi,3.202)
  reading_corner((-4.883,0,7.131),pi-.93,'6d9380')
  # Striped flax floor runner, narrow stitched bands, tabby ends.
  for i in range(19):
   x=(i-9)*.152
   col=[sage,'acbe95',cream,'7da48a','babb7d'][i%5]
   box((x,.0014,-.166),(.152,.003,11.215),col,'hide')
  for s in [-1,1]:
   for i in range(8):box((0,.0031,s*(5.51-i*.036)-.166),(2.877,.001,.012),jade if i%2 else wine,'hide')


def alcove(width,depth,high,shade,border=oak,window=False):
 # Local -Z from the threshold. Adjacent sections are joined by arched cased openings.
 with section('Annex'):
  box((0,-.05,-depth/2),(width*2,.10,depth),walnut,'floor',.001,True)
  for x in np.arange(-width+.16,width,.16):
   box((x,.00025,-depth/2),(.002,.0005,depth),ebony)
  box((0,high+.113,-depth/2),(width*2+.25,.245,depth),shade,'stone',.0,True)
  for s in [-1,1]:
   box((s*(width+.1),high/2,-depth/2),(.2,high,depth+.1),shade,'stone',0,True)
   pier(s*(width-.11),0,0,high,.176,border)
   solid((s*(width-.148),high/2,0),(.294,high,.3))
   with at((s*width,0,-depth*.5),-s*pi/2):
    wainscot(-depth/2,depth/2,1.145)
    sconce((0,2.05,.038))
  with at((0,0,-depth)):
   if window:
    wall(-width,-1.035,high,shade)
    lancet(0,1.035,1.37,high-1.363,high,shade)
    wall(1.035,width,high,shade)
   else:wall(-width,width,high,shade)
   solid((0,high/2,-.106),(width*2,high,.212))
   wainscot(-width,width)
  arch((0,high-1.182,.027),width-.14,.17,.216,border,h=1.074)
  arch((0,high-1.182,.027),width-.219,.027,.239,brass,'metal',.999)
  box((0,high-.091,0),(2*width,.23,.29),walnut,'wood',.01)
  box((0,high-.224,0),(2*width,.047,.29),edge,'wood',.006)
  lamp((0,high-.49,-depth*.5),'ffd49f',3.91,5.25)
def coffer(x,z,w,d,y,c=walnut):
 with section('Coffer'):
  box((x,y+.064,z),(w+.01,.156,d+.01),c,'wood')
  for q,t,m in [(.008,.129,wood),(.141,.032,edge),(.258,.061,oak),(.367,.036,brass)]:
   for s in [-1,1]:
    box((x+s*(w-q)/2,y-.108+q*.2,z),(t,.185-q*.391,d-q),m,'wood' if m!=brass else 'metal',.004)
    box((x,y-.108+q*.2,z+s*(d-q)/2),(w-q,.185-q*.391,t),m,'wood' if m!=brass else 'metal',.004)
  pole((x,y-.044,z),.073,.167,oak,'wood',20)
  ball((x,y-.094,z),.071,brass,'metal')
def octable(p,rad=1.088):
 with at(p):
  lathe((0,0,0),[(.01,.006),(.348,.006),(.358,.043),(.289,.081),(.157,.131),(.11,.249),(.157,.374),(.166,.403),(.151,.433),(.083,.551),(.114,.586),(.234,.629),(.239,.726)],walnut,'wood',24)
  for y,q in [(.092,.221),(.409,.172),(.462,.146)]:pole((0,y,0),.017,q,brass,'metal',24)
  solid((0,.341,0),(.432,.682,.432))
  solid((0,.702,0),(rad*1.634,.136,rad*1.634))
  for i in range(8):
   a=i*tau/8;b=(i+1)*tau/8
   u=np.array([sin(a),0,cos(a)]);v=np.array([sin(b),0,cos(b)])
   beam(u*rad*.948+Y*.676,v*rad*.948+Y*.676,.126,.064,walnut,bevel=.007)
   # A taut baize inset and padded octagonal rim.
   p1=u*rad*.886;p2=v*rad*.886
   for t1,t2,y,col,mat in [(.886,.892,.773,brass,'metal'),(.892,.993,.774,wood,'wood')]:
    quad(u*t1*rad+Y*y,u*t2*rad+Y*y,v*t2*rad+Y*y,v*t1*rad+Y*y,col,mat)
   quad(u*rad*.993+Y*.774,u*rad*.993+Y*.645,v*rad*.993+Y*.645,v*rad*.993+Y*.774,oak)
   quad(Y*.771+p1*.001,Y*.771+p1,Y*.771+p2,Y*.771+p2*.001,'286450','flax',uv=[(.5,.5),(.5+p1[0],.5+p1[2]),(.5+p2[0],.5+p2[2]),(.5,.5)])
   ball(((u+v)*rad*.462+Y*.774),.014,brass,'metal')
   if i%2==0:
    with at((0,0,0),a+pi/8):
     beam((0,.06,.171),(0,.084,.614),.113,.087,oak,bevel=.008)
     ball((0,.055,.579),.055,ebony)
     rod((0,.116,.441),(0,.326,.141),.028,walnut,'wood')
def gamechair(p,a):
 with at(p,a):
  solid((0,.442,0),(.477,.854,.435))
  for s in [-1,1]:
   for t in [-1,1]:
    lathe((s*.202,0,t*.195),[(.021,0),(.019,.041),(.013,.144),(.021,.321),(.028,.343),(.021,.392),(.024,.451)],walnut)
   box((s*.195,.735,-.196),(.044,.561,.041),oak,'wood',.006)
  box((0,.437,0),(.484,.065,.48),walnut,'wood',.012)
  soft((0,.497,0),(.491,.089,.49),wine,rows=10,cols=22)
  soft((0,.82,-.195),(.362,.31,.082),wine,rows=10,cols=22)
  box((0,1.001,-.201),(.467,.061,.069),oak,'wood',.011)
  for x in [-.16,.16]:
   for y in np.linspace(.704,.928,7):ball((x,y,-.157),.006,brass,'metal',6)
def chessboard(p):
 with section('Chess'),at(p,.19):
  box((0,.013,0),(.579,.026,.579),edge,'wood',.004)
  for x in range(8):
   for z in range(8):
    xx=(x-3.5)*.066;zz=(z-3.5)*.066
    box((xx,.028,zz),(.066,.007,.066),ebony if (x+z)%2 else cream,'wood')
    if z not in [0,1,6,7]:continue
    col='d9bd86' if z<=1 else '382a24'
    if z==1 and x in [1,4,6]:zz+=.132
    if z==6 and x in [0,5]:zz-=.066
    ht=.032 if z in (1,6) else [.047,.054,.062,.084,.077,.062,.054,.047][x]
    lathe((xx,.031,zz),[(.008,0),(.018,.003),(.018,.006),(.013,.011),(.011,.013),(.007,.023),(.007,ht-.004),(.014,ht),(.01,ht+.003)],col,'wood',12)
    if z in (1,6) or x in [2,5]:ball((xx,ht+.043,zz),.0097,col,'wood',10)
    elif x in (1,6):
     box((xx,ht+.042,zz+.004),(.016,.018,.027),col,'wood',.003)
    else:pole((xx,ht+.041,zz),.014,.012,col)
def salon():
 parquet();study_table()
 with section('Sala'):
  height=4.28;shade='924435'
  southwall(height);ground_west(height,shade)
  with at((0,0,-9.5)):
   for j in range(5):
    x=(j-2)*1.82
    wall(x-.91,x-.697,height,shade)
    lancet(x,.697,1.47,3.15,height,shade,wood,'f3b48b')
    wall(x+.697,x+.91,height,shade)
   wall(-6.5,-4.55,height,shade)
   wall(4.55,6.5,height,shade)
   wainscot(-6.5,6.5,1.282)
   for s in [-1,1]:case_run(5.42*s-.837,5.42*s+.837,0,9,1)
  with at((6.5,0,0),-pi/2):
   for a,b in [(-9.5,-4.12),(3.28,9.5)]:
    wall(a,b,height,shade)
    case_run(a+.026,b-.026,0,8,round((b-a)/1.35))
   wall(-4.12,3.28,height,shade,3.77)
  with at((6.5,0,-.42),-pi/2):
   alcove(3.7,4.5,3.772,'804231')
   club((-1.75,0,-2.54),1.285,c='404936')
   club((1.75,0,-2.54),-1.285,c='404936')
   with at((0,0,-4.5)):
    case_run(-3.51,-1.446,0,8,2)
    case_run(1.446,3.51,0,8,2)
   carpet(0,-2.61,1.595,3.27,.004,pi/2)
  mantel((11,0,-.42),-pi/2,3.72)
  for x in np.linspace(-5.201,5.201,5):
   for z in np.linspace(-8.133,8.133,7):coffer(x,z,2.604,2.713,height)
  for z in [-7.237,-2.721,2.719,7.231]:
   for x in (-4.17,4.17):
    if x<0 and z in (-2.721,2.719):continue
    pier(x,0,z,4.15,.24,jade)
    solid((x,1.91,z),(.273,3.82,.273))
    sconce((x,2.14,z+.105))
  for x,z in [(0,-7.71),(4.697,5.183),(4.573,-5.21)]:
   rad=.916 if x else 1.037
   if x and z>0:
    # Preserve the route around the conservation bench
    x=4.939
   octable((x,0,z),rad)
   chessboard((x,.775,z))
   for a in ([0,pi] if x else [pi/2,pi*1.5,pi*.71,.763]):
    gamechair((x+1.135*sin(a-.0),0,z+1.135*cos(a)),a+pi)
   chandelier(x,2.757,z,height,.49,6)
  for z in [-2.4,2.43]:chandelier(.42,3.13,z,height,.579,8)
  reading_corner((-4.818,0,7.583),pi-.81,'6c3224')
  table((-5.096,0,5.129),.71,.671)
  planter((-5.096,.671,5.129),.977)
  for s in [-1,1]:
   carpet(s*1.445,-.586,2.379,8.716,.005)
   planter((s*3.924,0,-8.739),1.12,pot='a88e63')


def tiled(dark='7b6b5d',pale='cdb393',large=False):
 with section('Tile'):
  box((0,-.049,0),(13,.09,19),black)
  n,m=(14,20) if large else (24,35)
  for i in range(n):
   for j in range(m):
    x=(i+.5)*13/n-6.5;z=(j+.5)*19/m-9.5
    col=dark if i in (1,n-2) or j in (1,m-2) or large and (i+j)%2 else pale
    box((x,-.016,z),(13/n-.002,.032,19/m-.002),tint(col,r.uniform(.887,1.071)),'stone',.003)
    if not large and i%2 and j%2:
     with at((x-6.5/n,.0001,z-9.5/m),pi/4):box((0,0,0),(.084,.0002,.084),dark,'stone')
def indexchest(p,yaw,w=1.45,n=7,c=walnut):
 with at(p,yaw):
  tall=.14+n*.104
  box((0,tall/2,0),(w,tall,.558),c,'wood',.006,True)
  box((0,tall+.025,0),(w+.061,.05,.597),oak,'wood',.007)
  box((0,.053,0),(w+.022,.102,.581),wood,'wood',.003)
  for i in range(n):
   for s in (-1,1):
    x=s*w*.24;y=.174+i*.104
    box((x,y,.288),(w*.47,.098,.043),tint(c,r.uniform(.95,1.15)),'wood',.005)
    box((x,y,.313),(.102,.043,.006),brass,'metal',.002)
    box((x,y,.317),(.079,.028,.003),cream,'matte')
    for k in [-1,1]:
     polex=x+w*k*.132
     rod((polex,y,.301),(polex,y,.337),.009,brass)
     ball((polex,y,.34),.014,brass,'metal',8)
  return tall+.052
def maps(p):
 with at(p):
  for k in range(3):
   with at((.034*k,.002+k*.002,.016*k),-.073*k):
    box((0,0,0),(.536,.0019,.368),cream,'matte')
    for sign in [-1,1]:
     box((sign*.239,.001,0),(.002,.0002,.311),wood,'matte')
     box((0,.001,sign*.154),(.478,.0002,.002),wood,'matte')
  with at((.034*2,.009,.016*2),-.146):
   with at((-.132,.001,-.04),-pi*.5,X):
    arch((0,0,0),.051,.001,.001,ebony,'wood',start=0,stop=tau)
    for i in range(7):beam((0,0,0),(.06*sin(tau*i/7),.06*cos(tau*i/7),.0),.001,.001,walnut)
   for i in range(11):
    x=r.uniform(-.08,.196);z=r.uniform(-.113,.113)
    box((x,.0,z),(.014,.001,.011),slate,'matte')
    beam((x-.013,0,z),(.076,0,-.031),.002,.003,slate,'wood')
   for j in range(9):box((-.17,0,.058+j*.008),(r.uniform(.061,.116),.001,.001),wood)
  for i in [0,1,2]:
   z=-.19-.036*i;y=.016
   rod((-.17,y,z),(.28,y,z),.0185,pale,'matte',16)
   rod((.038,y,z),(.053,y,z),.02,wine,'hide',12)
def archive_light(p):
 with at(p):
  for s in [-1,1]:
   box((.16*s,0,0),(.02,.26,.202),black,'metal')
   rod((s*.106,.052,0),(s*.106,.052,.091),.011,brass)
  lathe((0,0,0),[(.096,-.166),(.122,-.129),(.122,.121),(.074,.164)],cream,'light',16)
  for j in [-.136,0,.136]:halo((0,j,0),.126,.008,black)
  for a in np.linspace(0,tau,6,endpoint=False):pole((.124*sin(a),0,.124*cos(a)),.264,.006,black,'metal',6)
  pole((0,.44,0),.592,.009,black,'metal')
  lamp((0,-.19,0),'ffce8d',2.14,4.88)
def archives():
 tiled();study_table()
 H=4.68;c='cba576'
 ground_west(H,'b7a183');east_cases(H,'b7a183');southwall(H)
 with section('Archive'):
  # Ceiling with dark beaded terracotta arches, side aisles and sheltered study.
  arch((0,2.843,0),3.819,.143,19.165,'d2b590','stone',1.75,48)
  for z in np.linspace(-9.29,9.29,5):
   arch((0,2.833,z),3.706,.227,.264,wood,'wood',1.619,48)
   arch((0,2.833,z),3.564,.065,.186,oak,'wood',1.502,48)
   for j in range(27):
    t=j*pi/27
    arch((0,2.833,z),3.683,.142,.287,tint('ae7651',r.uniform(.81,1.159)),'stone',1.599,3,t+.004,t+pi/27-.004)
   for s in [-1,1]:
    x=3.712*s
    if abs(z)>8.9:x=3.713*s
    if s<0 and z>4.32 and z<5.12:continue
    pier(x,0,z,2.99,.241)
    solid((x,1.5,z),(.29,3,.29))
    for y in [.085,.244,2.514,2.716,2.849]:
     box((x,y,z),(.378,.089,.378),c,'stone',.015)
    if abs(z)<5.02:
     with at((x,1.95,z),-s*pi*.5):sconce((0,0,.146))
  for s in (-1,1):
   x=5.127*s
   box((x,3.605,0),(2.73,.23,19.12),pale,'stone')
   box((s*3.764,3.151,0),(.232,.631,19.1),c,'stone')
   box((s*3.728,2.848,0),(.311,.183,19.1),wood,'wood',.012)
   for z in np.linspace(-9.218,9.218,9):
    box((x,3.419,z),(2.688,.153,.18),walnut,'wood',.009)
   # Map chests mounted in short transepts, preserving access to every case.
   for z in [-.879,1.894] if s>0 else [-7.038]:
    p=(x,0,z)
    level=indexchest(p,0,1.496,9)
    maps((x,level,z));readinglamp((x+.481,level,z-.017),.141)
  for z in [-6.71,-2.31,2.31,6.71]:
   for x in [-1.703,1.703]:
    archive_light((x,3.574,z))
  with at((0,0,-9.5)):
   for s in [-1,1]:
    x=3.19*s
    wall(x-.84,x-.52,H,pale)
    lancet(x,.518,1.31,2.581,H,pale)
    wall(x+.518,x+.85,H,pale)
    wall(5.26*s-1.275,5.26*s+1.275,H,pale)
    case_run(5.25*s-1.118,5.25*s+1.118,0,8,2)
   wall(-2.35,2.35,H,pale,3.468)
   alcove(2.35,3.5,3.47,pale,window=True)
   y=indexchest((0,0,-2.712),0,1.948,8)
   maps((0,y,-2.712));readinglamp((.621,y,-2.72))
   for s in [-1,1]:
    indexchest((1.763*s,0,-1.847),-s*pi/2,1.863,13)
  carpet(0,-.406,2.17,12.574)
  reading_corner((-3.731,0,-8.136),.263)
  globe((4.713,0,4.009))
  indexchest((4.17,0,7.699),pi,1.917,8)
  indexchest((-4.411,0,7.712),pi,1.86,8)
  table((-5.273,0,6.137),.719,.776)
  planter((-5.273,.779,6.137),.857)


def refractor(p,yaw=0):
 with at(p,yaw):
  solid((0,.71,0),(.696,1.42,.699))
  for a in [0,2*pi/3,4*pi/3]:
   with at((0,0,0),a):
    beam((.559,0,0),(.062,1.168,0),.062,.048,walnut,bevel=.004)
    rod((.562,0,0),(.489,.163,0),.034,brass)
    rod((.299,.631,0),(.0,.522,0),.012,brass)
  pole((0,1.168,0),.147,.131,brass,'metal',24)
  pole((0,1.249,0),.088,.081,black,'metal')
  rod((-.171,1.3,0),(.172,1.3,0),.065,brass)
  for s in [-1,1]:
   with at((.133*s,1.321,0),pi/2,Z):halo((0,0,0),.127,.013,brass)
  with at((0,1.325,0),-.903,X):
   lathe((0,0,0),[(.021,-.69),(.022,-.665),(.018,-.639),(.018,-.56),(.045,-.549),(.047,-.51),(.064,-.459),(.072,-.413),(.085,.617),(.079,.728)],brass,'metal',32)
   for hh,rr in [(-.538,.052),(-.424,.079),(-.15,.084),(.12,.086),(.476,.093),(.657,.094),(.749,.089)]:
    pole((0,hh,0),.051,rr,black if hh<.7 else brass,'metal',32)
   pole((0,.764,0),.013,.078,'1c495f','metal',32)
   rod((.092,-.42,0),(.092,-.048,0),.023,black)
   pole((.092,-.047,0),.026,.026,brass)
def orrery(p,s):
 with at(p):
  for radius in [s,.766*s,.488*s]:
   halo((0,0,0),radius,.013,brass,'metal',64)
  for a in [0,pi/4,pi/2,3*pi/4]:
   with at((0,0,0),a):arch((0,0,0),s,.017,.026,brass,'metal',start=0,stop=tau,n=52)
  with at((0,0,0),.414,Z):
   halo((0,0,0),s*1.097,.046,brass,'metal',60)
   halo((0,0,0),s*1.109,.013,ebony)
  pole((0,0,0),2.281*s,.018,brass)
  ball((0,0,0),s*.263,cream,'light',32)
  for i in range(6):
   a=i*2.41
   rad=([s,.766*s,.488*s][i%3])
   x=rad*sin(a);z=rad*cos(a)
   ball((x,0,z),.058+i*.0097,[brass,jade,cream,ox,'c97847',pale][i],'metal',18)
   rod((0,0,0),(x,0,z),.012,brass)
  lamp((0,-.31,0),'ffd189',2.737,5.69)
def skybridge(rear=False):
 # A cross-gallery at the northern end replaces the first room's south return.
 with section('Gallery'):
  mezz(-6.5,-4.28,-9.5,9.5)
  mezz(3.55,6.5,-9.5,-1.4)
  mezz(5.30,6.5,-1.4,4.2)
  mezz(4.28,6.5,4.2,9.5)
  mezz(-4.28,3.55,-9.5,-7.42)
  fascia((-4.28,3.2,-7.42),(-4.28,3.2,7.42 if rear else 9.47))
  fascia((-4.28,3.2,-7.42),(3.55,3.2,-7.42))
  fascia((3.55,3.2,-7.42),(3.55,3.2,-1.4))
  fascia((5.3,3.2,4.2),(5.3,3.2,-1.4))
  fascia((4.28,3.2,4.2),(5.3,3.2,4.2))
  fascia((4.28,3.2,4.2),(4.28,3.2,7.42 if rear else 9.475))
  if rear:
   mezz(-4.28,4.28,7.42,9.5)
   fascia((-4.28,3.2,7.42),(4.28,3.2,7.42))
  for x in [-5.18,5.127]:
   for z in [-6.72,-2.854,5.121,8.192]:
    sconce((x,2.73,z),True)
  for x in [-2.214,0.,2.287]:sconce((x,2.73,-8.263),True)
  for x,z in [(-4.28,-7.42),(3.55,-7.42),(3.55,-1.4),(-4.28,7.942),(4.28,7.942)]:
   pier(x,0,z,3.18)
   solid((x,1.59,z),(.309,3.18,.309))
def observatory():
 parquet();study_table()
 skybridge();stairs()
 carpet(0,-.373,3.017,10.74)
 with section('Sky'):
  with at((0,0,-9.5)):
   wall(-6.5,6.5,3.88,navy)
   wall(-6.5,-5.82,9.68,navy)
   wall(5.82,6.5,9.68,navy)
   quad((-5.87,3.87,-.037),(5.87,3.87,-.037),(5.87,9.57,-.037),(-5.87,9.57,-.037),cream,'dusk')
   for x in np.linspace(-5.791,5.791,19):
    box((x,6.635,.0),(.054,5.53,.11),brass,'metal',.005)
   for y in [3.84,4.028,5.089,6.304,7.256,8.131]:
    box((0,y,0),(11.78,.047,.119),brass,'metal',.007)
   for y in [4.02,6.314]:
    box((0,y,.0),(11.8,.083,.131),black,'metal',.005)
   arch((0,3.872,.036),4.816,.113,.142,brass,'metal',n=56)
   for s in [-1,1]:
    case_run(3.437*s-2.317,3.437*s+2.317,0,7,4)
   indexchest((0,0,.337),0,1.862,10)
   clock((0,1.762,.115),.489)
   rose((0,1.107,.678),.124)
  entrance()
  with at((0,0,9.5),pi):
   wall(-6.5,6.5,9.71,navy,8.842)
   for s in [-1,1]:
    case_run(3.922*s-2.337,3.922*s+2.337,0,7,4)
    case_run(3.922*s-2.337,3.922*s+2.337,2.704,8,4)
    cornice(3.922*s-2.337,3.922*s+2.337,5.733)
   clock((0,3.654,.174),.716)
   rose((0,6.127,.212),1.328)
  with at((-6.5,0,0),pi/2):
   wall(-9.5,9.5,3.2,navy)
   wall(-4.42,9.5,6.472,navy,3.2)
   wall(-9.5,-8.23,6.472,navy,3.2)
   case_run(-9.4,-4.166,0,7,4)
   case_run(6.119,9.46,0,7,3)
   case_run(3.999,9.44,3.2,7,4)
   case_run(-4.12,-1.38,3.2,7,2)
   cornice(-3.92,6.02,2.568)
   cornice(-1.3,3.9,5.768)
   with at((-6.325,3.2,0)):
    alcove(1.905,4.4,3.17,'67788d')
    with at((0,0,-4.4)):
     case_run(-1.729,1.729,0,7,3)
    reading_corner((-.359,0,-2.893),.532,'54453d')
    carpet(.0,-1.88,1.564,2.93)
  east_cases(6.421,navy)
  with at((6.5,0,0),-pi*.5):case_run(-9.41,9.44,3.2,7,12)
  # Telescope dome / deep blue cast iron and brass segmented ribs.
  arch((0,6.312,0),6.568,.083,19.17,navy,'metal',3.015,64)
  for s in [-1,1]:
   box((s*6.39,6.21,0),(.17,.228,19),walnut,'wood',.008)
  for a in np.linspace(.041,pi-.041,21):
   box((6.43*cos(a),6.229+2.947*sin(a),0),(.073,.09,19.08),brass,'metal',.009)
  for z in np.linspace(-9.254,9.251,6):
   arch((0,6.248,z),6.41,.132,.173,brass,'metal',2.867,54)
   arch((0,6.247,z),6.256,.18,.131,black,'metal',2.799,54)
  for z in [-5.37,-.74,4.227]:
   pole((0,7.65,z),3.043,.017,brass,'metal')
   orrery((0,5.19,z),.81 if z!=-.74 else 1.124)
  for s in [-1,1]:
   for z in [-3.62,2.213,6.916]:
    pendant(s*2.966,z,4.614,8.703)
   for z in (-5.991,5.929):
    trailing(((-4.18 if s<0 else (3.5 if z<0 else 4.2)),4.183,z),-s*pi/2,.943)
  for x in (-1.763,1.762):
   lamp((x,5.34,-8.748),'afcaff',2.17,6.86)
  refractor((-.83,3.2,-8.91),.244)
  globe((1.493,3.2,-8.991))
  globe((-3.026,0,-6.968))
  table((-1.744,0,-7.741),.914,.78)
  maps((-1.744,.78,-7.741))
  reading_corner((2.104,0,-7.982),-.663,'554643')
  reading_corner((-5.187,0,7.747),pi-.56,'3c5a54')
  planter((5.329,0,6.281),1.287)


def safebox(a,b,y=0,n=8):
 width=(b-a)
 box(((a+b)*.5,y+1.31,.187),(width,2.62,.374),black,'metal',.014,True)
 count=round(width/.486)
 for i in range(count):
  for j in range(n):
   x=a+width/count*(i+.5);cy=y+.187+j*(2.343/n)+.5*(2.343/n)
   tone=tint(r.choice(['9f845b','b58b57','9b794c','927753']),r.uniform(.76,1.05))
   box((x,cy,.389),(width/count-.018,2.343/n-.016,.064),tone,'metal',.009)
   box((x-.049,cy,.424),(.096,.036,.012),cream,'matte',.005)
   box((x+.104,cy,.427),(.046,.076,.021),brass,'metal',.009)
   ball((x+.104,cy,.441),.012,black,'metal',8)
   for j1 in [-1,1]:
    box((x-width/count*.5+.031,cy+j1*.076,.424),(.027,.058,.022),brass,'metal')
 for yy in [.096,2.581]:
  box(((a+b)/2,yy,.392),(width,.073,.114),brass,'metal',.013)
def safe_door():
 # Massive machined door on a 72-degree hinge. North passage remains open.
 with section('Safe'):
  with at((0,0,-9.38)):
   for m,rho,d,t in [(black,1.733,.081,.216),(brass,1.676,.17,.087),(slate,1.559,.158,.161),(brass,1.451,.14,.023)]:
    arch((0,1.577,d),rho,t,.237,m,'metal',n=52,start=-.979,stop=pi+.979)
   for s in [-1,1]:
    box((s*2.093,1.966,.129),(1.157,3.931,.222),slate,'metal',.008,True)
    frame((s*2.073,1.945,.253),.962,3.51,brass,'metal',.035,.019)
   for a in np.linspace(-.938,pi+.938,36):
    ball((1.739*cos(a),1.577+1.739*sin(a),.227),.028,brass,'metal',9)
   for s in [-1,1]:
    pole((1.61,1.58+s*.865,.418),.342,.132,brass,'metal')
    box((1.866,1.58+s*.865,.287),(.495,.226,.361),black,'metal',.021)
   box((0,3.611,.094),(5.121,.72,.283),slate,'metal',.013,True)
   for k in [-1,1]:
    box((0,3.672+k*.112,.241),(4.621,.017,.031),brass,'metal')
   with at((1.606,1.583,.427),1.113):
    with at((-1.39,0,0)):
     solid((0,0,0),(2.53,2.288,.344))
     with at((0,0,0),pi*.5,X):
      for rr,y,t,c in [(1.401,0,.23,black),(1.347,.133,.061,brass),(1.295,.154,.084,slate),(1.124,.206,.071,black),(1.05,.245,.047,'42545b'),(1.32,-.113,.064,slate)]:
       pole((0,y,0),t,rr,c,'metal',64)
      for v in [-1,1]:
       pole((0,.247*v,0),.282,.112,brass,'metal')
       halo((0,.374*v,0),.467,.029,brass,'metal',48)
       for j in range(8):
        a=tau*j/8
        rod((0,.374*v,0),(.466*sin(a),.374*v,.466*cos(a)),.018,brass)
     for i in range(20):
      with at((0,0,0),tau*i/20,Z):
       ball((1.227,0,.206),.038,brass,'metal',10)
       box((1.117,0,-.166),(.363,.067,.068),brass,'metal',.006)
def stand(p):
 with at(p):
  box((0,.439,0),(.669,.878,.669),navy,'stone',.021,True)
  for h in [.086,.13,.817,.876]:box((0,h,0),(.71,.032,.71),brass,'metal',.008)
  for x in [-.301,.301]:
   for z in [-.302,.302]:
    pole((x,1.252,z),.73,.011,brass)
    ball((x,1.639,z),.029,brass,'metal',10)
  box((0,1.614,0),(.624,.021,.627),brass,'metal')
  box((0,.905,0),(.607,.032,.607),wine,'hide')
  pole((0,1.011,0),.202,.046,brass,'metal')
  with at((0,1.21,0),-.28,Z):
   ball((0,0,0),.137,jade,'matte',28)
   for q in [0,pi/2]:
    with at((0,0,0),q):arch((0,0,0),.224,.018,.019,brass,'metal',start=0,stop=tau)
  lamp((0,1.544,0),'ffedc5',.192,.932)
def vault():
 tiled('536066','938b7a',True);study_table()
 H=4.281;c='576872'
 with section('Vault'):
  ground_west(H,c,False);southwall(H)
  with at((6.5,0,0),-pi/2):
   wall(-9.5,9.5,H,c)
   cornice(-7.31,-2.04,2.568)
   safebox(-9.38,-7.37)
   safebox(-1.941,1.076)
   safebox(1.159,4.121)
   case_run(4.172,9.423,0,7,4)
   for x in [-7.144,-4.623,-2.186,.35,2.89,5.42,7.86]:
    sconce((x,3.092,.074))
  with at((0,0,-9.5)):
   wall(-6.5,-2.55,H,c);wall(2.55,6.5,H,c)
   wall(-2.55,2.55,H,c,3.723)
   alcove(2.55,3.5,3.856,'647075',border=navy)
   for s in [-1,1]:
    safebox(s*4.38-1.663,s*4.38+1.663)
    with at((s*2.55,0,-1.75),-s*pi/2):safebox(-1.137,1.161)
   with at((0,0,-3.5)):
    safebox(-1.914,1.914)
   pendant(0,-1.778,2.795,3.854)
  safe_door()
  for x in [-4.385,4.385]:
   box((x,H,0),(4.244,.243,19.15),c,'stone')
   for z in [-7.456,-1.877,3.047,7.046]:
    pier(x,0,z,4.15,.221,slate)
    solid((x,1.537,z),(.29,3.074,.294))
    for v in [-1,1]:box((x+v*.128,2.064,z),(.015,3.477,.064),brass,'metal')
    box((x,.237,z),(.362,.438,.372),slate,'stone',.008)
    box((x,.49,z),(.387,.046,.38),brass,'metal',.006)
  for x in [-2.31,2.31]:
   for y,t,c1 in [(3.944,.178,navy),(4.01,.041,brass),(4.177,.169,navy)]:
    box((x,y,0),(.292,t,19.122),c1,'metal',.008)
  quad((-2.264,4.294,-9.5),(2.264,4.294,-9.5),(2.264,4.294,9.5),(-2.264,4.294,9.5),'abd2e4','sky',(1,1))
  for z in np.linspace(-9.317,9.327,9):
   box((0,4.043,z),(12.953,.199,.174),navy,'metal',.008)
   box((0,3.949,z),(12.974,.017,.076),brass,'metal',.003)
   for x in [-1.672,-.575,.575,1.672]:
    box((x,4.173,z),(.044,.083,2.372),slate,'metal')
  for z in [-6.943,-2.33,2.324,6.945]:
   for x in [-2.348,2.348]:archive_light((x,3.356,z))
  for x,z in [(-3.759,-6.92),(-3.702,3.36),(3.581,3.429),(3.669,-6.972)]:stand((x,0,z))
  # Low banks of ledger drawers flank the entry. Dark leather softens this reach of the floor.
  for x in [-4.09,4.124]:indexchest((x,0,7.827),pi,1.825,7)
  for s in [-1,1]:
   box((1.67*s,.002,0),(.033,.003,18.754),brass,'metal')
   box((1.603*s,.002,0),(.027,.003,18.754),brass,'metal')


def sunburst():
 # Full-thickness quatrefoil leadwork and radiating coloured fanlights.
 rad=2.356
 with at((0,6.335,.03)):
  for a,t,g in [(rad+.181,.274,wood),(rad+.292,.049,edge),(rad+.117,.062,gilt),(rad+.063,.079,ebony),(rad-.024,.057,brass),(rad*.839,.057,wood),(rad*.789,.022,brass),(rad*.346,.092,walnut),(rad*.309,.042,brass)]:
   arch((0,0,0),a,t,.241 if g==wood else .218,g,'wood' if g in [wood,walnut] else 'metal',start=0,stop=tau,n=84)
  for n in range(16):
   angle=tau*n/16
   with at((0,0,0),angle,Z):
    beam((.783,0,.017),(rad+.021,0,.017),.067,.135,walnut,bevel=.005)
    beam((.783,0,.102),(rad+.021,0,.102),.018,.029,brass)
    with at((0,0,-.042),pi/16,Z):
     for side in [-1,1]:
      beam((.793,0,.008),(1.511,.254*side,.008),.038,.088,wood)
     arch((1.489,0,0),.259,.041,.093,wood,n=14,start=-pi/2,stop=pi/2)
     arch((2.169,0,.024),.128,.029,.055,brass,start=0,stop=tau,n=16)
  rose((0,0,.126),.722)
  # Adapt the glass to individual sectors.
  for j in range(64):
   a=tau*j/64;b=tau*(j+1)/64
   u=np.array([cos(a),sin(a),0]);v=np.array([cos(b),sin(b),0])
   for q,e,c in [(.001,.779,'fff1ad'),(.779,1.923,['d0faff','fffbe6','ffce7e','f7c8ab'][j//4%4]),(1.923,rad+.01,['b2e3f5','ffa887','ffdf91','96d7d9'][j%4])]:
    quad(u*q-Z*.156,u*e-Z*.156,v*e-Z*.156,v*q-Z*.156,c,'sky')
  # Squared stone frame outside the rose, with no shadow leakage through the wall.
  for j in range(96):
   a=tau*j/96;b=tau*(j+1)/96
   u=np.array([cos(a),sin(a),0]);v=np.array([cos(b),sin(b),0])
   aa=2.77/max(abs(u[0]),abs(u[1]));bb=2.77/max(abs(v[0]),abs(v[1]))
   quad(u*rad,u*aa,v*bb,v*rad,'e9cc9e','stone')
def aula(p):
 with at(p):
  for s in [-1,1]:
   with at((s*1.093,0,0)):
    gamechair((0,0,0),-s*pi/2)
  table((0,0,0),1.155,.779)
  maps((0,.781,0))
  teacup((.289,.781,.306))
  readinglamp((-.341,.783,-.137),.169)
def long_hall():
 parquet();study_table()
 skybridge(True);stairs();entrance()
 H=10.785;shade='e6c899'
 with section('Great'):
  with at((0,0,-9.5)):
   wall(-6.5,6.5,3.575,shade)
   wall(-6.5,6.5,H,shade,9.095)
   sunburst()
   for s in [-1,1]:
    x=s*4.432
    wall(x-1.666,x-.885,9.128,shade,3.568)
    wall(x+.885,x+1.665,9.129,shade,3.568)
    wall(s*6.294-.235,s*6.294+.235,9.11,shade,3.556)
    lancet(x,.885,4.003,6.651,9.108,shade,wood,'ffd38c')
    case_run(s*3.701-2.168,s*3.701+2.168,0,7,3)
    pier(s*2.817,3.2,.255,6.147,.284)
    sconce((s*2.817,4.971,.483))
    sconce((s*2.817,7.676,.483))
  with at((0,0,9.5),pi):
   wall(-6.5,6.5,H,shade,8.84)
   for s in [-1,1]:
    case_run(s*3.993-2.059,s*3.993+2.059,0,7,3)
   case_run(-5.91,5.91,3.2,12,9)
   clock((0,8.706,.28),.745)
  for s in [-1,1]:
   with at((s*6.5,0,0),-s*pi/2):
    if s<0:
     wall(-9.5,-7.892,8.272,shade)
     lancet(-6.037,1.855,1.198,5.75,8.272,shade)
     wall(-4.182,9.5,8.272,shade)
     case_run(-9.33,-8.152,0,7,1);case_run(6.103,9.341,0,7,2)
     case_run(-3.899,-1.332,3.2,11,2)
     case_run(3.928,9.316,3.2,11,4)
     cornice(-3.903,6.03,2.568)
     cornice(-1.307,3.907,5.768)
     case_run(-1.302,3.902,5.952,4,4)
    else:
     wall(-9.5,9.5,8.272,shade)
     case_run(-9.448,-7.323,0,7,2)
     case_run(-2.035,9.44,0,7,9)
     case_run(-9.445,9.44,3.2,11,14)
     cornice(-7.31,-2.08,2.568)
  mantel(height=2.864,stone='ceb08f')
  lamp((0,2.51,-7.34),'ffce8d',2.67,5.24)
  for s in [-1,1]:
   club((s*2.143,0,-7.96),-s*1.387,c='5d472e' if s<0 else '4c5040')
   table((s*1.679,0,-8.447),.618,.615)
   planter((s*3.331,0,-8.797),.867)
   teacup((s*1.693,.618,-8.413))
   for z in [-5.22,-1.002,5.82]:
    if s>0 and z<-.99 and z>-2:continue
    x=3.51 if s>0 and z<0 else 4.21*s
    trailing((x,4.193,z),-s*pi*.5,1.298)
  carpet(0,-.29,4.866,12.445)
  carpet(0,-7.578,1.338,3.316,.004,pi*.5)
  carpet(0,8.418,1.691,7.23,3.206,pi*.5)
  # Graduated rib vault and side bays. A secondary set of diagonal ribs intersects each vault.
  arch((0,7.109,0),4.373,.21,19.17,'edd5a6','stone',3.495,56)
  for x in [-5.307,5.307]:
   box((x,7.85,0),(2.497,.19,19.077),shade,'stone')
   box((x*.805,7.464,0),(.315,.79,19.121),wood,'wood',.011)
   box((x*.79,7.152,0),(.32,.192,19.072),oak,'wood',.009)
  for z in np.linspace(-9.167,9.167,5):
   arch((0,7.102,z),4.162,.176,.234,wood,'wood',3.282,48)
   arch((0,7.094,z),4.038,.057,.182,edge,'wood',3.155,48)
   for s in [-1,1]:
    x=s*4.202
    if s==1 and -1.4<z<4.2:
     beam((x,5.946,z),(6.192,4.49,z),.178,.19,wood,bevel=.011)
     box((x,6.52,z),(.226,1.374,.221),walnut,'wood',.008)
    else:
     pier(x,3.2,z,4.037,.246)
    if z<9.157:
     with at((x,5.318,z+2.293),pi/2):
      arch((0,0,0),2.271,.182,.211,walnut,'wood',1.746)
      arch((0,-.003,0),2.137,.049,.186,brass,'metal',1.617)
    for sf in [-1,1]:
     rod((x+sf*.096,5.227,z),(x+sf*.096,7.09,z),.021,brass)
   if abs(z)<8:
    for y in [7.333,8.879]:
     x=4.16*sqrt(1-((y-7.088)/3.355)**2)
     beam((-x,y,z),(x,y,z),.108,.122,oak,bevel=.008)
    for s in [-1,1]:beam((3.889*s,7.3,z),(2.289*s,9.577,z),.103,.109,wood,bevel=.007)
    box((0,9.501,z),(.117,1.827,.117),wood)
    ball((0,8.779,z),.112,brass,'metal')
  for x in [-2.01,2.016]:
   for z in [-4.583,0.,4.583]:
    chandelier(x,5.052,z,7.367,.427,6)
  for z in [-7.42,7.42]:
   for s in [-1,1]:
    sloc=3.31*s
    sconce((sloc,3.516,z+.111 if z<0 else z-.111))
  reading_corner((-4.98,0,7.561),2.446,'423937')
  reading_corner((5.052,0,7.246),3.894,'406053')
  globe((-5.343,0,5.017))
  planter((5.916,0,4.873),1.185)
  table((-5.507,0,-7.342),.731,.691)
  planter((-5.507,.696,-7.342),1.082)
if __name__=='__main__':run()

