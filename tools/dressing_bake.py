"""Folio House 1.1. Additional joinery, picture hanging, textiles and plants.
Run from source root after tools/dressing_prints.py. No third party models.
The old collision map controls the room. New pieces decorate otherwise fixed
walls, high fittings, existing chairs and tables, and the interior of windows.
"""
from pathlib import Path
import sys,math,struct
import house_bake as h
from house_bake import (X,Y,Z,np,pi,tau,r,sin,cos,atan2,sqrt,rgb,tint,norm,at,mx,
    box,quad,skin,beam,rod,pole,arch,ball,lathe,frame,soft,oak,edge,walnut,wood,ebony,
    brass,cream,gilt,wine,black,fern)
from baskets_bake import pipe
from collections import defaultdict
ROOT=Path('tools/dressing_work')
ROOT.mkdir(parents=True,exist_ok=True)
u=r.uniform
pick=r.choice
pine='254b45';ivory='fff3d8';cinnabar='93372f';gold='f8c975';navy='243750'
def save(idx):
    pieces=defaultdict(list)
    rename={'flax':'cloth','hide':'cloth','matte':'plain','stone':'plain'}
    for (zone,mat),p in h.data.items():
        pieces[rename.get(mat,mat)].extend(p)
    path=ROOT/f"kit{idx}.bin"
    nt=0
    with path.open('wb') as f:
        f.write(struct.pack('<I',len(pieces)))
        for finish,parts in pieces.items():
            positions,n,uv,c,faces=zip(*parts)
            indices=np.cumsum([0]+[len(v) for v in positions[:-1]])
            tri=np.concatenate([a+k for a,k in zip(faces,indices)]).astype('<i4')
            nt+=len(tri)
            v=np.concatenate(positions)
            n=norm(np.concatenate(n))
            uv=np.concatenate(uv)
            assert all(np.isfinite(a).all() for a in (v,n,uv))
            srgb=np.clip(np.concatenate(c),0,1)
            linear=np.where(srgb>.04045,((srgb+.055)/1.055)**2.4,srgb/12.92)
            f.write(struct.pack('<III',len(finish),len(v),len(tri)))
            f.write(finish.encode())
            for a in [v,n,uv,np.column_stack([linear,np.ones(len(v))])]:f.write(a.astype('<f4').tobytes())
            f.write(tri.tobytes())
    print(idx,len(pieces),"surfaces",nt,"triangles",flush=True)
def atlas(i,x,y):
    return np.stack([((i%4)*512+9+494*np.asarray(x))/2048,((i//4)*512+9+494*np.asarray(y))/2048],axis=-1)
def print_quad(p,w,height,i,c='ffffff'):
    x,y,z=p
    w*=.5;height*=.5
    quad([x-w,y-height,z],[x+w,y-height,z],[x+w,y+height,z],[x-w,y+height,z],c,'print',
          uv=atlas(i,[0,1,1,0],[1,1,0,0]))
def picture(p,w,height,i,yaw=0,accent=brass):
    with at(p,yaw):
        d=min(w,height)
        t=min(.074,d*.079)
        box((0,0,.015),(w,height,.026),ebony,'wood',.005)
        frame((0,0,.026),w,height,oak,'wood',t,.029)
        frame((0,0,.041),w-.011,height-.011,accent,'metal',t*.4,.013)
        frame((0,0,.046),w-.052*d,height-.052*d,walnut,'wood',t*.45,.024)
        frame((0,0,.042),w-.119*d,height-.119*d,gilt,'metal',t*.21,.021)
        frame((0,0,.036),w-.155*d,height-.155*d,brass,'metal',t*.14,.011)
        print_quad((0,0,.0301),w-.14*d,height-.14*d,i)
        if d>.7:
            for s in [-1,1]:
                for t in [-1,1]:
                    ball((s*(w*.5-.026),t*(height*.5-.026),.06),.024,accent,'metal',6,(1,1,.45))
            box((0,-height*.5+d*.035,.064),(w*.174,d*.033,.009),accent,'metal',.002)
            box((0,-height*.5+d*.035,.069),(w*.114,d*.005,.001),ebony)
def desk_print(p,w,height,i,angle=0):
    with at(p,mx(Y,angle)@mx(X,-pi/2)):
        box((0,0,.002),(w+.003,height+.002,.004),cream,'plain')
        print_quad((0,0,.0046),w,height,i)
def chain(p,q,t=.008,c=brass,mat='metal'):
    p=np.array(p);q=np.array(q)
    up=norm(q-p);side=norm(np.cross(up,X if abs(up[0])<.78 else Z));front=np.cross(up,side)
    pts=[side*t+front*t,-side*t+front*t,-side*t-front*t,side*t-front*t]
    for i in range(4):
        a=pts[i];b=pts[i-1]
        quad(p+a,q+a,q+b,p+b,c,mat)
def leaf(p,v,w,c,tilt=.1,curl=.1):
    p=np.array(p);v=np.array(v)
    ax=norm(np.cross(v,Y if abs(norm(v)[1])<.96 else X))
    d=mx(norm(v),tilt)@ax*w*.5
    q=p+v*.42
    a=q+d-Y*curl*w;b=q-d-Y*curl*w
    tip=p+v-Y*curl*2*w
    quad(p,a,tip,q+Y*.001,c,'leaf')
    quad(p,q+Y*.001,tip,b,tint(c,.84),'leaf')
def palm(p,s=.7,n=14,col='577b3d',lean=0):
    """Fan of curved ribbed leaves overhanging the actual ceramic pot."""
    p=np.array(p)
    for j in range(n):
        a=tau*(j+u(-.3,.3))/n
        d=np.array([cos(a),0,sin(a)])
        w=np.cross(Y,d)
        k=u(.77,1.17)*s
        c=tint(col,u(.76,1.4))
        if j%3==1:c=tint(c,1.14)
        rise=u(.88,1.5);fall=u(.79,1.24)
        def stem(t):return p+k*(d*.75*t+Y*(rise*t-fall*t*t)+Z*t*lean)
        for t in [0,.25,.5,.75]:
            chain(stem(t),stem(t+.25),k*.0036,tint(c,.87),'leaf')
        for t in np.linspace(.12,.96,13):
            length=k*sin(t*pi+.03)**.59*u(.09,.17)
            base=stem(t)
            for sign in [-1,1]:
                ax=w*sign*.8+d*.75+Y*(.34-.69*t)+Z*lean
                mid=base+ax*length*.55+Y*k*.018
                span=(w*sign*.66-d*.58+Y*(.54*t-.23))*length*.133
                quad(base,mid+span,base+ax*length,mid-span,tint(c,u(.81,1.12)),'leaf')
def pot(p,height=.26,tile=11,colour=ivory):
    hgt=height
    with at(p):
        lathe((0,0,0),[(.09*hgt,0),(.312*hgt,0),(.326*hgt,.055*hgt),(.302*hgt,.12*hgt),(.466*hgt,.83*hgt),(.497*hgt,.863*hgt),(.49*hgt,.929*hgt),(.438*hgt,hgt),(.391*hgt,hgt),(.381*hgt,.928*hgt)],colour,'plain',24)
        a=np.linspace(0,tau,41)
        v=[]
        for y,rad in [(.114,.306),(.33,.429),(.62,.494),(.724,.502),(.851,.467)]:
            v.append(np.stack([rad*np.cos(a),np.full_like(a,y),-rad*np.sin(a)],axis=-1)*hgt)
        pole((0,.003,0),.006,.185*hgt,ivory,'plain',14)
        # Repeat only at segment seams, avoiding interpolation across the sheet.
        for j in range(4):
            points=np.array(v)[:,j*10:j*10+11]
            u0,v0=np.meshgrid(np.linspace(0,1,11),np.linspace(1,0,len(v)))
            skin(points,colour,'print',uv=atlas(tile,u0,v0))
        for y,rad in [(.091,.335),(.83,.486),(.94,.486),(.992,.446)]:
            lathe((0,0,0),[(rad*hgt,(y-.019)*hgt),((rad+.009)*hgt,y*hgt),(rad*hgt,(y+.019)*hgt)],brass,'metal',24)
        pole((0,.949*hgt,0),.009,.393*hgt,'342722','plain',12)
    return np.array(p)+Y*hgt*.95
def flowers(p,s=1.,palette=0,n=14):
    """Fine woody sprays, paired leaves and five cupped petals per blossom."""
    p=np.asarray(p)
    colours=[['fff4dd','ebb9ae','f8e4d7','e9998f'],['c75050','cd6d56','e2a071','f8e8c4'],
             ['e2b16e','f0d5af','dcc1ba'],['b8a4df','e8d5ff','e196b2','fcf0e3']][palette]
    for i in range(n):
        a=tau*(i+u(-.22,.22))/n
        reach=u(.16,.36)
        high=.83-reach*.85+u(-.138,.17)
        toward=np.array([cos(a),0,sin(a)])
        side=np.cross(toward,Y)
        k=s*u(.77,1.18)
        def branch(t):return p+k*(toward*reach*(t**1.22)+Y*(t*high+.11*sin(t*pi)))
        stem=pick(['665632','785033','53713f'])
        for t in [0,.33,.66]:chain(branch(t),branch(t+.34),.0024*s,stem,'leaf')
        for t in [.19,.34,.56,.64,.81]:
            sign=pick([-1,1])
            leaf(branch(t),(toward*(.042+t*.035)+side*sign*u(.023,.093)+Y*(.105-t*.093))*s,.045*s,pick(['456738','517331','8c9748']),u(-.76,.76),.26)
        for t in [.56,.74,.89,1.]:
            o=branch(t)
            q=o+(side*u(-.083,.068)+toward*u(-.01,.052)+Y*u(.032,.091))*s
            chain(o,q,.00168*s,stem,'leaf')
            rad=s*u(.024,.046)
            c=pick(colours)
            for j in range(5):
                ang=j*tau/5
                d=rad*(toward*cos(ang)+side*sin(ang)+Y*u(.28,.77))
                w=rad*(-toward*sin(ang)+side*cos(ang))*.527
                quad(q,q+.63*d-w,q+1.206*d,q+.63*d+w,tint(c,u(.88,1.12)),'leaf')
            quad(q+Y*.006-X*rad*.24,q+Y*.006-Z*rad*.24,q+Y*.006+X*rad*.24,q+Y*.006+Z*rad*.24,'ffbb50','leaf')
def cascade(p,s=1,n=11,tone=0,width=.53,hang=True):
    p=np.array(p)
    dark,mid,bright=[('223e23','4c752d','a1b755'),('254437','467450','96b081'),('543e1e','71822c','cca943')][tone]
    for j in range(n):
        x=width*((j+.5)/n-.5)
        reach=u(.32,.95)*s
        length=s*u(.27,1.01)*(1.23 if abs(x)<.15 else .85)
        d=-1. if hang else 1.
        def stem(t):return p+np.array([x*(1+t*.53)+.049*sin(10*t+j),d*length*t+.219*s*(1.-np.exp(-31*t))*np.exp(-7*t),.12+reach*.211*(1.-np.exp(-17*t))+.037*cos(t*7+j)])
        tip=stem(0.)
        for t in np.linspace(.04,1,max(5,int(length/.071))):
            pt=stem(t)
            chain(tip,pt,.00218,mid,'leaf');tip=pt
            size=(1.057-.42*t)*s**.5
            for sign in [-1.,1.]:
                vec=np.array([sign*u(.04,.121),d*u(.061,.116)+.052*(1-t),u(.014,.108)])*size
                c=pick([dark,mid,bright,mid])
                leaf(pt,vec,u(.062,.113)*size,tint(c,u(.86,1.27)),u(-.84,.81),.21)
def full_rail(p,yaw=0,scale=1.,tone=0):
    with at(p,yaw):
        # Matches the bearing points of the existing high planters.
        cascade((0,0,-.054),scale,12,tone,.494)
        palm((0,.22,.011),.53*scale,11,'729739' if tone!=1 else '577747',.19)
def hanging(p,length,s=.68,tone=0):
    with at(p):
        c=pot((0,-length-.21,0),.241,11 if tone==0 else 12)
        for a in [0.,tau/3,2*tau/3]:
            chain([0,0,0],[.116*cos(a),-length-.074,.116*sin(a)],.0047,brass)
        pole((0,-.034,0),.068,.049,brass,'metal',10)
        palm(c,s,13,['618e49','39694c','789246'][tone])
        cascade(c-Z*.035,.65,6,tone,.182)
def loaf(p,angle,shade,seed=0):
    """A loose, pinched squab with a corded edge tailored to the club chair."""
    with at(p,angle):
        with at((0,.606,-.053),mx(Z,.19 if seed%2 else -.16)@mx(X,-.345)):
            a,b=np.meshgrid(np.linspace(-1,1,18),np.linspace(-1,1,18))
            pillow=.059*(np.maximum(0,1.-a*a)*np.maximum(0,1.-b*b))**.4
            press=.006*np.sin(a*16+b*22)*(a*a+b*b)**.5
            v=np.stack([a*(.184+.024*b*b),b*(.17+.024*a*a),pillow+press],-1)
            skin(v,ivory,'print',uv=atlas(shade,a*.5+.5,.5-b*.5))
            back=v.copy();back[:,:,2]=-pillow+press
            skin(back,'8d653c','cloth',flip=True)
            for points in (v[0],v[-1],v[:,0],v[:,-1]):
                pipe(points,.0054,'e0b875','cloth',5,Z)
def chair(p,angle,tile=12,side=-1,width=.925):
    with at(p,angle):
        loaf((.076*side if width<1. else .294*side,0,0),0,tile,tile)
        # A folded wool throw over one rolled arm.
        x0=-side*(width*.5-.105)
        profile=[(-.193,.441),(-.184,.604),(-.135,.68),(-.09,.746),(-.025,.77),(.045,.766),(.129,.719),(.159,.608),(.178,.463),(.153,.297),(.15,.251)]
        t=np.linspace(-1.,1.,25)
        cloth=[]
        for i,(w,y) in enumerate(profile):
            wr=.014*np.cos(10*t-i*.123)+.008*np.cos(16*t+i*.5)
            cloth.append(np.stack([x0-side*(w+wr*(.1 if 2<i<7 else .67)),y+wr*(1 if 2<i<7 else .45),t*.182+.121+.024*sin(.42*i)],-1))
        v=np.array(cloth)
        mat=['976531','395f53','c99043','6c414c'][tile-12]
        skin(v,mat,'cloth',(.743,.87))
        for i in [1,9]:
            pipe(v[i],.007,cream,'cloth',5,Y)
        for j in range(1,len(t),2):chain(v[-1,j],v[-1,j]+np.array([-.011*side,-u(.03,.067),.003]),.0037,cream,'cloth')
def corner(p,yaw,tile):
    with at(p,yaw):
        chair((-.59,0,0),.45,tile)
        shade((.303,.564,.076),.166)
        desk_print((.324,.563,.339),.134,.17,10,-.231)

def drape(x0,base,top,w=.62,c=wine,side=1,z=.208,lower=.19):
    """Weighted drapes gathered at the outside jamb. Width is measured at the rod."""
    with at((x0,base,z)):
        height=top-base
        ys=np.linspace(0.,1.,24)
        vs=np.linspace(-.5,.5,33)
        v,t=np.meshgrid(vs,ys)
        tie=.31
        k=np.clip(abs((t-tie)/.53),0,1)
        fall=.26+.75*k**.83+.11*(1-t)**4
        ripple=np.cos(v*29+.3*t+.41*np.sin(6*t+v*6))
        curve=.5+.5*ripple
        depth=np.minimum(.094,w*.132)
        xx=w*(v*fall+side*(.11-.305*k))
        yy=t*height+.018*ripple*(1.-t)**10+.021*curve*(1.-t)
        zz=depth*(.15+fall*.37)+ripple*depth*.72*fall+.022*np.sin(8*t+v)-.033*np.exp(-np.abs(t-tie)*22)
        q=np.stack([xx,yy,zz],axis=-1)
        shade=.765+.263*curve+.08*np.cos(v*19-t*2)
        skin(q,(rgb(c)*shade[...,None]).reshape(-1,3),'cloth',(w*2,height*1.4))
        # Silk selvedge, bottom hem and a two-strand tasselled cord.
        for j in ([0,2] if side==1 else [-1,-3]):
            pipe(q[:,j]+Z*.004,.009 if abs(j)<=1 else .005,gold,'cloth',6,X)
        pipe(q[0],.009,'c6944f','cloth',6,Y)
        y=height*tie
        k=side*.11*w
        for j in [0,.025]:
            a=np.linspace(0,tau,27)
            pipe(np.stack([k+.21*w*np.cos(a),y+j+.025*np.cos(a),.007+.087*np.sin(a)],-1),.012,gold,'cloth',7,Y)
        for j in [-.027,.027]:
            q0=np.array([k+.023*side,y,.085])
            q1=q0+[j,-.17+j,.015]
            chain(q0,q1,.0072,brass)
            lathe(q1,[(.036,-.128),(.038,-.112),(.022,-.052),(.015,-.012),(.021,-.005),(.006,.003)],'daae64','cloth',10)
            ball(q1,.024,brass,'metal',8)
        chain([-.46*w-side*.17*w,height,.042],[.46*w-side*.17*w,height,.042],.021,brass)
        # Return this short swinging rod to a hinge on the window post.
        anchor=.149*w*side
        chain((anchor,height,.043),(anchor,height,-z-.018),.018,brass)
        chain((anchor,height-.129,-z),(anchor,height,.033),.013,brass)
        box((anchor,height-.05,-z+.051),(.052,.188,.063),brass,'metal',.004)
        pipe(q[-1]+Z*.003,.014,'deb16a','cloth',7,Y)
        for j in [-1,1]:ball((w*(.46*j-side*.17),height,.042),.051,brass,'metal',9)
        for j in [0,7,16,24,32]:
            chain(q[-1,j],q[-1,j]*[1,1,0]+Z*.042,.0105,brass)
def curtain(x,z,yaw,span,low,high,w,c):
    with at((x,0,z),yaw):
        for side in [-1,1]:drape(.5*span*side,low,high,w,c,side)
def shade(p,w):
    """Inlaid amber and green glass scaled to the little reading lights."""
    with at(p):
        for i in range(32):
            a=tau*i/32;b=a+tau/32
            def arc(angle,r,y):
                return np.array([cos(angle)*r*w,y,sin(angle)*r*w])
            for j,((r0,y0),(r1,y1)) in enumerate(zip(
                [(1.027,.319),(1.022,.349),(.965,.403),(.715,.45),(.451,.48)],
                [(1.022,.349),(.965,.403),(.715,.45),(.451,.48),(.125,.498)])):
                c=[['c15b27','ffd364'],['528358','df772d'],['eda442','e7bf50'],['ffea92','d06323'],['ca6f2e','e8c26c']][j][i//2%2]
                q=[arc(a,r0,y0),arc(b,r0,y0),arc(b,r1,y1),arc(a,r1,y1)]
                quad(*q,c,'glass')
                if i%2==0:chain(q[0],q[-1],.003,black)
                if j in [1,2,3]:chain(q[0],q[1],.0018,black)
def panel_run(x0,x1,y,z,height,n,fill=walnut):
    step=(x1-x0)/n
    for i in range(n):
        x=x0+(i+.5)*step
        box((x,y,z),(step-.036,height,.018),fill,'wood')
        for k,c,t in [(0,edge,.029),(.063,wood,.021),(.113,brass,.006)]:
            frame((x,y,z+.017),step-.048-k,height-k,c,'metal' if c==brass else 'wood',t,.023)
def balustrade(x0,x1,z,high=False):
    y=3.073
    box(((x0+x1)*.5,y,z),(x1-x0,.132,.046),'563425','wood',.006)
    n=max(2,round((x1-x0)/.34))
    for i in range(n):
        x=x0+(i+.5)*(x1-x0)/n
        box((x,y,z+.036),((x1-x0)/n-.047,.102,.05),oak,'wood',.007)
        box((x,y,z+.055),((x1-x0)/n-.068,.071,.032),ebony,'wood',.006)
        if i%3==1:ball((x,y,z+.075),.023,brass,'metal',6,(1,1,.43))
    if high:
        for x in np.linspace(x0+.23,x1-.23,max(2,round((x1-x0)/2.54))):
            with at((x,3.134,z+.016)):
                for i in [0,.038,.078]:
                    box((0,-.129+i*.56,.024-i*.36),(.087+i,.16,.077),oak if i else wood,'wood',.006)
def stair_panels(idx):
    reverse=idx==1
    with at((8.85,0,2.6),pi) if reverse else at((0,0,0)):
        # Flat inserts on the under-stair cupboards. The full stair width stays clear.
        for j in range(5):
            z=-.93+j*.81
            height=(4.2-(z+.405))*3.2/5.6
            if height<.34:continue
            with at((5.298 if reverse else 3.451,height*.5,z),pi/2 if reverse else -pi/2):
                if reverse:
                    box((0,0,.002),(.796,height-.042,.014),walnut,'wood')
                    frame((0,0,.014),.736,height-.089,edge,'wood',.036,.034)
                if height>1.12:
                    count=2 if j==0 and idx!=5 else 1
                    for k in range(count):
                        plate={0:[8,0,9,5],1:[1,4,3,6],5:[9,3,8,2],7:[6,2,4,3]}[idx][j]
                        tall=.501 if count==2 or plate<4 else .621
                        picture((0,height*.081+((.5-k)*.609 if count==2 else 0),.012 if reverse else .001),.445,tall,plate if k==0 else [2,0,1,2,0,0,0,8][idx])
                for d,c in [(0,oak),(.051,brass)]:
                    frame((0,0,.014 if reverse else .005),.588-d,height-.24-d,c,'metal' if d else 'wood',.008 if d else .025,.014)
        for i in range(19):
            x=4.425;z=4.2-(i+.5)*5.6/19;y=(i+1)*3.2/19
            for side in [-1,1]:
                box((x+side*.47,y+.0062,z),(.014,.0026,.293),'ffe0b2','cloth')
                with at((x+side*.43,y+.0065,z),.785):
                    box((0,0,0),(.042,.003,.042),'d38b56','cloth')
def mantel(p,yaw,tile=3,bloom=1):
    with at(p,yaw):
        # Single red bloom, mantel ceramics, a paired photograph and letter.
        flowers(pot((-.775,1.634,.717),.232,11),.64,bloom,9)
        with at((.519,1.635,.651),-.204):
            picture((0,.117,.029),.341,.237,tile)
            beam((0,.16,.051),(0,.002,-.069),.034,.019,walnut)
        desk_print((.049,1.636,.721),.168,.219,10,-.247)
        for j in [0,1,2]:
            with at((.851,.0,.619)):
                lathe((.056*j,1.634,.043*j),[(.021,0),(.031,.021),(.022,.037),(.029,.072+j*.011),(.014,.089+j*.011),(.0,.099+j*.011)],'769f89' if j==0 else cream,'plain',9)
def quill(p,ang=0):
    with at(p,ang):
        box((0,.009,0),(.21,.018,.117),walnut,'wood',.006)
        box((0,.022,0),(.201,.01,.111),brass,'metal',.003)
        for x in [-.059,.059]:
            lathe((x,.024,0),[(.036,0),(.036,.039),(.017,.058),(.021,.071),(.006,.071)],navy,'plain',12)
            pole((x,.087,0),.007,.022,brass,'metal',10)
        chain([-.059,.073,0],[.116,.325,.027],.0022,brass)
        for f in np.linspace(.046,.164,15):
            p=np.array([.116-f*.658,.325-f,.027])
            for s in [-1,1]:
                end=p+[s*.031+.013,.021-.018*s,.004]
                quad(p,p+[0,.009,0],end+[0,.009,0],end,cream,'leaf')
def ledgers(p,n=3,yaw=.0):
    # Tied folio packets, distinguished from all loose books by waist tapes.
    with at(p,yaw):
        for i in range(n):
            with at((0,.032+i*.068,.0),u(-.076,.075)):
                box((0,.0,.0),(.323,.059,.229),tint(cream,u(.72,.95)),'plain',.003)
                for s in [-1,1]:
                    box((0,s*.029,.0),(.34,.006,.237),pick([pine,walnut,cinnabar]),'cloth')
                    box((s*.096,0,0),(.014,.067,.242),'d3ad75','cloth')
                box((0,.001,.117),(.124,.032,.008),cream,'plain')
                for z in [-1,1]:box((0,.008*z,.121),(.09,.0019,.0013),ebony)
def folio(p,scale=.18,angle=.0,plate=8):
    # A fixed, open manuscript for a reading table. Curved page profile and printed broadside.
    with at(p,angle):
        w=scale
        for s in [-1,1]:
            side=plate if s<0 else 10
            box((s*w*.5,.004,0),(w,.008,w*1.37),ebony,'wood',.002)
            t=np.linspace(0,1,15)
            page=np.stack([(t*w*.94+.002)*s,.012+.021*np.sin(t*pi)**.45,np.zeros_like(t)],axis=-1)
            q=np.stack([page-Z*w*.664,page+Z*w*.664])
            a,b=np.meshgrid(t,[.0,1.])
            skin(q,cream,'print',uv=atlas(side,a if s>0 else 1-a,b),flip=s>0)
            for j in [-1,1]:
                edge=page+j*Z*w*.664
                skin(np.stack([edge,edge*[1,0,1]+Y*.008]),cream,'cloth')
        box((.011,.013,.153),(.015,.001,.117),cinnabar,'cloth')
def cartouche(p,w=.81,c=pine):
    with at(p):
        box((0,0,0),(w,.162,.039),c,'wood',.006)
        frame((0,0,.023),w-.023,.138,gold,'metal',.012,.012)
        for side in [-1.,1.]:
            chain((side*.064,0,.024),(side*w*.414,0,.026),.0046,gold)
            for a in [0,.076,.14]:
                with at(((.098+a)*side,.0,.024),pi*.25,Z):
                    box((0,0,0),(.043,.043,.008),brass,'metal')
        with at((0,0,.024),pi*.25,Z):box((0,0,0),(.059,.059,.021),gold,'metal',.004)
def doorway(idx):
    with at((0,0,9.5),pi):
        # Fill the returns either side of the entrance with silk-covered panels.
        hgt=1.43
        for s in [-1,1]:
            x=s*1.545
            face=[pine,'753d2d','50745d','643528','644534',navy,'354c54','59322c'][idx]
            box((x,2.041,.009),(.749,hgt,.017),face,'wood')
            frame((x,2.041,.041),.756,hgt,walnut,'wood',.037,.046)
            frame((x,2.041,.034),.661,hgt-.104,brass,'metal',.014,.02)
            picture((x,1.563,.047),.462,.333,(idx+2*int(s>0))%4)
            with at((0,0,0)):
                frame((s*.502,1.59,.161),.424,.802,oak,'wood',.028,.013)
                frame((s*.502,1.59,.174),.363,.736,edge,'wood',.012,.012)
                with at((s*.502,1.59,.18),pi*.25,Z):
                    frame((0,0,0),.194,.194,brass,'metal',.009,.012)
                    box((0,0,0),(.061,.061,.021),gold,'metal',.006)
            if idx in [3,4,6]:
                y=3.481 if idx in [2,3,6] else 3.525
                if idx==4:
                    picture((2.011*s,3.235,.013),1.03,.64,8 if s<0 else 0)
                else:
                    for i in range(2):
                        x=(2.744+i*2.047)*s
                        picture((x,y,.014),1.367,.819,([5,4,6,7] if idx==2 else [0,2,3,1])[(0 if s>0 else 2)+i])
        cartouche((0,2.715,.051),1.39,face)
def rails(idx):
    if idx in [0,1,5,7]:
        reverse=idx==1
        stair_panels(idx)
        with at((-4.16 if reverse else -4.28,0,0),pi/2):
            balustrade(-4.53 if reverse else -7.3,7.204,.108,True)
        if idx!=1:
            with at((3.55,0,0),-pi/2):
                balustrade(-7.27,-1.49,.114)
        if idx in [5,7]:balustrade(-4.183,3.48,-7.31,True)
        if idx in [0,1,7]:
            with at((0,0,4.71 if reverse else 7.42),pi):
                balustrade(-3.45,4.056,.117)
def northbase(low=1.205,width=3.95):
    with at((0,0,-9.5)):
        panel_run(-width,width,low*.502,.078,low-.19,round(width/.682))
        for k in [0,.062]:
            box((0,low-k,.115),(width*2,.023,.047),brass if k else walnut,'metal' if k else 'wood')
def stem_lights(pos):
    for x,y,z in pos:
        with at((x,y,z)):
            # Thin ribs over the luminous underside of the existing pendant.
            for a in np.linspace(0,tau,16,endpoint=False):
                p=[(rad*cos(a),elev,rad*sin(a)) for rad,elev in [(.256,-.014),(.217,-.088),(.179,-.133),(.094,-.174),(.021,-.186)]]
                for p1,p2 in zip(p,p[1:]):chain(p1,p2,.0041,'b07938')
            pole((0,-.201,0),.021,.046,brass,'metal',10)
            ball((0,-.24,0),.041,brass,'metal',9,(.77,1.417,.77))
def west_window(x_center,span,base,top,col):
    curtain(-6.5,x_center,pi*.5,span,base,top,.48,col)
    with at((-6.5,0,x_center),pi/2):
        # Clip-on oak shelf for the herb pots, within the jamb.
        box((0,base+.009,.092),(span+.076,.033,.241),oak,'wood',.006)
        for k in [-1,1]:
            c=pot((span*k*.312,base+.027,.11),.182,11)
            palm(c,.412,8,'6f8535',.16)
def chandelier_trim(x,y,z,rad,count):
    with at((x,y,z)):
        for j in range(count):
            a=tau*j/count
            with at((0,0,0),a):
                lathe((rad,-.06,0),[(.001,-.185),(.031,-.11),(.028,-.063),(.008,.014)],gilt,'glass',7)
                pts=[(rad*cos(t),-.007-.122*sin(t*count*.5),rad*sin(t)) for t in np.linspace(0,tau/count,7)]
                for a,b in zip(pts[:-1],pts[1:]):chain(a,b,.0043,gilt)

def sounding():
    # Three arched north windows, the chairs and the bright western return.
    curtain(0,-9.5,0,7.42, .18,5.67,.819,'35594d')
    northbase()
    for x in [-2.63,0,2.63]:
        box((x,1.50,-9.374),(2.09 if x else 2.545,.049,.273),oak,'wood',.009)
        box((x,1.482,-9.237),(2.066 if x else 2.521,.016,.019),edge,'wood')
    for j,x in enumerate([-2.835,-1.03,1.087,2.771]):
        p=pot((x,1.526,-9.343),.302 if j!=2 else .358,11)
        if j in [0,2]:
            palm(p,.772 if j else .687,15,'71973d',.236)
            cascade(p-Z*.018,.661,6,0,.212)
        else:flowers(p,.991 if j==1 else .84,1 if j==1 else 2,13)
    # A mahogany print rack carries two botanical records at the sunny window.
    for j,x in enumerate([2.041,-2.029]):
        with at((x,1.526,-9.398),-.044*(-1)**j):
            picture((0,.216,.044),.336,.43,4 if j==0 else 6)
            beam((0,.251,.051),(0,.002,-.064),.037,.024,walnut)
    palm((-5.85,.35,4.68),.824)
    palm((5.66,.308,4.99),.805)
    # Ceramics and a broad spray of blossom extending above the old fern.
    flowers((3.13,1.198,-8.31),1.811,0,21)
    palm((-.86,.379,-8.933),.961,19,'608532')
    palm((2.49,.336,-8.863),.73,11,'4b723a')
    palm((-5.59,1.262,6.55),.98,20,'779331')
    chair((-2.09,0,-7.73),.69,12,-1,1.61)
    chair((1.77,0,-7.98),-.63,14,1)
    chair((-4.91,0,7.83),pi-.82,13)
    chair((5.16,0,7.56),pi+.6,15,1)
    shade((.013,.631,-7.83),.20)
    shade((5.52,.624,6.17),.2)
    folio((-.031,.631,-7.58),.162,.361,8)
    quill((-.376,.632,-7.823),.214)
    for x,z,k in [(-4.18,-4.44,1.29),(-4.18,.85,1.26),(-4.18,3.77,1.18),(3.48,-5.74,1.24),(3.46,-3.31,.981)]:
        full_rail((x,4.307,z),pi/2 if x<0 else -pi/2,k)
    # Additional hanging gardens at the empty casement and stairhead.
    for x,z in [(-4.27,5.463),(-4.27,-1.104),(3.562,-2.157)]:
        with at((x,4.19,z),pi/2 if x<0 else -pi/2):
            box((0,.051,.026),(.676,.124,.187),oak,'wood',.006)
            for j in [-1,1]:
                palm(pot((.163*j,.111,.025),.255),.45,10,'6a8d43',.185)
            cascade((0,.145,.018),.78,9)
    west_window(6.17,3.19,1.03,3.525,'386357')
    for z in [-9.23,-5.538,-1.846,1.846,5.538,9.23]:
        for s in [-1.,1.]:
            with at((s*3.714,6.704,z)):
                arch((0,0,0),.372,.054,.143,oak,n=24,start=0,stop=tau)
                arch((0,0,.016),.318,.027,.119,brass,'metal',n=24,start=0,stop=tau)
                for t in np.linspace(0,pi,5,endpoint=False):
                    chain([.308*cos(t),.308*sin(t),0],[-.308*cos(t),-.308*sin(t),0],.014,walnut,'wood')
                ball((0,0,.033),.086,brass,'metal',10,(1,1,.82))
                chain([s*.301,0,0],[s*.482,0,0],.042,oak,'wood')
                chain([-.238*s,-.229,0],[-.361*s,-.264,0],.034,oak,'wood')
    stem_lights([(x,4.5,z) for x in [-2.25,2.25] for z in [-5.82,.85,6.07]])

def novels():
    for s in [-1,1]:
        curtain(s*2.63,-9.5,0,2.061,.16,5.681,.583,'812d2a')
        chair((1.9*s,0,-7.41),-s*1.217,15 if s>0 else 13,s)
        flowers((3.41*s,.486,-8.84),1.36,1 if s<0 else 0)
        palm((3.41*s,.486,-8.84),.922)
        box((s*2.63,1.067,-9.365),(1.754,.033,.275),walnut,'wood',.006)
        palm(pot((s*2.636,1.087,-9.353),.199,12),.481,11,'81893d')
    mantel((0,0,-9.5),0,2,0)
    folio((-1.487,.494,-8.413),.158,.252,3)
    corner((.487,3.2,8.235),pi+.224,12)
    corner((5.326,0,7.77),pi+.72,13)
    for z in [-4.39,0]:chandelier_trim(0,4.247,z,.81,10)
    for x,z in [(3.5,4.37),(-4.14,-6.61),(-4.14,1.88)]:
        full_rail((x,4.341,z),pi/2 if x<0 else -pi/2,1.168,1)
    for z in [-4.147,.211,4.138]:
        with at((-4.153,4.197,z),pi/2):
            box((0,-.015,0),(.339,.033,.249),oak,'wood',.006)
            for k in [-1,1]:
                box((k*.103,-.017,0),(.019,.04,.253),brass,'metal',.004)
            flowers(pot((0,0,.006),.271,13),.874,0 if z<0 else 2,10)
            cascade((0,.137,0),.694,7)
    flowers((-5.204,1.255,4.693),1.074,2)
    west_window(6.17,3.2,1.03,3.51,'803526')
    for z in np.linspace(-8.76,8.77,5):
        for s in [-1,1]:
            with at((s*1.141,7.382,z)):
                arch((0,0,0),.332,.048,.136,edge,n=20,start=0,stop=tau)
                for a in np.arange(0,4):
                    chain([.316*cos(a*pi/4),.316*sin(a*pi/4),0],[-.316*cos(a*pi/4),-.316*sin(a*pi/4),0],.018,walnut,'wood')
                ball((0,0,0),.078,brass,'metal',8)
                for dy in [-1.,1.]:
                    chain([0,.303*dy,0],[0,(.619 if dy<0 else .617)*dy,0],.034,edge,'wood')

def yarn():
    northbase(.664,6.29)
    curtain(0,-9.5,0,12.28,.19,3.213,.67,'929d76')
    west_window(6.08,3.05,1.16,2.74,'577853')
    with at((-6.5,0,0),pi/2):
        for j in range(8):
            x=(j-3.5)*1.306+1.064
            picture((x,3.822,.023),.735,.977,4+j%4,accent='eab96b')
        for z in [3.078,4.418]:
            box((1.,z,.032),(11.71,.038,.178),pine,'wood',.004)
            box((1.,z+.035,.092),(11.71,.021,.121),brass,'metal')
    for j,z in enumerate([-5.596,-1.842,1.912,5.666]):
        for sign in [-1,1]:
            x=-3.24 if sign<0 else 2.1
            if sign<0 and j in [0,2]:x=-4.297
            elif sign>0 and j==1:x=5.993
            hanging((x,4.54,z),.76 if j%2 else .93,.69 if sign==1 else .744,0 if j%2 else 1)
        # Wrought spray braces tied to the exposed green roof frame.
        for side in [-1,1]:
            with at((3.842+side*.385,4.151,z)):
                arch((0,0,0),.361,.031,.074,pine,'metal',n=24,start=0,stop=tau)
                arch((0,0,0),.283,.018,.077,brass,'metal',n=24,start=0,stop=tau)
                for a in np.linspace(0,pi,6,endpoint=False):
                    chain([.268*cos(a),.268*sin(a),0],[-.268*cos(a),-.268*sin(a),0],.009,brass)
    for j,x in enumerate([-5.06,-2.53,0,5.06]):
        box((x,.872,-9.383),(1.98,.041,.27),oak,'wood',.007)
        for s in [-1,1]:
            p=pot((x+s*.492,.893,-9.351),.172 if s<0 else .253,11)
            if (j+s)%2:flowers(p,.759,1 if j%2 else 3,7)
            else:palm(p,.574,11,'6a9435',.12)
    for x in [-4.381,4.35]:
        flowers((x,.563,-8.517),1.237,3 if x>0 else 0,11)
        flowers((x-.016,.944,-6.949),.967,1,11)
    flowers((-2.582,1.161,-7.577),1.04,1,13)
    for z in [-1.84,1.898]:full_rail((3.79,3.887,z),-pi/2,.72)
    corner((-4.883,0,7.131),pi-.93,14)
    stem_lights([(-.13,3.27,z) for z in [-6.31,-1.17,4.71]])
    # Tensioned lengths of canvas partially shade the west side of the glass roof.
    for j,z in enumerate([-9.35,-5.596,-1.842,1.912,5.666]):
        v,t=np.meshgrid(np.linspace(0,1,15),np.linspace(0,1,23))
        xx=-6.14+v*[2.94,2.25,1.4,3.311,2.472][j]
        yy=6.327+.286*xx-.391*np.sin(t*pi)+.071*np.cos(v*32)*np.sin(t*pi)
        zz=z+3.754*t
        p=np.stack([xx,yy,zz],-1)
        skin(p,tint(cream,.93),'cloth',(1.4,2.1))
        for a in [0,1,-2,-1]:pipe(p[:,a],.018 if a in [0,-1] else .008,pine,'cloth',5,X)

def games():
    northbase(1.28,4.484)
    curtain(0,-9.5,0,8.524,.16,3.245,.57,'582638')
    west_window(6.08,3.,1.16,2.435,'662b32')
    corner((-4.818,0,7.583),pi-.81,14)
    flowers((-5.096,1.081,5.129),1.065,2,11)
    for s in [-1,1]:
        palm((3.924*s,.477,-8.739),.941)
        flowers((3.924*s,.477,-8.739),1.017,2 if s<0 else 0,10)
        with at((6.5,0,-.42),-pi/2):
            chair((s*1.75,0,-2.54),-s*1.285,12 if s<0 else 14,s)
            with at((s*3.7,0,-2.25),-s*pi/2):
                for j in [-1,1]:
                    picture((1.092*j,2.214,.011),1.369,.986,1+int(j>0)+int(s>0)%2)
        for j in range(3):
            x=s*(.99+j*1.2)
            box((x,1.48,-9.396),(1.18,.032,.233),oak,'wood',.005)
            if j!=1:flowers(pot((x,1.5,-9.355),.177,13),.628,1,6)
        for z in [-2.4,2.43]:
            if s<0:chandelier_trim(.42,3.13,z,.579,8)
    mantel((11,0,-.42),-pi/2,3,2)
    with at((-6.5,0,0),pi/2):
        for j,x in enumerate([-2.495,.033,2.635,5.206]):
            picture((x,3.473,.018),1.44,.896,[2,0,3,1][j])
        for y in [2.972,3.979]:
            box((1,y,.051),(11.1,.086,.116),oak,'wood',.009)
            box((1,y+.019,.11),(11.12,.014,.022),brass,'metal')
    for x,z in [(0,-7.71),(4.939,5.183),(4.573,-5.21)]:
        chandelier_trim(x,2.757,z,.49,6)
        # Match clocks on green baize. Paired enamel dials with brass buttons.
        with at((x-.49,.774,z),pi/2 if x>0 else .246):
            box((0,.056,0),(.209,.111,.095),walnut,'wood',.007)
            box((0,.01,0),(.24,.019,.115),edge,'wood',.003)
            for s in [-1,1]:
                pole((s*.054,.119,0),.02,.015,brass,'metal')
                with at((s*.052,.061,.05),pi*.5,X):
                    pole((0,0,0),.009,.041,brass,'metal',20)
                    pole((0,.004,0),.004,.037,ivory,'plain',20)
                    for i in range(12):
                        a=tau*i/12
                        box((.031*sin(a),.0066,.031*cos(a)),(.003,.0016,.004),black)
                    chain((0,.008,0),(.022*s,.008,-.015),.0015,black)
                    chain((0,.008,0),(-.008*s,.008,-.018),.0019,black)
        desk_print((x+.568,.773,z+.141),.19,.292,10,-.173)
        h.teacup((x+.503,.774,z-.25))

def records(p,plate=8):
    with at(p,pi):
        ledgers((-.545,0,-.022),3,.092)
        desk_print((-.032,.001,.055),.524,.358,plate,-.085)
        quill((.344,.001,-.122),-.32)
        desk_print((.657,.001,.009),.21,.275,10,.139)
def archives():
    # The archive ceiling follows the spring of each terracotta arch. A stepped
    # gilt and red spine supports the alternating medallions of the old nave.
    for a in [0,.457,.943]:
        for s in ([-1,1] if a else [1]):
            with at((3.694*sin(a)*s,2.841+1.634*cos(a),0),-atan2(1.634*sin(a)*s,3.694*cos(a)),Z):
                width=.303 if not a else .117
                box((0,0,0),(width,.095,19.),'885131','wood',.006)
                for side in [-1,1]:
                    box((width*side*.381,-.046,0),(.016,.012,18.99),brass,'metal')
    for z in [-6.965,-2.324,2.324,6.965]:
        with at((0,4.405,z),pi/2,X):
            for rad,t,c in [(.49,.046,wood),(.434,.014,brass),(.176,.018,brass),(.12,.022,oak)]:
                arch((0,0,0),rad,t,.066,c,'metal' if c==brass else 'wood',n=32,start=0,stop=tau)
            for k in np.linspace(0,pi,8,endpoint=False):
                chain((.433*cos(k),.433*sin(k),0),(-.433*cos(k),-.433*sin(k),0),.016,oak,'wood')
            ball((0,0,.027),.117,brass,'metal',12,(1,1,.41))
    west_window(6.08,3.06,1.16,2.86,'87362e')
    for x,z,yaw in [(4.17,7.699,pi),(-4.411,7.712,pi)]:records((x,1.023,z),8 if x>0 else 9)
    corner((-3.731,0,-8.136),.263,13)
    flowers((-5.273,1.132,6.137),1.225,2,12)
    # Cabinet-makers' charts in the map archive. Keep the north opening clear.
    for s in [-1,1]:
        with at((s*2.35,0,-11.25),-s*pi/2):
            picture((-.821,2.335,.012),1.019,.795,8 if s<0 else 3)
            picture((.821,2.335,.012),1.019,.795,9 if s>0 else 1)
        picture((s*1.624,2.254,-12.98),.816,1.023,5 if s<0 else 6)
        for d in [-1,1]:
            p=(1.764*s,1.544,-11.344+.517*d)
            if d<0:flowers(pot(p,.251,11),.898,1 if s<0 else 0)
            else:ledgers(p,2,-s*pi*.485)
        curtain(3.19*s,-9.5,0,1.166,.89,2.53,.231,'913a31')
        panel_run(3.19*s-.476,3.19*s+.476,.622,-9.449,1.044,1)
        palm(pot((3.19*s,1.327,-9.357),.251),.546,11,'63773a')
        box((3.19*s,1.304,-9.388),(1.097,.046,.273),oak,'wood',.008)
    for x,z in [(-5.127,-7.038),(5.127,-.879),(5.127,1.894)]:
        quill((x-.437,1.128,z-.058),.21)
        desk_print((x+.076,1.142,z+.034),.403,.251,8,-.145)
    desk_print((.064,1.036,-12.174),.44,.295,8,-.14)
    quill((-.518,1.024,-12.29),.07)
    cartouche((0,3.664,-9.472),1.571,'762f24')
    for si in [-1,1]:
        with at((si*6.5,0,0),-si*pi/2):
            for j in range(4 if si<0 else 2):
                picture(((-2.545+2.57*j) if si<0 else (-5.933+2.57*j),3.083,.021),.933,.432,[2,0,3,1][j])
def stars():
    # Midnight velvet, matching brass astronomical charts and a draughtsman's desk.
    curtain(0,-9.5,0,10.89,3.297,7.069,.903,'304a71')
    # Observatory quadrant. Open brass calibrations stay to the edge of the
    # arched window, leaving the sightline from the refractor unobstructed.
    with at((0,3.872,-9.394)):
        for radius,breadth,col in [(4.639,.031,navy),(4.489,.034,brass),(4.446,.014,brass)]:
            arch((0,0,0),radius,breadth,.041,col,'metal',n=96)
        for i in range(91):
            a=i*pi/90
            d=.317 if i%5==0 else .235 if i%2==0 else .146
            v=np.array([cos(a),sin(a),0])
            chain(v*4.727,v*(4.727-d),.022 if i%5==0 else .011,brass)
            if i%15==0:
                ball(v*4.447+Z*.033,.087,gold,'metal',10,(1,1,.48))
            elif i%5==0:
                ball(v*4.479+Z*.034,.047,brass,'metal',9,(1,1,.47))
        for i in range(1,10):
            a=i*pi/10
            v=np.array([cos(a),sin(a),0])
            with at(v*4.269,a,Z):
                arch((0,0,0),.173,.022,.04,brass,'metal',n=22,start=0,stop=tau)
                for k in np.linspace(0,pi,5,endpoint=False):
                    w=np.array([cos(k),sin(k),0])
                    chain(w*.168,-w*.168,.011,brass)
                ball((0,0,.021),.046,brass,'metal',10)
    for s in [-1,1]:
        with at((0,0,9.5),pi):
            picture((s*3.688,6.526,.013),1.835,1.198,9 if s<0 else 8)
            for k in [-1,1]:
                x=s*3.688+k*1.314
                with at((x,6.526,.031)):
                    for a in np.linspace(0,pi,4,endpoint=False):
                        t=.295 if a==pi/2 else .211
                        chain((t*cos(a),t*sin(a),0),(-t*cos(a),-t*sin(a),0),.015,brass)
                    ball((0,0,.007),.063,brass,'metal',9)
        x=2.532*s
        with at((x,4.194,-7.418)):
            box((0,-.015,0),(.336,.034,.254),oak,'wood',.006)
            for k in [-1,1]:
                box((k*.109,-.014,0),(.018,.042,.261),brass,'metal',.004)
            palm(pot((0,0,.0),.268,15),.579,15,'548344')
            cascade((0,.174,.025),.911,8,1,.263)
    for x,z in [(-4.18,-5.991),(-4.18,5.929),(3.5,-5.991),(4.2,5.929)]:
        full_rail((x,4.343,z),pi/2 if x<0 else -pi/2,1.011,1)
    with at((-4.28,0,1.868),pi/2):
        box((0,4.236,0),(.727,.092,.18),oak,'wood',.012)
        for k in [-1,1]:
            palm(pot((.174*k,4.282,0),.252),.573,11,'518452',.13)
        cascade((0,4.365,.026),1.134,9,1,.572)
    stem_lights([(x,4.614,z) for x in [-2.966,2.966] for z in [-3.62,2.213,6.916]])
    corner((2.104,0,-7.982),-.663,15)
    corner((-5.187,0,7.747),pi-.56,12)
    ledgers((-.571,1.231,-9.177),2,.13)
    desk_print((-.07,1.232,-9.069),.37,.259,9,-.167)
    quill((.308,1.233,-9.234),.061)
    flowers(pot((.734,1.231,-9.185),.203),.836,0,8)
    desk_print((-1.671,.795,-7.712),.442,.291,9,-.146)
    palm((5.329,.551,6.281),1.177,23,'457242')
    with at((-6.5,3.2,6.325),pi/2):
        corner((-.359,0,-2.893),.532,15)
        for s in [-1,1]:
            with at((s*1.905,0,-2.2),-s*pi/2):
                picture((1.074,2.015,.013),1.216,.832,9 if s>0 else 3)
                picture((-1.074,2.015,.013),1.236,.889,8 if s<0 else 2)
def deco(p,yaw,w,hgt,tone=navy):
    with at(p,yaw):
        box((.0,.0,.0),(w,hgt,.03),tone,'metal')
        frame((0,0,.016),w,hgt,brass,'metal',.028,.041)
        for j in [-1,1]:
            for k in [.14,.22,.29]:
                chain((j*.5*w*k,.0,.026),(j*.51*w*(k+.164),hgt*.337,.026),.009,gilt)
                chain((j*.5*w*k,.0,.026),(j*.51*w*(k+.164),-hgt*.337,.026),.009,gilt)
            box((j*w*.376,0,.027),(w*.168,.022,.036),brass,'metal')
        with at((0,0,.026),pi*.25,Z):
            frame((0,0,0),hgt*.418,hgt*.418,brass,'metal',.027,.032)
            box((0,0,0),(hgt*.215,hgt*.215,.03),gold,'metal')
def vault():
    # Gilt grillework between riveted cast iron capitals.
    for x in [-4.385,4.385]:
        for z in [-7.456,-1.877,3.047,7.046]:
            for k in [1,-1]:
                for a in [.106,.212]:
                    chain((x,3.444-a,z),(x+.576*k,4.156-a,z),.023,brass)
                    chain((x,3.444-a,z),(x,4.156-a,z+.576*k),.023,brass)
            for y,c,wid in [(3.344,brass,.262),(3.491,navy,.342),(3.556,brass,.369)]:
                box((x,y,z),(wid,.056,wid),c,'metal',.007)
        deco((x,3.231,-9.46),0,3.195,.791)
        for k in [-1,1]:
            x0=x+k*.901
            box((x0,4.113,0),(.135,.107,18.99),navy,'metal',.008)
            box((x0,4.061,0),(.027,.018,18.99),brass,'metal')
    for s in [-1,1]:
        with at((s*6.5,0,0),-s*pi/2):
            xs=[-5.853,-3.411,-.928,1.583,4.141,6.628] if s>0 else [-7.617,-5.368,-2.548,.036,2.616,4.937,7.52]
            for j,x in enumerate(xs):
                if j%2==0:deco((x,3.372,.036),0,1.353,.751)
                else:picture((x,3.321,.041),1.395,.781,(j+int(s>0))%4)
        with at((2.55*s,0,-11.25),-s*pi/2):picture((0,3.213,.023),1.4,.853,3 if s>0 else 0)
        picture((1.215*s,3.183,-12.976),1.139,.917,8 if s>0 else 9)
    cartouche((0,3.681,-9.117),1.357,navy)
    for z in np.linspace(-8.139,8.149,8):
        for x in [-1.671,1.671]:
            with at((x,4.091,z)):
                for k in [1,-1]:
                    for j in [-1,1]:
                        chain((0,0,.717*j),(.569*k,0,0),.016,navy,'metal')
                        chain((0,-.014,.618*j),(.474*k,-.014,0),.008,brass)
                pole((0,0,0),.054,.087,brass,'metal',12)
    for x in [-4.09,4.124]:records((x,.919,7.827),9 if x>0 else 8)
def grand():
    # Full height velvet flags and carved oak hanging baskets in the nave.
    picture((0,2.199,-9.162),1.627,.977,2)
    mantel((0,0,-9.5),0,0,2)
    for z in [-4.583,0.,4.583]:
        with at((0,8.097,z)):
            for radius,col in [(.768,walnut),(.702,brass),(.347,brass),(.303,oak)]:
                arch((0,0,0),radius,.048,.094,col,'metal' if col==brass else 'wood',n=40,start=0,stop=tau)
            for a in np.linspace(0,pi,10,endpoint=False):
                v=np.array([cos(a),sin(a),0])
                chain(-v*.739,v*.739,.026,oak,'wood')
            for side in [-1,1]:
                for i,x in enumerate([1.064,1.662,2.223,2.799]):
                    beam((side*x,-.784,0),(side*x,.777,0),.064,.079,walnut)
                    for yy in [-.637,.632]:
                        box((side*x,yy,0),(.098,.047,.103),brass,'metal')
            ball((0,0,0),.24,brass,'metal',12,(1,1,.49))
    for s in [-1,1]:
        curtain(4.432*s,-9.5,0,1.958,3.278,6.714,.49,'823628')
        chair((s*2.143,0,-7.96),-s*1.387,13 if s<0 else 12,s)
        flowers((s*3.331,.379,-8.797),1.171,2 if s<0 else 1,19)
        for z in [-5.22,-1.002,5.82]:
            if s>0 and -.99>z>-2:continue
            x=3.51 if s>0 and z<0 else 4.21*s
            full_rail((x,4.341,z),-s*pi*.5,1.251,2)
        for z in [-4.583,0.,4.583]:
            chandelier_trim(2.01*s,5.052,z,.427,6)
        for z in [-7.42,7.42]:
            with at((s*2.14,4.192,z),0 if z<0 else pi):
                box((0,.092,.007),(.856,.183,.198),oak,'wood',.009)
                box((0,.174,.007),(.872,.035,.204),brass,'metal',.004)
                for k in [-1,1]:
                    palm((.215*k,.183,0),.559,11,'6a8a3c',.22)
                flowers((0,.183,0),1.026,0 if s>0 else 1,12)
                cascade((0,.156,.057),.866,9,2,.774)
    west_window(6.037,3.55,1.198,5.739,'873f2a')
    corner((-4.98,0,7.561),2.446,14)
    corner((5.052,0,7.246),3.894,15)
    palm((5.916,.482,4.873),1.174,17,'627a41')
    flowers((-5.507,1.112,-7.342),1.229,0,15)
def textile_uv(i,x,y):
    # Saltwater, hooked lozenges, turning board and four club crests.
    x0,y0=[(0,0),(1024,0),(0,1024),(1024,1024),(1536,1024),(1024,1536),(1536,1536)][i]
    size=998 if i<3 else 486
    return np.stack([(x0+13+size*np.asarray(x))/2048,(y0+13+size*np.asarray(y))/2048],-1)
def cloth_drop(p,wid,hgt,tile,yaw=0,wall=True,point=0.,flourish=True):
    """Soft pleats over a finished brass dowel. Hanging lengths measured below the dowel."""
    with at(p,yaw):
        rod((-wid*.5-.108,0,0),(wid*.5+.108,0,0),.0195,brass)
        for s in [-1,1]:
            ball((s*(wid*.5+.117),0,0),.041,brass,'metal',9,(1.36,1,1))
            x=s*wid*.428
            if wall:
                rod((x,0,0),(x,0,-.209),.023,oak,'wood')
                box((x,-.006,-.16),(.101,.152,.06),brass,'metal',.005)
        u,v=np.meshgrid(np.linspace(0,1,38),np.linspace(1,0,15))
        phase=pi*wid*u*4.163
        waves=np.sin(phase+v*.68)*.026 + np.sin(phase*2.021-v)*.012
        shift=np.sin(v*2.689)*u*.0121
        xx=(u-.5)*wid + shift
        yy=-.088-v*(hgt-.088-point*np.abs(u-.5)*2)+.018*waves
        zz=waves + v*.036 + .024*np.cos(v*6.231+.513)*v
        points=np.stack([xx,yy,zz],-1)
        skin(points,'fff4e0','woven',uv=textile_uv(tile,u,v))
        for edge in [points[:,0],points[:,-1],points[0],points[-1]]:
            pipe(edge,.009,'edbe73','cloth',5,Z)
        # Looped canvas ties and a hand-cut fringe.
        hook_count=round(wid/.143)
        for j in np.linspace(0,37,hook_count,dtype=int):
            q=points[-1,j]
            with at(q):
                a=np.linspace(0,pi,7)
                loop=np.stack([np.zeros_like(a),-q[1]+.027*np.sin(a),-q[2]+.027*np.cos(a)],-1)
                loop=np.concatenate([[(0,0,0)],loop,[(0,0,-.007)]])
                pipe(loop,.019,'cdaa63','cloth',5,X,.005)
        if flourish:
            for j,q in enumerate(points[0]):
                ln=(.035 if j%3==0 else .057)+.006*sin(j)
                chain(q,q+[.006,-ln,.011],.0045,'e5bc74','cloth')
            for j in [0,37]:
                q=points[0,j]
                chain(q,q-Y*.081,.006,brass)
                ball(q-Y*.082,.019,gold,'cloth',8)
                lathe(q-Y*.08,[(.022,-.092),(.024,-.084),(.011,-.014)],gold,'cloth',9)
def dyed_loop(p,length,c,angle):
    """Loose hanks looped over a round rail, with a separate warp and dye shading."""
    with at(p,angle,Z):
        a=np.linspace(0,tau,29)
        radial=np.sign(np.sin(a))*abs(np.sin(a))**.714
        vert=np.sign(np.cos(a))*abs(np.cos(a))**.743
        h=.5*(length-.057)
        q=np.stack([.009*np.sin(a*2),.04+h*(vert-1),radial*(.054+.012*(1-vert))],-1)
        side=norm(np.cross(norm(np.gradient(q,axis=0)),X))
        # The two bundles share a dye bath. They wind around one another and
        # part slightly where the loop turns over the rail.
        phase=a*3+u(-pi,pi)
        for k in [1,-1]:
            loose=q+k*(X*(.024*np.cos(phase))[:,None]+side*(.011*np.sin(phase))[:,None])
            dye=(.94+.085*np.cos(phase+angle)+.062*k)*(.97+.098*np.sin(a*3+.37))
            pipe(loose,.034,rgb(c)[None,:]*dye[:,None],'cloth',6,X,.026,grain=(.42,.031))
        j=r.choice([5,6,7,9])
        y=q[j,1]
        lathe((q[j,0],y,0),[(.069,-.012),(.071,-.009),(.071,.009),(.069,.012)],'e3c096','cloth',11,1,1.73)
        ball((.024,y,.118),.013,'e7c69f','cloth',6)
        chain((.024,y,.118),(.05,y-.069,.136),.0031,'f8e1af','cloth')
def pulley(p):
    with at(p):
        box((0,.002,0),(.164,.103,.095),pine,'metal',.012)
        for s in [-1,1]:
            box((0,-.068,.041*s),(.044,.142,.019),brass,'metal',.003)
        with at((0,-.128,0),pi/2,X):
            lathe((0,0,0),[(.011,-.034),(.078,-.034),(.077,-.011),(.063,-.005),(.063,.005),(.077,.011),(.077,.034),(.01,.034)],brass,'metal',16)
            pole((0,0,0),.127,.023,walnut,'wood',10)
        with at((0,-.128,0)):
            a=np.linspace(0,pi/2,8)
            pipe(np.stack([-.071*np.cos(a),.071*np.sin(a),np.zeros_like(a)],-1),.0072,'d5b072','cloth',5,Z)
def drying_frame(x,y,z,wid,tone):
    # A two-rod pulley airer. Each end lifts on a separate cotton line, the two
    # lines clear the ironwork on the visible side of the truss.
    colours=[['8c3845','ac3f4b','ca5251','d56250','dd745c','e59663','d69f4e','e6b55a','f1d194','e9d9b7'],
             ['b1ac5c','84a261','659366','418677','388486','377b83','356585','364e6d','4a4263','744575'],
             ['71455a','97516c','cd7381','db9273','d4a770','dbb985','ebcfaa','f5dfba']][tone]
    n=int(wid/.15)-1
    span=wid*.5
    with at((x,y,z)):
        distance=4.54-y
        for s in [-1,1]:
            tx=span*s
            box((tx,0,0),(.074,.081,.382),walnut,'wood',.013)
            box((tx,.006,0),(.079,.038,.392),brass,'metal',.005)
            for j in [-1,1]:
                rod([tx,.018,j*.154],[tx,.196,.0],.011,brass)
            arch((tx,.213,0),.031,.012,.019,brass,'metal',n=11,start=0,stop=tau)
            delta=.047*s
            pulley((tx+.071,distance,delta))
            chain([tx,.216,0],[tx,distance-.126,delta],.0074,'d2ac6e','cloth')
            # Keep hoisting ropes over the frame and head them toward the column.
            chain([tx+.071,distance-.057,delta],[span+.177,distance-.057,.09+delta],.0074,'d2ac6e','cloth')
            for j in [-1,1]:ball((tx+s*.063,0,j*.127),.036,brass,'metal',7)
        for j in [-1,1]:
            rod((-span-.039,0,j*.127),(span+.039,0,j*.127),.024,oak,'wood')
        for i in range(n):
            k=(i+.5)/n
            c=colours[int(k*len(colours))]
            x0=(wid-.097)*(k-.5)
            if i==n-3 and tone==2:continue
            dyed_loop((x0,0,.127),u(.467,.664),tint(c,u(.93,1.09)),u(-.028,.028))
        for i in range(2):
            cloth_drop(((i-.5)*wid*.425,0,-.127),.28,.41+.113*i,1,wall=False,flourish=False)
        # Twin falls gathered onto a cleat at the end of the drying rail.
        with at((span+.177,distance-.057,.09)):
            box((0,.035,0),(.084,.085,.218),brass,'metal',.006)
            for s in [-1,1]:
                chain([0,0,s*.047],[-.144,-distance+.064,0],.007,'dcba77','cloth')
            a=np.linspace(0,4*pi,21)
            pipe(np.stack([np.cos(a)*.048-.144,np.sin(a)*.048,-.117+a*.014],-1),.007,'d3b370','cloth',5,Z)
def gallery_textiles():
    drying_frame(-2.032,3.484,1.912,2.547,0)
    drying_frame(1.894,3.433,-1.842,2.233,1)
    drying_frame(-2.308,3.672,-5.596,2.572,2)
    # Fitted tapestries above the lintel at the south end.
    with at((0,0,9.5),pi):
        for sign in [-1,1]:cloth_drop((3.015*sign,4.364,.169),2.892,1.258,0 if sign>0 else 1)
    # A sample taken from the loom hangs in the upper bay against the tall windows.
    for z,i in [(-1.842,0),(1.912,1)]:
        with at((4.948,4.512,z)):
            for xx in [-.523,.523]:
                rod((xx,.031,0),(xx,-.636,.0),.0095,brass)
                pole((xx,-.017,0),.061,.037,brass,'metal',8)
            cloth_drop((0,-.636,0),1.403,1.137,i,wall=False)
    # Pattern bands woven into the original strip runner at a common height.
    with at((0,.00461,-.166)):
        for sign in [-1,1]:
            cx=sign*.986
            for j in range(8):
                z=(j-3.5)*1.307
                q=.6535
                quad((cx-.31,0,z+q),(cx+.31,0,z+q),(cx+.31,0,z-q),(cx-.31,0,z-q),'f0dbbf','woven',uv=textile_uv(1,[0,1,1,0],[1,1,0,0]))
            for k in [-1,1]:
                for d,col,w in [(.327,'24534d',.019),(.347,'af5132',.012)]:
                    box((cx+k*d,-.00075,0),(w,.0016,10.454),col,'cloth')
            for x in np.linspace(-1.42,1.42,94):
                chain((x,-.001,sign*5.602),(x+.003,-.003,sign*u(5.652,5.719)),.002,cream,'cloth')
            for d,col in [(0.,'b5543b'),(.044,'265850')]:
                box((0,-.0007,sign*(5.242+d)),(2.831,.002,.03),col,'cloth')
    # Pattern just over the stretched silk on the loom at the far end.
    for p,a in [((-.383,0,-7.896),.039),((5.771,0,3.533),-pi/2)]:
        with at(p,a):
            quad((-.746,.451,.537),(.746,.451,.537),(.746,.799,.544),(-.746,.799,.544),'fcebd8','woven',uv=textile_uv(1,[0,1,1,0],[.611,.611,.388,.388]))
            for y in [.444,.804]:
                box((0,y,.546),(1.51,.013,.01),gold,'cloth')
def shade_hall(x,y,z,style=0):
    """An open silk drum around the existing bulbs, fitted on radial brass ribs.
    Light from the sockets falls through the pleated cloth onto a cream lining.
    """
    with at((x,y,z)):
        fac=1 if style==0 else .901
        waist=.876*fac
        top=.45*fac
        q=np.linspace(0,tau,193)
        profile=[(waist,.0),(waist,.066),(.842*fac,.122),(.802*fac,.227),(.771*fac,.352),(.752*fac,.405),(.666*fac,.487),(top,.579)]
        def panels(diff):
            return np.stack([np.stack([(r+diff+.008*np.cos(q*48))*np.cos(q),0*q+e,-(r+diff+.008*np.cos(q*48))*np.sin(q)],-1) for r,e in profile])
        ex=panels(0)
        inside=panels(-.006)
        # Forty-eight ribs of silk. Scalloped highlights stand in for the glow
        # leaking through the silk immediately in front of each lamp socket.
        values=[];lining=[]
        for j,(r,hgt) in enumerate(profile):
            rim=.083*np.cos(q*48)
            lights=.099*np.cos(q*(8 if style==0 else 6))
            weight=.95+rim+lights
            if j in (0,1,6,7):weight*=.88
            c=rgb('41896a' if style==0 else '397262')*weight[:,None]
            values.extend(c)
            level=[.491,.512,.613,.752,.793,.724,.574,.489][j]
            warm=rgb('fbd08e')*(level*(1.+lights*1.311+rim))[:,None]
            lining.extend(warm)
        skin(ex,np.array(values),'cloth',(4.5,.62))
        skin(inside,np.array(lining),'glass',(4.5,.62),True)
        for r,e,c,s in [(waist+.008,.016,brass,.018),(waist+.006,.071,'c49147',.011),(.759*fac,.41,brass,.012),(top,.581,brass,.019)]:
            lathe((0,e,0),[(r-.019,-s),(r,-s),(r+.011,0),(r,s),(r-.019,s)],c,'metal',64)
        lathe((0,.006,0),[(waist-.034,-.012),(waist+.015,-.011),(waist+.019,.001),(waist-.021,.002)],'cca25b','metal',64)
        for k in range(0,192,16):
            pipe(ex[:,k],.0074,brass,'metal',6,X if k%48==0 else Z)
            if k%32==0:
                chain(ex[-1,k],(0,.651,0),.009,brass)
                ball(ex[-1,k],.029,gold,'metal',7)
        # Tight edging, stitched scallops and a single decorative drop at each joint.
        for n in range(12):
            a=np.linspace(n*tau/12,(n+1)*tau/12,11)
            s=.063*np.abs(np.sin(a*6))
            p=np.stack([(waist-.019+s*.056)*np.cos(a),.089+s,-(waist-.019+s*.056)*np.sin(a)],-1)
            pipe(p,.0074,'ffd478','cloth',5,Y)
            for k in [0,5]:
                t=a[k]
                w=np.array([cos(t),0,-sin(t)])
                b=w*waist
                length=.079 if k==0 else .043
                chain(b,b-Y*length,.005,brass)
                ball(b-Y*length,.016,'ffe4a5','glass',6,(.782,1.41,.782))
            for t in np.linspace(n*tau/12,(n+1)*tau/12,8,endpoint=False)[1:]:
                w=np.array([cos(t),0,-sin(t)])
                b=w*waist
                chain(b,b-Y*u(.037,.049),.0055,'e1a745','cloth')
def turning_board(p,rad=.78):
    # Inlaid circular turning board at floor level. Keep the field of play level.
    with at(p):
        a=np.linspace(0,tau,81)
        c=np.cos(a);s=np.sin(a)
        t=np.array([.001,1.])[:,None]
        xx=rad*t*c;zz=-rad*t*s
        v=np.stack([xx,xx*0,zz],-1)
        skin(v,'e8c59c','woven',uv=textile_uv(2,.5+.496*xx/rad,.5+.496*zz/rad),flip=True)
        for mult,w,col in [(1.082,.054,walnut),(1.027,.031,'dab55e'),(1.007,.012,ebony),(1.111,.017,'b88346')]:
            a=rad*mult
            q=np.stack([a*c,0*c,-a*s],-1)
            pt=rad*mult-w*.5
            outer=q*(a+w*.5)/a
            inner=q*pt/a
            skin(np.stack([inner,outer]),col,'wood' if col in [walnut,ebony] else 'metal',(5.,.13),flip=True)
def apron_games(x,z,radius):
    # A scored brass tally under the felt on each fixed card table.
    with at((x,.715,z)):
        for j in range(8):
            with at((0,0,0),pi*(j+.5)/4):
                front=radius*.9188
                for a in [-1,1]:
                    box((0,.041*a,front),(radius*.721,.006,.004),brass,'metal')
                    for x in [.19,.238,.286]:
                        with at((x*a*radius,.0,front),pi*.25,Z):
                            box((0,0,0),(.023,.023,.005),gold,'metal')
                box((0,0,front),(.212,.006,.005),brass,'metal')
                ball((0,0,front),.019,brass,'metal',6,(1,1,.31))
def county_club():
    # Emerald shades at the north table and the nearest chandelier.
    shade_hall(.42,3.13,2.43)
    shade_hall(0,2.757,-7.71,1)
    for x,z in [(0,-7.71),(4.939,5.183),(4.573,-5.21)]:
        apron_games(x,z,.916 if x>0 else 1.037)
    # County competition pennants secured to the piers. The centre of each
    # opening and the entire restoration area remain clear.
    for i,(x,z,sign) in enumerate([(-4.17,-7.237,1),(4.17,-7.237,-1),(4.17,-2.721,-1),(4.17,2.719,1)]):
        with at((x,3.765,z)):
            w=1.016 if i<2 else 1.076
            length=1.249 if i<2 else 1.312
            centre=(w*.5+.23)*sign
            cloth_drop((centre,0,0),w,length,[3,6,5,3][i],wall=False,point=.191)
            rod((0,0,0),(centre,0,0),.031,brass)
            rod((0,.227,0),(centre,0,0),.021,brass)
            box((0,.005,0),(.286,.081,.287),pine,'wood',.007)
            box((.133*sign,0,0),(.053,.117,.14),brass,'metal',.008)
            chain((.124*sign,.247,0),((w+.149)*sign,0,0),.008,brass)
    # The knight hangs from the coffer on the west side, clear of ladder rails.
    with at((-3.186,3.772,1.356)):
        for t in [-.374,.374]:
            rod((t,.407,0),(t,0,0),.007,brass)
            pole((t,.304,0),.084,.04,brass,'metal',10)
        cloth_drop((0,0,0),.963,1.255,4,wall=False,point=.149)
    turning_board((0,.00182,5.199),1.064)
    turning_board((0,.00173,-5.671),.531)
    # Herringbone field borders reflect the adjacent baize. All bands are
    # slightly recessed relative to the original carpet pile.
    for s in [-1,1]:
        x=s*3.181
        for offset,w,col in [(0,.17,ebony),(.119,.024,walnut),(-.119,.024,walnut),(.148,.008,brass),(-.148,.008,brass)]:
            box((x+offset,.0006,-.22),(w,.0012,11.785),col,'wood' if col!=brass else 'metal')
        for j in range(48):
            z=-5.978+j*.2451
            with at((x,.00176,z),pi/4):
                box((0,0,0),(.107,.00082,.107),edge if j%2 else oak,'wood')
            if j%3==0:box((x,.00224,z),(.031,.0007,.031),'bd8d59','wood')
def writing_table(idx):
    # Lightweight apron detail only, entirely inside the fixed tabletop footprint.
    with at((2.4,.677,-5.65)):
        for side in [-1,1]:
            box((0,.031,.363*side),(1.264,.008,.016),brass,'metal')
            box((0,-.032,.363*side),(1.264,.008,.016),brass,'metal')
            for sign in [-1,1]:
                for j in range(4):
                    with at((sign*(.583-j*.045),0,.363*side),pi/4,Z):
                        box((0,0,0),(.022,.022,.004),brass,'metal')
                x=.664*sign
                z=.333*side
                # Open carved corner brackets.
                chain((x,-.168,z),(x-sign*.131,-.032,z),.019,walnut,'wood')
                chain((x,-.168,z),(x,-.032,z-side*.131),.019,walnut,'wood')
            for sign in [-1,1]:
                with at((0,0,.363*side)):
                    box((.227*sign,0,0),(.36,.009,.005),oak)
                    ball((.046*sign,0,0),.0165,brass,'metal',8,(1,1,.44))
if __name__=='__main__':
    designs=[sounding,novels,yarn,games,archives,stars,vault,grand]
    for i in list(map(int,sys.argv[1:])) or range(len(designs)):
        h.setup(195+i)
        doorway(i)
        rails(i)
        writing_table(i)
        designs[i]()
        if i==2:gallery_textiles()
        if i==3:county_club()
        save(i)




