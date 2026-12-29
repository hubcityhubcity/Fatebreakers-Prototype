# Run in an isolated XDG_DATA_HOME, once per phase in the order below.
extends SceneTree
func _initialize():
	call_deferred("check")

func check():
	var mode = OS.get_cmdline_user_args()[0]
	assert(OS.get_environment("FB_RECOVERY_TEST")=="isolated")
	var g = load("res://race.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var state = "user://expected.bin"
	if mode=="start":
		assert(not g.running and g.finishes==0)
		g.tap_action()
		for i in 41: g.advance(1./60)
	elif mode=="done":
		assert(not g.running and g.finishes==2 and g.awakened)
		assert(not g.memory_frames.is_empty() and not g.frames.is_empty())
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
				assert(g.start_ticks==139)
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
	return [g.dist,g.race_time,g.start_ticks,g.boost,g.reveal,g.surge,g.results,g.frames,g.splits.times,g.splits.activation,g.profile_code()]
