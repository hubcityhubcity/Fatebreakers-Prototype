# Run in an isolated XDG_DATA_HOME, once per phase in the order below.
extends SceneTree
func _initialize():
	call_deferred("check")

func check():
	var mode = OS.get_cmdline_user_args()[0]
	assert(OS.get_environment("FB_RECOVERY_TEST")=="isolated")
	if mode=="launch":
		check_launch()
		return
	var g = load("res://race.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var state = "user://expected.bin"
	if mode=="start":
		assert(not g.running and g.finishes==0)
		g.tap_action()
		for i in 150: g.advance(1./60)
		g.lock_start()
		assert(g.launch_level()==1)
		for i in 180: g.advance(1./60)
		g.lock_start()
		assert(g.launch_level()==2)
		for i in 12: g.advance(1./60)
	elif mode=="done":
		assert(not g.running and g.finishes==2 and g.awakened)
		assert(not g.memory_frames.is_empty() and not g.frames.is_empty())
		assert(g.drive_clip.size()==391 and g.drive_clip.front()[3]==140)
		assert(g.drive_clip[90][0][0]>=140 and g.drive_clip.back()[0][0]<275)
		assert(g.drive_clip.back()[5]==Vector2.ZERO)
		assert(g.drive_clip[89][0][0]<140 and g.drive_clip[90][5]==Vector2(0,5))
		assert(g.drive_clip.slice(0,90).all(func(f):return f[5]==Vector2.ZERO))
		print("PASS: 90 pre-boost samples across checkpoint recovery")
		var saved = g.drive_clip.duplicate(true)
		g.tap_action()
		while g.running: g.advance(1./60)
		assert(g.drive_clip==saved and g.load_clip("drive")==saved)
		print("PASS: separate early Overdrive survives restart and unboosted race")
		# Isolated test save only. A 0.35 recording begins at activation.
		var legacy = saved.slice(90)
		assert(g.save_clip("drive",legacy) and g.load_clip("drive")==legacy)
		var long_lead = saved.duplicate(true)
		long_lead.push_front(saved.front())
		assert(g.save_clip("drive",long_lead) and g.load_clip("drive").is_empty())
		assert(g.save_clip("drive",saved.slice(0,90)) and g.load_clip("drive").is_empty())
		assert(g.save_clip("drive",saved))
		print("PASS: legacy drive loads, excess lead and missing activation rejected")
		print("PASS: no duplicate finish and both clips readable")
		quit()
		return
	else:
		assert(g.running and g.pause_screen.visible and "RESTORED" in g.pause_status.text)
		var file = FileAccess.open(state,FileAccess.READ)
		var expected = file.get_var(false)
		var actual = snapshot(g)
		for i in actual.size(): assert(actual[i]==expected[i],"Mismatch at index %d" % i)
		file.close()
		g.resume_trial()
		assert(not FileAccess.file_exists(g.CHECKPOINT))
		match mode:
			"reveal":
				assert(g.start_ticks==258 and g.launch_level()==2)
				while g.running and g.reveal<=0: g.advance(1./60)
				assert(g.surge)
				for i in 40: g.advance(1./60)
			"boost":
				assert(g.surge and g.reveal>0)
				while g.running: g.advance(1./60)
				assert(g.finishes==1 and g.points()==1 and not g.memory_frames.is_empty())
				g.open_selector()
				g.choose_trial(1)
				g.tap_action()
				while g.dist[0]<140: g.advance(1./60)
				g.press()
				for i in 61: g.advance(1./60)
			"finish":
				assert(g.used and g.boost>0 and g.storm and not g.surge)
				g.press()
				while g.running: g.advance(1./60)
				assert(g.finishes==2 and g.points()==2 and not g.surge)
				assert(is_equal_approx(g.player_time,62.8758333333))
				print("PASS: exact Headwind finish, no duplicate surge")
				quit()
				return
	g.pause_trial()
	assert(FileAccess.file_exists(g.CHECKPOINT))
	var out = FileAccess.open(state,FileAccess.WRITE)
	out.store_var(snapshot(g))
	out.close()
	print("PASS: ",mode)
	quit()

func snapshot(g):
	return [g.camera.global_transform,g.fighters[0].torso.global_transform,g.launch_fx.visible,g.attempts,g.locks,g.dist,g.race_time,g.start_ticks,g.boost,g.reveal,g.surge,g.results,g.drive_pending,g.frames,g.splits.times,g.splits.activation,g.profile_code()]

func check_launch():
	var probe = load("res://race.tscn").instantiate()
	root.add_child(probe)
	probe.set_physics_process(false)
	probe.tap_action()
	for slot in 3:
		var radius = [14,6,2][slot]
		for tick in 180:
			probe.attempts = 0
			probe.locks = 0
			probe.start_ticks = 540-slot*180-tick
			probe.show_launch()
			var expected = absi(tick-90)<=radius
			assert(is_equal_approx(probe.zone.size.x,600.*(radius+.5)*[1.,1.5,2.][slot]/90.))
			assert(is_equal_approx(probe.zone.position.x+probe.zone.size.x*.5,300.))
			assert((probe.lock_button.text=="TAP NOW")==expected)
			assert(not probe.lock_button.disabled)
			var center = probe.needle.position.x+5.
			assert((absf(center-300.)<probe.zone.size.x*.5)==expected)
			if tick==91: assert(is_equal_approx(center-300.,600./180.*[1.,1.5,2.][slot]))
			probe.lock_start()
			assert(probe.launch_level()==int(expected))
		print("PASS: all 180 target ticks for sweep ",slot+1)
	for mistime in [507,513]:
		probe.attempts=0
		probe.locks=0
		for tick in [150,330,mistime]:
			probe.start_ticks=600-tick
			probe.lock_start()
		assert(probe.launch_level()==1 and probe.attempts==7)
		probe.lock_start()
		assert(probe.launch_level()==1)
	print("PASS: early and late loss costs one lock, duplicate taps ignored")
	probe.free()
	for level in 4:
		var g = load("res://race.tscn").instantiate()
		root.add_child(g)
		g.set_physics_process(false)
		g.tap_action()
		for i in 600:
			if i in [136,336,512] and g.launch_level()<level: g.lock_start()
			g.advance(1./60)
			var f = g.fighters[0]
			if i>=60:
				for side in 2:
					var sole = f.limbs[side][4].to_global(Vector3(0,-.07,0))
					assert(absf(sole.y)<.001 and absf(sole.z+(2*side-1)*.26)<.001)
			var uv = g.camera.unproject_position(f.position)/root.get_visible_rect().size
			assert(uv.y>.36 and uv.y<.63 and uv.x>.25 and uv.x<.75)
			assert(g.launch_fx.visible==(g.launch_level()>0))
			assert(g.grid_lights.visible==(g.launch_level()>0))
			if g.grid_lights.visible: assert(g.grid_lights.multimesh.visible_instance_count==g.launch_level()*2)
			if g.launch_fx.visible: assert(g.launch_fx.multimesh.visible_instance_count==g.launch_level()*12)
			if i==350:
				var view = g.camera.global_transform
				var body = f.torso.global_transform
				g.pause_trial()
				g.advance(1./60)
				assert(view==g.camera.global_transform and body==f.torso.global_transform)
				g.resume_trial()
		print("PASS: planted charge, camera, pause and lock effects ",level)
		assert(g.launch_level()==level and g.race_time==0. and not g.used)
		for i in 120: g.advance(1./60)
		assert(not g.grid_lights.visible and not g.launch_fx.visible and g.camera.fov==75.)
		var distance = g.dist[0]
		assert(is_equal_approx(distance,12.*(1.+level*.12)))
		g.advance(1./60)
		assert(is_equal_approx(g.dist[0]-distance,.1))
		g.tap_action()
		assert(g.used and g.boost==5.)
		print("PASS: level ",level," distance ",distance," expiration and independent Overdrive")
		g.free()
	quit()
