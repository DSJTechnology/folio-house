extends Node
## One-shot voices use the position of the contact, not a child of the player.
var bank = {}
var previous = {}
var voices = []
var score
var fire
var rain
var settings
var rng = RandomNumberGenerator.new()
var last_hit = {}
var quiet = 0.0
var album = ["tide","loft","night"]
var side = 0
var pendulum
var rolling
var fire_spots=[]
func setup(config):
	settings = config
	for k in ["step","slide","heavy","die","yarn","page","open","close","oak","latch","roll","brake"]:
		bank[k] = []
		for i in 8:
			var path = "res://foley/"+k+str(i)+".wav"
			if not ResourceLoader.exists(path): break
			bank[k].append(load(path))
	for k in ["hearth","rain","tide"]:
		var p = AudioStreamPlayer.new()
		p.stream = load("res://foley/"+k+".ogg")
		if k != "tide": p.stream.loop = true
		add_child(p)
		if k == "tide": score = p
		elif k == "rain": rain = p
		else: fire = p
		p.play()
	pendulum=AudioStreamPlayer3D.new()
	pendulum.stream=load("res://foley/pendulum.ogg")
	pendulum.stream.loop=true
	pendulum.unit_size=2.5
	pendulum.max_distance=7.8
	add_child(pendulum)
	pendulum.play()
	rolling=AudioStreamPlayer3D.new()
	add_child(rolling)
	rolling.unit_size=1.66
	rolling.max_distance=8.
	adjust(config)
func acoustics(r,hearths):
	fire_spots=hearths
	pendulum.position=Vector3(0,2.42,-8.77) if r in [1,5,7] else Vector3(0,2,9.1)
	if r in [2,3,6]:pendulum.position.y=15.
func near(pos):
	var d=12.0
	for p in fire_spots:d=minf(d,p.distance_to(pos))
	fire.volume_db=linear_to_db(maxf(.00001,settings.ambience))+1.-minf(25.,maxf(0.0,d-1.5)*2.25)
	var dr=minf(absf(pos.z+9.2),absf(pos.x+6.25))
	rain.volume_db=linear_to_db(maxf(.00001,settings.ambience))-2.0-minf(5.,.9*dr)
func wheels(at,speed):
	if speed<.05:
		if rolling.playing:rolling.stop()
		return
	if not rolling.playing:
		rolling.stream=bank.roll[rng.randi_range(0,bank.roll.size()-1)]
		rolling.play()
	rolling.position=at
	rolling.pitch_scale=clampf(.76+speed*.145,.8,1.14)
	rolling.volume_db=-4.0+linear_to_db(minf(1.,.15+.67*speed))
func adjust(config):
	settings = config
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.00001,settings.volume)))
	AudioServer.set_bus_mute(0,settings.volume<=0)
	pendulum.volume_db=linear_to_db(maxf(.00001,settings.ambience))-9
	score.volume_db = linear_to_db(maxf(.00001,settings.music)) - 7
	rain.volume_db = linear_to_db(maxf(.00001,settings.ambience)) - 3
	fire.volume_db = linear_to_db(maxf(.00001,settings.ambience)) + 1
func _process(delta):
	if score and not score.playing:
		quiet += delta
		if quiet > [75,105,122][side]:
			quiet = 0
			side = (side+1)%album.size()
			score.stream = load("res://foley/"+album[side]+".ogg")
			score.play()
func play(k:String,at=Vector3.INF,gain=0.0):
	if not bank.has(k) or bank[k].is_empty():return
	var tick = Time.get_ticks_msec()
	if tick - last_hit.get(k,-1000) < 85:return
	last_hit[k] = tick
	var size = bank[k].size()
	var ix = rng.randi_range(0,size-1)
	if ix==previous.get(k,-1):ix=(ix+1)%size
	previous[k] = ix
	var p
	if at==Vector3.INF:
		p=AudioStreamPlayer.new()
		add_child(p)
	else:
		p=AudioStreamPlayer3D.new()
		add_child(p)
		p.position=at
		p.unit_size=1.8
		p.max_distance=12
		p.max_db=1
	p.stream=bank[k][ix]
	p.pitch_scale=rng.randf_range(.98,1.02)
	p.volume_db=gain + rng.randf_range(-.8,.8)
	p.finished.connect(p.queue_free)
	p.play()
