"""Folio House • Tidal Atlas desktop mark, drawn from original geometry.

Run python tools/bookplate.py from the source tree to build the PNG and ICO.
Requires NumPy and Pillow. --proof also renders an actual-size preview.
"""
from pathlib import Path
from math import sin,cos,pi
import struct,sys
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'/'collection_deps'))
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops

SIZES=(16,24,32,48,64,128,256)

def draw_book(pixels):
    # Work in a flat 820 x 794 cover coordinate system. All decoration is
    # authored on that board before projecting the whole binding in one pass.
    s=2 if pixels>=1024 else 1
    N=1024*s
    dims=(N,N)
    ox,oy=76,24
    tiny=pixels<=24
    small=pixels<=48
    detail=pixels>=96
    rng=np.random.default_rng(1906)
    art=Image.new('RGBA',dims)
    x=(np.arange(N,dtype=np.float32)[None,:]+.5)/s-ox
    y=(np.arange(N,dtype=np.float32)[:,None]+.5)/s-oy

    def xy(p):
        return round((p[0]+ox)*s),round((p[1]+oy)*s)
    def stroke(w):
        return max(1,round(s*w))
    def mask():
        return Image.new('L',dims)
    def line(m,pts,w,col=255):
        ImageDraw.Draw(m).line([xy(p) for p in pts],col,width=stroke(w),joint='curve')
    def poly(m,pts,col=255):
        ImageDraw.Draw(m).polygon([xy(p) for p in pts],col)
    def rect(m,box,r=0,w=None,col=255):
        a,b,c,d=box
        ImageDraw.Draw(m).rounded_rectangle([xy((a,b)),xy((c,d))],stroke(r) if r else 0,
            fill=col if w is None else None,outline=col if w else None,width=stroke(w or 1))
    def blob(m,x,y,r,c=255):
        ImageDraw.Draw(m).ellipse([xy((x-r,y-r)),xy((x+r,y+r))],c)
    def offset(m,u=0,v=0,blur=0):
        a=m.filter(ImageFilter.GaussianBlur(s*blur)) if blur else m
        return ImageChops.offset(a,round(u*s),round(v*s))
    def layer(m,tint,alpha=1):
        if alpha<1:m=m.point(lambda j:int(j*alpha))
        if isinstance(tint,Image.Image):
            t=tint.copy()
            t.putalpha(m)
        else:
            t=Image.new('RGBA',dims,tint)
            t.putalpha(m)
        art.alpha_composite(t)
    def shade(m,*args):
        layer(m,Image.merge('RGB',[Image.fromarray(np.clip(np.broadcast_to(f,dims),0,255).astype('uint8')) for f in args]))
    def noise(n):
        f=rng.normal(0,1,(n,n)).astype('float32')
        return np.asarray(Image.fromarray(f).resize(dims,Image.Resampling.BICUBIC))
    def ramp(pos,*stops):
        a,b=zip(*stops)
        return np.interp(pos,a,b).astype('float32')
    def grain():
        blocks=noise(146)+noise(275)*.46
        rolled=np.abs(blocks+.16)
        ridge=rolled-np.roll(rolled,(s,s),axis=(0,1))
        return np.clip(ridge*11+noise(38)*2.2+noise(N)*2.7,-19,22)
    tex=grain() if detail else 0
    # Brass and leaf gold share the same diagonal reflection. The deep cuts
    # cast their own narrow shadows into the leather.
    q=x+y*.67
    bands=ramp(q,(0,.29),(126,.91),(304,.28),(540,.85),(670,.6),
                    (790,1),(900,.44),(1040,.68),(1190,.21),(1340,.93))
    gold=np.clip(bands+tex*.011,0,1.21)
    def foil(m,w=2,depth=.93):
        if detail:
            layer(offset(m,-.5*w,-.45*w,w*.36),'#06100b',.8*depth)
            layer(offset(m,.6*w,.97*w,.84*w),'#020b07',depth)
            layer(offset(m,0,1.7*w,.62*w),'#81d3a0',.23*depth)
        if small:
            shade(m,247+12*gold,184+64*gold,80+98*gold)
        else:
            shade(m,171+98*gold,87+156*gold,29+155*gold)
        if detail:
            bottom=ImageChops.subtract(m,offset(m,-.55*w,-.72*w,w*.3))
            top=ImageChops.subtract(m,offset(m,.52*w,.79*w,w*.3))
            layer(bottom,'#763108',.78)
            layer(top,'#fff4c2',.92)
    # Lower cover and curved inner joint. The page block is inset by the
    # thickness of the boards. Cool shade on the left, warm gilt at the fore.
    back=mask()
    rect(back,(1,690,819,885),39)
    layer(back,'#031a13')
    rect(back,(2,690,818,875),36)
    e=np.clip((887-y)*.044,0,1)
    shade(back,6+15*e+tex*.4,26+50*e+tex*.5,23+33*e+tex*.35)
    lip=mask()
    line(lip,[(43,869),(770,869),(795,865),(808,856)],4)
    layer(lip,'#6db28c',.8)
    pages=mask()
    rect(pages,(56,698,798,856),21)
    rect(pages,(82,726,785,856),3)
    strip=ramp(y,(768,.16),(790,.29),(804,.7),(820,1),(840,.72),(853,.93),(856,.66))
    stripe=(np.sin(.76*y+np.sin(x*.004+1.6*y)*.64)*.082+np.sin(2*y+.012*x)*.08) if detail else 0
    leaf=np.clip(strip+stripe+tex*.006+(.15 if small else 0),.1,1.13)
    curve=ramp(x,(80,.28),(138,.61),(181,.84),(240,1),(744,1),(776,.98),(798,.61))
    shade(pages,(119+149*leaf)*curve,(52+178*leaf)*curve,(23+153*leaf)*curve)
    if detail:
        edges=mask()
        for j in range(799,854,3):
            line(edges,[(122,j),(275,j+1),(345,j),(679,j),(780,j),(796,j-5)],1.2,int(rng.integers(90,214)))
        layer(edges,'#7d4316',.75)
    # Wine silk bookmark, folded over the gilt edge.
    ribbon=mask()
    a,b=(552,721) if small else (569,686)
    fold=mask()
    line(fold,[(a-6,821),(b+9,821)],2.6)
    layer(fold,'#522919',.85)
    line(fold,[(a+3,822),(b+4,822)],5)
    layer(offset(fold,0,-1,2),'#321107',.79)
    poly(ribbon,[(a+14,821),(b,821),(b+2,854),(b-4,929),((a+b)/2,896),(a-5,929),(a,852)])
    layer(offset(ribbon,-9,5,4),'#120306',.52)
    silk=ramp(x+np.clip((y-848)*.08,-1,12),(a,.36),(a+9,.84),(a+18,.54),(a+45,.76),(b-18,.92),(b-7,.6),(b,.29))
    silk=silk*ramp(y,(821,.34),(838,1.37),(850,.88),(890,.7),(929,1.11))+tex*.004
    shade(ribbon,106+136*silk,5+48*silk,22+40*silk)
    if detail:
        trim=mask()
        for xx in (a+10,b-10):
            line(trim,[(xx+2,830),(xx,853),(xx-4,919)],2)
        layer(trim,'#f88861',.83)
    # Rolled spine. Bottom silhouette forms a second curve across the
    # fore-edge with a dark recess immediately behind the upper board.
    spine=mask()
    rect(spine,(0,0,154,884),58)
    rect(spine,(0,57,166,793))
    k=ramp(x,(0,.12),(5,.37),(18,.86),(39,.74),(73,.41),(109,.22),(137,.11),(166,.33))
    t=k*ramp(y,(759,1),(810,.47),(863,.15),(873,.44),(885,0))
    shade(spine,6+32*t+tex*.65,20+109*t+tex,18+78*t+tex*.8)
    # Padded morocco front board. Calculate distance to edge for the
    # rounded rolled piping and controlled highlights on either side.
    board=mask()
    rect(board,(0,0,820,794),34)
    rect(board,(0,0,150,794),56)
    rect(board,(0,0,53,53),0,col=0)
    blob(board,55,55,55)
    rect(board,(50,0,77,65))
    face=np.clip(1.08-((x-314)/626)**2-((y-256)/762)**2,0,1.07)
    t=ramp(x,(0,.1),(5,.34),(20,.94),(36,.89),(56,.68),(96,.33),
           (113,.13),(121,.04),(127,.12),(132,.5),(138,.6),(145,.5),(174,.36),(216,.31))
    u=np.maximum(abs(x-410)-376,0)
    v=np.maximum(abs(y-397)-363,0)
    edge=34-np.hypot(u,v)
    rim=ramp(edge,(-1,-.27),(2,-.13),(4,.12),(7,.19),(14,.05),(23,0),(33,0))
    tone=t+face*.28+rim+(x>=166)*.025
    shade(board,2+39*tone+tex,13+111*tone+tex,12+87*tone+tex*.81)
    if detail:
        roll=mask()
        line(roll,[(18,31),(26,19),(48,9),(128,8),(785,8),(800,12),(811,20)],4)
        layer(offset(roll,0,0,2),'#a7e9ba',.47)
        seam=mask()
        line(seam,[(124,6),(124,782)],5)
        layer(offset(seam,0,0,1),'#011c18',.68)
        line(seam,[(124,6),(124,782)],3)
        layer(offset(seam,7,0,.8),'#acdf94',.22)
    # Raised spine bands.
    for yy in ([96,686] if small else [84,164,633,713]):
        r=17 if small else 9
        cord=mask()
        pts=[(2,yy+5),(13,yy),(33,yy-3),(64,yy-4),(91,yy-1),(111,yy+3)]
        line(cord,pts,r*2)
        layer(offset(cord,2,6,3),'#081b0d',.65)
        foil(cord,2.5)
        if detail:
            groove=mask()
            line(groove,pts,5)
            layer(groove,'#7f4218',.87)
    if detail:
        stitches=mask()
        for i in range(175,790,16):
            for j in (20,774):
                line(stitches,[(i,j),(i+9,j-1)],3)
        for j in range(37,766,16):
            for i in (153,799):
                line(stitches,[(i,j),(i+1,j+9)],3)
        layer(offset(stitches,0,1,1),'#061807')
        layer(stitches,'#e4be70',.67)
    # Twin gilt rules and the four corner palmettes from the Tidal Atlas.
    frame=mask()
    if not tiny:
        rect(frame,(175,42,778,752),11,6.5 if detail else 14)
        if detail:
            rect(frame,(190,57,763,737),6,3.3)
        for px,py,dx,dy in [(196,63,1,1),(757,63,-1,1),(196,731,1,-1),(757,731,-1,-1)]:
            def petal(path):
                poly(frame,[(px+dx*a,py+dy*b) for a,b in path])
            petal([(0,0),(37,12),(50,28),(63,63),(31,52),(14,39)])
            if not small:
                petal([(4,5),(111,6),(68,15),(47,13)])
                petal([(5,4),(6,111),(15,68),(13,47)])
                if dx==dy:blob(frame,px+dx*75,py+dy*75,5.4)
                line(frame,[(px+dx*15,py+dy*15),(px+dx*40,py+dy*40)],2.4,0)
        foil(frame,1.9)
    # The rachis bows towards the binding. Shorter runs on the small plates
    # keep the dark separations legible instead of turning into solid gold.
    def stem(t):
        return 254+464*t-33*sin(t*pi),673-564*t-13*sin(t*pi)
    def tangent(t):
        return np.arctan2(-564-13*pi*cos(t*pi),464-33*pi*cos(t*pi))
    def unit(p,angle,d):
        return p[0]+cos(angle)*d,p[1]+sin(angle)*d
    n={16:3,24:4,32:5,48:7,64:8,128:10}.get(pixels,11)
    core={16:57,24:44,32:31,48:23,64:19,128:16}.get(pixels,14)
    fern,veins,glint=mask(),mask(),mask()
    def axis(t,side):
        return unit(stem(t),tangent(t)+side*pi/2,(core*(1-.62*t)*.5+1)*min(1,14-14*t))
    poly(fern,[axis(i/128.,1) for i in range(129)]+[axis(i/128.,-1) for i in range(128,-1,-1)])
    blob(fern,*stem(0),core*.56)
    for j in range(n):
        for side in (-1,1):
            t=.15+.755*(j+.073*side)/n
            direction=tangent(t)+side*(1.17-.45*t)
            base=stem(t)
            length=(116+117*sin((.065+t)*pi)-35*t)*(1.03 if side==-1 else 1)
            if tiny:length*=1.24
            elif small:length*=1.04
            width=(480/n)*(.94-.42*t**2)
            def trace(f,edge=0):
                u=unit(base,direction,f*length)
                swell=sin(pi*(f**.8))**.79
                return unit(u,direction+pi/2,side*(edge*width*.54*swell+length*.093*sin(f*pi)))
            poly(fern,[trace(i/32.,1) for i in range(33)]+[trace(i/32.,-1) for i in range(32,-1,-1)])
            if detail:
                line(veins,[trace(i/32.) for i in range(5,28)],2.5)
                line(glint,[trace(i/32.,-.57) for i in range(7,24)],1.8)
    # Crown leaf taper.
    def crown(t,side):
        d=stem(.87+.13*t)
        return unit(d,tangent(1)+side*pi/2,410/n*.43*sin(pi*t))
    poly(fern,[crown(i/24.,1) for i in range(25)]+[crown(i/24.,-1) for i in range(24,-1,-1)])
    if not tiny:
        # Leave breathing room for the tip and the finial.
        a=1/(.88 if not small else .84)
        transform=(a,0,(1-a)*s*(ox+476)+s*4,0,a,(1-a)*s*(oy+398)-s*10)
        fern,veins,glint=(m.transform(dims,Image.Transform.AFFINE,transform,Image.Resampling.BICUBIC) for m in (fern,veins,glint))
    if tiny:
        # Strengthen the book proportions when the left board is just 2 px.
        layer(offset(fern,2,10,10),'#001a13',.7)
    else:
        layer(offset(fern,1,6,3),'#001c12',.61)
    foil(fern,3.5)
    if detail:
        layer(veins,'#924c13',.73)
        layer(glint,'#fffbd6',.78)
    # Affine oblique view. Small sizes sit almost upright on their pixel grid.
    shear,tilt=(.032,.018) if tiny else ((.075,.044) if small else (.124,.077))
    tx,ty=(1024-820+887*shear)*.5,(1024-925-700*tilt)*.48
    det=1+tilt*shear
    matrix=(1/det,shear/det,(ox-(tx+shear*ty)/det)*s,
            -tilt/det,1/det,(oy-(ty-tilt*tx)/det)*s)
    art=art.transform(dims,Image.Transform.AFFINE,matrix,Image.Resampling.BICUBIC)
    alpha=art.getchannel('A')
    combined=Image.new('RGBA',dims,(18,7,2))
    outer=offset(alpha,1,4,5).point(lambda v:v*.26)
    combined.putalpha(outer)
    combined.alpha_composite(art)
    return combined.resize((pixels,pixels),Image.Resampling.LANCZOS)


def dib(img):
    """A 32-bit Windows DIB icon, including legacy 1-bit transparency mask."""
    w=img.width
    stride=((w+31)//32)*4
    bits=img.tobytes('raw','BGRA',0,-1)
    plane=bytearray(stride*w)
    for j in range(w):
        for i in range(w):
            if bits[(j*w+i)*4+3]==0:
                plane[j*stride+i//8]|=128>>(i%8)
    header=struct.pack('<IIIHHIIIIII',40,w,w*2,1,32,0,len(bits),0,0,0,0)
    return header+bits+plane


def write_ico(icons,path):
    chunks=[dib(icons[w]) for w in SIZES]
    base=6+len(chunks)*16
    table=struct.pack('<HHH',0,1,len(chunks))
    for w,chunk in zip(SIZES,chunks):
        table+=struct.pack('<BBBBHHII',w%256,w%256,0,0,1,32,len(chunk),base)
        base+=len(chunk)
    path.write_bytes(table+b''.join(chunks))
    # Decode the actual ICO, not the in-memory source.
    check=Image.open(path)
    assert check.ico.sizes()=={(w,w) for w in SIZES}
    for n in SIZES:
        original=np.asarray(icons[n])
        decoded=np.asarray(check.ico.getimage((n,n)).convert('RGBA'))
        assert np.array_equal(original,decoded)


def proof(path):
    check=Image.open(path)
    sheet=Image.new('RGB',(860,600),'#172128')
    d=ImageDraw.Draw(sheet)
    d.rectangle((0,300,860,600),fill='#ebeae4')
    for row in (0,300):
        x=24
        for n in reversed(SIZES):
            img=check.ico.getimage((n,n))
            sheet.paste(img,(x,row+150-n//2),img)
            x+=n+36
    sheet.save(path.with_name('Folio-proof.png'))


if __name__=='__main__':
    dest=ROOT/'art'
    icons={n:draw_book(n) for n in SIZES}
    draw_book(1024).save(dest/'Folio.png')
    write_ico(icons,dest/'Folio.ico')
    if '--proof' in sys.argv: proof(dest/'Folio.ico')
    print('Created alpha PNG (1024) and tested 32-bit ICO frames',*SIZES)




