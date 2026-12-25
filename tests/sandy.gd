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
	app.show_intro(load("res://scripts/catalog.gd").EPISODES[5])
	app.start_episode()
	var runner = app.world.sandy_runner
	check(app.world.mode == "sandy" and runner.running, "Episode starts")
	runner.advance(11.9)
	check(runner.intro_time < 12 and runner.elapsed == 0, "Intro stays stationary")
	runner.advance(0.1)
	check(is_equal_approx(runner.intro_time, 12), "Intro completes")
	for i in range(4100):
		if not runner.running: break
		if runner.hazard_index < runner.hazards.size():
			var blocked: Array = runner.hazards[runner.hazard_index]["lanes"]
			for lane in range(3):
				if not blocked.has(lane):
					runner.lane = lane
					runner.lane_visual = float(lane)
					break
		runner.advance(0.1)
	check(not runner.crashing, "A safe route exists")
	check(runner.phase == 3 and not runner.running, "City and finale complete")
	check(app.page == "result", "Progress saved")
	print("Sandy tests: ", "PASS" if failures == 0 else "FAIL", " (", failures, " failures)")
	app.queue_free()
	quit(1 if failures else 0)
