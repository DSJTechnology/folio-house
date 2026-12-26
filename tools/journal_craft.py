"""Build Folio House's eight trade instruments in a clean Blender process.
    Units here are mm. X runs across the front, Y into a work surface, Z up.
    Profiles are generated analytically. Export in metres with Godot +Y up.
"""
import bpy, math, sys, os
from mathutils import Vector, Quaternion, Matrix
from math import sin, cos, pi, tau
from pathlib import Path
import json

root = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = 'METRIC'
mat_defs = {
    'Elm': ('955630',.43,0), 'Oak': ('bd7844',.43,0), 'Ebony': ('42291e',.42,0),
    'Brass': ('d3984e',.30,.63), 'Bright': ('f2d388',.23,.57),
    'Slate': ('28342c',.34,.48), 'Ink': ('2e2724',.53,.13),
    'Velvet': ('235643',.85,.03), 'Hide': ('713c29',.61,0), 'Red': ('9d5038',.67,0),
    'Ivory': ('efdaae',.42,.02), 'Cord': ('9c4026',.81,.0), 'Flax': ('edbd84',.82,.0),
    'Glass': ('aad5d4',.08,.18),
}
def linear(hex):
    return tuple((int(hex[i:i+2],16)/255)**2.2 for i in (0,2,4))
materials={}
for name,(color,rough,metal) in mat_defs.items():
    m=bpy.data.materials.new(name); m.use_nodes=True
    p=m.node_tree.nodes['Principled BSDF']
    p.inputs['Base Color'].default_value=(*linear(color),1)
    m.diffuse_color=(*linear(color),1); m.metallic=metal; m.roughness=rough
    p.inputs['Metallic'].default_value=metal
    p.inputs['Roughness'].default_value=rough
    if name=='Glass':
        p.inputs['Alpha'].default_value=.17
        m.surface_render_method='BLENDED'
    materials[name]=m
assembly=[]
manifest={}
def begin():
    assembly.clear()

def body(m,verts,faces,smooth=False):
    v=[tuple(Vector(pt)*.001) for pt in verts]
    assembly.append((m,v,faces,smooth))

def finish(name):
    names=[]
    verts=[]; polygons=[]; indexes=[]; smooth=[]
    for m,v,f,s in assembly:
        if m not in names:names.append(m)
        base=len(verts); verts.extend(v)
        for face in f:
            parts=[face] if len(face)<=4 else [(face[0],face[k],face[k+1]) for k in range(1,len(face)-1)]
            for tri in parts:
                polygons.append(tuple(base+i for i in tri))
                indexes.append(names.index(m))
                smooth.append(s and len(face)<=4)
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],polygons)
    for key in names:mesh.materials.append(materials[key])
    mesh.update()
    uv=mesh.uv_layers.new(name='Stock_coordinates')
    for face,mi,sm in zip(mesh.polygons,indexes,smooth):
        face.material_index=mi
        face.use_smooth=sm
        k=max((0,1,2),key=lambda i:abs(face.normal[i]))
        for li in face.loop_indices:
            v=mesh.vertices[mesh.loops[li].vertex_index].co
            uv.data[li].uv=(v[(k+1)%3]*4,v[(k+2)%3]*4)
    mesh.update(); mesh.validate(verbose=True)
    obj=bpy.data.objects.new(name,mesh); scene.collection.objects.link(obj)
    mesh.calc_loop_triangles()
    manifest[name]={'triangles':len(mesh.loop_triangles),'dimensions_m':[round(v,5) for v in obj.dimensions],'materials':names}
    print('Equipment',name,manifest[name])

def column(m,points,caps=True,rounded=True):
    n=len(points[0]); rings=len(points)
    faces=[]
    for k in range(rings-1):
        for i in range(n):
            j=(i+1)%n
            faces.append((k*n+i,k*n+j,k*n+n+j,k*n+n+i))
    if caps:
        faces.append(tuple(reversed(range(n))))
        faces.append(tuple(range(n*(rings-1),n*rings)))
    body(m,[p for ring in points for p in ring], faces, rounded)

def basis(t):
    v=Vector(t).normalized()
    axis=Vector((0,0,1)) if abs(v.z)<.92 else Vector((0,1,0))
    u=axis.cross(v).normalized()
    return u,v.cross(u).normalized()

def lathe(m,origin,d,profile,n=16):
    t=Vector(d).normalized(); u,v=basis(t)
    column(m,[[Vector(origin)+t*h+(u*cos(i*tau/n)+v*sin(i*tau/n))*r for i in range(n)] for h,r in profile])

def rod(m,a,b,r,n=10):
    d=Vector(b)-Vector(a); length=d.length
    f=min(.3,r*.22,length*.14)
    lathe(m,a,d,[(0,r*.87),(f,r),(length-f,r),(length,r*.87)],n)
def bead(m,a,r,n=12):
    lathe(m,a,(0,0,1),[(r*sin(t),r*cos(t)) for t in [-1.53,-1.1,-.58,0,.58,1.1,1.53]],n)

def band(m,center,axis,R,r,n=28,p=6):
    t=Vector(axis).normalized(); u,v=basis(t)
    # The first and last rings meet in a closed cross-section.
    points=[]
    for j in range(p+1):
        a=j*tau/p
        points.append([Vector(center)+t*(sin(a)*r)+(u*cos(i*tau/n)+v*sin(i*tau/n))*(R+cos(a)*r) for i in range(n)])
    column(m,points,False)
def curve(m,points,r,n=8):
    pts=list(map(Vector,points)); rings=[]
    u=None
    for i,q in enumerate(pts):
        t=(pts[min(i+1,len(pts)-1)]-pts[max(0,i-1)]).normalized()
        if u is None:u,v=basis(t)
        else:
            v=t.cross(u).normalized();u=v.cross(t).normalized()
        rings.append([q+(u*cos(j*tau/n)+v*sin(j*tau/n))*r for j in range(n)])
    column(m,rings)
def rounded(w,d,r,n=2):
    result=[]
    for k,(x,y) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1))):
        for j in range(n+1):
            t=(k+j/n)*pi*.5
            result.append((x*(w*.5-r)+r*cos(t),y*(d*.5-r)+r*sin(t)))
    return result
def block(m,p,dim,r=1.15,fillet=None,rotation=None):
    w,d,h=dim
    r=min(w*.48,d*.48,r); f=min(r*.8,h*.42,fillet if fillet is not None else 1.08)
    rings=[]
    transform=rotation if rotation is not None else Matrix.Identity(3)
    for z,cut in [(-.5*h,f),(-.5*h+f,0),(.5*h-f,0),(.5*h,f)]:
        rings.append([Vector(p)+transform@Vector((x,y,z)) for x,y in rounded(w-cut*2,d-cut*2,r-cut,2)])
    column(m,rings,True,False)
def nail(x,y,z,r=2.2):
    lathe('Bright',(x,y,z),(0,-1,0),[(0,r),(.45*r,r),(.62*r,.68*r)],10)
    block('Ebony',(x,y-r*.65,z),(r*1.12,.22,.34),.09)
def frame(x,y,z,w,h):
    block('Brass',(x,y,z),(w,2,h),1)
    block('Ivory',(x,y-1,z),(w-10,1.3,h-5),.52)
    for i in [-1,1]:nail(x+i*(w-5)*.5,y-1,z,1.2)
def tray():
    begin()
    block('Elm',(0,0,5),(422,316,10),6,1.8)
    block('Velvet',(0,0,10),(400,295,4),5,1)
    for s in [-1,1]:
        block('Oak',(0,153*s,20),(420,11,32),2.2)
        block('Ebony',(0,158*s,16),(401,2,3),.9)
        block('Elm',(0,153*s,36),(420,13,3),1.5)
        block('Elm',(205*s,0,22),(11,299,40),1.75)
        block('Oak',(205*s,0,42),(13,298,4),1.85)
        for z in (10,30):
            nail(205*s,-158.5,z)
        for j in [-1,1]:
            lathe('Brass',(205*s,52*j,43),(0,0,1),[(0,6),(3,6),(4,3),(19,3),(22,4)],12)
            bead('Bright',(205*s,52*j,65),4.4)
        rod('Brass',(205*s,-53,65),(205*s,53,65),3.7)
        lathe('Ebony',(205*s,0,65),(0,1,0),[(-41,4),(-39,6),(-33,5.5),(0,6.35),(33,5.5),(39,6),(41,4)])
    frame(0,-159,21,72,20)
    finish('Tray')

def scanner():
    begin()
    c=(-61,0,10)
    band('Brass',c,(0,0,1),38,4.2,60,10)
    band('Bright',(-61,0,13),(0,0,1),39,1.3,60,8)
    band('Ebony',(-61,0,10),(0,0,1),34.7,1.1,60,6)
    lathe('Glass',c,(0,0,1),[(-3.4,.5),(-3,19),(-1.2,35),(1.2,35),(3,19),(3.4,.5)],48)
    lathe('Brass',(-23,0,10),(1,0,0),[(0,5),(6,7),(8,5),(17,5),(19,8),(25,8),(29,7)])
    lathe('Ebony',(2,0,10),(1,0,0),[(0,7),(3,8),(9,7),(50,8.7),(83,10),(88,9),(91,7)],18)
    for x in (6,10,84,88):
        band('Brass',(x,0,10),(1,0,0),7.5 if x<80 else 9.3,1.08,20)
    lathe('Brass',(91,0,10),(1,0,0),[(0,7),(2,9),(5,9),(8,7),(9,3)])
    finish('Scanner')

def folder():
    begin()
    rings=[]
    for x,w,t in [(-94,.6,.5),(-91,2,1),(-82,5,2),(-66,8.5,3),(-32,12,3.5),(40,13,4),(77,12,4),(84,10,3),(89,6,2.5),(91,.5,.6)]:
        rings.append([Vector((x,cos(i*tau/16)*w,4+sin(i*tau/16)*t)) for i in range(16)])
    column('Ivory',rings)
    band('Brass',(73,0,7.65),(0,0,1),3,.8,24)
    rod('Ink',(73,0,7.3),(73,0,8.05),2.4,16)
    for x in (39,44,49):
        curve('Oak',[(x,13*cos(i*pi/12),4+4*sin(i*pi/12)) for i in range(13)],.53,6)
    finish('Folder')

def swift():
    begin()
    block('Elm',(0,0,7),(165,85,14),5,2)
    block('Oak',(0,0,18),(144,73,9),4,1.7)
    lathe('Elm',(0,0,20),(0,0,1),[(0,24),(5,24),(8,15),(14,14),(19,9),(71,9),(76,14),(86,14),(91,9)])
    rod('Brass',(0,0,95),(0,0,274),4.5)
    for z in (98,112,244,258):
        lathe('Brass',(0,0,z),(0,0,1),[(0,14),(2,17),(6,17),(8,14)])
    for z in (120,239):
        lathe('Oak',(0,0,z),(0,0,1),[(-5,8),(0,24),(7,24),(9,19)])
    bead('Ebony',(0,0,274),10)
    bead('Bright',(0,0,285),3.2)
    finish('Swift')
    begin()
    n=8
    for i in range(n):
        a=tau*(i+.5)/n
        u=Vector((cos(a),sin(a),0));v=Vector((-sin(a),cos(a),0));up=Vector((0,0,1))
        for j in [-1,1]:
            rod('Elm' if i%2 else 'Oak',u*12+up*(180+j*57)+v*j*3,u*135+up*(180-j*44)+v*j*3,3.25,8)
        rod('Brass',u*81+up*180-v*6,u*81+up*180+v*6,2.18,8)
        rod('Oak',u*135+up*129,u*135+up*232,5.5,12)
        for z in (128,232):bead('Ebony',u*135+up*z,6)
    for j in range(12):
        points=[(141*cos((i+.5)*tau/n),141*sin((i+.5)*tau/n),159+j*3.64+sin(i*tau/n+j)*1.15) for i in range(n+1)]
        curve('Red' if j%4==1 else 'Cord',points,2.15,6)
    finish('Arms')

def board():
    begin()
    block('Elm',(0,0,3),(234,135,6),5)
    block('Velvet',(0,0,6),(225,127,5),4)
    for sign in [-1,1]:
        block('Oak',(0,64*sign,15),(233,7,25),1.6)
        block('Brass',(0,64*sign,27),(230,4,1.6),.72)
        block('Oak',(113*sign,0,15),(7,122,25),1.6)
        block('Brass',(113*sign,0,27),(4,122,1.6),.72)
        nail(111*sign,-67.4,16,1.86)
    for i in range(6):
        block('Elm',((i-2.5)*31,0,15),(3,121,13),1.3)
    for z in [-19,19]:
        block('Elm',(0,z,15),(223,3,13),1.3)
    frame(0,-68,16,53,15)
    finish('Board')

def press():
    begin()
    block('Elm',(0,0,6),(205,152,12),6)
    block('Oak',(0,0,15),(193,143,7),4)
    block('Slate',(-12,-13,23),(134,104,11),4)
    block('Brass',(-12,-14,29),(126,96,3),2)
    block('Ivory',(-12,-40,31),(79,77,1.4),.62)
    for x in (-71,48):
        lathe('Brass',(x,6,28),(0,0,1),[(0,9),(4,9),(7,5),(77,5),(81,6),(83,7)])
        bead('Bright',(x,6,112),8.3)
        for j in range(8):band('Slate',(x,6,39+j*4.6),(0,0,1),6.5,1.4,14,6)
    block('Ebony',(-12,0,61),(96,73,8),3)
    block('Brass',(-12,0,68),(105,77,7),3)
    block('Slate',(-12,0,78),(92,67,15),4)
    block('Slate',(-12,5,92),(145,33,18),6)
    for x in range(-65,55,26):nail(x,-11.5,91,2.9)
    for y in (-6,18):
        rod('Slate',(-49,y,99),(-25,y,122),8)
        rod('Slate',(12,y,99),(-25,y,122),9)
    rod('Bright',(-25,-18,122),(-25,29,122),6)
    lathe('Brass',(-25,5,122),(1,0,.49),[(0,7),(12,9),(14,7),(89,5),(95,9),(99,8)])
    lathe('Ebony',(59,5,163),(1,0,.49),[(0,8),(4,10),(40,11),(49,10),(52,5)])
    finish('Press')

def ends():
    begin()
    for s in [-1,1]:
        x=66*s
        block('Elm',(x,0,7),(91,132,14),4)
        block('Oak',(x+s*12,0,18),(65,122,9),3)
        block('Elm',(x-s*15,0,84),(15,118,140),3)
        for j in range(3):block('Oak' if j%2 else 'Elm',(x-s*15,0,153+j*4),(18+j*3,121+j*4,5),2)
        for sign in [-1,1]:
            y=sign*44
            curve('Brass',[(x+s*(34*(1-i/12)**2-7),y,21+123*i/12) for i in range(13)],6.5,10)
            for i in range(3):
                rad=14-i*2
                band('Elm',(x+s*(14-i*5),y,38+i*23),(0,1,0),rad,4,16)
                bead('Bright',(x+s*(14-i*5),y,38+i*23),rad-3)
    finish('Ends')

def luggage():
    begin()
    block('Hide',(0,0,91),(354,207,176),11,6)
    block('Ebony',(0,0,177),(358,211,9),7)
    block('Hide',(0,0,202),(358,211,45),11,5)
    for z in (10,171,189,216):
        block('Red',(0,0,z),(359,212,4),8)
    for s in [-1,1]:
        x=120*s
        for j in [-1,1]:
            block('Red',(x,108*j,113),(25,7,217),3.4)
            for h in (14,208):
                block('Brass',(s*165,95*j,h),(31,28,24),5)
        for xx in (x-8,x+8):
            for hh in range(14,215,9):
                ln=(xx,-111.85,hh)
                rod('Flax',ln,(xx,-111.85,hh+5),.48,5)
        block('Red',(x,0,223),(25,211,8),4)
        block('Brass',(x,-113,164),(33,8,41),3)
        block('Ebony',(x,-117,164),(24,3,29),1.4)
        block('Red',(x,-119,164),(18,3,26),1.2)
        nail(x,-121,164,3.7)
        for z in (11,207):nail(164*s,-109,z,3.2)
        block('Brass',(s*57,0,227),(25,31,7),4)
        band('Brass',(s*57,0,235),(0,1,0),11,3.4,22)
    block('Brass',(0,-109,162),(51,8,56),5)
    block('Ebony',(0,-114,162),(28,7,24),2)
    nail(0,-118,162,7)
    for z in [145,182]:
        for x in [-19,19]:nail(x,-113.5,z,2.6)
    curve('Ebony',[(57*cos(i*pi/20),0,240+40*sin(i*pi/20)) for i in range(21)],9,12)
    curve('Hide',[(57*cos(i*pi/20),0,245+40*sin(i*pi/20)) for i in range(3,18)],8,12)
    finish('Case')

for fn in (tray,scanner,folder,swift,board,press,ends,luggage):fn()
(root/'art/journal_craft.json').write_text(json.dumps(manifest,indent=2))
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art/journal_craft.blend'))
bpy.ops.export_scene.gltf(filepath=str(root/'art/journal_craft.glb'),export_format='GLB',export_yup=True,export_tangents=True)
