extends Node3D
## Measured in metres, +Z is the presentation side. The caller owns physics.
## The case lid pivots at its brass knuckle. Set its X angle to 0 to close it.

const OPEN_ANGLE := -1.85
const HINGE := Vector3(0,.062,-.088)
var lid:MeshInstance3D
var _built := false

func build(basket:bool=true):
	if _built:return
	_built=true
	if basket:
		_piece("Willow",preload("res://baskets/willow.res"))
	else:
		_piece("Case",preload("res://baskets/casket.res"))
		lid=_piece("Lid",preload("res://baskets/lid.res"))
		lid.position=HINGE
		lid.rotation.x=OPEN_ANGLE

func _piece(label:String,mesh:ArrayMesh) -> MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.name=label
	part.mesh=mesh
	part.lod_bias=.5
	add_child(part)
	return part
