"""Decorative fabrics and inlays for the glasshouse and the games room.
Original drawings. All art for the two rooms fits on a single texture page.
"""
from pathlib import Path
import sys
sys.path.insert(0,"tools/house_lib")
import math,random
from math import pi,tau,cos,sin
from PIL import Image,ImageDraw
import numpy as np
from dressing_prints import polar,leaf
rng=np.random.default_rng(4816)
rnd=random.Random(8820)
root=Path("tools/dressing_work")
root.mkdir(parents=True,exist_ok=True)
N=1000
gold="#e5b466";cream="#f6e3b2";teal="#20554f";dark="#273c44";red="#aa4637"
def circle(d,p,r,fill,line=None,w=1):
    d.ellipse((p[0]-r,p[1]-r,p[0]+r,p[1]+r),fill,line,w)
def rosette(d,p,s,c,e):
    for a in np.arange(0,tau,.25*pi):
        leaf(d,p,a,s,.421*s,c,e)
    circle(d,p,.317*s,gold,dark,max(1,int(s*.051)))
    circle(d,p,.15*s,e)
def diamond(d,p,w,h,c):
    x,y=p
    d.polygon([(x-w,y),(x,y-h),(x+w,y),(x,y+h)],c)
def weave(im):
    y,x=np.mgrid[:im.height,:im.width]
    thread=np.cos(x*1.54)*np.sin(y*1.583)*.118+.062*np.sin(y*1.57)
    dye=rng.normal(0,.033,x.shape)+rng.normal(0,.024,(len(x),1))
    m=np.clip(np.asarray(im)*(1.+thread+dye)[...,None],0,255)
    return Image.fromarray(m.astype('uint8'))
def hills(d,y,amplitude,c,phi):
    p=[]
    for i,x in enumerate(range(0,1001,5)):
        cy=y+amplitude*(.6*sin(x*.0071+phi)+.38*sin(x*.013+phi*2)+.167*sin(x*.044))
        p.append((x,round(cy/8)*8))
    d.polygon([(0,1000)]+p+[(1000,1000)],c)
def branch(d,x,y,rise,c,detail):
    d.line((x,y,x,y-rise),c,8)
    for i in range(7):
        for s in [-1,1]:
            base=x,y-rise*(.13+.124*i)
            a=-pi/2+s*.827
            n=rise*(.407-i*.028)
            leaf(d,base,a,n,n*.466,c,detail)
    leaf(d,(x,y-rise*.86),-pi/2,rise*.416,rise*.149,c,detail)
def tapestry():
    im=Image.new('RGB',(N,N),'#d66a4a')
    d=ImageDraw.Draw(im)
    for i in range(20):
        a=i*pi/20
        d.line((polar((500,445),a,139),polar((500,445),a,346)),gold,7)
        d.line((polar((500,445),a,139),polar((500,445),a+pi,346)),gold,7)
    circle(d,(500,445),141,cream,'#ec9a53',17)
    hills(d,460,143,'#926051',.8)
    hills(d,512,149,'#47696a',2.37)
    hills(d,531,78,'#245456',4.79)
    d.rectangle((0,587,1000,1000),'#508a81')
    for k in range(10):
        y=607+k*19
        d.line([(x,y-6*cos(x*tau/91+k)) for x in range(0,1000,5)],cream if k%4==0 else '#96afa0',4)
    # A regatta stitched in flax and indigo.
    for x,y,q in [(363,686,.83),(574,632,1.19),(726,698,.64)]:
        def points(lst):return [(x+u*q,y+v*q) for u,v in lst]
        d.polygon(points([(-78,-21),(86,-24),(61,0),(-58,0)]),dark)
        d.line(points([(0,-185),(0,-23)]),dark,5)
        d.polygon(points([(-3,-166),(-72,-39),(-4,-47)]),cream)
        d.polygon(points([(5,-140),(68,-55),(6,-39)]),'#efb45a')
        d.polygon(points([(0,-185),(-30,-175),(0,-167)]),red)
    hills(d,847,65,dark,.1)
    for s in [-1,1]:
        for x,rise in [(373,387),(321,296),(247,164)]:
            branch(d,500+s*x,845,rise,dark,'#8db485')
        for x in range(0,348,66):
            rosette(d,(531+s*x,853+sin(x*.17)*23),35,rnd.choice([gold,cream,red]),teal)
    for gap,c,width in [(0,dark,58),(19,cream,3),(41,gold,8),(57,red,24),(83,teal,13),(96,gold,8)]:
        d.rectangle((gap,gap,999-gap,999-gap),outline=c,width=width)
    for k in range(11):
        x=70+k*86
        for y in [35,964]:
            diamond(d,(x,y),36,21,gold);diamond(d,(x,y),24,13,red)
            diamond(d,(y,x),21,36,gold);diamond(d,(y,x),13,24,red)
    return weave(im)
def kilim():
    # A continuous hooked lozenge chain along the natural length of the runner.
    im=Image.new('RGB',(N,N),'#e2ce9a')
    d=ImageDraw.Draw(im)
    for cx in [0,500,1000]:
        for cy in [0,500,1000]:
            for t,c in [(226,teal),(210,cream),(193,red),(145,gold),(112,teal),(46,gold)]:
                diamond(d,(cx,cy),t,t,c)
            for j in range(4):
                a=j*pi*.5
                b=a+pi*.25
                d.line([polar((cx,cy),a,rr,ww) for rr,ww in [(112,0),(94,-19),(94,-55),(65,-55),(65,-83)]],cream,9)
                diamond(d,polar((cx,cy),b,179),35,35,dark)
                circle(d,polar((cx,cy),b,179),11,cream)
            diamond(d,(cx,cy),30,30,red)
    for cx in [250,750]:
        for cy in [250,750]:
            diamond(d,(cx,cy),241,241,dark)
            diamond(d,(cx,cy),227,227,cream)
            diamond(d,(cx,cy),206,206,'#50837b')
            rosette(d,(cx,cy),167,cream,red)
            for k in range(4):
                diamond(d,polar((cx,cy),pi*.5*k,186),9,9,gold)
    return weave(im)
def flag(j):
    base=['#25484a','#873344','#204469','#9b452b'][j]
    im=Image.new('RGB',(488,488),base)
    d=ImageDraw.Draw(im)
    # Diagonal satin band and silhouette sewn inside a laurel wreath.
    for s in [-1,1]:
        d.line([(-90,163+s*278),(595,163-s*278)],gold,23)
        d.line([(-90,163+s*278),(595,163-s*278)],'#a26d37',13)
    for m,c,w in [(7,gold,6),(20,cream,2),(29,gold,4)]:
        d.rectangle((m,m,487-m,487-m),outline=c,width=w)
    for k in range(8):
        x=62+k*52
        for y in [53,393]:
            diamond(d,(x,y),24,16,gold)
            diamond(d,(x,y),14,8,base)
    for r,c in [(175,gold),(168,dark),(160,gold),(153,base)]:
        circle(d,(244,220),r,c)
    for s in [-1,1]:
        arc=[]
        for i in range(15):
            a=pi/2+s*(.18+i*.189)
            v=polar((244,220),a,136)
            arc.append(v)
            for t in [-1,1]:
                leaf(d,v,a+s*pi*.5+t*.714,23,13,cream if i%3 else gold)
        d.line(arc,gold,3)
    if j==0: # Rook
        d.polygon([(195,273),(205,206),(188,184),(188,138),(213,138),(213,159),(231,159),(231,138),(257,138),(257,159),(275,159),(275,138),(300,138),(300,184),(282,206),(293,273)],cream)
        d.rectangle((184,176,302,188),gold)
        d.rectangle((201,200,287,206),base)
    elif j==1: # Knight
        d.polygon([(186,271),(186,253),(224,225),(221,208),(179,220),(166,193),(192,167),(221,140),(213,111),(246,132),(282,148),(307,192),(310,238),(293,274)],cream)
        d.line([(251,153),(278,173),(289,204),(285,231),(272,251)],gold,8)
        circle(d,(220,165),8,base)
        d.line([(181,209),(193,200)],base,3)
    elif j==2: # Queen
        d.polygon([(190,274),(210,240),(213,204),(177,151),(222,176),(245,125),(267,176),(310,151),(278,204),(280,240),(298,274)],cream)
        for xy in [(177,151),(245,125),(310,151)]:circle(d,xy,12,gold)
        d.rectangle((200,201,289,212),gold)
        d.rectangle((210,221,282,228),base)
    else: # Pawn
        d.polygon([(189,271),(216,236),(223,192),(265,192),(272,236),(299,271)],cream)
        circle(d,(244,160),46,cream)
        d.rectangle((202,198,288,212),gold)
        d.rectangle((211,212,278,218),base)
    d.rectangle((182,269,306,281),gold)
    d.rounded_rectangle((165,285,322,303),8,cream)
    d.rectangle((169,303,318,310),gold)
    return weave(im)
def ornament():
    im=Image.new('RGB',(N,N),'#24423f')
    d=ImageDraw.Draw(im)
    # Alternating dark stained pear and warm sycamore. The seams imitate
    # a turning board inset in the surrounding planks.
    for ring in range(12):
        radius=496-36*ring
        n=[64,64,32,32,32,16,16,16,8,8,8,8][ring]
        for i in range(n):
            c=('#7d432b' if ring%2 else '#774027') if (ring+i)%2 else '#dab16d'
            d.pieslice((500-radius,500-radius,500+radius,500+radius),360*i/n,360*(i+1)/n,c,'#3d2a21',2)
    for r,col,w in [(497,dark,5),(477,dark,4),(443,gold,8),(408,dark,24),(366,gold,10),(338,'#552c24',56),(288,gold,7)]:
        circle(d,(500,500),r,None,col,w)
    for k in range(48):
        v=polar((500,500),k*pi/24,313)
        diamond(d,v,11,11,gold)
    for k in range(16):
        a=k*tau/16
        b=(500,500)
        l=283 if k%2==0 else 161
        d.polygon([b,polar(b,a,52,43),polar(b,a,l)],dark)
        d.polygon([b,polar(b,a,52,-43),polar(b,a,l)],gold)
    circle(d,(500,500),58,red,gold,6)
    rosette(d,(500,500),47,cream,teal)
    y,x=np.mgrid[:N,:N]
    grain=1+.037*np.cos(y*.761+np.sin(x*.044))+.029*np.cos(y*.33+np.sin(x*.017))+rng.normal(0,.021,x.shape)
    return Image.fromarray(np.clip(np.asarray(im)*grain[...,None],0,255).astype('uint8'))
if __name__=='__main__':
    sheet=Image.new('RGB',(2048,2048))
    for i,art in enumerate([tapestry(),kilim(),ornament(),*[flag(i) for i in range(4)]]):
        x,y=[(0,0),(1024,0),(0,1024),(1024,1024),(1536,1024),(1024,1536),(1536,1536)][i]
        sheet.paste(Image.fromarray(np.pad(np.asarray(art),((12,12),(12,12),(0,0)),mode='edge')),(x,y))
    sheet.save(root/'craft.png')
    sheet.resize((884,884),Image.Resampling.LANCZOS).save(root/'craft.jpg',quality=92)

