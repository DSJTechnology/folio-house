extends RefCounted
## Folio House. Measured in metres, north is -Z. See tools/house_bake.py.

var door := Vector3(0, 1, 9.35)
var decor_runs := []
var hearths: Array[Vector3] = []
var bays := []
var _body: StaticBody3D
var _room := 0

## Top walkable surface. Call with x,z when looking for the highest floor.
## Optional y distinguishes objects underneath bridges from objects above them.
func ground_height(x:float,z:float,y:float=10.) -> float:
	if _room not in [0,1,5,7]:return 0.
	if x>=3.55 and x<=5.30 and z>=-1.4 and z<=4.2 and _room!=1:
		return (4.2-z)*3.2/5.6
	if x>=3.55 and x<=5.30 and z>=-1.6 and z<=4.0 and _room==1:
		return (z+1.6)*3.2/5.6
	if y<2.91:return 0.
	if _room==1:
		return 3.2 if x<=-4.16 or z>=4.71 or (x>=3.55 and z>=4.0) else 0.
	if x<=-4.28 or (x>=3.55 and z<=-1.4) or (x>=5.3 and z<=4.2) or (x>=4.28 and z>=4.2):
		return 3.2
	if (_room!=5 and z>=7.42) or (_room in [5,7] and z<=-7.42):return 3.2
	return 0.

func build(parent: Node3D, room_index: int):
	var r := room_index
	_room = r
	_body = StaticBody3D.new()
	_body.name = "Interior"
	parent.add_child(_body)
	for i in range(8):
		bays.append([Vector3(-6.25, 0, 3.25 - 1.3 * i), PI/2])
	if r not in [2,3]:
		for i in range(4):
			bays.append([Vector3(6.25, 0, -6.65 + 1.3 * i), -PI/2])
	if r in [0,1,5,7]:
		for i in range(4):
			bays.append([Vector3(-6.25, 3.2, .65 - 1.3 * i), PI/2])
	# Interior envelope
	_solid(Vector3(0,-.1,0), Vector3(13.1,.2,19.1))
	for s in [-1,1]:
		if r==3 and s==1:
			_solid(Vector3(6.6,4,-6.81),Vector3(.2,8,5.38))
			_solid(Vector3(6.6,4,6.39),Vector3(.2,8,6.22))
		elif r==5 and s==-1:
			_solid(Vector3(-6.6,1.6,0),Vector3(.2,3.2,19.1))
			_solid(Vector3(-6.6,5.6,-2.54),Vector3(.2,4.8,13.92))
			_solid(Vector3(-6.6,5.6,8.865),Vector3(.2,4.8,1.27))
		else:
			_solid(Vector3(6.6*s,4,0), Vector3(.2,8,19.1))
		if r in [4,6] and s==-1:
			var width := 2.35 if r==4 else 2.55
			for sign_x in [-1,1]:
				_solid(Vector3(sign_x*(width+6.5)*.5,4,-9.6),Vector3(6.5-width,8,.2))
		else:
			_solid(Vector3(0,4,9.6*s), Vector3(13.1,8,.2))
	var fixture := "res://house/hall%d.res" % r
	if ResourceLoader.exists(fixture):
		var interior = load(fixture).instantiate()
		_body.add_child(interior)
		decor_runs = interior.get_meta("runs", [])
		for source in interior.get_meta("fires", []):
			var hearth := preload("res://house/hearth.gd").new()
			hearth.position = Vector3(source[0],source[1],source[2])
			hearth.rotation.y = source[3]
			interior.add_child(hearth)
			hearths.append(hearth.position)
		for light in interior.get_meta("lights", []):
			var bulb := OmniLight3D.new()
			bulb.position = Vector3(light[0][0], light[0][1], light[0][2])
			bulb.light_color = Color(light[1])
			bulb.light_energy = light[2] * .62
			bulb.omni_range = light[3]
			bulb.omni_attenuation = 1.3
			bulb.light_volumetric_fog_energy = .27
			bulb.light_size = .12
			bulb.light_specular = .52
			interior.add_child(bulb)
	else:
		push_error("Missing architecture resource " + fixture)
	_lights(parent, r)
	var dressing=preload("res://house/dressing.gd").new()
	parent.add_child(dressing)
	dressing.build(self, r)
	_dust(parent)

func _dust(parent:Node3D):
	# Slowly settling flecks in the two most direct shafts.
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.billboard_keep_scale = true
	material.vertex_color_use_as_albedo = true
	var soft_edge := Gradient.new()
	soft_edge.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	var fleck := GradientTexture2D.new()
	fleck.width=32
	fleck.height=32
	fleck.fill = GradientTexture2D.FILL_RADIAL
	fleck.fill_from = Vector2(.5,.5)
	fleck.fill_to = Vector2(.5,1.)
	fleck.gradient = soft_edge
	material.albedo_texture = fleck
	material.proximity_fade_enabled = true
	material.proximity_fade_distance = .035
	var particles := ParticleProcessMaterial.new()
	particles.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	particles.emission_box_extents = Vector3(1.45,2.14,1.79)
	particles.direction = Vector3(-.2,-.9,.3)
	particles.spread = 85.
	particles.initial_velocity_min = .024
	particles.initial_velocity_max = .077
	particles.gravity = Vector3(0,-.009,0)
	particles.scale_min = .26
	particles.scale_max = 1.
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.,.25,.52,.78,1.])
	grad.colors = PackedColorArray([Color(1,1,1,0),Color(1,.84,.59,.35),Color(1,.94,.73,.72),Color(1,.91,.69,.27),Color(1,1,1,0)])
	var curve := GradientTexture1D.new()
	curve.gradient = grad
	particles.color_ramp = curve
	var mote := QuadMesh.new()
	mote.size = Vector2(.008,.007)
	mote.material = material
	for spot in [Vector3(-1.62,2.1,-.12),Vector3(1.27,2.29,-6.94),Vector3(-2.2,1.55,4.8)]:
		var dust := GPUParticles3D.new()
		dust.amount = 315
		dust.lifetime = 7.4
		dust.preprocess = 4.4
		dust.draw_pass_1 = mote
		dust.position = spot
		dust.process_material = particles
		dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dust.visibility_aabb = AABB(Vector3(-3,-3,-3),Vector3(6,6,6))
		parent.add_child(dust)

func _solid(p:Vector3, size:Vector3):
	var child := CollisionShape3D.new()
	child.shape = BoxShape3D.new()
	child.shape.size = size
	child.position = p
	_body.add_child(child)

func _lights(parent:Node3D, _r:int):
	var lighting := WorldEnvironment.new()
	lighting.name = "WorldEnvironment"
	var env := Environment.new()
	lighting.environment = env
	parent.add_child(lighting)
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("fcf0d8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d8e1eb")
	env.ambient_light_energy = .31
	env.adjustment_enabled = true
	env.adjustment_saturation = .86
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .84
	env.tonemap_white = 4.5
	env.ssao_enabled = true
	env.ssao_radius = .52
	env.ssao_intensity = 2.65
	env.ssao_power = 1.65
	env.ssao_detail = .88
	env.glow_enabled = true
	env.glow_intensity = .36
	env.glow_strength = .83
	env.glow_bloom = .05
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = .008
	env.volumetric_fog_albedo = Color("e4c3a0")
	env.volumetric_fog_length = 28.
	env.volumetric_fog_anisotropy = .32 if _r==0 else .48
	env.volumetric_fog_ambient_inject = .22
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("ffe5bc")
	sun.rotation_degrees = [Vector3(-16,165,0),Vector3(-26,-149,0),Vector3(-32,-128,0),Vector3(-13,-171,0),Vector3(-19,-155,0),Vector3(-27,-153,0),Vector3(-25,-149,0),Vector3(-31,-171,0)][_r]
	sun.light_energy = [4.5,3.2,3.1,1.8,2.5,1.28,1.42,5.3][_r]
	if _r==5:
		env.ambient_light_color = Color("a5bde8")
		env.ambient_light_energy = .45
		sun.light_color = Color("9dbafd")
	if _r==6:
		env.ambient_light_energy = .42
	if _r==2:
		env.ambient_light_energy = .53
	sun.light_angular_distance = .0
	sun.light_volumetric_fog_energy = .68 if _r==0 else 2.6
	sun.light_specular = .287 if _r==0 else .55
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 27
	sun.shadow_bias = .041
	sun.shadow_normal_bias = .96
	sun.shadow_blur = 2.3
	parent.add_child(sun)
