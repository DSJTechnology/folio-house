extends "res://collection/cut.gd"
## Small-scale cabinet work. The profiles below use millimetres, then convert to world metres.
enum {BRASS,LIGHT,WOOD,ENAMEL,PAPER,PRINT,EARTH,FEATHER,SILK,IVORY,SAND,LEAF,CERAMIC,BLACK,RED,TEAL,SOIL,GILT,GLASS,BLUE}
const I=Basis.IDENTITY

func build(key:String) -> ArrayMesh:
	match key:
		"brace": _brace()
		"frame": _frame()
		"globe": _globe()
		"quill": _quill()
		"spool": _spool()
		"chess": _chess()
		"glass": _glass()
		"bulb": _lathe(Vector3.ZERO,[16,0,16,38,19,39,45,38,70,23,87,7,93,5,100,5,109,7,132,29,150,38,173,39,177,36,177,0],GLASS,24)
		"orbit": _orbit()
		"vessel": _vessel()
		"fern": _fern()
	var arrays:Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	for i in points.size(): points[i]*=.001
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_NORMAL]=norms
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_TEX_UV2]=tags
	arrays[Mesh.ARRAY_INDEX]=ix
	var m:=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return m

func _lathe(c:Vector3,profile:Array,zone:int,steps:int=18,b:Basis=I) -> void:
	var prev:Vector2
	var tip:int=profile.size()/2
	for k in tip:
		var edge:=Vector2(profile[k*2+1],profile[k*2])
		var left:=Vector2(profile[maxi(0,k*2-2)+1],profile[maxi(0,k*2-2)])
		var right:=Vector2(profile[mini(k*2+3,profile.size()-1)],profile[mini(profile.size()-2,k*2+2)])
		var delta:=(right-left).normalized()
		if edge.x==0:delta=Vector2(1,0) if k==0 else Vector2(-1,0)
		for i in range(steps+1):
			var a:=TAU*(float(i)/steps-.5)
			var radial:=Vector3(sin(a),0,cos(a))
			var n:=b*(radial*delta.y-Y*delta.x)
			var u:=Vector2(float(i)/steps,1.-float(k)/(tip-1))
			var j:=points.size()
			if k>0 and i>0:
				if edge.x>.00001:ix.append_array([j-steps-2,j-1,j])
				if prev.x>.00001:ix.append_array([j-steps-2,j,j-steps-1])
			_v(c+b*(radial*edge.x+Y*edge.y),n,u,zone)
		prev=edge

func _ball(p:Vector3,r:float,zone:int,steps:int=12,b:Basis=I) -> void:
	var curve:Array=[]
	var rings:=steps/2
	for i in rings+1:
		var a:=PI*(float(i)/rings-.5)
		curve.append(r*sin(a))
		curve.append(r*cos(a) if i!=0 and i!=rings else 0.)
	_lathe(p,curve,zone,steps,b)

func _pin(p:Vector3,q:Vector3,r:float,zone:int=BRASS,steps:int=9) -> void:
	var delta:=q-p
	var l:=delta.length()
	_lathe(p,[0.,0.,0.,r,l,r,l,0.],zone,steps,Basis(Quaternion(Y,delta.normalized())))

func _arc(c:Vector3,r:float,w:float,zone:int=BRASS,b:Basis=I,start:float=0,span:float=TAU,steps:int=38)->void:
	var path:=PackedVector3Array()
	for i in steps+1:
		var a:=start+span*float(i)/steps
		path.append(c+b*Vector3(cos(a)*r,sin(a)*r,0))
	_tube(path,w,zone,6)

func _panel(p:Vector3,size:Vector3,zone:int,b:Basis=I) -> void:
	var dx:=b.x*size.x
	var dy:=b.y*size.y
	var dz:=b.z*size.z
	_rect(p+dz*.5,dx,dy,zone)
	_rect(p-dz*.5,-dx,dy,zone)
	_rect(p+dx*.5,-dz,dy,zone)
	_rect(p-dx*.5,dz,dy,zone)
	_rect(p+dy*.5,-dx,dz,zone)
	_rect(p-dy*.5,dx,dz,zone)

func _stand(p:Vector3) -> void:
	_lathe(p,[0,0,0,50,1,52,3,52,5,48,7,47,8,45,13,45,14,39,16,39,18,32,20,28,26,18,28,17,31,13,32,13,34,8,51,9,53,12,54,12,56,9,56,0],WOOD,24)
	_lathe(p,[6,48,7,49,9,49,10,47,10,44],LIGHT,24)
	_lathe(p,[16,37,16,39,17,40,19,38,19,32],BRASS)
	_lathe(p,[31,13,32,14,34,14,35,10,48,10,49,13,51,14,54,12],BRASS)
	_lathe(p,[55,10,57,11,61,9,65,4,65,0],LIGHT)

func _brace() -> void:
	# Paired C-scroll braces, pierced medallions and a turned brass bead on both ends.
	_panel(Vector3(38,4,0),Vector3(76,8,142),WOOD)
	_panel(Vector3(38,8,0),Vector3(74,2,140),LIGHT)
	_panel(Vector3(37,10.5,0),Vector3(71,3,137),ENAMEL)
	_panel(Vector3(5,73,0),Vector3(10,129,134),WOOD)
	_panel(Vector3(5,138,0),Vector3(11,4,136),BRASS)
	_panel(Vector3(11,72,0),Vector3(3,119,126),ENAMEL)
	for signum in [-1.,1.]:
		var z:float=signum*61.
		_pin(Vector3(6,10,z),Vector3(6,144,z),4,BRASS,12)
		_ball(Vector3(6,144,z),6,LIGHT)
		var p:=PackedVector3Array()
		for k in 19:
			var t:=float(k)/18.
			p.append(Vector3(13+55*t*t,121-110*t,z))
		_tube(p,3.7,BRASS,8)
		_arc(Vector3(26,27,z),13,2.7,LIGHT,I,-.24,TAU,20)
		_pin(Vector3(26,27,z-3),Vector3(26,27,z+3),8,WOOD,14)
		_ball(Vector3(26,27,z+signum*4),4,LIGHT,10)
		_arc(Vector3(19,56,z),6,2,BRASS,I,0,TAU,14)
		_ball(Vector3(66,14,z),5,LIGHT,10)
	_pin(Vector3(5,140,-61),Vector3(5,140,61),2.1,LIGHT)

func _frame() -> void:
	var b:=Basis(X,-.13)
	var c:=Vector3(0,1,22)
	_panel(c+b*Y*83,Vector3(136,166,10),WOOD,b)
	_panel(c+b*Vector3(0,83,6),Vector3(129,159,3),LIGHT,b)
	_panel(c+b*Vector3(0,83,8),Vector3(123,153,2),BLACK,b)
	_rect(c+b*Vector3(0,83,9.25),b.x*116,b.y*145,PRINT)
	for side in [-1.,1.]:
		_pin(c+b*Vector3(63*side,6,9),c+b*Vector3(63*side,160,9),3,BRASS)
		_pin(c+b*Vector3(-63,83+side*77,9),c+b*Vector3(63,83+side*77,9),3,BRASS)
		for top in [-1.,1.]:
			_ball(c+b*Vector3(63*side,83+top*77,9),4,LIGHT,8)
	_panel(Vector3(0,57,-29),Vector3(41,118,7),WOOD,Basis(X,.35))

func _globe() -> void:
	_stand(Vector3.ZERO)
	var c:=Y*137
	var tilt:=Basis(Z,-.387)
	_ball(c,64,EARTH,36,tilt)
	_arc(c,73,3.4,BRASS)
	_arc(c,77,2.9,LIGHT,Basis(X,PI*.5))
	_arc(c,70,1.5,LIGHT,tilt*Basis(Y,PI*.5))
	_pin(c+tilt.y*64,c+tilt.y*82,2.4,LIGHT)
	_ball(c+tilt.y*83,4.5,BRASS)

func _quill() -> void:
	_panel(Y*5,Vector3(141,10,88),WOOD)
	_panel(Y*9,Vector3(138,2,85),BRASS)
	_panel(Y*11,Vector3(133,2,80),ENAMEL)
	var base:=Vector3(-29,12,0)
	_lathe(base,[0,0,0,26,3,29,9,29,12,27,41,27,49,19,51,14,59,14,60,10,49,8,46,0],TEAL,12)
	_lathe(base,[49,15,51,18,54,18,55,16,61,16,61,11],BRASS,16)
	_lathe(base,[4,28,5,30,8,30,9,28],LIGHT)
	_panel(Vector3(33,14,2),Vector3(55,3,66),PAPER,Basis(Y,-.19))
	_lathe(Vector3(33,15,4),[0,0,0,12,3,11,4,8,4,0],RED,14)
	_ball(Vector3(33,18,4),4,LIGHT)
	var p:=PackedVector3Array()
	for j in 33:
		var t:=float(j)/32.
		p.append(base+Vector3(t*64+18*sin(t*PI),51+183*t,-24*t+7*sin(t*PI)))
	_tube(p,1.7,IVORY,7)
	for side in [-1,1]:
		for j in range(6,32):
			var t:=float(j-6)/26.
			var r:float=sin(pow(t,.76)*PI)*side*(20.+3*side)
			var left:Vector3=Vector3(r,16.-5*side,-3)
			var end:Vector3=Vector3(r*.89,15.-5*side,-3)
			var k:=j+1
			if side>0:
				_quad(p[k],p[k]+end,p[j]+left,p[j],FEATHER)
			else:
				_quad(p[k]+end,p[k],p[j],p[j]+left,TEAL)
	for j in range(7,31,2):
		var offset:float=sin(PI*(j-6)/26.)*17
		_pin(p[j]+Z*.5,p[j]+Vector3(offset,11,-1),.39,LIGHT,4)
	_tube(p,1.2,LIGHT,5)

func _spool() -> void:
	_lathe(Vector3.ZERO,[0,0,0,50,2,54,7,54,10,48,12,36,113,36,115,54,122,54,125,50,125,0],WOOD,24)
	_lathe(Vector3.ZERO,[9,46,12,49,17,45,61,43,107,44,113,48,115,47],SILK,32)
	_lathe(Vector3.ZERO,[6,54,7,55,9,54],LIGHT,24)
	_lathe(Vector3.ZERO,[118,54,120,55,121,54],LIGHT,24)
	for side in [-1.,1.]:
		var start:=Vector3(7*side,123,-4*side)
		var top:=Vector3(39*side,189,-9*side)
		_pin(start,top,1.9,LIGHT)
		_ball(top,5,ENAMEL)
	var p:=PackedVector3Array()
	for j in 72:
		var a:=TAU*j/27.
		p.append(Vector3(sin(a)*46.5,32+j,cos(a)*46.5))
	_tube(p,.85,IVORY,5)

func _chess() -> void:
	_panel(Y*5,Vector3(176,10,104),WOOD)
	_panel(Y*10,Vector3(174,2,102),LIGHT)
	for j in range(5):
		for i in range(3):
			_rect(Vector3((j-2)*32,11.5,(i-1)*32),X*32,-Z*32,BLACK if (i+j)%2==0 else PAPER)
	var p:=Vector3(-30,12,-4)
	_lathe(p,[0,0,0,30,2,33,6,33,9,31,11,30,16,30,19,24,23,23,26,19,32,14,66,10,73,20,77,21,79,15,82,15,97,20,99,22,102,19,106,9,109,7,110,0],IVORY,24)
	_lathe(p,[15,28,16,31,17,30,19,26],BRASS)
	_panel(p+Y*120,Vector3(7,32,7),BRASS)
	_panel(p+Y*124,Vector3(22,7,7),LIGHT)
	var q:=Vector3(36,12,14)
	_lathe(q,[0,0,0,21,5,25,9,24,12,18,17,17,19,12,30,9,39,14,42,14,44,0],BLACK)
	_ball(q+Y*57,16,BLACK)
	_lathe(q,[39,14,41,15,43,14],LIGHT)

func _glass() -> void:
	for h in [0,177]:
		var p:=Y*float(h)
		_lathe(p,[0,0,0,54,3,60,10,60,14,55,16,47,16,0],WOOD,24)
		_lathe(p,[4,60,6,61,9,61,10,60],BRASS,24)
	for j in 4:
		var p:Vector3=Vector3(0,0,49).rotated(Y,j*PI*.5+.65)
		_lathe(p,[15,5,19,7,25,7,29,4,164,4,168,7,173,7,177,5],BRASS,10)
		_ball(p+Y*194,5,LIGHT,8)
	_lathe(Vector3.ZERO,[16,0,16,36,19,38,30,37,35,31,44,15,53,0],SAND)
	_lathe(Vector3.ZERO,[97,0,99,3,115,8,135,23,146,29,148,24,146,0],SAND)
	_pin(Y*50,Y*100,.8,SAND,6)
	_lathe(Vector3.ZERO,[91,5,92,6,101,6,102,5],LIGHT)

func _orbit() -> void:
	_stand(Vector3.ZERO)
	var c:=Y*137.
	_ball(c,25,EARTH,24)
	var tilt:=Basis(Z,-.42)
	_arc(c,74,3.1,BRASS)
	_arc(c,62,2.3,BRASS,tilt)
	_arc(c,62,1.8,BRASS,tilt*Basis(Y,PI*.5))
	_arc(c,62,1.8,LIGHT,tilt*Basis(X,PI*.5))
	_arc(c,49,2.1,LIGHT,Basis(Z,.43)*Basis(X,1.14))
	_pin(c-tilt.y*70,c+tilt.y*70,1.6,LIGHT)
	_ball(c+Vector3(-39,17,24),8,RED)
	_ball(c+Vector3(33,-13,37),5,IVORY)
	_ball(c+tilt.y*75,5,LIGHT)

func _vessel() -> void:
	_lathe(Vector3.ZERO,[0,0,0,48,4,49,9,47,13,38,14,35,14,0],WOOD,22)
	_lathe(Vector3.ZERO,[12,0,12,34,15,36,19,34,24,24,28,24,32,28],LIGHT,22)
	_lathe(Vector3.ZERO,[24,21,31,29,43,43,58,54,85,60,102,57,116,46,124,31,135,21,147,23,157,29,161,33,165,31,164,24,153,21,136,18,122,20,119,0],CERAMIC,32)
	_lathe(Vector3.ZERO,[156,29,158,33,162,34,166,32,166,26,164,24],LIGHT,30)
	_lathe(Vector3.ZERO,[52,51,56,55,58,56,60,55],BRASS,32)
	_lathe(Vector3.ZERO,[104,56,105,58,107,58,110,53],BRASS,32)
	for j in [-1.,1.]:
		var p:=PackedVector3Array()
		for k in 17:
			var t:=float(k)/16.
			p.append(Vector3(j*(22+30*t+34*sin(PI*t)),145.-45*t+9*sin(PI*t),0))
		_tube(p,3.8,LIGHT,9)
		_ball(Vector3(59*j,104,0),7,LIGHT,10)

func _fern() -> void:
	_lathe(Vector3.ZERO,[0,0,0,37,4,39,9,37,71,51,74,56,86,56,88,54,88,50,80,46],ENAMEL,26)
	_lathe(Vector3.ZERO,[74,56,75,57,78,57,79,55],BRASS,26)
	_lathe(Vector3.ZERO,[78,47,83,41,85,19,83,0],SOIL)
	for i in 12:
		var a:=float(i)*2.39996
		var reach:=51.+19.*sin(float(i)*.623)
		var h:=95.+48.*cos(float(i)*.681)
		var dir:=Vector3(sin(a),0,cos(a))
		var ydir:=Vector3(-cos(a),0,sin(a))
		var p:=PackedVector3Array()
		for j in 15:
			var t:=float(j)/14.
			p.append(dir*(6.+reach*t*t)+Y*(83+h*t+43*sin(PI*t)))
		_tube(p,1.16,LEAF,5)
		for j in range(4,14):
			for side in [-1.,1.]:
				var tip:Vector3=p[j+1]+ydir*side*(20.-j*.75)+dir*(9.+(14-j)*1.5)+Y*(3-j*.4)
				var v:Vector3=(p[j]+tip)*.5+Y*2.
				_quad(p[j],v+dir*5.4,tip,v-dir*5.4,LEAF)



