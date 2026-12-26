extends Node3D
## Wall art, joinery, window treatments and horticulture.
## Render-only fittings. All per-room detail is baked into one mesh.
func build(_house,idx:int):
	var path:="res://house/dressing_kit%d.res"%idx
	if not ResourceLoader.exists(path):return
	var fittings:=MeshInstance3D.new()
	fittings.name="Fittings"
	fittings.mesh=load(path)
	fittings.lod_bias=.56
	add_child(fittings)

