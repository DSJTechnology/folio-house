"""Folio House. The keeper's print room. All marks are drawn here.
Run from source root with Python, Pillow, NumPy and SciPy."""
import sys
sys.path.insert(0,"tools/house_lib")
from pathlib import Path
from math import pi,tau,sin,cos
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from scipy.ndimage import gaussian_filter,map_coordinates
import random
rnd=random.Random(2117)
u=rnd.uniform
pick=rnd.choice
rng=np.random.default_rng(8702)
out=Path("tools/dressing_work")
out.mkdir(parents=True,exist_ok=True)

W=512
N=W-16
Y,X=np.mgrid[:N,:N]
def noise(a,b):
    return np.asarray(Image.fromarray(rng.normal(0,1,(a,b)).astype('f')).resize((N,N),Image.Resampling.BICUBIC))
def rgb(c):return np.frombuffer(bytes.fromhex(c),dtype=np.uint8).astype(float)
def colour(c,k):return tuple(np.clip(rgb(c)+k,0,255).astype(int))
def image(a):return Image.fromarray(np.clip(a,0,255).astype('uint8'))
def polar(c,a,l,w=0):
    return c[0]+l*cos(a)-w*sin(a),c[1]+l*sin(a)+w*cos(a)
def leaf(d,p,a,l,w,col,vein=None):
    d.polygon([p,polar(p,a,.36*l,w*.42),polar(p,a,.65*l,w*.38),polar(p,a,l),
               polar(p,a,.69*l,-w*.34),polar(p,a,.39*l,-w*.46)],col)
    if vein:d.line((p,polar(p,a,l*.88)),vein,max(1,int(w/19)))
def font(n,style=''):return ImageFont.truetype('georgia'+style+'.ttf',n)
def paper(base):
    wear=1.8*noise(14,14)+6*noise(236,236)+8*noise(500,500)+3*noise(8,8)
    wear-=20*np.exp(-np.minimum.reduce([Y,X,N-Y,N-X])/11)
    return image(rgb(base)+wear[...,None])
def frame(d,c='#967851',st=(8,12)):
    for l in st:d.rectangle((l,l,N-l-1,N-l-1),outline=c,width=2 if l==8 else 1)
def finish(im):
    m=np.asarray(im,dtype=float)
    # Stippled pigment over a faint weave.
    shade=1+.012*np.sin(X*1.572)*np.cos(Y*2.13)+rng.normal(0,.021,(N,N))
    return image(m*shade[...,None])
def coast(i):
    # Four views of the bay, from first light to dusk.
    top,haze,sea,hill,light=[
        ('4b7488','ffe4b3','2e5860','637059','f4c68b'),
        ('718a98','ffe1b5','608186','566452','fab651'),
        ('686f87','f5b776','294757','4c5053','ffdd9b'),
        ('374965','e48d54','18293e','32353b','ffcf8e')][i]
    cx=[297,190,355,174][i];cy=[154,218,196,231][i]
    horizon=[269,252,274,262][i]
    cloud=np.maximum(0,noise(9,3)*.87+noise(19,11)*.5+.32*noise(58,27)+.14*noise(119,75))
    sun=np.exp(-((X-cx)**2+(Y-cy)**2)/5231)
    grad=np.clip((Y+.7*cloud*sun*63)/horizon,0,1)[:,:,None]
    backdrop=rgb(top)+(rgb(haze)-rgb(top))*grad+cloud[...,None]*(8+36*(1-grad))+sun[...,None]*39
    f=np.minimum(1,np.maximum(0,(Y-horizon)/185))[:,:,None]
    water=(.57*rgb(sea)+.43*rgb(haze))*(1.-f)+rgb(sea)*f
    spark=np.exp(-abs(X-cx)/52)
    water+=(noise(295,15)*14+noise(468,44)*7+spark*(20+np.maximum(0,noise(440,13))*85))[...,None]
    im=image(np.where(Y[:,:,None]>horizon,water,backdrop))
    d=ImageDraw.Draw(im)
    if i in [1,2,3]:
        rad=11 if i!=3 else 21
        d.ellipse((cx-rad,cy-rad,cx+rad,cy+rad),fill='#fff5bf')
    def ridge(height,base,col,scale,bias):
        xs=np.arange(N)
        hgt=(np.sin(xs*.013+bias)*.36+np.sin(xs*.034)*.19+noise(1,9)[0]*.2+noise(1,48)[0]*.05+noise(1,214)[0]*.023)
        ys=base-(hgt+.65)*height*scale
        d.polygon([(x,y) for x,y in zip(xs,ys)]+[(N+1,base),(0,base)],col)
        return ys
    for j in range(3):
        col=tuple(np.clip(rgb(hill)*(.34+.23*j)+rgb(haze)*(.66-.23*j),0,255).astype(int))
        ridge([94,72,42][j],horizon,col,.86 if i!=1 else 1.21,j*.67+i*3.66)
    for _ in range(200):
        x=u(0,N);y=u(horizon,446);s=u(.1,13)
        d.line((x,y,x+s,y+u(-1.1,1)),colour(light,u(-58,9)),1)
    # Headlands with cypresses and a lantern house.
    for side in [-1,1]:
        start=0 if side==1 else N
        length=[198,119,238,151][i] if side==1 else [126,185,57,97][i]
        base=horizon+[62,49,42,38][i]+(18 if side<0 else 0)
        t=np.arange(length)
        yy=base-(1-t/length)**.714*(72+noise(1,12)[0,:length]*6+noise(1,45)[0,:length]*3)
        d.polygon([(start+x*side,y) for x,y in zip(t,yy)]+[(start,base)],'#323b32')
        for x,y in zip(t,yy):
            d.line((start+x*side,y,start+x*side,base-4),colour(hill,u(-20,7)),3)
            if rnd.random()<.32:
                h=u(3,38)*(1-x/length)**.61
                d.polygon([(start+x*side-6,y+4),(start+x*side,y-h),(start+x*side+7,y+3)],colour('354434',u(-11,20)))
        if side==1 and i in [0,2]:
            x=int(length*.65);y=int(yy[x])
            d.polygon([(x-9,y+8),(x-5,y-58),(x+5,y-58),(x+10,y+8)],'#f3dcad')
            d.polygon([(x-9,y+8),(x-5,y-58),(x-1,y-58),(x-3,y+8)],'#a17d63')
            d.rectangle((x-9,y-61,x+9,y-57),'#40352b')
            d.rectangle((x-5,y-72,x+5,y-61),'#fff2c6',outline='#41332b',width=2)
            d.polygon([(x-9,y-72),(x,y-81),(x+9,y-72)],'#743826')
            for j in range(3):d.rectangle((x+2,y-14-13*j,x+4,y-10-13*j),'#534330')
    # Fractional-rigged sloops and their broken reflections.
    def sail(x,y,k):
        def p(a,b):return round(x+a*k),round(y+b*k)
        d.polygon([p(-26,-5),p(28,-6),p(17,1),p(-19,1)],'#302521')
        d.line((p(0,-5),p(0,-84)),'#281d17',2)
        d.polygon([p(-3,-76),p(-31,-13),p(-2,-9)],pick(['#f5deac','#d5b483','#b85c34']))
        d.polygon([p(3,-68),p(3,-12),p(24,-17)],'#f7dfb9')
        d.polygon([p(0,-84),p(-13,-81),p(0,-80)],'#b54b2b')
        for j in range(26):
            w=u(-22,22)
            d.line((p(w,j*1.45+4),p(w+u(2,12),j*1.45+3)),pick(['#dfbc86','#6e5341']),1)
    sail(307 if i!=1 else 192,344,1.13)
    for j in range([1,2,3,6][i]):sail(u(190,362),u(275,315),u(.24,.51))
    # Foreground stone and gorse.
    for s in range(4300):
        x=u(-12,N+10);y=u(354,N+20)
        if y<434+26*sin(x*.013+2*i)+40*sin(.006*x+i):continue
        w=u(2,21);k=u(-35,31)-.32*(y-396)
        d.ellipse((x,y,x+w,y+w*.61),colour(pick(['62513a','4d552b','594026','51402c','504431']),k))
        if s%17==0:d.line((x,y,x+2,y+8),colour('bd883e',k),3)
    for j in range(8):
        x=u(60,431);y=u(85,189);l=u(2,9)
        d.line([(x-l,y),(x,y+2),(x+l,y-3)],'#454236',2)
    # Lift the edges of small impasto strokes.
    src=np.array(im,dtype=float)
    p=(Y+noise(99,182)*.71+noise(394,445)*.64,X+noise(121,105)*.92+noise(400,392)*.72)
    shifted=np.stack([map_coordinates(src[...,j],p,order=1,mode='nearest') for j in range(3)],axis=-1)
    m=shifted+rng.normal(0,3.6,(N,N,1))+noise(280,111)[...,None]*6.
    return finish(image(m))

def botanical(i):
    im=paper('f4dbac')
    d=ImageDraw.Draw(im)
    frame(d)
    names=['FOXGLOVE','BRACKEN','DOG ROSE','IRIS']
    d.text((248,41),"PLATE   "+["I","II","III","IV"][i],font=font(17),anchor="mm",fill="#895a36")
    d.text((248,451),names[i],font=font(23,'i'),anchor="mm",fill="#593721")
    def flowering(stem,tint,k):
        for j in range(7):
            a=tau*j/7
            leaf(d,stem,a,u(.86,1.13)*k,k*.85,colour(tint,u(-19,29)),'#f6d89f')
        x,y=stem
        d.ellipse((x-.29*k,y-.29*k,x+.29*k,y+.29*k),fill="#bd753a",outline="#8b542a",width=2)
        for _ in range(12):
            p=polar(stem,u(0,tau),u(.06,.23)*k)
            d.ellipse((p[0],p[1],p[0]+3,p[1]+3),'#f9d371')
    for j in [0,1,2]:
        origin=[244+j*6,415]
        angle=[-2.04,-1.06,-1.53][j]+u(-.15,.15)
        h=[264,245,340][j]
        def stalk(t):return polar(origin,angle,t*h,t*t*32)
        d.line([stalk(t) for t in np.linspace(0,1,36)],'#586135',4)
        for k in range(24 if i==1 else 12):
            t=(k+2)/(27 if i==1 else 16)
            for s in [-1,1]:
                b=stalk(t)
                a=angle+(s*(.94 if i!=3 else .32)-.061*j)*u(.79,1.09)
                l=sin(t*pi)**.53*h*.27
                c=colour('517045',u(-19,27))
                if i==1:
                    d.line([b,polar(b,a,l)],'#536540',2)
                    for x in np.arange(.08,.99,.083):
                        for q in [-1,1]:leaf(d,polar(b,a,l*x),a+q*.86,l*.21*(1.22-x*.8),8,c)
                elif i==0 and t>.52:
                    flowering(polar(b,a,28),'ae4860',u(11,26))
                else:leaf(d,b,a,l,l*(.52 if i!=3 else .29),c,'#bdba73')
        if i!=1:flowering(stalk(1),['b2527c','d1845a','c85941','755380'][i],26 if i==0 else 52)
    return finish(im)

def chart(stars=False):
    im=paper('20394a' if stars else 'e4cba4')
    d=ImageDraw.Draw(im)
    c='#ccae72' if stars else '#846943'
    frame(d,c)
    if not stars:
        for i in range(19):
            t=23+i*25
            d.line((20,t,N-20,t),'#b69972')
            d.line((t,20,t,N-20),'#baa37a')
        for x,y,r in [(126,146,68),(313,278,71),(251,175,17),(129,351,32),(382,116,42)]:
            q=noise(1,73)[0]*.119+noise(1,17)[0]*.27+noise(1,130)[0]*.06
            pts=[polar((x,y),tau*i/N,r*(1+q[i])) for i in range(N)]
            d.line(pts,'#9e9975',14)
            d.polygon(pts,'#bf9964','#745034',2)
            for j in range(24):
                a,b=polar((x,y),u(0,tau),r*u(.06,.72))
                d.line((a-5,b+4,a,b-7,a+5,b+4),'#805638',2)
    for k in range(3):
        p=[(248,248),(248,248),(248,248)][k] if stars else [(157,256),(393,383),(303,79)][k]
        rad=214-(77*k) if stars else 31
        for f in [1,.96,.55]:
            a=rad*f
            d.ellipse((*polar(p,0,-a,-a),*polar(p,0,a,a)),outline=c,width=2)
        for i in range(32):
            a=tau*i/32
            d.line([p,polar(p,a,rad)],c,1)
            if not stars and i%4==0:leaf(d,p,a,rad,9,'#995b3a',c)
    if stars:
        for j in range(750):
            x,y=polar((248,248),u(0,tau),u(0,199))
            radius=.5+u(0,1)**6*3
            d.ellipse((x-radius,y-radius,x+radius,y+radius),'#ffefb8')
        for a in np.arange(0,tau,pi/6):
            d.line([polar((248,248),a+j*.122,u(114,191)) for j in range(5)],'#efe1bd',2)
    return finish(im)
def brocade(n):
    im=paper(['385351','7d2b36','d6a45f','2a4253'][n])
    d=ImageDraw.Draw(im)
    ink=['#d6a654','#e8bd7e','#984330','#d6b774'][n]
    for x in range(0,520,124):
        for y in range(0,520,124):
            for j in range(8):
                a=tau*j/8
                leaf(d,(x,y),a,58 if j%2==0 else 34,24,ink,'#602b23')
            d.ellipse((x-12,y-12,x+12,y+12),'#9a492e',ink,3)
            for a in np.arange(0,tau,pi/2):
                d.line([polar((x+62,y+62),a-.76,56),polar((x+62,y+62),a+.76,56)],ink,2)
    frame(d,ink,(6,14,17))
    return finish(im)
def letter():
    im=paper('f4e7cb')
    d=ImageDraw.Draw(im)
    d.text((248,37),"Folio House",font=font(32,"i"),fill="#653a24",anchor='mm')
    d.text((248,75),"BOUND   FOR   THE   QUAY",font=font(14),fill="#9e6240",anchor='mm')
    for j in range(19):
        y=115+17*j
        x=47+(24 if j%5==0 else 0)
        while x<408-(120 if j%5==4 else 0):
            w=u(12,58)
            d.line([(x+p,y+u(-1,2)-5*(p%5==0)) for p in range(0,int(w),2)],'#614525',2)
            x+=w+8
    d.ellipse((388,390,449,452),'#972e24',outline='#7c211b',width=4)
    d.text((417,420),'F',font=font(36,'i'),fill='#d86450',anchor='mm')
    return finish(im)
def tile():
    im=paper('f3debe')
    d=ImageDraw.Draw(im)
    for y in [0,248,496]:
        for x in [0,248,496]:
            for j in range(8):
                a=tau*j/8
                leaf(d,(x,y),a,118 if j%2 else 95,56,'#2d5171','#6896ac')
                leaf(d,polar((x,y),a,34),a,61,21,'#527497')
            d.ellipse((x-22,y-22,x+22,y+22),'#b78840','#23334f',3)
            for i in range(5):leaf(d,(x+124,y+124),tau*i/5,67,42,'#6f89aa','#1b4763')
    return finish(im)

def main():
    sheet=Image.new("RGB",(W*4,W*4))
    tiles=[coast(i) for i in range(4)]+[botanical(i) for i in range(4)]
    tiles.extend([chart(),chart(True),letter(),tile()])
    tiles.extend([brocade(i) for i in range(4)])
    for i,tile_im in enumerate(tiles):
        g=np.pad(np.asarray(tile_im),((8,8),(8,8),(0,0)),mode='edge')
        sheet.paste(Image.fromarray(g),(W*(i%4),W*(i//4)))
    sheet.save(out/'atlas.png')
    sheet.resize((840,840),Image.Resampling.LANCZOS).save(out/'atlas.jpg',quality=94)
if __name__=='__main__':main()

