"""Cut original three-ink plates for Folio House. Pillow and NumPy. Then run print_detail_pack.gd."""
from pathlib import Path
from math import cos, sin, pi, atan2, sqrt, exp
from functools import lru_cache
import random,sys
base=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(base/'tools'/'collection_deps'))
from PIL import Image,ImageDraw,ImageFont
import numpy as np
out=base/'review'/'prints'
out.mkdir(exist_ok=True,parents=True)
# Offset copperplate register. R is metallic gold or chalk, G is dark ink, B a second colour.
F=(255,0,0)
K=(0,255,0)
R=(0,0,255)
X=(0,0,0)
def pal(ink,a):return tuple(round(a*v) for v in ink)
def P(x,y):return (round(2*x),round(2*y))
def line(pts,c=F,w=2):d.line([P(*p) for p in pts],c,width=max(1,round(w*2)),joint='curve')
def poly(pts,c=F):d.polygon([P(*p) for p in pts],fill=c)
def oval(x,y,a,b,c=F,w=2,f=None):d.ellipse([P(x-a,y-b),P(x+a,y+b)],fill=f,outline=c,width=max(1,round(w*2)))
def ring(x,y,r,c=F,w=2,f=None):oval(x,y,r,r,c,w,f)
def dot(x,y,r,c=F):ring(x,y,r,c,1,c)
def rect(x,y,w,h,c=F):d.rectangle([P(x,y),P(x+w,y+h)],fill=c)
def rr(x,y,w,h,r,c=F,k=2,f=None):d.rounded_rectangle([P(x,y),P(x+w,y+h)],int(r*2),fill=f,outline=c,width=round(k*2))
def radial(x,y,r,a):return (x+r*cos(a),y+r*sin(a))
def arc(x,y,r,t0,t1):return [radial(x,y,r,t0+(t1-t0)*v/72) for v in range(73)]
def star(x,y,r,c=F,n=4):poly([radial(x,y,r*(1 if j%2==0 else .22),pi*j/n) for j in range(2*n)],c)
def qbez(a,b,c,N=28):return [((1-u)**2*a[0]+2*u*(1-u)*b[0]+u*u*c[0],(1-u)**2*a[1]+2*u*(1-u)*b[1]+u*u*c[1]) for u in (k/N for k in range(N+1))]
def leaf(p,q,w,c=F,k=None,bend=.14):
    a=atan2(q[1]-p[1],q[0]-p[0])+pi/2
    m=(p[0]*.48+q[0]*.52,p[1]*.48+q[1]*.52)
    u=radial(*m,w*(1+bend),a)
    v=radial(*m,w*(bend-1),a)
    poly(qbez(p,u,q)+qbez(q,v,p),c)
    if k is not None:line(qbez(p,radial(*m,w*bend,a),q)[:24],k,max(.8,w*.07))
@lru_cache(None)
def font(size,b):return ImageFont.truetype('georgia'+b+'.ttf',size)
def text(x,y,s,w,h,c=F,b='',gap=0):
    f=font(112,b)
    box=Image.new('L',(int(f.getlength(s)+200+gap*len(s)),180))
    pt=ImageDraw.Draw(box)
    left=40
    for s1 in s:
        pt.text((left,4),s1,fill=255,font=f)
        left+=f.getlength(s1)+gap
    box=box.crop(box.getbbox()).resize(P(w,h),Image.Resampling.LANCZOS)
    t.paste(c,(int(2*x-w),int(2*y-h),int(2*x-w)+box.width,int(2*y-h)+box.height),box)
def coast(y,c):
    # Shelf of dark headlands and a sea cut with a graver.
    for s in range(4):
        X0=s%2
        a=y-117+s*26
        b=298-31*s
        p=[(j*5,a+(y-a)*(j*5/b)+sin(j/2+s)*6+sin(j/6)*9+rand.uniform(-2,3)) for j in range(int(b/5))]
        p+=[(b,y),(0,y)]
        if X0:p=[(512-i,j) for i,j in p]
        poly(p,c if s>=2 else pal(c,.45))
def sky(sun,pale=F):
    x,y,r=sun
    for j in range(62):
        a=j*2*pi/62
        poly([radial(x,y,r,a),radial(x,y,590,a-.011),radial(x,y,590,a+.013)],pal(pale,.5))
    dot(x,y,r,R)
    ring(x,y,r+5,pale,3)
    for j in range(4):
        cy=rand.randrange(20,135)
        cx=rand.randrange(80,400)
        for k in range(3):
            line([(cx-54+9*k,cy+k*5),(cx+132-13*k,cy+k*5)],pale,2)
def waves(y,s):
    for j in range(y,513,5):
        for _ in range(11):
            x=rand.randrange(-30,512)
            u=rand.randrange(12,76)
            col=F if abs(s-x)<rand.uniform(15,109) else rand.choice([K,F,pal(K,.75)])
            line([(x+v,j+1.3*sin(2*pi*v/u)) for v in range(0,u,3)],col,rand.choice([1,1.5,2.5]))
def gull(x,y,k):
    for a in [-1,1]:line(qbez((x,y),(x+7*a*k,y-16*k),(x+24*a*k,y-9*k)),K,2.25*k)
def ship(x,y,k):
    def tr(a,b):return x+k*a,y+k*b
    def dr(pts,c=K,w=2):line([tr(i,j) for i,j in pts],c,w*k)
    def fill(pts,c):poly([tr(i,j) for i,j in pts],c)
    fill([(-137,-27),(148,-35),(95,5),(-86,3)],K)
    dr([(-132,-26),(200,-37)],K,4)
    dr([(-119,-17),(123,-22)],F,3)
    dr([(-103,-8),(107,-12)],R,3)
    for a,h,w in [(-68,192,71),(39,247,112)]:
        dr([(a,-5),(a,-h)],K,5)
        fill([(a,-h),(a-43,-h+7),(a-24,-h+14),(a,-h+13)],R)
        f=4
        for b in range(3):
            y0=-h+24+(h-71)*b/3
            y1=y0+(h-71)/3-4
            r=w*(.69+b*.171)
            q=[(a-5,y0),(a+13,y1),(a+10-r,y1-5),(a-r-9,y0-8)]
            fill(q,F)
            dr([q[0],q[3]],K,2.4)
            for u in range(7):
                v=a-r-8+u*3
                dr([(v,y0-6),(v+19,y1-6)],K if u<2 else pal(K,.69),1.2)
        dr([(a,-h+14),(a-w*.87,-32)],K,1.7)
    for j in range(2):
        fill([(47,-209+j*53),(166-39*j,-45),(131-38*j,-45)],F)
        dr([(50,-211+j*53),(171-38*j,-43)],K,2)
    dr([(43,-245),(193,-38)],K,2)
def tree(x,y,h,c=K):
    for j in range(10):
        a=j*.08+.02
        w=h*.14*(.46+a)
        poly([(x,y-h*(1-a)),(x-w,y-h*(.77-a)),(x,y-h*(.84-a)),(x+w,y-h*(.77-a))],c)
    line([(x,y),(x,y-h*.8)],c,3)
def pane(i):
    if i==0:
        sky((131,176,81))
        coast(348,K)
        waves(348,131)
        ship(256,407,1.23)
        for x,y in [(403,125),(368,130),(456,98),(435,128)]:gull(x,y,.73)
    if i==1:
        sky((339,202,100))
        coast(345,K)
        waves(345,351)
        poly([(0,340),(83,331),(123,312),(240,319),(249,360),(339,410),(381,509),(0,512)],K)
        for j in range(130):
            x=rand.uniform(-5,272);y=rand.uniform(352,512)
            line([(x,y),(x+rand.uniform(5,29),y-6)],rand.choice([F,R]),1.2)
        for x,y in [(340,137),(390,88),(382,150),(438,125)]:gull(x,y,.83)
        poly([(129,345),(156,142),(198,142),(224,345)],F)
        poly([(178,144),(199,142),(224,345),(203,345)],K)
        for j in range(2):
            y=185+76*j
            poly([(151-9*j,y),(203+10*j,y),(208+10*j,y+33),(147-10*j,y+33)],R)
            rect(163,y+41,6,16,K)
        rect(142,141,66,12,K);rect(148,99,54,42,K);rect(155,104,39,30,R)
        for k in [157,171,185]:rect(k,104,9,28,F)
        poly([(137,100),(175,67),(218,100)],K)
        line([(175,81),(175,49)],K,3);dot(175,47,4,K)
        for x in range(132,223,11):line([(x,122),(x,144)],K,1.3)
        line([(132,122),(221,122),(219,144),(132,144),(132,122)],K,3)
    if i==2:
        sky((209,130,79))
        for j,c in enumerate([K,F,R,K]):
            chain=[(x,179+j*64+39*sin(.012*x+j)+13*sin(.033*x+j)) for x in range(0,525,4)]
            poly(chain+[(530,520),(0,520)],c)
            for offset in range(7):line([(x,y+7+6*offset) for x,y in chain],X if c!=F else K,1)
        rect(160,242,147,83,F)
        rect(243,242,63,83,K)
        poly([(149,248),(187,201),(275,201),(251,248)],R)
        poly([(251,248),(274,202),(313,248)],K)
        rect(211,179,13,56,R);rect(209,173,18,7,K)
        for x in range(171,242,26):rect(x,258,11,23,K);rect(x,294,11,18,K)
        rect(270,282,15,43,F)
        for x in [90,121,338,365,425]:tree(x,340,rand.uniform(170,261))
        for j in range(6):line(qbez((264,338),(55,376+j*3),(436,478+j*19)),F if j%2 else X,3+j)
    if i==3:
        for j in range(150):
            x=rand.uniform(0,512);y=rand.uniform(0,398)
            star(x,y,rand.uniform(2,10),F)
        dot(169,154,92,F);dot(205,118,95,X)
        coast(390,K)
        for y in range(370,520,12):
            line([(i,y+22*cos(y*.1+i*.013)) for i in range(0,515,5)],R if y<454 else K,6)
        ring(304,287,89,K,2,F)
        for x in [267,288,343,367]:
            line(qbez((304,200),(x,211),(x,287)),K,2)
        rect(201,284,209,116,K)
        rect(201,301,189,93,R)
        for x in range(211,390,30):rect(x,316,18,53,K);rect(x+3,324,8,19,F)
        line([(311,263),(179,160)],K,19);line([(310,259),(180,157)],R,4)
        line([(188,146),(166,174)],K,7)
        for x in range(0,513,24):tree(x,520,rand.uniform(60,154),K)
    if i==4:
        for j in range(5):
            y0=513-j*62
            col=[K,R,F,X,K][j]
            for x in range(0,525,26):rect(x,y0-62,24,62,col)
        for x0 in [26,157,278,421]:
            rect(x0,76,56,358,K)
            for x in range(x0+3,x0+50,10):rect(x,101,2,319,F)
            for y,h,w in [(69,9,98),(81,15,78),(412,17,67),(426,13,82)]: rect(x0+28-w*.5,y,w,h,F);rect(x0+28-w*.5,y+h-3,w,3,K)
            for dx in [6,51]:ring(x0+dx,85,10,K,3)
        for x in [122,248,378]:
            for y0 in [62,231]:
                ring(x,y0+71,43,K,5,F)
                rect(x-43,y0+72,86,83,K)
                for dw in range(4):
                    line(arc(x,y0+70,28+dw*4,pi,pi*2),K,1.4)
                for x1 in range(x-22,x+24,11):rect(x1,y0+66,2,73,F)
    if i==5:
        for j in range(2):
            for p in range(3):
                x=p*182+73; y=j*207+145
                for r in range(8,143,20):
                    for z in [-1,1]:line(arc(x,y+z*31,r,0 if z==-1 else pi,pi if z==-1 else 2*pi),[R,K,F][p],5)
        for p in range(5):
            x=56+100*p
            line([(x,0),(x,512)],F,4)
            for s in [-1,1]:
                for j in range(6):
                    y=67+82*j
                    leaf((x,y),(x+s*49,y-65),31,F if j%2 else R,K)
    if i==6:
        # A hawk moth, engraved in spots, veins and bands.
        for s in [-1,1]:
            def p(x,y):return (256+s*x,y)
            upper=qbez(p(3,235),p(127,56),p(227,91))+qbez(p(227,91),p(229,264),p(19,281))
            lower=qbez(p(0,261),p(185,147),p(155,353))+qbez(p(155,353),p(135,415),p(15,344))
            for wing in [lower,upper]:
                poly(wing,F);line(wing,K,2)
                for j in range(11,57,3):line(qbez(p(0,258),p(149,208),wing[j]),K,1.6)
                for j in range(29,50,3):
                    x,y=wing[j]
                    dot(x-8*s,y-7,7,R)
            for x,y in [(103,309),(124,176)]:
                for r,c in [(32,K),(28,R),(23,F),(16,K),(8,F)]:dot(*p(x,y),r,c)
            line(qbez(p(3,215),p(22,143),p(64,145)),F,4)
            ring(*p(63,150),6,F,2)
        oval(256,271,16,72,F,4,K)
        for j in range(8):line([(245+j,264+9*j),(267-j,264+9*j)],F,3)
        dot(256,205,12,F)
    if i==7:
        # A cut wild fern. Each pinna carries a vein and two rows of individual leaflets.
        spline=qbez((83,479),(227,202),(410,26),96)
        for j in range(96):line(spline[j:j+2],F,7-5.6*j/96)
        for j in range(13,96,5):
            x,y=spline[j]
            r=(j-13)/83
            length=158*(1-r**1.52)*(.71+.29*sin(pi*(r+.10)))
            a=atan2(spline[j+1][1]-y,spline[j+1][0]-x)
            for s in [-1,1]:
                a1=a+s*(1.16-.59*r+.094*sin(j*2))
                k0=radial(x,y,5+s*2,a)
                k1=radial(*k0,length*.73,a1+.15*s)
                k2=radial(*k0,length,a1-.08*s)
                axis=qbez(k0,k1,k2,28)
                line(axis,F,2.7-r)
                n=max(3,round(length/7))
                for k in range(1,n):
                    pos=axis[int(k*27/n)]
                    for sign in [-1,1]:
                        b=a1+sign*.81-s*.29*k/n
                        size=(13-4*r)*(1-.46*k/n)
                        leaf(pos,radial(*pos,size,b),5.8-2*r,F,None,.21)
        leaf(spline[93],(415,22),5)
    if i==8:
        for s in [-1,1]:
            line(qbez((256,467),(256+s*180,152),(256+s*97,90)),F,5)
            for n in range(5):
                x=256+s*45+s*19*n
                leaf((x,376-n*49),(x-124*s,240-n*31),55,F,K)
                leaf((x,379-n*49),(x+85*s,278-n*43),48,F,K)
        for x,y in [(142,102),(374,102),(256,201)]:
            for n in range(10):
                a=n*pi/5
                leaf((x,y),radial(x,y,88,a),46,F,K)
            dot(x,y,27,R)
            for n in range(9):dot(*radial(x,y,15,n*2*pi/9),3,K)
    if i==9:
        def shell(a,b):return radial(253,237,exp(.151*(a+b*2*pi))*8.4,a-.5)
        p0=shell(0,0)
        for j in range(565):
            a=j*.037
            p=shell(a,0)
            line([p0,p],F,1.2+j/105)
            if j%7==0:
                u=shell(a,-1)
                rail=qbez(p,shell(a+.298,-.32),u)
                line(rail,F,1+j/160)
                if j>340:
                    for m in range(4):
                        b=a+.045+.038*m
                        line(qbez(shell(b,0),shell(b+.29,-.31),shell(b,-.12-.08*m)),R,1.5)
            p0=p
        line([shell(20.865,0),shell(20.865,-1)],F,6)
    if i==10:
        # Observatory transit run.
        for r in [69,123,155,208,215,231]:ring(256,256,r,F,2.2)
        for j in range(96):
            a=j*pi/48
            line([radial(256,256,217,a),radial(256,256,231 if j%4==0 else 222,a)],F,2)
        for m in range(7):
            a=m*pi/7
            pts=[radial(256,256,190*cos(t),a) for t in np.linspace(0,pi*2,130)]
            line([radial(*p,61*sin(t),a+pi/2) for p,t in zip(pts,np.linspace(0,pi*2,130))],R,2.4)
        dot(256,256,72,K);ring(256,256,68,F,4);dot(254,255,57,F);dot(276,238,53,K)
        star(276,238,27,F)
        for j in range(12):star(*radial(256,256,161,j*pi/6),14,F)
    if i==11:
        # A jacquard shuttle and shears.
        for j in range(19):
            x=86+j*19
            line([(x,60),(x,449)],F,2)
            for m in range(1,19):
                y=62+m*20
                if int(abs(9-j)+abs(9-m))%7<4:poly([(x-9,y),(x,y-9),(x+9,y),(x,y+9)],R)
        poly([(28,240),(513,124),(513,242),(8,373)],X)
        leaf((14,329),(496,156),118,F,K)
        leaf((69,308),(443,175),82,K)
        for j in range(21):
            x=164+j*9
            y=331-.36*x
            line([(x-10,y-25),(x+14,y+22)],R,5)
        line(qbez((312,238),(341,408),(469,404)),F,4)
    if i==12:
        # Brass corner tool, reflected in the four corners. Blank towards the title.
        for u in [False,True]:
            def xy(x,y):return (y,x) if u else (x,y)
            for n in range(10):dot(*xy(52+n*36,34),5,F)
            for k in range(2):
                x=188+k*104
                y=137-k*50
                r=61-k*22
                spiral=[xy(*radial(x,y,r*(1-v*.87),v*10-2.49)) for v in np.linspace(0,1,72)]
                line(spiral,F,7)
                dot(*spiral[-1],10,F)
            leaf(xy(45,54),xy(263,72),27,F,K,-.68)
            leaf(xy(91,108),xy(119,164),24,F,K,.44)
            leaf(xy(291,149),xy(415,42),39,F,K,-.41)
            star(*xy(451,36),23,F)
            line([xy(12,12),xy(496,12)],F,7)
        leaf((126,126),(239,239),49,F,K)
        ring(97,97,29,F,6,K);star(97,97,25,F)
        star(270,270,26,F)
    if i==13:
        # Hand-set circulating library plate. A small sun over an open volume.
        for a,b in [(19,5),(26,1),(34,3)]:
            rr(a,a+38,512-2*a,436-2*a,13,F,b)
        text(256,123,'FOLIO  HOUSE',353,43,F,'b',9)
        text(256,176,'LENDING  LIBRARY',258,24,F,'',12)
        for j in range(25):
            a=pi+j*pi/24
            line([radial(256,303,39,a),radial(256,303,85 if j%2 else 71,a)],F,3)
        ring(256,303,29,F,5)
        for s in [-1,1]:
            line([(256,353),(256+134*s,332),(256+114*s,277)],F,7)
            poly([(256,344),(256+124*s,316),(256+104*s,267),(256,289)],F)
            for j in range(5):line([(256+9*s,301+j*8),(256+(94+j*3)*s,280+j*7)],X,2)
            star(256+162*s,261,21,F)
        text(256,391,'Reading Room',244,33,F,'i')
    if i==14:
        # Catalogued publisher's imprint.
        text(256,67,'HARBOUR   EDITIONS',451,43,F,'b',8)
        line([(70,99),(442,99)],F,2)
        text(256,141,'Selected works from',329,34,F,'i')
        text(256,194,'The Quayside Press',414,42,F,'')
        line([(120,244),(392,244)],F,2)
        star(256,244,19,F)
        for index,l in enumerate(['Published at the old ropewalk','overlooking the west landing','and sold at the bookstall by','the steps of the morning ferry.']):
            text(256,293+index*42,l,[431,418,391,449][index],28,F)
    if i==15:
        # Border and ornamental spine stamp.
        for v in [1,-1]:
            for k in range(3):
                y=256+v*(46+k*43)
                leaf((256,y),(256+127-k*14,y+v*45),59,F,K)
                leaf((256,y),(256-127+k*14,y+v*45),59,F,K)
            for u in [-1,1]:
                line(qbez((256,256),(256+u*235,256+v*19),(256+u*151,256+v*127)),F,9)
                dot(256+u*151,256+v*127,13,F)
                star(256+u*202,256+v*38,23,F)
            leaf((256,256+v*128),(256,256+v*234),49,F,K)
        ring(256,256,70,F,6,K)
        star(256,256,64,F,8)
        dot(256,256,17,K)
        ring(256,256,14,F,5)
    if i in (13,14):
        # Spare separations for two other imprints, registered on the same stock.
        old=t.getchannel('R')
        rect(0,0,512,512,X)
        if i==13:
            for r,k in [(206,8),(195,2),(188,5)]:ring(256,256,r,K,k)
            for j in range(66):
                dot(*radial(256,256,214,2*pi*j/66),3.4,K)
            text(256,173,'EX   LIBRIS',238,31,K,'b',12)
            text(256,280,'Nell',229,82,K,'i')
            for x in [172,340]:
                leaf((256,354),(x,355),14,K)
            star(256,351,21,K)
            star(256,115,18,K)
        else:
            text(256,71,'QUAYSIDE',321,49,K,'b',19)
            text(256,123,'PAPERBACKS',275,37,K,'',17)
            rr(186,172,140,136,63,K,5)
            dot(256,203,14,K)
            line([(256,212),(256,282)],K,8)
            line([(232,225),(280,225)],K,7)
            line(qbez((215,251),(256,315),(298,251)),K,8)
            for x in [217,297]:star(x,251,13,K)
            text(256,353,'Small books to carry',366,29,K,'i')
            text(256,397,'on the water and ashore',401,29,K,'i')
            line([(126,451),(389,451)],K,3)
        t.paste(Image.merge('RGB',(old,t.getchannel('G'),t.getchannel('B'))),(0,0))
s=Image.new('RGB',(2048,2048))
for i in range(16):
    rand=random.Random(1869+i)
    t=Image.new('RGB',(1024,1024))
    d=ImageDraw.Draw(t)
    pane(i)
    s.paste(t.resize((508,508),Image.Resampling.LANCZOS),(2+(i%4)*512,2+(i//4)*512))
s.save(out/'blocks.png')

# A photographic scale is inappropriate here. All three finishes tile on a closed sheet.
rng=np.random.default_rng(1480)
N=1024
Y,XA=np.mgrid[:N,:N].astype('f')
def noise(f):
    a=rng.standard_normal((f,f)).astype('f')
    return np.asarray(Image.fromarray(np.pad(a,1,mode='wrap')).resize((N,N),Image.Resampling.BICUBIC,box=(1,1,f+1,f+1)))
def grain(n):
    # Voronoi grain with a depressed capillary at the edge of each hide cell.
    x=XA*(n/N)+noise(64)*.11+noise(277)*.08
    y=Y*(n/N)+noise(72)*.12+noise(277)*.08
    px,py=rng.random((2,n,n)).astype('f')*.82+.09
    first=np.ones_like(x)*20
    second=first.copy()
    for i in range(-1,2):
        for j in range(-1,2):
            u=np.floor(x).astype('i')+i
            v=np.floor(y).astype('i')+j
            m=(u-x+px[v%n,u%n])**2+(v-y+py[v%n,u%n])**2
            second=np.minimum(np.maximum(m,first),second)
            first=np.minimum(m,first)
    return 1-np.exp(-4*(second-first))
hide=.12+grain(134)*.47+grain(38)*.2+.074*noise(305)+.069*noise(85)+.08*noise(941)
a=XA*2*pi*149/N+noise(61)*.26
b=Y*2*pi*136/N+noise(79)*.28
weft=.48+.21*np.sin(a)*np.cos(b)+.13*np.cos(2*a)+.105*np.sin(b*2)+.047*noise(977)+.064*noise(142)
base=XA*2*pi/N
v=Y*2*pi/N
m=5*v+3*np.sin(7*base+np.sin(v*5))+1.7*np.cos(v*3-base*2)
w=11*base+2.2*np.cos(m)+2.*np.cos(3*v-2*base)
marble=.50+.30*np.cos(w+1.6*np.sin(m))+.14*np.cos(w*4)+.07*noise(405)
Image.fromarray(np.uint8(np.clip(np.dstack([hide,weft,marble])*255,0,255))).save(out/'finishes.png',compress_level=3)
