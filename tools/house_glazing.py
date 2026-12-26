"""Hand-authored stochastic leaded glass vista. Wind-bent oak canopy against an autumn sky."""
import sys,random,math
sys.path.insert(0,'tools/house_lib')
from PIL import Image,ImageDraw
from scipy.ndimage import gaussian_filter,map_coordinates
import numpy as np
from house_materials import save,noise
r=random.Random(935)
W,H=2048,1280
X,Y=np.meshgrid(np.arange(W),np.arange(H))
sky=np.array([157,190,209])+np.clip(Y[:,:,None]/900,0,1)*np.array([89,48,19])
buf=Image.fromarray(sky.astype('uint8'))
d=ImageDraw.Draw(buf)
def blade(x,y,a,s,col):
 u=s*math.cos(a);v=s*math.sin(a);w=r.uniform(.24,.48)
 d.polygon([(x,y),(x+u*.46-w*v,y+v*.46+w*u),(x+u,y+v),(x+u*.4+v*w,y+v*.4-u*w)],col)
def paint(p,k,alpha):
 return tuple(round(v*alpha+(1-alpha)*u+k) for v,u in zip(p,[239,224,192]))
def leaves(x,y,s,p,alpha):
 c=r.choice(p)
 sm=r.uniform(10,34)
 for i in range(9):
  a=r.random()*math.tau;q=r.uniform(.02,.84)
  u=s*q*math.cos(a);v=s*q*math.sin(a)*.71
  shade=r.randint(-20,22)-v*.42+6
  for j in range(28):
   xx=x+u+r.gauss(0,sm/2);yy=y+v+r.gauss(0,sm*.41)
   blade(xx,yy,r.uniform(-.64,4.75),r.uniform(5,17),paint(c,shade+r.randint(-37,36),alpha))
def branch(x,y,a,s,n,w,p,alpha):
 c=paint((64,56,43),r.randint(-9,9),alpha)
 for j in range(3):
  a+=r.uniform(-.33,.33)
  x2=x+math.cos(a)*s*.33;y2=y+math.sin(a)*s*.33
  d.line((x,y,x2,y2),c,max(1,round(w)))
  d.line((x-w*.28,y-1,x2-w*.28,y2-1),paint(c,14,.96),max(1,round(w*.25)))
  x=x2;y=y2;w*=.92
 if n==0 or y<70 or y>H+30:
  leaves(x,y,54,p,alpha)
  return
 for i in range(2):
  branch(x,y,a+(-1 if i==0 else 1)*r.uniform(.13,.94),s*r.uniform(.61,.84),n-1,w*.78,p,alpha)
 if n in [1,2] and r.random()>.4:leaves(x,y,72,p,alpha)
warm=[(134,145,61),(187,168,58),(204,176,67),(186,139,68),(172,125,48)]
cool=[(127,140,71),(144,151,64),(87,122,54),(81,101,57),(120,135,49)]
for i in range(12):
 branch(180*i,1250,r.uniform(-1.92,-1.3),r.randint(220,345),5,20,r.choice([warm,cool]),.48)
for i in range(7):
 branch(374*i,1249,r.uniform(-2.02,-1.18),r.randint(260,450),6,29,r.choice([warm,cool]),.69)
for i in range(126):
 leaves(r.uniform(0,W),r.gauss(1140,118),126,r.choice([cool,warm]),.77)
for i in range(5):
 branch(475*i,1330 if i%2 else 1240,r.uniform(-2.08,-1.09),r.randint(339,470),6,33,warm if i%2 else cool,.96)
for i in range(90):
 leaves(r.uniform(0,W),r.gauss(1150,70),106,cool,.97)
buf=np.asarray(buf).astype('float32')
# Distorted rays through old glazing
rng=np.random.default_rng(83)
def wav():
 return gaussian_filter(rng.standard_normal((H,W)).astype('float32'),6)*18+gaussian_filter(rng.standard_normal((H,W)).astype('float32'),24)*127
coords=np.stack([Y+wav(),X+wav()],axis=0)
out=np.stack([map_coordinates(buf[:,:,i],coords,order=1,mode='nearest') for i in range(3)],axis=-1)
out=gaussian_filter(out,(1.85,1.85,0))
glare=np.exp(-((X-655)**2+(Y-368)**2)/122500.)
save("glass_garden",out+glare[:,:,None]*[59,53,44])

