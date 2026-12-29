# Run with godot --headless --script replay_touch_test.gd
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
	Input.emulate_mouse_from_touch = true
	var game = load("res://race.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.awakened = true
	game.memory_frames = []
	for width in [1280,1560,1600]:
		root.size = Vector2i(width,720)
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
	quit()
