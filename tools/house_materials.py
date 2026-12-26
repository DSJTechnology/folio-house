"""Draw original textile patterns and generate procedural tileable surface maps.
Run python tools/house_materials.py at the FolioHouse root with numpy Pillow scipy."""
import sys,math,random
sys.path.insert(0,'tools/house_lib')
from PIL import Image, ImageDraw
import numpy as np
from scipy.ndimage import gaussian_filter,map_coordinates
from pathlib import Path
out=Path('game/house')
out.mkdir(exist_ok=True)
rng=np.random.default_rng(17351)
random.seed(224)
def save(path,m):
 if not isinstance(m,Image.Image):m=Image.fromarray(np.clip(m,0,255).astype('uint8'))
 m.save(out/(path+'.png'))
def noise(y,x,res=1024):
 f=rng.normal(0,1,(y,x)).astype('float32')
 idx=np.meshgrid(np.arange(res)*y/res,np.arange(res)*x/res,indexing='ij')
 return map_coordinates(f,idx,order=3,mode='grid-wrap')
def mono(t):return np.stack((t,t,t),axis=-1)
def main():
 # Sawed quarter walnut, UVs along the grain. Rings, wavy fibers and pores at different scales.
 y,x=np.mgrid[:1024,:1024]
 warp=6*noise(5,3)+1.9*noise(11,4)+.3*noise(26,15)
 v=y+warp
 def grain(y,x):
  return map_coordinates(noise(y,x),[v,np.indices((1024,1024))[1]],order=1,mode='grid-wrap')
 arcs=(np.sin(v*2*math.pi*27/1024 + grain(27,4))+.99)*.5
 wood=188+22*grain(28,3)+12*grain(72,4)+15*grain(230,7)+13*grain(613,24)+12*noise(1024,1024)
 wood+=14*grain(130,26)+9*grain(21,18)-33*arcs**7
 wood-=np.maximum(0,grain(800,95)-1.15)*64
 def finish(n,x,f):
  save(n,x)
  gy,gx=np.gradient(gaussian_filter((x-185.)/75,.64))
  z=np.ones_like(gx)
  v=np.stack((-gx*f,gy*f,z),axis=-1)
  v=v/np.maximum(.0001,np.linalg.norm(v,axis=-1,keepdims=True))
  save(n+'_n',(v+1)*127.5)
 finish('walnut',wood,1.4)
 stone=213+noise(4,5)*8+noise(48,48)*6+noise(215,240)*4+noise(1000,1000)*12
 stone-=np.maximum(0,noise(380,380)-1.5)*21
 finish('limewash',stone,.8)
 hide=208+noise(10,9)*10+noise(98,98)*9+noise(880,880)*16
 from scipy.spatial import cKDTree
 d=cKDTree(rng.uniform(0,1024,(33000,2)),boxsize=1024).query(np.stack((y+.6*noise(640,640),x+.6*noise(640,640)),axis=-1),k=2)[0]
 hide-=np.exp(-abs(d[:,:,0]-d[:,:,1])*1.5)*54
 finish('hide',hide,2.3)
def rug():
 # A runner carrying the house's octfoil and fan motifs, drawn by successive rings of rosettes.
 W,H=1024,2048
 carpet=Image.new('RGB',(W,H),'#873131')
 d=ImageDraw.Draw(carpet)
 red='#8d362c'; brick='#b45230'; indigo='#202d44'; cobalt='#304566'; teal='#387170'; cream='#edd9a7'; saffron='#e49e5e'; maroon='#441e27'; gold='#b28b59'
 def poly(x,y,r,n,col,ang=0,scale=1):
  d.polygon([(x+r*math.cos(ang+math.tau*i/n),y+scale*r*math.sin(ang+math.tau*i/n)) for i in range(n)],col)
 def rose(x,y,r,a,n=6,palette=(brick,cream,teal)):
  b,c,f=palette
  poly(x,y,r,n*2,b,a)
  for i in range(n):
   t=a+math.tau*i/n;u=r*math.cos(t);v=r*math.sin(t)
   d.polygon([(x+.16*u,y+.16*v),(x+.6*u+.21*v,y+.6*v-.21*u),(x+u,y+v),(x+.6*u-.21*v,y+.6*v+.21*u)],c,maroon)
  poly(x,y,.32*r,n*2,f,a)
  poly(x,y,.21*r,n,cream,a)
 def band(l,t,c):
  d.rectangle((l,l,W-1-l,H-1-l),outline=c,width=t)
 for l,t,c in [(0,3,cream),(3,8,maroon),(11,3,saffron),(14,28,teal),(42,6,red),(48,4,cream),(52,86,indigo),(138,4,cream),(142,9,red),(151,11,gold),(162,21,indigo),(183,4,cream),(187,5,maroon)]:
  band(l,t,c)
 for j,w in [(28,25),(95,69),(172,19),(156,6)]:
  for x in np.linspace(j,W-j,int((W-2*j)/w)+1):
   for y in [j,H-j]: rose(x,y,w*.49,math.pi/4,8 if w>30 else 4)
  for y in np.linspace(j,H-j,int((H-2*j)/w)+1)[1:-1]:
   for x in [j,W-j]:rose(x,y,w*.49,0,8 if w>30 else 4)
 for i in range(-4,5):
  for j in range(-11,12):
   x=512+i*69;y=1024+j*70
   d.line((x-34,y-35,x+34,y+35),gold,width=3)
   d.line((x+34,y-35,x-34,y+35),gold,width=3)
   rose(x,y,32 if (i+j)%2==0 else 25,i*1.5+j*.8,6,(maroon,teal if i%2 else saffron,brick))
   if i<4 and j<11:rose(x+34,y+35,17,i+j,4,(cream,maroon,teal))
 for x in (192,W-192):
  for y in (192,H-192):
   sx=1 if x==192 else -1;sy=1 if y==192 else -1
   for k,col in [(250,cream),(240,maroon),(225,teal),(198,indigo)]:
    d.polygon([(x,y),(x+sx*k,y),(x,sy*k*1.3+y)],col)
   for j in range(4):
    for i in range(4-j):rose(x+sx*(24+43*i),y+sy*(26+j*58),22,i,5)
 for dy,rad in [(0,306),(-530,105),(530,105)]:
  cx=512;cy=1024+dy
  for r,c in [(1,maroon),(.97,cream),(.95,indigo),(.82,saffron),(.8,cobalt),(.68,maroon),(.65,gold),(.62,indigo),(.53,red)]:
   poly(cx,cy,r*rad,8,c,0,1.36)
  for rr,n,s in [(.83,24,.073),(.64,18,.096),(.41,12,.133)]:
   for i in range(n):
    a=i*math.tau/n
    rose(cx+rad*rr*math.cos(a),cy+1.36*rad*rr*math.sin(a),s*rad,a,6)
  rose(cx,cy,.28*rad,0,8,(maroon,saffron,teal))
  rose(cx,cy,.17*rad,math.pi/8,8,(teal,cream,maroon))
 v=np.array(carpet).astype('float32')
 yarn=rng.normal(.93,.117,(H,W))+rng.normal(0,.045,(H,1))+rng.normal(0,.037,(1,W))
 yarn+=gaussian_filter(rng.normal(0,1,(H,W)),sigma=21)*2.3
 yarn[::3,:]*=.83
 save("carpet",v*yarn[:,:,None]+12)
def gardens():
 # Distant painted trees outside the wavy panes. Original silhouette stamp, several receding planes.
 W,H=2048,1280
 y=np.linspace(0,1,H)
 sky=np.stack([133+120*y,196+56*y,208+35*y],axis=-1)
 m=Image.fromarray(np.tile(sky[:,None,:],(1,W,1)).astype('uint8'))
 d=ImageDraw.Draw(m)
 def clump(x,y,r,t):
  h,s,v=t
  for i in range(140):
   a=random.random()*math.tau;b=random.uniform(0.05,1)
   cx=x+math.cos(a)*r*b;cy=y+math.sin(a)*r*b*.72
   bright=random.uniform(-18,19)-math.sin(a)*b*19
   for j in range(9):
    f=cx+random.gauss(0,r*.088);g=cy+random.gauss(0,r*.098)
    k=r*random.uniform(.02,.09)
    b1=bright+random.randint(-19,17)
    d.ellipse((f-k,g-k*.65,f+k,g+k*.65),tuple(round(c+b1) for c in t))
 def tree(x,y,r,n,p):
  x2=x+random.gauss(0,r*.28);y2=y-r
  d.line((x,y,x2,y2),p[0],max(1,int(r*.051)))
  if n:
   for s in [-1,1]:
    xx=x2+s*r*random.uniform(.3,.76);yy=y2-r*random.uniform(.06,.38)
    d.line((x2,y2,xx,yy),p[0],max(1,int(r*.035)))
    tree(xx,yy,r*.59,n-1,p)
  else:clump(x2,y2,r*1.05,random.choice(p[1:]))
 for i in range(18):
  tree(i*131,1320,random.uniform(130,260),3,[(155,166,148),(177,192,146),(181,176,107),(197,192,121)])
 for i in range(8):
  tree(i*302,1370,random.uniform(245,376),3,[(114,95,73),(140,156,77),(179,157,72),(206,175,87),(164,178,102)])
 for x in (80,1410):
  tree(x,1470,random.uniform(355,435),4,[(94,74,52),(106,124,68),(132,156,72),(206,186,77),(189,158,70)])
 m=np.array(m).astype('float32')
 m=gaussian_filter(m,(1.65,1.65,0))
 save("glass_garden",m)
if __name__=='__main__':main();rug();gardens()
