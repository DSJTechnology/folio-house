extends RefCounted
## Centred unit solids. Each mesh is built once per collection, never once per copy.
## UV2.x selects material region. UV2.y selects local options such as a registered pip.
var points := PackedVector3Array()
var norms := PackedVector3Array()
var uv := PackedVector2Array()
var tags := PackedVector2Array()
var ix := PackedInt32Array()
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK

func build(key:String) -> ArrayMesh:
	if key.trim_suffix("_held") in ["gallery","case","marker","wrap"]: _book(key.trim_suffix("_held"),key.ends_with("_held"))
	elif key.begins_with("D"): _die(key)
	else: _yarn(key.trim_suffix("_held"),key.ends_with("_held"))
	var m:=ArrayMesh.new()
	var arrays:Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_NORMAL]=norms
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_TEX_UV2]=tags
	arrays[Mesh.ARRAY_INDEX]=ix
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return m

func _v(p:Vector3,n:Vector3,coord:Vector2,region:float,value:float=0) -> void:
	points.append(p)
	norms.append(n)
	uv.append(coord)
	tags.append(Vector2(region,value))

func _q(i:int,rev:bool=false) -> void:
	if rev: ix.append_array([i+2,i+1,i,i+3,i+2,i])
	else: ix.append_array([i,i+1,i+2,i,i+2,i+3])

func _quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,region:int=4) -> void:
	var n := (d-a).cross(b-a).normalized()
	_q(points.size())
	_v(a,n,Vector2.ZERO,region)
	_v(b,n,Vector2.RIGHT,region)
	_v(c,n,Vector2.ONE,region)
	_v(d,n,Vector2.DOWN,region)

func _rect(p:Vector3,right:Vector3,up:Vector3,region:int=4) -> void:
	var x:=right*.5
	var y:=up*.5
	_quad(p-x+y,p+x+y,p+x-y,p-x-y,region)

func _book(key:String, in_hand:bool) -> void:
	# Flat gallery copy is used only on high reserve tiers.
	if key=="gallery":
		_rect(Z*.5,X,Y,2)
		_rect(-Z*.5,-X,Y,3)
		_rect(Y*.5,-X,Z,3)
		_rect(-Y*.5,X,Z,3)
		_rect(X*.5,-Z,Y,0)
		_rect(-X*.5,Z,Y,1)
		return
	var soft:=key=="wrap"
	var inner:=.477 if soft else .441
	var heel:=.496 if soft else .485
	var lip:=.494 if soft else .478
	var hinge:=.487 if soft else .460
	var bevel:=.007 if soft else .018
	var wy:=.0013 if soft else .0034
	# Executed as two boards with return bevels and marbled pastedown rims.
	for side in [1,-1]:
		var face:Vector3=X*side
		var right:Vector3=-Z*side
		var start:=hinge
		var cc:=face*.5+Z*(start-.5+wy)*.5
		var w:=right*(start+.5-wy)
		var h:=Y*(1.-2.*wy)
		_rect(cc,w,h,0 if side==1 else 1)
		for k in [1,-1]:
			var front:Vector3=cc+h*.5*k
			var outer:Vector3=front+Y*k*wy-face*bevel
			var inside:Vector3=outer-face*(.5-bevel-inner)
			var edge:Vector3=w*.5*k
			_quad(outer-edge,outer+edge,front+edge,front-edge)
			_quad(inside-edge,inside+edge,outer+edge,outer-edge)
		var fore:Vector3=cc-Z*(w.length()*.5)
		var ridge:=fore-Z*wy-face*bevel
		var lower:=ridge-face*(.5-bevel-inner)
		var u:Vector3=Y*.5*side
		_quad(fore+u,ridge+u,ridge-u,fore-u)
		_quad(ridge+u,lower+u,lower-u,ridge-u)
		_rect(face*inner+Z*(hinge-.5)*.5,-right*(hinge+.5),Y,5)
	# Sewn barrel. The non-uniform scale of each instance also scales the normals.
	var steps:=20 if in_hand else 10
	# In-hand editions get the binder's rounded cords, including the shadow
	# beneath each roll. The crown never extends beyond the original unit box.
	var sections:Array[Vector2]=[Vector2(0,0)]
	if in_hand and not soft:
		for y in [.028,.153,.65,.85,.972]:
			for p in [Vector2(-.014,0),Vector2(-.010,-.0016),Vector2(-.006,.0027),Vector2(0,.0058),Vector2(.006,.0027),Vector2(.010,-.0016),Vector2(.014,0)]:
				sections.append(Vector2(y+p.x,p.y))
	sections.append(Vector2(1,0))
	var barrel=hinge+(.034 if in_hand and not soft else (.5-hinge))
	for j in range(steps):
		var a:=float(j)/steps
		var b:=float(j+1)/steps
		var r:float=barrel-hinge
		var left:=Vector3(a-.5,0,.5-4.*r*(a-.5)*(a-.5))
		var right:=Vector3(b-.5,0,.5-4.*r*(b-.5)*(b-.5))
		var na:=Vector3(8.*r*(a-.5),0,1).normalized()
		var nb:=Vector3(8.*r*(b-.5),0,1).normalized()
		var off:float=.5-barrel
		left.z-=off
		right.z-=off
		for i in range(sections.size()-1):
			var t:=sections[i]
			var v:=sections[i+1]
			var nz:=(v.y-t.y)/(v.x-t.x)
			var l:=(na+Y*nz).normalized()
			var u:=(nb+Y*nz).normalized()
			var fa:=1.-4.*(a-.5)*(a-.5)
			var fb:=1.-4.*(b-.5)*(b-.5)
			_q(points.size())
			_v(left+Y*(.5-t.x)+Z*t.y*fa,l,Vector2(a,t.x),2)
			_v(right+Y*(.5-t.x)+Z*t.y*fb,u,Vector2(b,t.x),2)
			_v(right+Y*(.5-v.x)+Z*v.y*fb,u,Vector2(b,v.x),2)
			_v(left+Y*(.5-v.x)+Z*v.y*fa,l,Vector2(a,v.x),2)
		for k in [1,-1]:
			var t:Vector3=Y*.5*k
			var p:=Vector3(a-.5,t.y,hinge-.012)
			var q:=Vector3(b-.5,t.y,hinge-.012)
			if k>0: _quad(left+t,right+t,q,p)
			else: _quad(right+t,left+t,p,q)
	_rect(Vector3(0,0,-lip),-X*(inner*2),Y*(heel*2),3)
	_rect(Vector3(0,heel,(hinge-lip)*.5),-X*(inner*2),Z*(hinge+lip),3)
	_rect(Vector3(0,-heel,(hinge-lip)*.5),X*(inner*2),Z*(hinge+lip),3)
	if in_hand and not soft:
		for s in [-1,1]:
			_rect(Vector3(0,(heel+.001)*s,hinge-.025),-X*.848*s,Z*.029,7)
	if key=="marker":
		# Red silk tail folded over the fore edge of the page block.
		_rect(Vector3(.028,-.26,-lip-.002),-X*.54,Y*.032,6)
		_quad(Vector3(-.235,-.244,-lip-.002),Vector3(-.374,-.24,-lip-.011),Vector3(-.365,-.266,-lip-.011),Vector3(-.235,-.276,-lip-.002),6)


# Small convex parts. The supporting plane test keeps trapezohedron kites and
# dodecahedron pentagons whole, rather than projecting numbers over triangle seams.
func _planes(v:Array) -> Array:
	var faces:Array=[]
	var seen:Dictionary={}
	for i in v.size()-2:
		for j in range(i+1,v.size()-1):
			for k in range(j+1,v.size()):
				var n:Vector3=(v[j]-v[i]).cross(v[k]-v[i]).normalized()
				if n.dot(v[i])<0: n=-n
				var members:Array=[]
				for t in v.size():
					var delta:=n.dot(v[t]-v[i])
					if delta>.00003:
						members.clear()
						break
					if delta>-.00003: members.append(t)
				if members.size()<3: continue
				var code:=str(members)
				if seen.has(code):continue
				seen[code]=true
				var c:=Vector3.ZERO
				for t in members: c+=v[t]
				faces.append([n,members,c/members.size()])
	return faces

func _poly(v:Array,n:Vector3,c:Vector3,mark:int,region:int=0) -> void:
	var up:Vector3=(v[0]-c).normalized()
	if v.size()==4:up=(up+(v[1]-c).normalized()).normalized() if up.dot((v[1]-c).normalized())>-.8 else up
	var right:=up.cross(n).normalized()
	v.sort_custom(func(a,b):return atan2(up.dot(a-c),right.dot(a-c))>atan2(up.dot(b-c),right.dot(b-c)))
	var rad:=10.
	for i in v.size():
		var d:Vector3=v[i-1]-v[i]
		rad=minf(rad,(v[i]-c).cross(d).length()/d.length())
	var base:=points.size()
	for p in v:
		var u:=Vector2(.5+.477*right.dot(p-c)/rad,.5-.477*up.dot(p-c)/rad)
		_v(p,n,u,region,mark)
	if region==0:
		var middle:=points.size()
		_v(c,n,Vector2(.5,.5),.25,mark)
		for j in v.size():ix.append_array([middle,base+j,base+(j+1)%v.size()])
	else:
		for j in range(1,v.size()-1):ix.append_array([base,base+j,base+j+1])

func _die(key:String) -> void:
	var v:Array=[]
	var phi:=1.618033989
	match key:
		"D4": v=[Vector3(-1,-1,-1),Vector3(1,1,-1),Vector3(-1,1,1),Vector3(1,-1,1)]
		"D6":
			for j in range(8): v.append(Vector3(-1+2*(j%2),-1+(j&2),-1+(j&4)*.5))
		"D8": v=[X,-X,Y,-Y,Z,-Z]
		"D10","D%":
			v=[Y*1.14,-Y*1.14]
			var shift:=1.14*(1.-cos(PI/5))/(1.+cos(PI/5))
			for j in 10:v.append(Vector3(cos(PI*j/5),shift*(1-2*(j%2)),sin(PI*j/5)))
		"D12","D20":
			for q in [Vector3(0,1,phi),Vector3(1,phi,0),Vector3(phi,0,1)]:
				for signum in [Vector3.ONE,Vector3(-1,-1,-1),Vector3(-1,-1,1),Vector3(1,1,-1),Vector3(1,-1,-1),Vector3(-1,1,1)]:
					var p:Vector3=q*signum
					if not v.has(p):v.append(p)
			if key=="D12":
				var tri:=_planes(v)
				v.clear()
				for f in tri: v.append(f[2])
	var faces:=_planes(v)
	var rot:=Basis(Quaternion(faces[0][0],-Y))
	if key=="D6": rot=Basis.IDENTITY
	var mn:=Vector3.ONE*10
	var mx:=-mn
	for i in v.size():
		v[i]=rot*v[i]
		mn=mn.min(v[i])
		mx=mx.max(v[i])
	var bounds:=mx-mn
	var scale:float=1./maxf(bounds.x,maxf(bounds.y,bounds.z))
	var centre:=(mx+mn)*.5
	for i in v.size(): v[i]=(v[i]-centre)*scale
	for j in faces.size(): 
		faces[j][2]=(rot*faces[j][2]-centre)*scale
		faces[j][0]=rot*faces[j][0]
	var values:Dictionary={}
	var counter:int=0 if key=="D10" or key=="D%" else 1
	var sum:int=faces.size()-1 if counter==0 else faces.size()+1
	# Opposite faces always sum to one more than the maximum, or nine for d10.
	for j in faces.size():
		if values.has(j):continue
		values[j]=counter
		for k in range(j+1,faces.size()):
			if faces[j][0].dot(faces[k][0])<-.999:
				values[k]=sum-counter
				break
		counter+=1
	var adjacent:Dictionary={}
	var vertices:Dictionary={}
	for j in faces.size():
		var f:Array=faces[j]
		var face:Array=[]
		var inset:float=.063 if key!="D4" else .045
		for k in f[1]:
			var p:Vector3=v[k].lerp(f[2],inset)
			if not vertices.has(k):vertices[k]=[]
			vertices[k].append(p)
			face.append(p)
		var number:int=values[j]
		if key=="D%":number=21+number
		if key=="D4":
			for a in f[1]:
				var others:Array=f[1].duplicate()
				others.erase(a)
				var pos:int=f[1].find(a)
				var anchor:Vector3=face[pos]
				var left:Vector3=face[f[1].find(others[0])]
				var right:Vector3=face[f[1].find(others[1])]
				var n:Vector3=f[0]
				var mid:Vector3=f[2]
				var vec3:Array=[anchor,(anchor+left)*.5,mid,(anchor+right)*.5]
				if (vec3[1]-anchor).cross(mid-anchor).dot(n)>0: vec3=[vec3[0],vec3[3],vec3[2],vec3[1]]
				var up:Vector3=(anchor-mid).normalized()
				var across:=up.cross(n)
				var qposition:=anchor.lerp(mid,.63)
				_q(points.size())
				for pt in vec3: _v(pt,n,Vector2(.5+across.dot(pt-qposition)/.276,.5-up.dot(pt-qposition)/.281),.25 if pt==mid else 0.,a+1)
		else:
			_poly(face.duplicate(),f[0],f[2],number)
		for k in f[1].size():
			for a in range(k+1,f[1].size()):
				var id:=Vector2i(f[1][k],f[1][a])
				if adjacent.has(id):
					var g:Array=adjacent[id]
					var m:Vector3=(f[0]+g[0]).normalized()
					_poly([g[1],g[2],face[k],face[a]],m,(g[1]+g[2]+face[k]+face[a])*.25,0,1)
				else: adjacent[id]=[f[0],face[k],face[a]]
	for k in vertices:
		var corner:Vector3=Vector3.ZERO
		for p in vertices[k]: corner+=p
		_poly(vertices[k],(v[k]+centre*scale).normalized(),corner/vertices[k].size(),0,1)


# Tubular fibres and folded yarn. Local y is the spindle / label axis.
func _tube(path:PackedVector3Array,rad:float,t:int,sides:int) -> void:
	var prev:=Z
	for j in path.size():
		var p:=path[j]
		var tangent:Vector3=(path[mini(j+1,path.size()-1)]-path[maxi(j-1,0)]).normalized()
		var other:=tangent.cross(prev).normalized()
		if other.length()<.1:other=tangent.cross(X).normalized()
		prev=other.cross(tangent).normalized()
		for k in sides+1:
			var a:=TAU*k/sides
			var n:=prev*cos(a)+other*sin(a)
			var i:=points.size()
			if j and k:ix.append_array([i-sides-2,i-1,i,i-sides-2,i,i-sides-1])
			_v(p+n*rad,n,Vector2(float(k)/sides,j*.12),t)

func _yarn(key:String, held:bool) -> void:
	var slices:=40 if held else 20
	var twist:=40 if held else 30
	var rings:=22 if held else 14
	var turns:=48 if held else 24
	var tails:=56 if held else 24
	if key=="Hank":
		_hank(twist,20 if held else 11)
	else:
		# An annular centre-pull cake, or a wound ellipsoid on the spindle.
		var profile:Array=[]
		if key=="Cake":
			profile=[Vector2(.087,-.418),Vector2(.097,-.487),Vector2(.22,-.49),Vector2(.415,-.474),Vector2(.477,-.439),Vector2(.489,-.302),Vector2(.484,.318),Vector2(.471,.45),Vector2(.419,.471),Vector2(.291,.49),Vector2(.146,.497),Vector2(.095,.461),Vector2(.087,.418),Vector2(.087,-.418)]
		else:
			for k in rings+1:
				var theta:float=PI*(float(k)/rings-.5)
				var radius:float=.48*cos(theta)
				if key=="Skein":radius*=1.+.14*sin(theta*5.)*sin(theta*5.)-.131*cos(theta)
				profile.append(Vector2(maxf(.0001,radius),.488*sin(theta)))
		for k in profile.size():
			var vec:Vector2=(profile[mini(profile.size()-1,k+1)]-profile[maxi(0,k-1)]).normalized()
			for i in slices+1:
				var a:=TAU*i/slices
				var dir:=Vector3(sin(a),0.,cos(a))
				var j:=points.size()
				if i and k:ix.append_array([j-slices-2,j-1,j,j-slices-2,j,j-slices-1])
				_v(dir*profile[k].x+Y*profile[k].y,dir*vec.y-Y*vec.x,Vector2(float(i)/slices,float(k)/profile.size()),2 if key=="Cake" else 0)
		if key in ["Ball","Remnant"]:
			for k in 9:
				if not held and k in [0,4,5,8]: continue
				var length:=PackedVector3Array()
				var offset:float=(k-2. if k<5 else k-6.5)*.023
				for j in turns+1:
					var a:=TAU*j/turns
					var p:=Vector3(sin(a)*.484,offset+sin(a*2.)*.038,cos(a)*.484)
					length.append(p.rotated(Z,.755) if k<5 else p.rotated(X,-.82).rotated(Z,-.35))
				_tube(length,.012,6,5 if held else 3)
	if key in ["Skein","Hank","Cake"]:
		var r:=.467 if key!="Cake" else .497
		for j in slices:
			var a:=TAU*(float(j)/slices-.5)
			var b:=a+TAU/slices
			for k in [0,1]:
				var theta:float=a if k==0 else b
				var n:=Vector3(sin(theta),0,cos(theta))
				var band:=n*r
				if key=="Hank":
					band.z*=.713
					n=Vector3(n.x,0.,n.z/.713).normalized()
				var x:float=float(j+k)/slices
				if k==0: _q(points.size())
				for h in ([1,-1] if k==1 else [-1,1]):
					_v(band+Y*(.136*h),n,Vector2(x,.5-h*.5),3)
	_fuzz(1000 if held else 132)
	# A loose, snagged loop is tucked away by the shader once rewound.
	for k in range(2):
		var tail:=PackedVector3Array()
		for j in tails+1:
			var a:=TAU*j/tails
			var v:=Vector3(sin(a)*.488,cos(a)*.489,sin(a*4.+k)*.08)
			tail.append(v.rotated(Y,.9+k*.72))
		_tube(tail,.011,4,4 if held else 3)



func _fuzz(n_fibres:int) -> void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=1542
	var triangles:=ix.size()/3
	for f in n_fibres:
		var base:=rng.randi_range(0,triangles-1)*3
		var a:=ix[base]
		var b:=ix[base+1]
		var c:=ix[base+2]
		if tags[a].x==3 or tags[a].x==6: continue
		var ratio:=rng.randf()
		var root_point:=points[a].lerp(points[b],ratio).lerp(points[c],rng.randf()*.93)
		var n:=norms[a].lerp(norms[b],ratio).normalized()
		var tangent:=n.cross(Vector3(rng.randf(),rng.randf(),rng.randf())).normalized()
		var w:=tangent.cross(n).normalized()*rng.randf_range(.00043,.00093)
		var knee:=root_point+n*rng.randf_range(.006,.019)+tangent*rng.randf_range(.001,.017)
		var end:=knee+tangent*rng.randf_range(.007,.018)+n*rng.randf_range(-.006,.011)
		var weight:=rng.randf()
		if weight<.59: end-=n*.009
		var j:=points.size()
		ix.append_array([j+2,j+1,j,j+3,j+2,j,j+4,j+2,j+3])
		_v(root_point-w,n,Vector2.ZERO,5,weight)
		_v(root_point+w,n,Vector2.DOWN,5,weight)
		_v(knee+w*.73,n,Vector2.ONE,5,weight)
		_v(knee-w*.73,n,Vector2.RIGHT,5,weight)
		_v(end,n,Vector2(1.4,.5),5,weight)







# A folded hank wound around its long axis. Twisting paired convex lobes
# keeps their inner edge from folding back over itself at the crowns.
func _hank_point(u:float,a:float,side:float) -> Vector3:
	var t:=sin(u)
	var flank:=pow(maxf(.0001,cos(u)),.751)
	var x:=.212*flank + cos(a)*.237*flank
	var z:=sin(a)*.208*flank
	return Vector3(x,t*.488,z).rotated(Y,t*4.176*smoothstep(.219,.634,absf(t))+side)

func _hank(rings:int,slices:int) -> void:
	for side in [0.,PI]:
		for k in rings+1:
			var u:=PI*(float(k)/rings-.5)*.9991
			for i in slices+1:
				var a:=TAU*i/slices
				var p:=_hank_point(u,a,side)
				var du:=_hank_point(u+.0003,a,side)-_hank_point(u-.0003,a,side)
				var da:=_hank_point(u,a+.0003,side)-_hank_point(u,a-.0003,side)
				var n:=du.cross(da).normalized()
				var j:=points.size()
				if i and k:ix.append_array([j-slices-2,j-slices-1,j,j-slices-2,j,j-1])
				_v(p,n,Vector2(float(i)/slices,float(k)/rings*8.),1)




