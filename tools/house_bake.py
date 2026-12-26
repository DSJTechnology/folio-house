"""Folio House | measured joinery and environmental art
Build from root using Python 3 + numpy. Repack with Godot and tools/house_pack.gd.
Right-handed coordinates Y up. All dimensions in metres. UVs measured along grain.
"""
import sys,math
sys.path.insert(0,'tools/house_lib')
import numpy as np
from pathlib import Path
import json, struct, random, functools
from contextlib import contextmanager
from math import sin,cos,pi,tau,sqrt,atan2,hypot
from collections import defaultdict
from functools import lru_cache
r=random.Random()
Y=np.array([0.,1.,0.])
X=np.array([1.,0.,0.])
Z=np.array([0.,0.,1.])
def norm(v):
 return v/np.maximum(1e-8,np.linalg.norm(v,axis=-1,keepdims=True))
def mx(axis,ang):
 x,y,z=axis;c=cos(ang);s=sin(ang);k=1-c
 return np.array([[c+x*x*k,x*y*k-z*s,x*z*k+y*s],[y*x*k+z*s,c+y*y*k,y*z*k-x*s],[z*x*k-y*s,z*y*k+x*s,c+z*z*k]])
def setup(room):
 global data,M,T,meta,zone,R
 R=room
 zone='Shell'
 r.seed(21341+R)
 data=defaultdict(list)
 M=np.eye(3)
 T=np.zeros(3)
 meta=dict(runs=[],colliders=[],lights=[],fires=[],props=[],dust=[])
@contextmanager
def at(p,angle=0,axis=Y):
 global M,T
 prev=M,T
 T=T+M@p
 if isinstance(angle,np.ndarray):M=M@angle
 elif angle:M=M@mx(axis,angle)
 yield
 M,T=prev
@contextmanager
def section(name):
 global zone
 o=zone;zone=name
 yield
 zone=o
def solid(p,size):
 meta['colliders'].append([(M@p+T).tolist(),list(size),M.tolist()])
def lamp(p,col,power,radius):
 meta['lights'].append([(M@p+T).tolist(),col,power,radius])
def row(p,width):
 meta['runs'].append([(M@p+T).tolist(),atan2(M[0,2],M[0,0]),width])
def rgb(c):
 return np.array(list(bytes.fromhex(c)))/255 if isinstance(c,str) else np.asarray(c)
def tint(c,m):
 return rgb(c)*m
def add(mat,v,n,uv,f,c):
 v=np.asarray(v);n=np.asarray(n)
 if n.ndim==1:n=np.broadcast_to(n,v.shape)
 co=rgb(c)
 rgba=np.broadcast_to(co,v.shape)
 data[(zone,mat)].append((v@M.T+T,n@M.T,uv,rgba,f))
def quad(p0,p1,p2,p3,c,mat='wood',s=None,uv=None):
 v=np.array([p0,p1,p2,p3])
 u=v[1]-v[0];w=v[3]-v[0]
 if uv is None:
  a,b=(np.linalg.norm(u),np.linalg.norm(w)) if s is None else s
  uv=[(0,0),(a,0),(a,b),(0,b)]
 add(mat,v,norm(np.cross(u,w)),uv,[[0,2,1],[2,0,3]],c)
@lru_cache(maxsize=1024)
def lump(sx,sy,sz,b,axis):
 half=np.array([sx,sy,sz])*.5; b=min(b,np.min(half)*.7)
 vert=[];uv=[];nor=[];tri=[]
 def face(v,n):
  a=len(vert)
  tri.extend([(a,a+i+1,a+i) for i in range(1,len(v)-1)])
  vert.extend(v);nor.extend([n]*len(v))
  # Grain follows longest in-plane dimension except on deliberate transverse ends.
  h=sorted(range(3),key=lambda k:-half[k])
  if axis>=0:h.remove(axis);h.insert(0,axis)
  major=np.argmax(abs(n))
  h.remove(major)
  uv.extend(v[:,h]/[1.48,.71])
 axes=np.eye(3)
 for i in range(3):
  j=(i+1)%3;k=(i+2)%3
  for s in [1,-1]:
   n=axes[i]*s
   u=axes[j]*(half[j]-b);v=axes[k]*(half[k]-b)*s
   face(np.array([-u-v,u-v,u+v,-u+v])+n*half[i],n)
   if b:
    for t in [1,-1]:
     n2=axes[j]*t
     c=n*(half[i]-b)+n2*(half[j]-b)
     # n x n2 = s*t*axis[k]. Towards n2, then +k.
     face(c+np.array([n*b-v*t,n2*b-v*t,n2*b+v*t,n*b+v*t]),(n+n2)*.7071)
 if b:
  for x in [-1,1]:
   for y in [-1,1]:
    for z in [-1,1]:
     s=np.array([x,y,z]);pts=(half-b)*s+b*axes*s
     face(pts[::x*y*z],s*.57735)
 return tuple(map(np.asarray,(vert,nor,uv,tri)))
def box(p,size,c,mat='wood',b=.0,solid_shape=False,axis=-1):
 v,n,uv,f=lump(*size,b,axis)
 add(mat,v+p,n,uv+[r.random(),r.random()],f,c)
 if solid_shape:solid(p,size)
def beam(a,b,w,d,c,mat='wood',bevel=0):
 a=np.asarray(a);b=np.asarray(b)
 up=norm(b-a);x=norm(np.cross(up,Z if abs(up[2])<.97 else X));z=np.cross(x,up)
 with at((a+b)/2,np.stack([x,up,z],axis=1)): box((0,0,0),(w,np.linalg.norm(b-a)+.001,d),c,mat,bevel)
@lru_cache(maxsize=1024)
def grid(m,n,flip=False):
 p=np.arange(m*n).reshape(m,n)[:-1,:-1].flatten()
 f=np.concatenate([np.stack([p,p+n+1,p+1],-1),np.stack([p,p+n,p+n+1],-1)])
 return f[:,::-1] if flip else f
def skin(v,c,mat='wood',uvscale=(1,1),flip=False,normal=None,uv=None):
 m,n,_=v.shape
 if normal is None:
  a,b=np.gradient(v,axis=(0,1))
  normal=norm(np.cross(b,a))*(-1 if flip else 1)
 if uv is None:
  u,w=np.meshgrid(np.linspace(0,uvscale[0],n),np.linspace(0,uvscale[1],m))
  uv=np.stack([u,w],axis=-1)
 add(mat,v.reshape(-1,3),normal.reshape(-1,3),uv.reshape(-1,2),grid(m,n,flip),c)
@lru_cache(maxsize=512)
def spun(profile,sides):
 # Cross section is listed bottom-to-top. Radius then elevation.
 rad,y=np.asarray(profile).T
 a=np.linspace(0,tau,sides+1)
 v=np.stack((np.outer(rad,np.cos(a)),y[:,None]*np.ones_like(a),np.outer(rad,-np.sin(a))),axis=-1)
 dr,dy=np.gradient(rad),np.gradient(y)
 n=norm(np.stack((np.outer(dy,np.cos(a)),np.outer(-dr,np.ones_like(a)),np.outer(dy,-np.sin(a))),axis=-1))
 uv=np.stack(np.meshgrid(a*max(rad),y),axis=-1)
 return v,n,uv
def lathe(p,profile,c,mat='wood',sides=16,sx=1,sz=1):
 v,n,uv=spun(tuple(profile),sides)
 scale=np.array([sx,1,sz])
 skin(v*scale+p,c,mat,normal=n if sx==1 and sz==1 else norm(n/scale),uv=uv)
def pole(p,h,rad,c,mat='wood',sides=12):
 lathe(p,[(.0001,-h/2),(rad,-h/2),(rad,-h/2+.001),(rad,h/2-.001),(rad,h/2),(.0001,h/2)],c,mat,sides)
def rod(a,b,rad,c,mat='metal',sides=10):
 a=np.asarray(a);b=np.asarray(b)
 up=norm(b-a);x=norm(np.cross(up,Z if abs(up[2])<.97 else X));z=np.cross(x,up)
 with at((a+b)/2,np.stack([x,up,z],axis=1)):pole((0,0,0),np.linalg.norm(b-a),rad,c,mat,sides)
def ball(p,rad,c,mat='wood',sides=14,scale=(1,1,1)):
 a=np.linspace(.001,pi-.001,2+sides//2)
 lathe(p,list(zip(rad*np.sin(a),-scale[1]*rad*np.cos(a))),c,mat,sides,scale[0],scale[2])
def arch(p,rad,t,d,c,mat='wood',h=0,n=36,start=0,stop=pi):
 if not h:h=rad
 a=np.linspace(start,stop,n+1)
 def ring(dr,dz):return np.stack([(rad+dr)*np.cos(a),(h+dr)*np.sin(a),np.full_like(a,dz)],axis=-1)+p
 u=ring(t*.5,d*.5);v=ring(-t*.5,d*.5);w=ring(-t*.5,-d*.5);q=ring(t*.5,-d*.5)
 for i,j in [(u,v),(v,w),(w,q),(q,u)]:
  skin(np.stack((i,j)),c,mat,(rad*(stop-start)/1.45,t))
def save():
 path=Path('art/house')/('hall%d.bin'%R)
 path.parent.mkdir(exist_ok=True,parents=True)
 with path.open('wb') as f:
  payload=json.dumps(meta).encode()
  f.write(struct.pack('<II',len(payload),len(data)))
  f.write(payload)
  nt=0
  for (z,mat),pieces in data.items():
   p,n,uv,co,tri=zip(*pieces)
   i=np.cumsum([0]+[len(x) for x in p[:-1]])
   tris=np.concatenate([x+j for x,j in zip(tri,i)]).astype('<i4')
   nt+=len(tris);v=np.concatenate(p);n=np.concatenate(n);uv=np.concatenate(uv)
   assert np.isfinite(v).all() and np.isfinite(n).all() and np.isfinite(uv).all()
   # Precompute UV tangents from derivatives, average across curved ornaments only.
   a,b,c=tris.T
   a1=v[b]-v[a];a2=v[c]-v[a];d1=uv[b]-uv[a];d2=uv[c]-uv[a]
   d=d1[:,0]*d2[:,1]-d2[:,0]*d1[:,1]
   u=norm((a1*d2[:,1,None]-a2*d1[:,1,None])*np.sign(d)[:,None])
   w=norm((a2*d1[:,0,None]-a1*d2[:,0,None])*np.sign(d)[:,None])
   tang=np.zeros_like(v);bit=np.zeros_like(v)
   for col in tris.T:
    np.add.at(tang,col,u);np.add.at(bit,col,w)
   tang=norm(tang-(n*tang).sum(-1,keepdims=True)*n)
   bad=np.linalg.norm(tang,axis=-1)<.1
   tang[bad]=norm(np.cross(n[bad],[.28,.57,.82]))
   sign=np.where((np.cross(n,tang)*bit).sum(-1)<0,-1.,1.)
   srgb=np.clip(np.concatenate(co),0,1)
   linear=np.where(srgb>.04045,((srgb+.055)/1.055)**2.4,srgb/12.92)
   mats=np.column_stack([linear,np.ones(len(v))])
   name=(z+'_'+mat).encode()
   f.write(struct.pack('<III',len(name),len(v),len(tris)))
   f.write(name)
   for x in [v,n,np.column_stack([tang,sign]),uv,mats]:f.write(x.astype('<f4').tobytes())
   f.write(tris.tobytes())
 print(path, len(data),'batches',nt,'tris',len(meta['runs']),'rows', round(path.stat().st_size/1e6,1),'MB raw')
# Finishes in sRGB before grain and lighting.
oak='996044';edge='bd8553';ebony='502d24';wood='70412e';walnut='81492e';brass='ddad58';gilt='f6cf7d';black='39302c';cream='eee1c5';ox='984127';fern='356054';wine='702336'


def wall(a,b,h,shade=cream,y=0):
 if b-a>.001 and h>y:
  box(((a+b)/2,(y+h)/2,-.118),(b-a,h-y,.235),shade,'stone')
def frame(p,w,h,c,mat='wood',t=.035,d=.022):
 x,y,z=p
 for s in [-1,1]:
  box((x+s*(w-t)*.5,y,z),(t,h,d),c,mat,.003)
  box((x,y+s*(h-t)*.5,z),(w-2*t,t,d),c,mat,.003)
def panel(x,y,z,w,h,c=oak):
 box((x,y,z),(w,h,.055),c,'wood',.003)
 for gap,th,shade,d in [(.016,.032,wood,.035),(.073,.021,edge,.046),(.115,.013,walnut,.041)]:
  frame((x,y,z+d),w-gap,h-gap,shade,'wood',th,.022)
def wainscot(a,b,h=1.25):
 n=max(1,round((b-a)/.76));w=(b-a)/n
 for i in range(n):
  panel(a+(i+.5)*w,h/2,.022,w-.006,h)
 for y,t,d,c in [(.061,.122,.115,wood),(.132,.018,.131,edge),(h-.08,.112,.115,wood),(h,.062,.144,oak),(h+.035,.013,.148,edge)]:
  box(((a+b)/2,y,d*.5),(b-a,t,d),c,'wood',.005)
def lancet(x,rad,base,top,walltop,shade=cream,border=wood,sky='ffffff',fac=.72):
 with at((x,0,0)):
  wall(-rad,rad,base,shade)
  # curved spandrels above opening
  a=np.linspace(0,pi,41)
  arc=np.stack([rad*np.cos(a),top+rad*np.sin(a),np.zeros_like(a)],axis=-1)
  rect=arc.copy();rect[:,1]=walltop
  skin(np.stack([arc,rect]),shade,'stone',(2*rad,1.5),True)
  # tree canopy just beyond the frame, left unshadowed
  u=.5+x/14
  v=.91-(top+rad-base)/8
  quad((-rad,base,-.16),(rad,base,-.16),(rad,top+rad,-.16),(-rad,top+rad,-.16),sky,'garden',uv=[(u-rad/14,.91),(u+rad/14,.91),(u+rad/14,v),(u-rad/14,v)])
  m=(base+top)/2
  for r1,t,d,k,c in [(rad+.101,.192,.22,-.01,border),(rad+.208,.036,.143,.026,oak),(rad+.165,.039,.159,.048,edge),(rad+.13,.021,.167,.026,ebony),(rad+.041,.07,.208,.04,walnut),(rad+.01,.027,.23,.048,edge),(rad-.022,.044,.12,-.042,black)]:
   arch((0,top,k),r1,t,d,c,n=32)
   for s in [-1,1]:box((s*r1,m,k),(t,top-base,d),c,'wood',.004)
  # curved fan and radial leadwork
  for j in [0,.48,.96]:
   if j: arch((0,top,-.045),rad*j,.036 if j<.9 else .019,.065,wood if j<.9 else brass,'wood' if j<.9 else 'metal',n=24)
  for i in range(1,10):
   a=i*pi/10
   start=.48 if i not in (5,) else 0.
   beam((start*rad*cos(a),top+start*rad*sin(a),-.06),(rad*cos(a),top+rad*sin(a),-.06),.023 if i!=5 else .057,.05,black)
   if i%2:
    xx=.76*rad*cos(a);yy=top+.76*rad*sin(a)
    with at((xx,yy,-.052),a,Z):frame((0,0,0),.19,.19,brass,'metal',.016,.033)
  # sash and astragals
  for j in range(-3,4):
   box((j*rad/4,m,-.043),(.061 if j==0 else .021,top-base,.102 if j==0 else .055),wood)
  n=2*round((top-base)/.83)
  for j in range(1,n+1):
   big=j==n or j==n//2
   box((0,base+(top-base)*j/n,-.036),(2*rad,.074 if big else .025,.126 if big else .06),wood)
  for j in [-1,1]:
   box((j*(rad+.1),top,.046),(.267,.074,.228),oak,'wood',.005)
   box((j*(rad+.1),top-.051,.056),(.225,.034,.209),edge)
  for y,w,d,t,c in [(base-.053,.31,.36,.09,oak),(base-.114,.23,.27,.041,edge),(base-.162,.24,.22,.045,wood)]:
   box((0,y,.026),(rad*2+w,t,d),c,'wood',.006)
def endwall():
 with section('Glazing'),at((0,0,-9.5)):
  windows=[(-2.63,1.05,5.65),(0,1.29,6.02),(2.63,1.05,5.65)]
  prev=-6.5
  for x,rad,top in windows:
   wall(prev,x-rad,8.85)
   lancet(x,rad,1.49,top,8.85)
   prev=x+rad
  wall(prev,6.5,8.85)
  wainscot(-3.97,3.97,1.23)
def entrance():
 with section('Door'),at((0,0,9.5),pi):
  wall(-6.5,6.5,8.85)
  wainscot(-6.5,-1)
  wainscot(1,6.5)
  box((0,1.26,.026),(2.2,2.52,.062),ebony)
  for s in [-1,1]:
   box((.489*s,1.18,.068),(.967,2.36,.058),walnut,'wood',.01)
   for y,h in [(.493,.69),(1.59,1.21)]:
    panel(.489*s,y,.1,.79,h,wood)
    frame((.489*s,y,.154),.56,h-.24,brass,'metal',.009,.012)
   box((.09*s,.99,.119),(.083,.302,.046),brass,'metal',.009)
   ball((.09*s,1.047,.182),.047,gilt,'metal')
   for dx,t,c in [(1.05,.147,wood),(1.115,.031,oak),(1.008,.021,brass)]:
    box((s*dx,1.225,.079),(t,2.45,.15),c,'wood',.004)
  for j,col in enumerate((oak,wood,edge,ebony)):
   box((0,2.41+.053*j,.051),(2.28+.03*j,.049,.245+.032*j),col,'wood',.005)
  for s in [-1,1]:
   sconce((s*1.42,1.98,.045))
def parquet():
 with section('Floor'):
  # Long floor planks with contrasting parquet border
  box((0,-.053,0),(13,.092,19),ebony)
  for i in range(74):
   x=-6.5+13*(i+.5)/74
   start=-9.5
   while start<9.5:
    end=min(9.5,start+(r.uniform(.7,2.3) if start==-9.5 else r.uniform(1.85,3.36)))
    box((x,-.021,(start+end)/2),(13/74-.0011,.042,end-start),tint('bc7b4c',r.uniform(.83,1.1)),'floor',.0019)
    start=end
  for x in (-2.06,2.06,-2.204,2.204):
   box((x,.0006,0),(.024,.001,19),ebony,'floor')
  for x in (-2.13,2.13):box((x,.0007,0),(.11,.001,19),oak,'floor',axis=0)
def carpet(x,z,w,l,y=.005,angle=0):
 with at((x,y,z),angle):
  box((0,-.004,0),(w,.007,l),wine,'hide')
  quad((-w/2,0,l/2),(w/2,0,l/2),(w/2,0,-l/2),(-w/2,0,-l/2),'fce7df','rug',(1,1))
  for s in [-1,1]:
   for p in np.linspace(-w*.49,w*.49,int(w/.019)):
    a=r.uniform(.042,.075)
    box((p,-.0021,s*(l+a)/2),(.012,.004,a),tint(cream,r.uniform(.7,1)),'matte')
def pier(x,y,z,h,w=.24,c=wood):
 box((x,y+h/2,z),(w,h,w),c,'wood',.012)
 for i in [-1,1]:
  for j in [-1,1]:
   box((x+i*w*.41,y+h/2,z+j*w*.41),(w*.23,h,w*.23),oak,'wood',.01)
 for dy,t,s,m in [(.146,.292,1.29,c),(.3,.055,1.4,walnut),(.34,.033,1.23,edge),(h-.167,.06,1.27,oak),(h-.109,.045,1.37,edge),(h-.046,.089,1.53,wood)]:
  box((x,y+dy,z),(w*s,t,w*s),m,'wood',.006)
def clock(p,rad):
 # An enamel gallery dial with star division and turned brass hands.
 with at(p):
  with at((0,0,0),pi*.5,X):
   pole((0,.025,0),.067,rad*1.144,wood,'wood',56)
   pole((0,.058,0),.014,rad,'ede1bc','matte',64)
   lathe((0,0,0),[(rad*1.091,.053),(rad*1.136,.082),(rad*1.121,.089),(rad*1.047,.089),(rad,.084),(.982*rad,.063)],brass,'metal',64)
   pole((0,.072,0),.014,rad*.53,'254738','plain',48)
  for a in np.linspace(0,tau,60,endpoint=False):
   large=abs(sin(6*a))<.02
   with at((0,0,0),a,Z):
    box((0,rad*(.826 if large else .914),.068),(.022 if large else .006,rad*(.215 if large else .08),.005),ebony,'plain')
    if large:
     ball((0,rad*.629,.07),rad*.023,brass,'metal',6)
  for length,ang in [(.82,-1.17),(.59,1.52)]:
   with at((0,0,.084),ang,Z):
    box((0,rad*length*.44,0),(.019,rad*length,.009),black,'metal')
    box((0,rad*length*.282,.006),(.006,rad*length*.67,.004),brass,'metal')
    ball((0,rad*length*.64,0),rad*.05,wood,'metal',8)
  ball((0,0,.103),rad*.062,brass,'metal')
def cornice(a,b,h):
 w=b-a;m=(a+b)/2
 box((m,h+.153,.142),(w,.32,.283),wood,'wood')
 for y,t,d,c in [(.043,.061,.395,oak),(.084,.017,.404,edge),(.25,.023,.392,edge),(.29,.046,.448,oak)]:
  box((m,h+y,d/2),(w,t,d),c,'wood',.004)
 n=round(w/.35)
 for j in range(n):
  box((a+w*(j+.5)/n,h+.154,.315),(w/n*.92,.12,.041),walnut,'wood',.005)
  box((a+w*(j+.5)/n,h+.154,.334),(w/n*.82,.071,.015),wood,'wood',.003)
def cases(x,y,w,n=7):
 # Fixed cabinetry is used only away from interactive bays.
 pitch=.354;h=pitch*n+.19
 box((x,y+h/2,.041),(w,h,.082),ebony)
 for s in [-1,1]:
  box((x+s*(w/2-.033),y+h/2,.183),(.066,h,.366),wood,'wood',.004)
  box((x+s*(w/2-.033),y+h/2,.38),(.069,h,.054),oak,'wood',.008)
 for j in range(n+1):
  bottom=y+.106+j*pitch
  box((x,bottom,.205),(w-.117,.034,.32),walnut,'wood',.003)
  box((x,bottom-.005,.371),(w-.12,.039,.023),oak,'wood',.003)
  box((x,bottom,.384),(w-.122,.005,.006),brass,'metal')
  if j<n:row((x,bottom+.017,.215),w-.154)
 for q,t,d,c in [(y+.041,.082,.425,wood),(y+h-.055,.1,.436,oak),(y+h,.033,.454,edge)]:
  box((x,q,d*.5),(w,t,d),c,'wood',.006)
 solid((x,y+h/2,.201),(w,h,.402))
def case_run(a,b,y,n,count):
 for i in range(count):cases(a+(i+.5)*(b-a)/count,y,(b-a)/count,n)
def sidewalls():
 for s in [-1,1]:
  with section('East' if s==1 else 'West'),at((s*6.5,0,0),-s*pi/2):
   if s<0:
    # Western reading window close to the entry
    wall(-9.5,-7.8,7.52)
    lancet(-6.17,1.63,1.03,3.55,7.52)
    wall(-4.54,-3.94,7.52)
    lancet(-2.76,1.18,3.74,5.44,7.52)
    wall(-1.58,3.88,7.52)
    lancet(5.31,1.43,3.65,5.68,7.52)
    wall(6.74,9.5,7.52)
    case_run(-9.43,-8.04,0,7,1)
    case_run(6.08,9.43,0,7,3)
    cornice(-3.95,6.016,2.568)
    wainscot(-7.87,-4.46,.885)
    cornice(-1.3,3.9,5.768)
    case_run(-9.43,-7.99,3.2,10,1)
    case_run(7.,9.43,3.2,10,2)
    for a in [-3.986,-1.446,3.86,6.89]:
     pier(a,3.2,.071,3.68,.121)
   else:
    wall(-9.5,9.5,7.52)
    cornice(-7.307,-2.05,2.568)
    case_run(-9.43,-7.32,0,7,2)
    case_run(4.38,9.43,0,7,4)
    case_run(-9.43,9.43,3.2,10,14)
    if R!=1:wainscot(-2.05,4.29)
 for s in [-1,1]:
  with at((0,0,-9.5)):
   x=5.16*s
   case_run(x-.9,x+.9,0,7,2)
   case_run(x-.9,x+.9,3.2,10,2)
 with at((0,0,9.5),pi):
  for s in [-1,1]:
   x=3.96*s
   case_run(x-1.99,x+1.99,0,7,3)
  case_run(-6.01,6.01,3.2,10,10)


def newel(x,y,z):
 box((x,y+.508,z),(.12,1.016,.12),oak,'wood',.012)
 for q,h,w in [(.16,.32,.145),(.33,.032,.155),(.893,.047,.154),(.941,.043,.177)]:
  box((x,y+q,z),(w,h,w),wood,'wood',.005)
 pole((x,y+.976,z),.034,.067,brass,'metal')
 ball((x,y+1.046,z),.071,walnut)
 ball((x,y+1.112,z),.026,brass,'metal')
spindle=((.035,.064),(.034,.169),(.023,.203),(.026,.221),(.04,.255),(.039,.299),(.023,.33),(.021,.362),(.029,.374),(.021,.397),(.016,.537),(.021,.619),(.029,.635),(.02,.658),(.027,.704),(.034,.747),(.02,.783),(.032,.81),(.033,.93))
def baluster(p,q,stair=0):
 a=np.array(p);b=np.array(q);v=b-a
 n=round(hypot(v[0],v[2])/.154)
 if not n:return
 for dy,w,d,c in [(.046,.094,.1,wood),(.103,.014,.082,edge),(.928,.064,.072,walnut),(.967,.027,.098,oak),(.986,.011,.064,edge)]:
  beam(a+Y*dy,b+Y*dy,w,d,c,bevel=.006)
 for i in range(n+1):
  x=a+v*(i/n)
  if i in (0,n) or i%13==0 and n-i>3:newel(*x)
  else:
   with section('Turned'):lathe(x,spindle,wood,'wood',8)
 w=np.linalg.norm(v)
 u=norm(v);z=norm(np.cross(u,Y))
 with at((a+b)/2,np.stack([u,np.cross(z,u),z],axis=1)):
  solid((0,.464,0),(w,.99,.104))
def fascia(p,q):
 a=np.array(p);b=np.array(q)
 for dy,w,d,c in [(-.153,.286,.201,wood),(-.028,.065,.243,oak),(-.21,.043,.237,walnut),(-.254,.023,.225,edge),(-.316,.06,.172,oak),(-.353,.021,.126,edge),(-.139,.015,.213,brass)]:
  beam(a+Y*dy,b+Y*dy,w,d,c,'metal' if c==brass else 'wood',.004)
 baluster(p,q)
def mezz(x0,x1,z0,z1):
 w=x1-x0;l=z1-z0;cx=(x0+x1)/2;cz=(z0+z1)/2
 box((cx,3.066,cz),(w,.258,l),wood,'wood',.003)
 solid((cx,3.07,cz),(w,.26,l))
 n=round(w/.168)
 for i in range(n):
  box((x0+(i+.5)*w/n,3.192,cz),(w/n-.002,.016,l),tint(oak,r.uniform(.86,1.12)),'floor',.002)
 for z in np.linspace(z0,z1,max(2,round(l/.79))):
  box((cx,2.912,z),(w,.064,.109),walnut,'wood',.005)
def gallery():
 with section('Galleries'):
  mezz(-6.5,-4.28,-9.5,9.5)
  mezz(-4.28,4.28,7.42,9.5)
  mezz(3.55,6.5,-9.5,-1.4)
  mezz(5.30,6.5,-1.4,4.2)
  mezz(4.28,6.5,4.2,9.5)
  fascia((-4.28,3.2,-9.47),(-4.28,3.2,7.42))
  fascia((-4.28,3.2,7.42),(4.28,3.2,7.42))
  fascia((4.28,3.2,7.42),(4.28,3.2,4.2))
  fascia((4.28,3.2,4.2),(5.3,3.2,4.2))
  fascia((5.3,3.2,4.2),(5.3,3.2,-1.4))
  fascia((3.55,3.2,-9.47),(3.55,3.2,-1.4))
  # Brass edging and lateral joists
  for x in [-5.08,5.09]:
   for z in [-6.33,-3.07,1.56,6.97]:
    sconce((x,2.73,z),True)
  for x in (-4.28,4.28):
   for z in (-9.235,7.39):
    pier(x,0,z,3.1)
    solid((x,1.5,z),(.31,3,.31))
  pier(3.55,0,-1.4,3.12)
  solid((3.55,1.52,-1.4),(.31,3.04,.31))
def stairs():
 with section('Stair'):
  x=4.425
  run=5.6;rise=3.2
  for j in range(19):
   q=run/19;z=4.2-q*(j+.5)
   h=rise*(j+1)/19
   box((x,h/2,z),(1.746,h,q+.001),wood)
   if h>.3:solid((x,h*.5-.151,z),(1.721,h-.302,q))
   box((x,h-.024,z+.019),(1.8,.048,q+.038),oak,'wood',.007)
   box((x,h+.003,z+.002),(1.14,.006,q+.03),wine,'hide')
   box((x,h-.082,z+q/2+.009),(1.14,.166,.019),wine,'hide')
   for s in (-1,1):
    for k in (.51,.54):
     box((x+k*s,h+.007,z+.002),(.014,.003,q+.028),brass,'matte')
     box((x+k*s,h-.08,z+q/2+.02),(.014,.175,.003),brass,'matte')
   rod((x-.63,h+.016,z-q/2+.009),(x+.63,h+.016,z-q/2+.009),.014,brass)
  for u in [3.56,5.29]:
   beam((u,.009,4.2),(u,3.21,-1.4),.122,.134,walnut,bevel=.007)
   baluster((u,.008,4.2),(u,3.2,-1.4),1)
  with at((x,1.6,1.4),atan2(rise,run),X):
   solid((0,-.073,0),(1.75,.251,hypot(run,rise)))
  for zlo in range(6):
   z=-.93+zlo*.81
   h=(4.2-(z+.405))*3.2/5.6
   with at((3.525,0,z),-pi/2):
    panel(0,h/2,.0,.8,h-.018,walnut)
    box((0,h*.5,.065),(.64,max(.026,h-.154),.017),wood,'wood',.005)
    if h>.51:
     ball((.249,h*.56,.088),.023,brass,'metal')
  box((3.475,.084,1.18),(.066,.168,5.09),walnut,'wood',.008)
  with at((x,0,-1.405),pi):
   panel(0,1.427,.035,1.711,2.813)
   frame((0,1.427,.1),1.49,2.612,brass,'metal',.012,.012)
   clock((0,1.698,.111),.457)
   for s in [-1,1]:sconce((.604*s,1.566,.089))
def roof():
 with section('Vault'):
  h=6.92
  # Plaster vault, arches and turned bosses
  arch((0,h,0),4.31,.165,19.2,cream,'stone',1.795,52)
  for s in [-1,1]:
   box((s*5.38,7.44,0),(2.35,.22,19.12),cream,'stone')
   box((s*4.38,7.14,0),(.18,.65,19.18),oak)
   for y in [7.09]:box((s*4.16,y,0),(.224,.164,19),wood,'wood',.009)
  for a in [.167,.33,.5,.67,.833]:
   with at((4.16*cos(a*pi),h+1.67*sin(a*pi),0),a*pi-pi*.5,Z):
    box((0,0,0),(.197,.209,19),wood,'wood',.008)
    box((0,-.116,0),(.087,.036,19),oak,'wood',.004)
  for i,z in enumerate(np.linspace(-9.23,9.23,6)):
   for s in [-1,1]:
    x=s*4.22
    pier(x,3.2,z,2.08,.207)
    if i<5:
     with at((x,5.22,z+1.846),pi/2):
      arch((0,0,0),1.84,.143,.233,wood,h=1.69)
      arch((0,0,0),1.736,.048,.195,oak,h=1.601)
      box((0,1.813,0),(3.75,.256,.273),walnut,'wood',.006)
    beam((x,5.34,z),(s*2.53,7.511,z),.129,.134,oak)
    box((x,6.218,z),(.195,2.06,.217),wood,'wood',.009)
   arch((0,h,z),4.074,.164,.227,wood,h=1.563)
   arch((0,h,z),3.972,.048,.18,oak,h=1.476)
   beam((-3.83,7.48,z),(3.83,7.48,z),.176,.195,wood,bevel=.009)
   box((0,7.956,z),(.145,1.152,.175),walnut,'wood',.005)
   for side in [-1,1]:
    ball((side*2.55,7.428,z),.094,walnut)
    box((side*2.55,7.68,z),(.171,.749,.178),wood,'wood',.006)
   ball((0,7.385,z),.12,edge)
  for x in (-2.25,2.25):
   for z in (-5.82,.85,6.07):pendant(x,z,4.5,7.99)
def sconce(p,down=False):
 with at(p):
  if not down:
   box((0,0,.04),(.144,.293,.047),brass,'metal',.019)
   rod((0,-.09,.06),(0,-.09,.201),.017,brass)
   pole((0,0,.197),.213,.082,cream,'light',16)
   for y in (-.117,.117):pole((0,y,.197),.021,.095,brass,'metal')
  else:
   pole((0,.111,0),.125,.08,brass,'metal')
   ball((0,0,0),.104,cream,'light',16,(1,.77,1))
  lamp((0,-.09,.24 if not down else 0),'ffbf77',1.63,3.8)
def pendant(x,z,y,top):
 with at((x,y,z)):
  rod((0,.16,0),(0,top-y,0),.009,brass)
  for a in np.linspace(0,tau,10,endpoint=False):
   u=.246*sin(a);v=.246*cos(a)
   if abs(sin(2*a))<.75:rod((0,.493,0),(u,.029,v),.005,brass)
   rod((u,.012,v),(u*.41,-.159,v*.41),.006,brass)
  lathe((0,0,0),[(.02,-.182),(.092,-.166),(.176,-.127),(.212,-.082),(.248,.008),(.211,.048),(.101,.091),(.017,.106)],cream,'light',36)
  lathe((0,0,0),[(.245,-.026),(.263,-.02),(.263,.018),(.251,.026),(.237,.033)],brass,'metal',36)
  for q,k in [(.13,.051),(.49,.039),(-.19,.041)]:ball((0,q,0),k,brass,'metal')
  lamp((0,-.28,0),'ffd99b',3.32,7)
def room_zero():
 parquet()
 carpet(0,-.23,3.85,9.52)
 endwall();sidewalls();entrance()
 stairs();gallery();roof()
 reading_nook()
 study_table()

def study_table():
 with section('Reading'),at((2.4,0,-5.65)):
  box((0,.754,0),(1.55,.052,.84),oak,'wood',.009,True)
  box((0,.719,0),(1.53,.018,.824),wood,'wood',.006)
  for s in [-1,1]:
   box((0,.677,.343*s),(1.378,.07,.039),walnut,'wood',.003)
   box((.667*s,.677,0),(.033,.07,.684),walnut,'wood',.003)
   for j in [-1,1]:
    x=s*.667;z=j*.333
    profile=[(.021,.001),(.029,.018),(.029,.061),(.026,.093),(.017,.138),(.021,.231),(.037,.522),(.047,.573),(.052,.586),(.043,.609),(.035,.62),(.039,.69)]
    lathe((x,0,z),profile,walnut,'wood',20)
    solid((x,.367,z),(.079,.734,.079))
    box((x,.675,z),(.091,.091,.091),wood,'wood',.005)
    for y,rad in [( .031,.029),(.617,.046)]:
     pole((x,y,z),.025,rad,brass,'metal')
  for a in [-1,1]:
   for t in [.026,.041]:
    box((0,.78015,a*(.42-t)),(1.55-2*t,.0003,.003),brass,'metal')
    box((a*(.775-t),.78015,0),(.003,.0003,.84-2*t),brass,'metal')

def soft(p,size,c,mat='hide',shape=.38,rows=18,cols=32):
 # Superellipsoid upholstery with rounded compression towards the edges
 a=np.linspace(.001,pi-.001,rows);b=np.linspace(0,tau,cols)
 h,t=np.meshgrid(b,a)
 def powr(q):return np.sign(q)*np.power(abs(q),shape)
 v=np.stack((powr(np.cos(h)*np.sin(t)),-powr(np.cos(t)),-powr(np.sin(h)*np.sin(t))),axis=-1)*size*.5
 skin(v+p,c,mat,((size[0]+size[2])*1.65,size[1]*1.4))
def cushions(w,c):
 # Recessed diamond quilting from hand coordinates. Width and inclination are derived from the frame.
 n=round(w/.136);x,y=np.meshgrid(np.linspace(-w/2,w/2,n*14+1),np.linspace(.39,.891,57))
 u=x*n/w;v=(y-.402)/.076
 a=(u-v*.5)*math.pi;b=(u+v*.5)*math.pi
 but=np.sin(a)**2+np.sin(b)**2
 center=np.abs(np.sin(a)*np.sin(b))**.51
 out=.021*center-.013*np.exp(-but*4.2)
 z=-.167-(y-.39)*.22+out
 # Pigment and occlusion follow each dimple
 shading=.69+.32*center+np.sin(4*x+y*8)*.035
 vtx=np.stack((x,y,z),axis=-1)
 skin(vtx,rgb(c)*shading[...,None].reshape(-1,1),'hide',(w*1.4,.76))
 for j in range(1,7):
  for i in np.arange(-n*.5,n*.5,.5):
   if (i+j*.5)%1<.01 and abs(i)<n*.5-.16:
    y=.402+j*.076;z=-.167-(y-.39)*.22-.009
    ball((i*w/n,y,z),.011,tint(c,.87),'hide',8)
def club(p,angle=0,w=.925,c='92452c'):
 with at(p,angle):
  half=w/2
  solid((0,.37,0),(w,.74,.78))
  for x in [-half+.11,half-.11]:
   for z in [-.293,.293]:
    lathe((x,0,z),[(.027,0),(.035,.014),(.028,.039),(.055,.066),(.06,.105),(.044,.129),(.048,.164)],ebony)
    pole((x,.024,z),.022,.036,brass,'metal')
  soft((0,.196,0),(w-.042,.151,.764),tint(c,.85))
  soft((0,.57,-.335),(w-.11,.732,.234),c)
  soft((0,.875,-.32),(w-.052,.125,.203),tint(c,.96))
  cushions(w-.21,c)
  # Rolled arms and a welt over the edge of the seat
  for s in [-1,1]:
   xx=(half-.105)*s
   soft((xx,.403,0),(.185,.45,.79),c)
   with at((xx,.604,-.025),pi/2,X):
    lathe((0,0,0),[(.02,-.39),(.088,-.386),(.124,-.369),(.123,.236),(.139,.318),(.141,.379),(.131,.426),(.116,.438),(.1,.445),(.05,.454),(.01,.456)],c,'hide',32)
    lathe((0,0,0),[(.114,.439),(.123,.44),(.125,.446),(.119,.449)],tint(c,1.14),'hide',32)
    for a in np.linspace(0,tau,21,endpoint=False):
     ball((.105*cos(a),.445,.105*sin(a)),.006,brass,'metal',8)
  n=round(w/.82)
  for j in range(n):
   wi=(w-.32)/n;x=-w*.5+.16+(j+.5)*wi
   soft((x,.343,.092),(wi,.177,.601),tint(c,.98))
   # Front seams
   for y in (.297,.384):rod((x-wi*.44,y,.391),(x+wi*.44,y,.391),.0041,tint(c,1.31),'hide')
  for j in np.arange(-half+.034,half,.032):
   ball((j,.164,.379),.005,brass,'metal',6)
def table(p,w=.74,h=.68):
 with at(p):
  sz=w*.5
  solid((0,h*.5,0),(w*.76,h,w*.76))
  for i in [-1,1]:
   for j in [-1,1]:
    x=sz*.58*i;z=sz*.58*j
    lathe((x,0,z),[(.03,.002),(.04,.023),(.029,.048),(.019,h*.35),(.027,h*.59),(.048,h*.64),(.048,h*.69),(.028,h*.74),(.029,h*.89),(.041,h*.9),(.04,h)],walnut)
    pole((x,h*.83,z),.024,.036,brass,'metal')
    beam((x,.163,z),(0,.163,0),.03,.03,oak)
  lathe((0,h,0),[(.002,-.118),(.9*sz,-.118),(.91*sz,-.105),(.89*sz,-.097),(.885*sz,-.047),(.982*sz,-.04),(sz,-.028),(sz,-.016),(.984*sz,-.004),(.94*sz,0)],oak,'wood',36)
  angle=np.linspace(0,tau,37)
  v=np.stack([sz*.94*np.cos(angle),np.full_like(angle,h),-sz*.94*np.sin(angle)],axis=-1)
  mid=np.zeros_like(v);mid[:,1]=h
  points=np.stack([v,mid])
  skin(points,oak,'wood',normal=np.broadcast_to(Y,points.shape),uv=points[:,:,(0,2)])
  lathe((0,h,0),[(.889*sz,-.09),(.894*sz,-.086),(.894*sz,-.078),(.889*sz,-.075)],brass,'metal',36)
def teacup(p):
 with at(p):
  lathe((0,0,0),[(.0001,0),(.042,.002),(.072,.009),(.075,.016),(.074,.019),(.05,.008),(.017,.007)],cream,'plain',24)
  lathe((0,.005,0),[(.013,0),(.023,.003),(.025,.014),(.044,.05),(.048,.066),(.045,.066),(.041,.052),(.037,.021)],cream,'plain',24)
  lathe((0,.005,0),[(.047,.063),(.0485,.065),(.0485,.068),(.046,.068)],brass,'metal',24)
  pole((0,.061,0),.002,.043,ebony,'plain')
  arch((.044,.043,0),.018,.006,.007,cream,'plain',.02,18,-pi/2,pi/2)
def readinglamp(p,w=.20):
 with at(p):
  lathe((0,0,0),[(.018,0),(.104,.002),(.11,.013),(.098,.023),(.063,.026),(.056,.039),(.035,.046),(.026,.081),(.014,.13),(.012,.347),(.022,.361),(.024,.38)],brass,'metal',24)
  ball((0,.112,0),.028,fern,'plain')
  lathe((0,.32,0),[(w,-.009),(w,.021),(w*.92,.078),(w*.68,.124),(w*.43,.149),(w*.27,.158),(.001,.161)],cream,'light',36)
  for i in np.linspace(0,tau,16,endpoint=False):
   u=cos(i);v=sin(i)
   rod((u*w,.315,v*w),(u*w*.94,.393,v*w*.94),.0034,black)
   rod((u*w*.94,.393,v*w*.94),(u*w*.7,.448,v*w*.7),.0034,black)
   rod((u*w*.7,.448,v*w*.7),(0,.498,0),.0034,black)
   ball((u*w*.996,.335,v*w*.996),.021,fern if u*v>0 else ox,'plain',9)
  pole((0,.309,0),.014,w+.005,brass,'metal',36)
  ball((0,.505,0),.027,brass,'metal')
  lamp((.09,.223,.055),'ffb258',.51,1.88)
def frond(o,u,h,w,c):
 # Opposing narrow leaflets with a bowed rachis and individual folds
 o=np.array(o);v=np.cross(u,Y)
 def tip(t):return o+h*(u*t*.84+Y*(1.52*t-1.31*t*t))
 for j in range(1,6):rod(tip((j-1)*.2),tip(j*.2),.0022,c,'leaf',5)
 for s in [-1,1]:
  for t in np.linspace(.09,.96,14):
   p=tip(t)
   length=h*w*sin(t*pi+.074)**.62
   end=p+length*(u*.68+v*s*.82+Y*(.21-.75*t))
   mid=(p+end)*.5+Y*.011
   hs=(u*.69-v*s*.63)*length*.16
   quad(p,mid+hs,end,mid-hs,tint(c,r.uniform(.85,1.16)),'leaf')
def planter(p,s=.7,c='6a734e',pot='c49062',count=17):
 with at(p):
  h=s*.438
  lathe((0,0,0),[(.009,0),(.267*h,0),(.296*h,.04*h),(.278*h,.096*h),(.308*h,.154*h),(.42*h,.36*h),(.465*h,.655*h),(.457*h,.8*h),(.482*h,.86*h),(.456*h,.94*h),(.419*h,h),(.374*h,h),(.365*h,h*.87)],pot,'plain',24)
  for f,t in [(.041,.307),(.83,.486),(.897,.48),(.993,.418)]:
   pole((0,h*f,0),h*.027,h*t,brass,'metal',24)
  pole((0,h*.948,0),.013,h*.36,ebony,'matte')
  for i in range(count):
   a=tau*i/count
   u=np.array([cos(a),0,sin(a)])
   height=s*r.uniform(.36,.683)
   frond(Y*h*.939+u*r.uniform(0,h*.21),u,height,r.uniform(.13,.26),tint(c,r.uniform(.66,1.27)))
def vine(p,s=.93):
 with at(p):
  for j in range(11):
   y=.025;x=r.uniform(-.241,.241)
   xx=x
   for i in range(r.randint(8,22)):
    x2=x+r.uniform(-.041,.045)
    y2=y-r.uniform(.039,.061)*s
    z=.09+.049*sin(i*.61+j)
    rod((x,y,z),(x2,y2,.09+.049*sin((i+1)*.61+j)),.0022,'60661d','leaf',5)
    col=tint(r.choice(['758a35','96a34a','415920']),r.uniform(.87,1.22))
    for side in [-1,1]:
     start=np.array([x2,y2,z]);stem=np.array([r.uniform(.023,.079)*side,r.uniform(-.134,-.021),r.uniform(.019,.106)])
     mid=start+stem*.48;tip=start+stem
     hs=np.array([.022,.014*side,.009])
     quad(start,mid+hs,tip,mid-hs,col,'leaf')
    x=x2;y=y2
def globe(p):
 with at(p):
  lathe((0,0,0),[(.004,0),(.241,.001),(.251,.026),(.192,.049),(.094,.068),(.048,.124),(.043,.159),(.023,.22),(.026,.411),(.086,.44),(.099,.509),(.061,.56),(.033,.713)],oak,'wood',32)
  with at((0,.994,0),-.37,Z):
   ball((0,0,0),.273,'bba47a','stone',48)
   arch((0,0,0),.309,.016,.034,brass,'metal',n=64,start=-pi/2,stop=1.5*pi)
   pole((0,0,0),.708,.014,brass)
   for a in np.linspace(-1.28,1.28,11):
    rad=.274*cos(a)
    lathe((0,.274*sin(a),0),[(rad,-.001),(rad,.001)],oak,'wood',48)
   for i in range(10):
    with at((0,0,0),pi*i/10):
     arch((0,0,0),.274,.001,.002,walnut,start=-pi,stop=pi,n=52)
   for i in range(12):
    u=r.uniform(0,tau);v=r.uniform(-1,1);scale=r.uniform(.07,.46)
    bounds=np.stack([np.linspace(-1,1,21),np.array([r.uniform(.42,1) for i in range(21)])])
    l=u+bounds[0]*scale
    n=v+bounds[1]*scale*np.sqrt(1-bounds[0]**2)
    rad=.275
    d=np.stack([l,l]);e=np.stack([n,v-(n-v)])
    g=rad*np.stack([np.cos(d)*np.cos(e),np.sin(e),np.sin(d)*np.cos(e)],axis=2)
    skin(g,r.choice(['527968','62775b','8b5934']),'matte',(.5,.5))
  archbase=[(.362,-.021),(.38,-.02),(.382,.009),(.38,.022),(.361,.022),(.34,.021),(.34,-.015)]
  lathe((0,.977,0),archbase,walnut,'wood',44)
  for a in np.linspace(0,tau,4,endpoint=False):
   u=cos(a);v=sin(a)
   beam((u*.024,.507,v*.024),(u*.354,.967,v*.354),.029,.033,oak,bevel=.005)
  solid((0,.65,0),(.6,1.29,.6))
def reading_nook():
 with section('Reading'):
  carpet(0,-7.71,2.2,5.22,.005,pi/2)
  club((-2.09,0,-7.73),.69,w=1.61)
  club((1.77,0,-7.98),-.63,c='6c362b')
  table((-.14,0,-7.7),.91,.63)
  teacup((-.33,.631,-7.48));readinglamp((.013,.631,-7.83))
  globe((-3.46,0,-8.6))
  table((3.13,0,-8.31),.68,.74)
  planter((3.13,.744,-8.31),1.11,pot='e0cfaa')
  for x,z,s in [(-.86,-8.933,.89),(2.49,-8.863,.78),(-5.85,4.68,.86),(5.66,4.99,.75)]:
   planter((x,0,z),s,pot='ad6346')
  for x,z,s in [(-4.18,-4.44,1.72),(-4.18,.85,1.44),(-4.18,3.77,1.33),(3.48,-5.74,1.65),(3.46,-3.31,.96)]:
   with at((x,4.158,z),-pi/2 if x>0 else pi/2):
    box((0,.079,0),(.48,.158,.187),walnut,'wood',.013)
    box((0,.153,.0),(.497,.033,.22),edge,'wood',.006)
    vine((0,.184,.055),s)
    planter((0,.156,0),.59,c='708335',count=11)
  lamp((-1.61,1.96,-7.72),'fdd5a1',2.8,3.29)
  lamp((1.53,1.96,-7.66),'ffddaa',2.1,3.29)
  table((-5.59,0,6.55),.73,.77)
  planter((-5.59,.771,6.55),1.2,pot='bfd1b4')
  club((-4.91,0,7.83),pi-.82,c='3c5b4f')
  club((5.16,0,7.56),pi+.6,c='385548')
  table((5.52,0,6.17),.67,.621)
  readinglamp((5.52,.624,6.17))
  teacup((5.31,.624,6.1))
if __name__=='__main__':
 for num in map(int,sys.argv[1:]):
  setup(num);room_zero();save()


