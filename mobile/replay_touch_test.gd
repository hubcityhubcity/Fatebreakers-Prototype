# Run with a fresh XDG_DATA_HOME and FB_RECOVERY_TEST=isolated using godot --headless --script replay_touch_test.gd
extends SceneTree

func _initialize():
	call_deferred("check")

func tap(pos):
	for down in [true,false]:
		var event = InputEventScreenTouch.new()
		event.position = pos
		event.pressed = down
		Input.parse_input_event(event)
		await process_frame

func check():
	assert(OS.get_environment("FB_RECOVERY_TEST")=="isolated")
	Input.emulate_mouse_from_touch = true
	var game = load("res://race.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	check_builds(game)
	game.awakened = true
	game.memory_frames = []
	for width in [1280,1560,1600]:
		root.size = Vector2i(width,720)
		var original = game.profile_code()
		var clips = game.frames.duplicate(true)
		await tap(game.course.get_global_rect().get_center())
		await tap(game.practice_button.get_global_rect().get_center())
		await process_frame
		assert(game.drill.visible and game.drill_ticks==600 and game.drill_tap.disabled)
		assert(game.drill_exit.get_global_rect().position.y>=0 and game.graphics_button.get_global_rect().end.x<=width)
		for n in (10 if width==1560 else 2):
			for tick in 600:
				if tick in [150,330,510] and n!=1 or n==1 and tick in [150,300,510]:
					await tap(game.drill_tap.get_global_rect().get_center())
					assert(game.drill_tap.disabled)
					if tick==300: assert(game.drill_locks==0 and "early" in game.drill_rows[1].text)
				game.advance(1./60)
			assert(game.drill_ticks==0 and game.drill_count==n+1)
			assert(game.drill_perfect==n+1-int(n>=1))
			assert(game.drill_locks==(4 if n==1 else 7))
			await tap(game.drill_next.get_global_rect().get_center())
		if width==1560: assert(game.drill_count==0 and game.drill_hits==[0,0,0])
		for tick in 600:
			if tick==525: await tap(game.drill_tap.get_global_rect().get_center())
			game.advance(1./60)
		assert("Skipped" in game.drill_rows[0].text and "late" in game.drill_rows[2].text)
		if width==1280: await tap(game.drill_exit.get_global_rect().get_center())
		else: game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		assert(not game.drill.visible and game.selector.visible and game.profile_code()==original and game.frames==clips and not game.running)
		print("PASS: practice touch, ten-second duration, loss, recovery, exit and isolation at ",width)
		await tap(game.customize.get_global_rect().get_center())
		await process_frame
		assert(game.wardrobe.visible and game.portrait_cam.current)
		var previous = game.appearance
		for n in 5:
			await tap(game.texture_button.get_global_rect().get_center())
			assert(game.draft==previous+((n+1)%5)*game.FighterRig.TEXTURE_STEP)
			assert(game.texture_button.get_global_rect().end.x<=width and game.profile_code()==original)
		print("PASS: hair texture cycle and profile isolation at ",width)
		await tap(game.face_toggle.get_global_rect().get_center())
		await process_frame
		assert(game.editing_face and not game.palette.visible and game.save_look.get_global_rect().end.y<=720)
		for i in 5:
			for j in 3:
				await tap(game.detail_buttons[i].get_global_rect().get_center())
				assert(game.draft==previous+((j+1)%3)*69984*game.FighterRig.DIGITS[i])
		await tap(game.detail_buttons[1].get_global_rect().get_center())
		await tap(game.detail_buttons[5].get_global_rect().get_center())
		assert(game.draft==previous and game.profile_code()==original)
		await tap(game.face_toggle.get_global_rect().get_center())
		await process_frame
		print("PASS: independent face details, reset and layout at ",width)
		assert(game.palette.visible and game.swatches.size()==18)
		assert(game.palette.get_global_rect().position.x>=0 and game.palette.get_global_rect().end.y<=720)
		for i in 18:
			await tap(game.swatches[i].get_global_rect().get_center())
			assert(game.FighterRig.tone_index(game.draft)==game.SHADE_ORDER[i])
			assert(game.swatches[i].text=="✓" and game.profile_code()==original)
		await tap(game.swatches[game.SHADE_ORDER.find(game.FighterRig.tone_index(previous))].get_global_rect().get_center())
		assert(game.draft==previous)
		print("PASS: direct palette and profile isolation at ",width)
		var model_offset = 5832 if previous<5832 else 0
		for b in game.look_buttons:
			assert(b.get_global_rect().end.x<=width)
			await tap(b.get_global_rect().get_center())
		assert(game.draft==(previous+259)%648+((previous/648+1)%3)*648+((previous/1944+1)%3)*1944+model_offset and game.angle_index==1)
		assert(game.model.lane_phase==0. and game.profile_code()==original)
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		assert(not game.wardrobe.visible and game.appearance==previous and game.camera.current)
		await process_frame
		await tap(game.customize.get_global_rect().get_center())
		await process_frame
		for index in [0,1,2,4,5,6,7]: await tap(game.look_buttons[index].get_global_rect().get_center())
		if width==1600:
			for n in 4: await tap(game.texture_button.get_global_rect().get_center())
			await tap(game.face_toggle.get_global_rect().get_center())
			await process_frame
			for i in 5: await tap(game.detail_buttons[i].get_global_rect().get_center())
			await tap(game.face_toggle.get_global_rect().get_center())
			await process_frame
			await tap(game.look_buttons[3].get_global_rect().get_center())
			await tap(game.look_buttons[2].get_global_rect().get_center())
			await tap(game.swatches[game.SHADE_ORDER.find(15)].get_global_rect().get_center())
			for i in 6: await tap(game.look_buttons[1].get_global_rect().get_center())
		if width==1600: await tap(game.look_buttons[4].get_global_rect().get_center())
		if width==1600: await tap(game.look_buttons[5].get_global_rect().get_center())
		if width==1600: await tap(game.look_buttons[6].get_global_rect().get_center())
		var expected = (4*game.FighterRig.TEXTURE_STEP+121*69984+58320 if width==1600 else 0)+(previous+(475 if width==1600 else 259))%648+(2 if width==1560 else 1)*(648+1944)+model_offset
		assert(game.model.female==(model_offset>0))
		assert(game.save_look.get_global_rect().end.y<=720 and game.model.physique==(expected/648)%3 and game.model.stature==(expected/1944)%3)
		assert(game.model.run_style==(game.draft/216)%3 and game.show_stride)
		var pose_before = game.model.limbs[0][2].rotation
		game.preview_stride(.08)
		assert(game.model.limbs[0][2].rotation!=pose_before)
		await tap(game.save_look.get_global_rect().get_center())
		assert(game.appearance==expected and game.read_training() and game.appearance==expected)
		assert(game.ribbons.all(func(r): return r.get_parent()==game.fighters[0].scarf))
		assert(game.fighters[0].lane_phase==0. and game.profile_code()==original)
		print("PASS: appearance preview, Back, save and stat isolation at ",width)
		await tap(game.graphics_button.get_global_rect().get_center())
		assert(game.measuring and game.diagnostics.visible)
		game.set_process(false)
		game.sample_start = -1
		game.sample_count = 0
		game.stalls = 0
		game.worst_ms = 0.
		game.measure_frame(0)
		for n in range(1,726):
			game.measure_frame(n*20000)
			if n==540: assert(game.cinematic.visible and game.fighters[0].mantle.visible)
		assert(game.report_ready and "50.0 FPS" in game.diagnostics.text and game.stalls==0)
		await process_frame
		assert(game.diagnostics.get_global_rect().end.x<=width)
		await tap(game.replay.get_global_rect().get_center())
		assert(not game.measuring and game.cursor<0 and game.action.visible)
		assert(game.profile_code()==original and game.frames==clips)
		game.set_process(true)
		print("PASS: graphics preview, synthetic frame timing and exit at ",width)
		game.toggle_replay(true)
		await process_frame
		await process_frame
		var edge = 0.
		for button in [game.replay,game.clean_button]+game.transport.get_children():
			var rect = button.get_global_rect()
			assert(rect.position.x>edge and rect.end.x<=width-55 and rect.size.y>=90)
			edge = rect.end.x
		var exit_pos = game.replay.get_global_rect().get_center()
		await tap(game.clean_button.get_global_rect().get_center())
		assert(game.clean_view.visible and not game.replay.visible)
		for tick in 155: game.advance(.016)
		assert(game.cursor==6 and game.cinematic.visible)
		await tap(exit_pos)
		assert(game.frozen and game.cursor==6 and game.replay.visible)
		await tap(game.pause_button.get_global_rect().get_center())
		assert(not game.frozen)
		await tap(exit_pos)
		assert(game.cursor==-1 and not game.clean_view.visible)
		print("PASS: clean preview loop and touch return at ",width)
		assert(not game.landing_button.visible)
		for tick in 141:
			var d = minf(400.,380.+tick/6.)
			game.frames.append([[d,d,d,d,d,d],0.,"TEST",0])
		var saved = game.frames.duplicate(true)
		game.toggle_replay()
		await process_frame
		assert(game.landing_button.visible)
		var play = game.landing_button.get_global_rect().get_center()
		await tap(play)
		assert(game.landing_mode and not game.landing_button.visible)
		for tick in 301:
			assert(game.cursor-1+game.landing_tail==tick)
			var eye = game.camera.position
			assert(eye.y-game.point(400.).y-.35*(game.point(400.).z-eye.z)>.75)
			for fighter in game.fighters:
				assert(fighter.position.is_finite())
			for y in [-.9,1.25]:
				assert(game.camera.is_position_in_frustum(game.fighters[0].position+Vector3.UP*y))
			game.advance(1./60)
		assert(game.frozen and not game.landing_mode and game.landing_tail==0)
		await tap(play)
		await tap(exit_pos)
		assert(game.frozen and game.replay.visible and game.frames==saved)
		game.toggle_replay()
		game.frames.clear()
		assert(game.profile_code()==original)
		print("PASS: landing framing, recovery extension and return at ",width)
		game.finishes = 39
		await tap(game.course.get_global_rect().get_center())
		await process_frame
		assert(game.selector.visible and game.cards[3].disabled)
		assert("Finish 1 more race" in game.cards[3].text)
		await tap(game.cards[3].get_global_rect().get_center())
		assert(game.selector.visible and not game.tide)
		await tap(game.dismiss.get_global_rect().get_center())
		assert(not game.selector.visible)
		game.finishes = 40
		game.splits.best["240"] = [13.,13.,13.,13.]
		var before = game.profile_code()
		for i in [3,1,2,0]:
			await tap(game.course.get_global_rect().get_center())
			await process_frame
			assert(game.selector.visible and "1.000 s to gold" in game.cards[3].text)
			var card = game.cards[i]
			var rect = card.get_global_rect()
			assert(rect.position.x>=40 and rect.end.x<=width-40)
			assert(rect.end.y<=game.dismiss.global_position.y and game.dismiss.get_global_rect().end.y<=700)
			await tap(rect.get_center())
			assert(not game.selector.visible and game.selected_trial()==i)
		assert(game.profile_code()==before)
		print("PASS: locked tap, cancel, gold gap and direct course selection at ",width)
		await tap(game.action.get_global_rect().get_center())
		await tap(game.action.get_global_rect().get_center())
		assert(game.start_ticks==600 and not game.used and game.action.disabled)
		assert(not quit_on_go_back)
		await tap(game.suspend_button.get_global_rect().get_center())
		assert(game.pause_screen.visible)
		await tap(game.action.get_global_rect().get_center())
		for i in 120: game.advance(1./60)
		assert(game.start_ticks==600 and not game.used)
		await tap(game.resume_button.get_global_rect().get_center())
		assert(not game.pause_screen.visible and game.action.disabled)
		assert(game.rail.visible and game.lock_button.visible and not game.action.visible)
		assert(not game.rail.get_global_rect().intersects(game.lock_button.get_global_rect()))
		for tick in 599:
			if tick in [90 if width==1280 else 150,323 if width==1560 else 330,510]:
				var target = game.lock_button.get_global_rect().get_center()
				await tap(target)
				await tap(target)
				assert(game.lock_button.disabled)
			if tick==150 and width==1280:
				await tap(game.lock_button.get_global_rect().get_center())
				assert(game.launch_level()==0)
			game.advance(1./60)
		assert(game.launch_level()=={1280:2,1560:1,1600:3}[width])
		assert(not game.used and game.attempts==7)
		print("PASS: ten-second timing, duplicate protection and recovery at ",width)
		assert(game.start_ticks==1 and game.race_time==0 and game.dist.max()==0)
		assert(game.coach.visible and not game.coach.get_global_rect().intersects(game.action.get_global_rect()))
		game.advance(1./60)
		assert(not game.rail.visible and not game.lock_button.visible and game.action.visible)
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		assert(game.pause_screen.visible)
		await tap(game.resume_button.get_global_rect().get_center())
		assert(not game.action.disabled and game.race_time==0)
		var flags = [game.storm,game.tide,game.sky]
		var input_rect = game.action.get_global_rect()
		assert(game.dashboard.visible and not game.title.visible and game.drive_state==0)
		assert(game.dashboard.mouse_filter==Control.MOUSE_FILTER_IGNORE)
		assert(not game.dashboard.get_global_rect().intersects(game.course_map.get_global_rect()))
		assert(not game.dashboard.get_global_rect().intersects(game.clock_label.get_global_rect()))
		game.storm = true
		for trial in 3:
			game.sky = trial==1
			game.tide = trial==2
			for gap in [20.,.2,0.]:
				game.dist[0] = game.wind_start()-gap
				game.live_status()
				assert(game.drive_state==(1 if gap==0. else 0))
				assert(game.dashboard.hazard!="")
				game.guide()
				await process_frame
				assert(("Wait to tap" if gap>0 else "Tap now") in game.coach.text)
				assert(not game.coach.get_global_rect().intersects(input_rect))
				assert(game.action.get_global_rect()==input_rect and not game.action.disabled)
		game.storm = flags[0]
		game.tide = flags[1]
		game.sky = flags[2]
		game.dist[0] = 0.
		game.guide()
		game.render_race([46.,39.,46.,53.,55.,38.],0.)
		assert(game.camera.fov==54. and game.action.visible)
		assert(game.action.get_global_rect()==input_rect)
		print("PASS: timing prompt, rivalry framing and fixed boost target at ",width)
		var delay = 0 if width==1280 else 16 if width==1560 else 128
		for tick in delay: game.advance(1./60)
		await tap(game.action.get_global_rect().get_center())
		for tick in 6: game.advance(1./60)
		assert(game.drive_state==2 and "OVERDRIVE" in game.action.text)
		assert(game.action.get_global_rect()==input_rect)
		print("PASS: live dashboard, hazard and active boost layout at ",width)
		var live = pose(game)
		for tick in 54: game.advance(1./60)
		await tap(game.action.get_global_rect().get_center())
		assert(game.used and is_equal_approx(game.boost,4.+.2*game.ranks[4]))
		assert(game.charge.visible and game.lights.all(func(light):return not light.visible))
		assert(not game.coach.get_global_rect().intersects(game.action.get_global_rect()))
		var held = [game.race_time,game.boost,game.dist.duplicate()]
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		for i in 120: game.advance(1./60)
		assert(game.pause_screen.visible and held==[game.race_time,game.boost,game.dist])
		await tap(game.resume_button.get_global_rect().get_center())
		game.advance(1./60)
		assert(game.used and game.action.disabled and game.boost<held[1])
		print("PASS: countdown pause, Android back and boost interruption at ",width)
		# End this in-memory input test without persisting synthetic progress.
		game.running = false
		game.guide()
		game.action.disabled = false
		game.show_course()
		assert(not game.coach.visible and not game.charge.visible)
		print("PASS: countdown, double taps, boost duration and layout at ",width)
		assert(game.save_clip("drive",game.drive_pending))
		game.drive_clip = game.load_clip("drive")
		assert(game.drive_clip==game.drive_pending)
		game.show_clips()
		await process_frame
		var rect = game.drive_button.get_global_rect()
		assert(not rect.intersects(game.replay.get_global_rect()))
		assert(not rect.intersects(game.memory_button.get_global_rect()))
		var before_drive = game.profile_code()
		await tap(rect.get_center())
		assert(game.cursor==0 and not game.drive_button.visible)
		var onset = mini(90,maxi(0,delay-1))
		assert(game.moment==onset and game.moment_button.text=="BOOST")
		game.display_clip(onset+55)
		game.display_clip(onset+6)
		assert(game.drive_fx.visible and pose(game)==live)
		game.display_clip(0)
		assert(game.drive_fx.visible==(delay==0))
		await process_frame
		await tap(game.moment_button.get_global_rect().get_center())
		assert(game.cursor==onset+1 and game.drive_fx.visible)
		print("PASS: live launch parity, seek and boost jump at ",width)
		await tap(game.replay.get_global_rect().get_center())
		assert(game.cursor<0 and game.drive_button.visible and game.profile_code()==before_drive)
		print("PASS: Overdrive touch, seek and exit at ",width)
	var saved = game.appearance
	game.free()
	var fresh = load("res://race.tscn").instantiate()
	root.add_child(fresh)
	fresh.set_physics_process(false)
	assert(fresh.wearing==saved and fresh.appearance==saved)
	fresh.open_selector()
	fresh.edit_look()
	fresh.toggle_details()
	fresh.change_detail(5)
	assert(fresh.draft/fresh.FighterRig.TEXTURE_STEP==4)
	fresh.change_detail(0)
	fresh.toggle_details()
	fresh.cycle_texture()
	fresh.cycle_texture()
	fresh.cycle_look(2)
	fresh.cycle_look(1)
	fresh.cycle_look(4)
	fresh.cycle_look(5)
	fresh.cycle_look(6)
	fresh.cycle_look(7)
	fresh.close_look(true)
	fresh.selector.hide()
	var changed = fresh.appearance
	assert(changed/69984==244 and saved/69984==1093)
	assert(fresh.FighterRig.tone_index(changed)==16 and fresh.FighterRig.tone_index(saved)==15)
	fresh.toggle_replay(false,false,true)
	assert(fresh.wearing==saved and fresh.fighters[0].female and fresh.cursor==0 and fresh.fighters[0].run_style==1 and fresh.fighters[0].physique==1 and fresh.fighters[0].stature==1)
	fresh.toggle_replay()
	assert(fresh.wearing==changed and not fresh.fighters[0].female and fresh.fighters[0].run_style==2 and fresh.fighters[0].physique==2 and fresh.fighters[0].stature==2)
	print("PASS: recorded running style and restored current style")
	var old = FileAccess.open(fresh.clip_path("drive"),FileAccess.WRITE)
	old.store_32(1)
	old.store_var(fresh.drive_clip,false)
	old.close()
	assert(fresh.load_clip("drive")==fresh.drive_clip and fresh.clip_looks.drive==0)
	print("PASS: scene reload, recorded look, current look restoration and legacy clip")
	quit()

func pose(game):
	var fx = game.launch_fx
	return [game.camera.global_transform,game.camera.fov,game.fighters[0].torso.global_transform,
		fx.visible,fx.multimesh.visible_instance_count if fx.visible else 0,
		fx.multimesh.get_instance_transform(0) if fx.visible else Transform3D.IDENTITY]

func check_builds(game):
	var rigs = []
	for slot in 6:
		var build := slot%3
		var rig = load("res://fighter.gd").new()
		root.add_child(rig)
		rig.build(game.COLORS[0],0,build*648+(slot/3)*5832)
		rigs.append(rig)
		var vertices = rig.torso.get_child(0).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var base = rigs[slot-build].torso.get_child(0).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		assert(vertices.size()==base.size())
		var width = 0.
		for i in vertices.size():
			if base[i].y>.70: assert(vertices[i]==base[i])
			if absf(base[i].y-.55)<.001: width=maxf(width,absf(vertices[i].x))
		assert(absf(width-[.28,.2548,.3052][build]*(.94 if slot>=3 else 1.))<.001)
	for d in [0.,30.,98.,102.,139.,197.,202.,250.,301.,351.,400.]:
		for rig in rigs:
			rig.position=Vector3.ZERO
			rig.pose(d,0.)
			for side in 2:
				for joint in 5:
					assert(rig.limbs[side][joint].global_transform==rigs[0].limbs[side][joint].global_transform)
	for rig in rigs: rig.free()
	print("PASS: both models, three chest widths, head vertices and terrain joint parity")
