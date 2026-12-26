"""Folio House handwork accessories. Run from the FolioHouse directory.
python tools/baskets_bake.py
engine/Godot_v4.7.2-stable_win64_console.exe --headless --path game --script ../tools/baskets_pack.gd
Standalone sources use the room workshop's measured modelling functions and Pillow.
Everything here is in metres, Y up and +Z away from the hinge.
"""
from pathlib import Path
from math import tau,pi,cos,sin,sqrt,atan2
import struct
import house_bake as h
from house_bake import np, r, X,Y,Z, mx,norm, rgb,tint, at,quad,box,lathe,pole,ball,rod,beam,skin
from PIL import Image,ImageDraw

out=Path("art/baskets")
out.mkdir(exist_ok=True,parents=True)
rng=np.random.default_rng(81328)
brass="e9b868"
darkgold="b17736"
gilt="ffdc93"
shadow="633e25"
ink="2d2622"
walnut="9f5334"
flame="c27849"
rose="643229"
fern="2b6256"
leather="85422d"
cream="fff0cd"
velvet="962d41"

def save(name):
    """Compact buffer for headless asset conversion. UVs and vertex colour are authored here."""
    path=out/(name+".bin")
    points=[]
    nt=0
    with path.open('wb') as f:
        f.write(struct.pack('<I',len(h.data)))
        for (_,finish),parts in h.data.items():
            p,n,uv,c,tri=zip(*parts)
            offsets=np.cumsum([0]+[len(x) for x in p[:-1]])
            tris=np.concatenate([x+j for x,j in zip(tri,offsets)]).astype('<i4')
            nt+=len(tris)
            v=np.concatenate(p)
            points.append(v)
            n=norm(np.concatenate(n))
            uv=np.concatenate(uv)
            assert all(np.isfinite(x).all() for x in (v,n,uv))
            srgb=np.clip(np.concatenate(c),0,1)
            linear=np.where(srgb>.04045,((srgb+.055)/1.055)**2.4,srgb/12.92)
            namebytes=finish.encode()
            f.write(struct.pack('<III',len(namebytes),len(v),len(tris)))
            f.write(namebytes)
            for values in [v,n,uv,np.column_stack([linear,np.ones(len(v))])]:
                f.write(values.astype('<f4').tobytes())
            f.write(tris.tobytes())
    points=np.concatenate(points)
    print(name,len(h.data),"surfaces,",nt,"triangles,",points.min(0).round(4),points.max(0).round(4))

def cloth_print():
    """Repeat of a flowering pea vine printed by hand on unbleached cotton."""
    W=512
    base=Image.new("RGB",(W,W),"#ffead1")
    d=ImageDraw.Draw(base)
    stem="#627453"; deep="#215b54"; soft="#9eac78"; gold="#c48b35"
    def leaf(p,a,w,l,col):
        f=np.array([cos(a),sin(a)])
        s=np.array([-f[1],f[0]])
        d.polygon([tuple(p+s*v*w+f*u*l) for u,v in [(0,0),(.27,.42),(.66,.32),(1,0),(.65,-.36),(.29,-.47)]],col)
        d.line([tuple(p),tuple(p+.77*f*l)],gold,2)
    for x0 in (-256,0,256,512):
        for y0 in (-256,0,256,512):
            x=x0+128
            y=y0+128
            t=np.linspace(0,pi,25)
            d.line([(x+32.*sin(2*q),y-128+256*q/pi) for q in t],stem,5,joint="curve")
            for a in [1,-1]:
                b=np.array([x+25*a,y-57*a])
                leaf(b,-1.82 if a==1 else 1.31,29,67,soft)
                leaf(b,-.83 if a==1 else 2.27,39,82,deep)
                leaf(b,.06 if a==1 else pi+.1,28,65,stem)
            for x1,y1,k in [(x,y,1),(x+126,y-127,.68)]:
                centre=np.array([x1,y1])
                for j in range(6):
                    a=tau*j/6+pi/8
                    leaf(centre,a,38*k,63*k,"#a02e32")
                    leaf(centre,a,28*k,53*k,"#ee8c61")
                d.ellipse((x1-13*k,y1-13*k,x1+13*k,y1+13*k),fill="#ffdb90",outline="#9d521a",width=4)
                d.ellipse((x1-4,y1-4,x1+4,y1+4),fill="#703732")
    y,x=np.indices((W,W))
    weave=np.uint8((x+y)%2)
    shade=.953+.052*np.cos(x*pi*.5)*np.cos(y*pi*.5)+.023*weave+rng.normal(0,.036,(W,W))
    Image.fromarray(np.clip(np.asarray(base)*shade[...,None],0,255).astype("uint8")).save(out/"cambric.png")

def pipe(path,s,c,mat="metal",sides=7,guide=Z,d=None,power=1.,grain=(.21,.029),ao=.0):
    """Parallel bands lie across a moving orthonormal frame. d is the half-width on its second axis."""
    p=np.asarray(path,float)
    t=norm(np.gradient(p,axis=0))
    first=norm(guide-t*(guide*t).sum(-1,keepdims=True))
    second=norm(np.cross(t,first))
    a=np.linspace(0,tau,sides+1)
    cs=np.cos(a);sn=np.sin(a)
    def rnd(x,m):
        return np.sign(x)*np.power(abs(x),m)
    vs=p[:,None,:]+s*rnd(cs,power)[None,:,None]*first[:,None,:]+(s if d is None else d)*rnd(sn,power)[None,:,None]*second[:,None,:]
    nn=norm(rnd(cs,2-power)[None,:,None]*first[:,None,:]/s+rnd(sn,2-power)[None,:,None]*second[:,None,:]/(s if d is None else d))
    dist=np.cumsum(np.r_[0,np.linalg.norm(np.diff(p,axis=0),axis=1)])
    u,v=np.meshgrid(dist/grain[0],a*s/grain[1],indexing='ij')
    col=rgb(c)
    if ao:
        col=np.broadcast_to(col[:,None,:] if col.ndim==2 else col,vs.shape)*(1.-ao*np.abs(cs)[None,:,None]**3)
        col=col.reshape(-1,3)
    elif col.ndim==2:
        col=np.repeat(col,sides+1,axis=0)
    skin(vs,col,mat,normal=nn,uv=np.stack([u+r.random(),v+r.random()],axis=-1))

def ring(rx,rz,y,s,c,mat='wood',n=72,sides=7):
    a=np.linspace(0,tau,n+1)
    pipe(np.stack([rx*np.cos(a),np.full_like(a,y),-rz*np.sin(a)],-1),s,c,mat,sides,Y)

def medallion(x,y,z,scale=1.):
    """A sprig of fern and a small lozenge. Bookplate, textile label and case use the same motif."""
    with at((x,y,z)):
        s=scale
        for side in [-1,1]:
            a=np.linspace(0,1,14)
            def stem(t):return np.array([side*(.001+.015*t),.011*t*t-.006,.00016])*s
            pipe([stem(t) for t in a],.00046*s,gilt,'metal',4,Z)
            for t in [.17,.37,.58,.78]:
                for j in [-1,1]:
                    base=stem(t)
                    w=norm([.015*side,.022*t,0])
                    n=np.array([-w[1]*side,w[0]*side,0])*j
                    end=(n*.0035+w*.0042)*s
                    cross=norm(np.cross(Z,end))*.0012*s
                    quad(base,base+end*.43-cross,base+end,base+end*.51+cross,gilt,'metal')
        quad([0,.0005*s,0],[.0027*s,.0048*s,0],[0,.0091*s,0],[-.0027*s,.0048*s,0],brass,"metal")

def basket_work():
    """Peeled willow stakes, with steamed flat reeds passed alternately over and under each stake."""
    n=46
    def rad(y):
        return .154+.202*y+.003*sin(15*y),.106+.15*y+.002*sin(15*y)
    # Ash base board, raised heel and two bound foot courses.
    lathe((0,0,0),[(.0001,.002),(.985,.002),(1,.005),(1,.017),(.979,.023),(.02,.023),(.0,.023)],"a76836","wood",64,.156,.108)
    ring(.156,.107,.005,.005,"aa6739")
    ring(.158,.11,.013,.0047,"d49352")
    for i in range(n):
        a=tau*i/n
        def pos(y):
            x,z=rad(y)
            return np.array([x*cos(a),y,z*sin(a)])
        pipe([pos(q) for q in (.009,.04,.129,.172)],.00245,tint("cc8248",r.uniform(.86,1.12)),'wood',8,[cos(a),0,sin(a)],.00435,.64)
    # Each warp has four control points per pitch. Vertex colour carries occlusion at crossings.
    for j in range(18):
        y=.0202+j*.00835
        x,z=rad(y)
        a=np.linspace(0,tau,4*n+1)
        high=np.cos(a*n/2+pi*j)
        offset=.00405*high+.0005*np.cos(a*7+j*.35)
        path=np.stack([(x+offset)*np.cos(a),y+.00036*np.cos(7*a+.27*j),(z+offset)*np.sin(a)],axis=-1)
        shade=(.897+.11*high+r.uniform(-.035,.035))*(.91 if j in (0,1,16,17) else 1.)
        pigment="ac6030" if j in [2,14] else ("e4b068" if j in (3,15) else "dd9951")
        pipe(path,.0041,rgb(pigment)*shade[:,None],"wood",8,Y,.00125,.48,ao=.19)
    # Rolled upper lip is hemmed into the cambric.
    ring(.187,.131,.166,.0051,"b2713c")
    # The padded wicker base receives a separate oval pad. Use planar UVs
    # and radial shading, including the seam in the deepest part.
    a=np.linspace(0,tau,89)
    paths=[]
    for y,x,z in [(.024,0,0),(.024,.08,.068),(.024,.13,.088),(.024,.143,.096),(.0236,.148,.1)]:
        paths.append(np.stack([x*np.cos(a),np.full_like(a,y),z*np.sin(a)],axis=-1))
    y1=np.array(paths)
    colors=np.repeat(np.array([.79,.76,.71,.6,.4])[:,None]*rgb("f3d6a1"),len(a),axis=0)
    skin(y1,colors,"hide",normal=np.broadcast_to(Y,y1.shape),uv=y1[:,:,[0,2]]*1.8)
    ring(.144,.097,.0247,.00187,fern,"hide")
    # The shadow inside the weave prevents pinprick leaks of direct sunlight.
    lathe((0,0,0),[(.968,.018),(1,.04),(1.11,.11),(1.152,.163)],"976038","wood",72,.157,.108)
    # Walnut label tabs, brass rivets and gilded fern. Canted to match the flaring basket.
    with at((0,.103,.1275),.15,X):
        box((0,0,-.004),(.080,.033,.007),shadow,"hide",.002)
        box((0,0,0),(.084,.037,.004),leather,"hide",.0018)
        for j in (-1,1):
            for i in range(17):
                box((.0044*(i-8),.0155*j,.0021),(.003,.00061,.00023),"fac58d","hide")
            ball((j*.034,0,.0023),.0032,brass,"metal",9,(1,1,.48))
        medallion(0,-.002,.00233,1.36)

def basket_cloth():
    # Gathered calico lining hanging over the lip with a scalloped hem.
    a=np.linspace(0,tau,161)
    verts=[];shades=[]
    fold=.0025*np.cos(21*a)+.0012*np.sin(34*a)
    dark=.915+.08*np.sin(21*a)
    drape=.096*np.exp(-((a-2.37)/.367)**4)
    def row(rx,rz,y,amount,shade):
        pts=np.stack([(rx+amount*fold)*np.cos(a),np.ones_like(a)*y,(rz+amount*fold)*np.sin(a)],-1)
        verts.append(pts)
        shades.append(shade*dark[:,None]*rgb("ffffff"))
    row(.146,.098,.0232,.37,.42)
    row(.148,.099,.031,.51,.48)
    row(.154,.105,.061,.61,.54)
    row(.16,.109,.09,.88,.63)
    row(.169,.115,.122,.9,.66)
    row(.177,.122,.147,.7,.68)
    row(.178,.122,.169,.75,.87)
    row(.181,.126,.177,.55,.96)
    row(.19,.133,.179+.42*fold,.5,1.)
    row(.197,.141,.174+.47*fold,.65,.97)
    row(.198,.142,.167+.53*fold,.8,.94)
    for k in range(7):
        f=(k+1)/7
        depth=drape*f
        scallop=.005*np.sin(11*a+f)
        row(.198-.053*depth,.142-.033*depth,.167+.53*fold+scallop*f-f*.026-depth,.9+15*depth,.93-.045*f)
    # Planar bleed at the underside of the cuffs is solved by a double-sided material.
    v=np.array(verts)
    u=.187*a+.007*np.sin(3*a)
    uv=np.stack([np.broadcast_to(u,v.shape[:2]),np.cumsum(np.linalg.norm(np.diff(v,axis=0,prepend=v[:1]),axis=-1),axis=0)],axis=-1)
    uv[:,:,0]*=12/(.187*tau)
    uv[:,:,1]*=10.25
    skin(v,np.concatenate(shades),'linen',uv=uv)
    pipe(v[-1],.00267,fern,'hide',6,Y)
    pipe(v[-2],.00076,'cf6f4a','hide',5,Y)

def handles():
    # Cast brass escutcheons carry the rolled pivots of an offset bail.
    for s in [-1,1]:
        with at((s*.187,.145,0),pi/2*s,Y):
            with at((0,-.014,-.003),.20,X):
                box((0,0,0),(.031,.052,.004),leather,"hide",.0012)
                for j in [-1,1]:
                    ball((j*.0083,-.017,.0021),.0027,gilt,'metal',8)
            with at((0,0,.01),pi/2,X):
                lathe((0,0,0),[(.012,-.007),(.014,.0002),(.013,.002),(.008,.003),(.006,.007),(.008,.009),(.005,.011),(.0001,.012)],brass,'metal',16)
    # The bend leans away to leave access to the open basket from the front.
    def rail(a):
        return [.204*cos(a),.145+.173*sin(a),-.087*sin(a)]
    angles=np.linspace(0,pi,73)
    pipe([rail(a) for a in angles],.0048,brass,"metal",9,[0,.45,.89])
    for side in [-1,1]:
        t=pi/2+side*.309
        for offset,d,col in [(0,.0087,gilt),(.018,.0074,darkgold),(.031,.0078,brass)]:
            a=t+offset*side
            rod(rail(a-.011),rail(a+.011),d,col,'metal',12)
    angles=np.linspace(pi/2-.314,pi/2+.314,38)
    pipe([rail(a) for a in angles],.0086,leather,'hide',9,[0,.45,.89])
    angles=np.linspace(pi/2-.3,pi/2+.3,125)
    p=np.array([rail(a) for a in angles])
    ax=norm(np.gradient(p,axis=0))
    w=norm(np.cross(ax,[0,.45,.89]))
    q=np.linspace(0,14*tau,len(p))[:,None]
    p+=.00826*(w*np.sin(q)+np.cross(w,ax)*np.cos(q))
    pipe(p,.00077,"efb87c","hide",5,ax)

def needles():
    # The sharpened ends are down in a short leather needle roll. The four
    # contrasting toggles above it form a small fan, held by a silk bow.
    pivot=np.array([-.126,.190,-.035])
    with at((-.116,.148,-.033),.21,Z):
        # Fasten the sheath through two slotted leather tabs, stitched
        # through to the dark side of the inner hem.
        with at((0,0,0),-.54,Y):
            for y in [.021,-.016]:
                p=np.array([[-.048,y,-.025],[-.018,y,-.023],[-.009,y,-.019],[-.003,y,-.014]])
                p[:,2]+=.005
                pipe(p,.0098,leather,"hide",8,Y,.0016,.34)
                p[:,2]*=-1
                pipe(p,.0098,leather,"hide",8,Y,.0016,.34)
                pole((0,y,0),.019,.0221,"ab5838","hide",18)
                for dy in [-.008,.008]:
                    pole((0,y+dy,0),.0018,.0223,"efc789","hide",18)
        pole((0,0,0),.106,.021,leather,"hide",20)
        pole((0,.051,0),.005,.022,"b56843","hide",18)
        pole((0,.054,0),.002,.0215,"322e25","hide",18)
        ball((0,.021,.0218),.0028,brass,"metal",9,(1,1,.56))
    for i,(a,hgt,z,col) in enumerate([(.365,.335,-.033,fern),(.26,.347,-.044,"b04b3e"),(.025,.317,-.027,fern),(-.154,.336,-.042,"b04b3e")]):
        stem=mx(Z,a)@mx(X,(i-1.5)*.067)
        length=(hgt-pivot[1])/stem[1,1]
        with at((pivot[0]-.01+i*.006,pivot[1],z),stem):
            pole((0,length*.5,0),length,.0033,"f3c883" if i%2 else "e6a65c","wood",9)
            pole((0,length-.004,0),.008,.004,brass,'metal',9)
            pole((0,length-.012,0),.0019,.0035,walnut,"wood",9)
            lathe((0,length,0),[(.003,-.002),(.006,.0),(.007,.004),(.006,.009),(.004,.011),(.001,.0113)],col,"wood",14)
            pole((0,length+.003,0),.0016,.00713,gilt,'metal',12)
            ball((0,length+.011,0),.0028,brass,"metal",9,(1,.57,1))
    # A narrow teal ribbon around the roll. Paths for each folded ear and tail
    # are separate to preserve the twist and silhouette at grazing angles.
    with at((-.127,.198,-.012),.13,Y):
        with at((0,0,-.021),.21,Z):
            lathe((0,0,0),[(.022,-.007),(.023,-.006),(.023,.007),(.0208,.007)],fern,'hide',16)
        ball((0,0,.002),.008,"49a489","hide",10,(.94,1,.54))
        for side in [-1,1]:
            t=np.linspace(0,1,22)
            loop=np.stack([(np.sin(t*pi)*.022+.003)*side,.009*np.sin(2*pi*t)+.006*t+.003,np.cos(t*pi)*.004],-1)
            pipe(loop,.0048,fern,"hide",8,Z,.0008,.64)
            tail=np.stack([side*(.003+.006*t+.005*np.sin(4*t)),-.002-t*(.045+side*.005),.004+np.sin(5*t)*.002],-1)
            pipe(tail,.0049,fern,"hide",8,X,.00091,.47)

def woven():
    basket_work()
    basket_cloth()
    handles()
    needles()

def strip(a,b,width,col=gilt,z=0.,mat="metal"):
    a=np.array([*a,z]);b=np.array([*b,z])
    n=norm(np.cross(Z,b-a))*(width/2)
    quad(a-n,b-n,b+n,a+n,col,mat)

def bezel(w,d,c,y,t=.002,hgt=.0015,mat="metal"):
    for side in [-1,1]:
        box((0,y,side*(d-t)*.5),(w,hgt,t),c,mat,.0004)
        box((side*(w-t)*.5,y,0),(t,hgt,d-t*2),c,mat,.0004)

def medallion_case():
    # The crystal shape represents an engraved twenty-sided die. Two fern
    # impressions and a four-point rule tie this case to the keeper's ticket.
    for radius in [.040,.043]:
        a=np.linspace(0,tau,53)
        pipe(np.stack([radius*np.cos(a),radius*np.sin(a),np.zeros_like(a)],-1),.00065,gilt,'metal',5,Z)
    for side in [-1,1]:
        for j in range(6):
            ang=side*(.64*j+.06)
            x=.0364*cos(ang);y=.0364*sin(ang)
            for sign in [-1,1]:
                ball([x*sign,y,.00025],.00093,"f4bc66","metal",6,(1,1,.33))
        for k in [-1,1]:
            with at((.093*side,.038*k,0),pi if k>0 else 0,Z):
                medallion(0,0,.0,.96)
            strip((.054*side,.022*k),(.113*side,.022*k),.00066)
            strip((.087*side,.021*k),(.117*side,.021*k),.00094)
            strip((.117*side,.021*k),(.119*side,.024*k),.00094)
            strip((.119*side,.024*k),(.119*side,.047*k),.00094)
        # Inward lozenges and double diamonds
        with at((.079*side,0,.0002),pi if side<0 else 0,Z):
            strip((-.031,0),(.041,0),.0012)
            for dx,rr in [(-.013,.006),(0,.012),(.013,.006)]:
                for k in [-1,1]:
                    strip((dx-rr,0),(dx,.88*rr*k),.0012)
                    strip((dx,.88*rr*k),(dx+rr,0),.0012)
    outer=[np.array([.031*cos(a),.031*sin(a)]) for a in np.arange(6)*pi/3+pi/2]
    inner=[np.array([.0175*cos(a),.0175*sin(a)]) for a in np.arange(3)*tau/3-pi/2]
    for j in range(6):
        strip(outer[j-1],outer[j],.0015)
    for j in range(3):
        strip(inner[j-1],inner[j],.00135)
        for k in range(2*j+2,2*j+5):
            strip(inner[j],outer[k%6],.00117)
    # A fleur-de-lis cut into the central facet
    medallion(0,.002,.00015,.4)

def marquetry():
    for i in range(16):
        a=i*pi/8
        l=.115 if i%8==0 else (.053 if i%4==0 else (.039 if i%2==0 else .024))
        tip=np.array([l*cos(a),l*sin(a)])
        half=np.array([.009*cos(a),.009*sin(a)])
        n=np.array([-sin(a),cos(a)])*.0048
        v=np.array([[0,0,0],[*(half-n),0],[*tip,0],[*(half+n),0]])
        quad(*v,"d59351" if i%2 else "efbf80","wood")
        strip(tip,half,.00124,brass,.00006)
    for rr in [.041,.043]:
        t=np.linspace(0,tau,49)
        pipe(np.stack([rr*np.cos(t),rr*np.sin(t),np.zeros_like(t)],-1),.00059,gilt,"metal",5,Z)
    for side in [1,-1]:
        for k in [-1,1]:
            with at((.103*side,.046*k,.00035),-2.5 if k>0 else .56,Z):
                medallion(0,0,0,.83)

def screw(x,y,z=.0):
    with at((x,y,z),r.uniform(.2,2.8),Z):
        with at((0,0,0),pi/2,X):
            pole((0,0,0),.0009,.00167,brass,'metal',9)
        box((0,0,.00055),(.00238,.00038,.00015),shadow,"metal")

def casket_corners(y,hgt):
    # Four wrapped and screwed corner bands with curled ends.
    for s in [-1,1]:
        for t in [-1,1]:
            with at((s*.148,y,t*.088),0 if t>0 else pi,Y):
                sign=-s*t
                for i in range(2):
                    with at((0,0,0),0 if i==0 else -sign*pi/2,Y):
                        side=sign if i==0 else -sign
                        box((side*.010,0,.0002),(.021,hgt,.00139),brass,"metal",.00044)
                        for dy in [-1,1]:
                            box((side*.011,dy*(hgt-.00125)*.5,.00095),(.021,.0013,.00066),gilt,"metal",.00026)
                        screw(side*.0145,0,.001)

def hinge(lid):
    for x in [-.093,.093]:
        for j in range(5):
            if j%2==int(lid):
                with at((x+.009*(j-2),0,-.002),pi/2,Z):
                    pole((0,0,0),.00885,.00325,brass,"metal",12)
        s=1. if lid else -1.
        box((x,s*.00925,-.00047),(.039,.012,.0013),brass,"metal",.00044)
        for sign in [-1,1]:
            with at((x,s*.009,0),pi,Y):
                screw(sign*.014,0,.0012)

def case_base():
    # Velvet settles in a removable shallow tray on a ten-millimetre plinth.
    for s in [-1,1]:
        for j in [-1,1]:
            lathe((s*.13,0,j*.069),[(0,0),(.007,0),(.008,.002),(.006,.005),(.008,.007)],darkgold,"metal",10)
    box((0,.0105,0),(.294,.011,.174),walnut,"wood",.0013)
    for s in [-1,1]:
        box((0,.038,.082*s),(.296,.047,.012),walnut,"wood",.00125)
        box((.142*s,.038,0),(.012,.047,.152),walnut,"wood",.00125)
        box((0,.036,.074*s),(.272,.043,.004),tint(velvet,.82),"velvet",.00086)
        box((.134*s,.036,0),(.004,.043,.144),tint(velvet,.83),"velvet",.00086)
    # Small diamonds pressed into the velvet base. The tops remain flush at
    # nineteen millimetres. Stitch depressions are less than half a millimetre.
    x,z=np.meshgrid(np.linspace(-.133,.133,82),np.linspace(-.073,.073,46))
    seam=np.exp(-42*np.minimum(np.sin(pi*(x+z)/.026)**2,np.sin(pi*(x-z)/.026)**2))
    edge=np.minimum(.133-np.abs(x),.073-np.abs(z))
    light=.96-.18*seam-.30*np.exp(-edge/.0075)
    surface=np.stack([x,.019-.0004*seam,z],axis=-1)
    skin(surface,(light[...,None]*rgb(velvet)).reshape(-1,3),"velvet",flip=True,uvscale=(.216,.128))
    # A compressed velvet welt and burnished edge.
    bezel(.264,.144,tint(velvet,.58),.0193,.0021,.0016,"velvet")
    bezel(.264,.144,tint(velvet,1.03),.0213,.0019,.0015,"velvet")
    bezel(.265,.145,tint(velvet,1.08),.0546,.0021,.0015,"velvet")
    bezel(.294,.174,rose,.061,.011,.002,"wood")
    bezel(.276,.156,brass,.0615,.0016,.0008)
    bezel(.297,.177,darkgold,.016,.0021,.0013)
    bezel(.297,.177,brass,.058,.0016,.001)
    bezel(.297,.177,"efca7f",.054,.0014,.0009,"wood")
    bezel(.297,.177,"efca7f",.021,.0014,.0009,"wood")
    casket_corners(.024,.024)
    with at((0,.062,-.088)):hinge(False)
    # Brass lock plate, ebony key opening, drop-shaped catch.
    with at((0,.04,.089)):
        box((0,0,0),(.042,.031,.0025),darkgold,"metal",.00086)
        box((0,0,.00065),(.037,.029,.0023),brass,"metal",.00088)
        for s in [-1,1]:
            screw(.014*s,-.007,.0019)
            screw(.014*s,.007,.0019)
        with at((0,.006,.00194),pi/2,X):
            pole((0,0,0),.00084,.0042,shadow,"metal",12)
        quad((-.003,-.008,.0021),(.003,-.008,.0021),(.00135,.004,.0021),(-.00135,.004,.0021),shadow,"metal")
        for s in [-1,1]:
            with at((.028*s,0,0),pi/4,Z):
                box((0,0,0),(.007,.007,.001),brass,"metal",.00028)

def case_lid():
    with at((0,0,.088)):
        box((0,.018,0),(.296,.012,.176),walnut,"wood",.00125)
        bezel(.296,.176,walnut,.0065,.013,.0127,"wood")
        bezel(.274,.154,brass,.0013,.002,.00125)
        bezel(.297,.177,gilt,.0043,.002,.0015)
        bezel(.297,.177,darkgold,.0202,.002,.0015)
        bezel(.294,.174,flame,.0235,.012,.002,"wood")
        bezel(.274,.154,brass,.024,.002,.0012)
        bezel(.256,.136,"efca7f",.024,.0014,.001,"wood")
        # Pressed interior panel and decorative rules in gold leaf.
        box((0,.007,0),(.2715,.010,.151),tint(velvet,.91),"velvet",.0015)
        bezel(.258,.138,gilt,.0018,.0016,.00075)
        bezel(.250,.130,brass,.0018,.00086,.00059)
        casket_corners(.015,.015)
        with at((0,.00179,0),pi/2,X):medallion_case()
        with at((0,.02421,0),-pi/2,X):marquetry()
        box((0,.009,.0895),(.034,.012,.0017),brass,"metal",.00069)
        rod((-.015,.003,.091),(.015,.003,.091),.0025,gilt,"metal",11)
        for s in [-1,1]:screw(.013*s,.011,.0905)
    hinge(True)

if __name__ == "__main__":
    cloth_print()
    for i,(name,build) in enumerate([("willow",woven),("casket",case_base),("lid",case_lid)]):
        h.setup(90+i)
        build()
        save(name)



