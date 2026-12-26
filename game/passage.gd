extends Node3D
## The Link Gallery. The caller owns the world environment and directional light.
## Coordinates here are local to the corridor so it can be placed independently.
const Deeds = preload("res://deeds.gd")
const Stock = preload("res://stock.gd")
const GALLERY = preload("res://passage/cloister.res")
const CENTRES = [5.1, 1.7, -1.7, -5.1]
const GOLD = Color("ffdea1")
const IVORY = Color("fff3d4")
const MINT = Color("a9e8be")
const ROSE = Color("ffb29a")
var face: SystemFont
var italic: SystemFont
var small: SystemFont

func _typeface(names: PackedStringArray, weight: int, slant := false) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = names
	f.font_weight = weight
	f.font_italic = slant
	f.generate_mipmaps = true
	return f

func _lettering(parent: Node3D, p: Vector3, wording: String, size: float, width: float, color: Color, font: SystemFont, angle := 0.0):
	var sign := Label3D.new()
	sign.font = font
	sign.font_size = 96
	var advance := font.get_string_size(wording, HORIZONTAL_ALIGNMENT_LEFT, -1, sign.font_size).x
	sign.pixel_size = minf(size / sign.font_size, width / maxf(advance, 1.0))
	sign.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	sign.modulate = color
	sign.outline_size = 0
	sign.double_sided = false
	sign.position = p
	sign.rotation.y = angle
	sign.text = wording
	sign.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(sign)

func build(unlocked: int, counts: Array):
	var interior: StaticBody3D = GALLERY.instantiate()
	add_child(interior)
	for item in interior.get_meta("lights", []):
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(item[0][0], item[0][1], item[0][2])
		lamp.light_color = Color(item[1])
		lamp.light_energy = item[2] * .62
		lamp.omni_range = item[3]
		lamp.omni_attenuation = 1.3
		lamp.light_volumetric_fog_energy = .27
		lamp.light_size = .12
		lamp.light_specular = .52
		interior.add_child(lamp)
	face = _typeface(["Georgia", "Cambria", "Times New Roman"], 400)
	italic = _typeface(["Georgia", "Cambria", "Times New Roman"], 400, true)
	small = _typeface(["Segoe UI", "Arial"], 650)
	var directory := Node3D.new()
	directory.name = "Directory"
	directory.position = Vector3(0,0,7.2)
	directory.rotation.y = PI
	add_child(directory)
	_lettering(directory, Vector3(0,2.34,.159), "The Link Gallery", .195, 2.15, IVORY, face)
	for s in [-1,1]:
		_lettering(directory, Vector3(s*.814,2.041,.159), "E A S T   W I N G" if s==-1 else "W E S T   W I N G", .065, 1.2, GOLD, small)
	var filed := 0
	var total := 0
	for i in range(8):
		var n := int(counts[i]) if i<counts.size() else 0
		var capacity := int(Stock.total(i))
		filed += n
		total += capacity
		_wing(i, i<=unlocked, n, capacity, directory)
	_lettering(directory, Vector3(0,1.033,.159), "Folio House      ·      %d of %d objects filed" % [filed,total], .075, 2.29, GOLD, italic)

func _wing(i: int, opened: bool, done: int, capacity: int, directory: Node3D):
	var side := -1 if i<4 else 1
	var wing := StaticBody3D.new()
	wing.name = "Door%d" % (i+1)
	wing.position = Vector3(side*3.2,0,CENTRES[i%4])
	wing.rotation.y = -side*PI*.5
	wing.collision_layer = 1
	wing.set_meta("tag","passage")
	wing.set_meta("wing",i)
	add_child(wing)
	var solid := CollisionShape3D.new()
	solid.position = Vector3(0,1.304,.121)
	solid.shape = BoxShape3D.new()
	solid.shape.size = Vector3(2.078,2.608,.25)
	wing.add_child(solid)
	var number := "%02d" % (i+1)
	var title: String = Deeds.NAMES[i]
	var state := "RESTORED" if done==capacity else ("OPEN" if opened else "LOCKED")
	var ink := GOLD if done==capacity else (MINT if opened else ROSE)
	# Enamel lintel, projecting brass roundel, and the keeper's filing card.
	_lettering(wing, Vector3(0,2.433,.284), title, .164, 1.706, IVORY, face)
	for s in [-1,1]:
		_lettering(wing, Vector3(s*.051,3.161,.753), str(i+1), .291, .292, IVORY if opened else GOLD, face, s*PI*.5)
	_lettering(wing, Vector3(.427,1.917,.222), "R O O M    "+number, .034, .433, GOLD, small)
	_lettering(wing, Vector3(.427,1.82,.222), title, .065, .449, IVORY, face)
	_lettering(wing, Vector3(.427,1.715,.222), "%d of %d filed" % [done,capacity], .041, .438, GOLD, italic)
	_lettering(wing, Vector3(.427,1.58,.222), state, .052, .441, ink, small)
	# Viewed from inside the south end, east is on the reader's left.
	var y := 1.226+(3-i%4)*.217
	_lettering(directory, Vector3(-side*.217,y+.006,.176), str(i+1), .083, .104, GOLD, face)
	_lettering(directory, Vector3(-side*.711,y,.159), title, .081, .811, IVORY, face)
	_lettering(directory, Vector3(-side*1.311,y,.159), state, .051, .302, ink, small)

