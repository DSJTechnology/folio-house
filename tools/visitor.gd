extends SceneTree
var g
var out:String
func _initialize():
	call_deferred("boot")
func boot():
	var args=OS.get_cmdline_user_args()
	out=args[0]+"/"+args[1]+"/"
	DirAccess.make_dir_recursive_absolute(out)
	g=load("res://main.tscn").instantiate()
	g.review=true
	g.review_intro=true
	g.run_id=args[1]
	root.add_child(g)
	call_deferred("go")

func go():
	await create_timer(1.5).timeout
	await snap("00-start")
	var idle = 0
	while idle < 4500:
		await create_timer(0.12).timeout
		idle+=1
		if not FileAccess.file_exists(out+"request.txt"):
			continue
		idle=0
		var instructions = FileAccess.get_file_as_string(out+"request.txt").strip_edges()
		DirAccess.remove_absolute(out+"request.txt")
		for s in instructions.split(";",false):
			var fields=s.strip_edges().split(" ",false)
			if not fields.size():continue
			match fields[0]:
				"quit":
					quit()
					return
				"wait": await create_timer(float(fields[1])).timeout
				"snap": await snap(fields[1])
				"look":
					var delta=Vector2(float(fields[1]), float(fields[2]))
					var n = int(fields[3]) if fields.size()>3 else 5
					for i in n:
						var motion = InputEventMouseMotion.new()
						motion.relative=delta/n
						motion.screen_relative=delta/n
						Input.parse_input_event(motion)
						await process_frame
				"click":
					for press in [true,false]:
						var b=InputEventMouseButton.new()
						b.position=Vector2(float(fields[1]),float(fields[2]))
						b.button_index=MOUSE_BUTTON_LEFT
						b.pressed=press
						Input.parse_input_event(b)
						await process_frame
				_:
					for press in [true,false]:
						for k in fields[0].split("+"):
							var e=InputEventKey.new()
							e.keycode=OS.find_keycode_from_string(k)
							e.physical_keycode=e.keycode
							e.pressed=press
							Input.parse_input_event(e)
						await create_timer(float(fields[1]) if fields.size()>1 and press else 0.08).timeout
		FileAccess.open(out+"done.txt",FileAccess.WRITE).store_string(instructions)
	quit()
func snap(title):
	await create_timer(0.14).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+title.validate_filename().replace(".","_").left(55)+".png")
