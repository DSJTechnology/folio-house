extends Node3D

var glow := OmniLight3D.new()
var phase := 0.

func _ready():
	for j in range(2):
		var sheet := MeshInstance3D.new()
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://house/fire.gdshader")
		mat.set_shader_parameter("offset", j*4.7)
		var mesh := QuadMesh.new()
		mesh.size = Vector2(1.02-.13*j,.61-.08*j)
		mesh.material = mat
		sheet.mesh = mesh
		sheet.position = Vector3(0,.305-.04*j,.07*j)
		sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sheet)
	glow.light_color = Color("ff9d4c")
	glow.omni_range = 4.1
	glow.omni_attenuation = 1.52
	glow.position = Vector3(0,.28,.236)
	glow.light_specular = .54
	add_child(glow)

func _process(seconds):
	phase += seconds
	glow.light_energy = 2.86 + sin(phase*2.4)*.31 + sin(phase*11.33)*.25 + cos(phase*5.21)*.19

