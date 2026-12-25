extends SceneTree

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: ", message)

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_intro(load("res://scripts/catalog.gd").EPISODES[4])
	app.start_episode()
	var runner = app.world.prison_runner
	check(app.world.mode == "prison" and runner.running, "Episode starts")
	runner.advance(9.0)
	check(runner.intro_left > 0 and runner.elapsed == 0, "Ten-second introduction stays still")
	runner.advance(1.0)
	check(runner.intro_left == 0, "Introduction ends")
	runner.advance(1.5)
	for i in range(4100):
		if not runner.running: break
		# Select an available lane to verify a route through every generated hazard.
		if runner.hazard_index < runner.hazards.size():
			var blocked: Array = runner.hazards[runner.hazard_index]["lanes"]
			for lane in range(3):
				if not blocked.has(lane):
					runner.lane = lane
					runner.lane_visual = float(lane)
					break
		runner.advance(0.1)
	check(not runner.crashing, "A safe route exists")
	check(runner.phase == 3 and not runner.running, "City and ending complete")
	check(app.page == "result", "Episode completion saved")
	print("Prison tests: ", "PASS" if failures == 0 else "FAIL", " (", failures, " failures)")
	app.queue_free()
	quit(1 if failures else 0)
