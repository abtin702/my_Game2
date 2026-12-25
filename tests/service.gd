extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	var runner = load("res://scripts/service_runner.gd").new()
	root.add_child(runner)
	runner.begin()
	runner.relocate(runner.customers[0])
	runner.begin()
	var served := 0
	for frame in range(38000):
		var target: int = runner.lane
		if runner.hazard_index < runner.hazards.size():
			var h: Dictionary = runner.hazards[runner.hazard_index]
			if float(h["t"])-runner.elapsed < 0.70 and float(h["t"]) >= runner.elapsed and h["lanes"].has(target):
				for l in range(3):
					if not h["lanes"].has(l):
						target = l
						break
		for customer in runner.customers:
			if not customer["served"] and absf(float(customer["t"])-runner.elapsed) < 1:
				target = int(customer["lane"])
		runner.lane = target
		runner.advance(1.0/60)
		if not runner.running or runner.slipping: break
	served = runner.served_count()
	var ok: bool = not runner.running and not runner.slipping and served == 10 and runner.elapsed >= runner.DURATION and runner.speech == runner.END_LINE
	print("Service simulation: ", "PASS" if ok else "FAIL", " time=", runner.elapsed, " served=", served)
	runner.begin()
	var h: Dictionary = runner.hazards[0]
	h["kinds"][0] = 1
	runner.elapsed = float(h["t"])-0.01
	runner.distance = runner.distance_at(runner.elapsed)
	runner.lane = int(h["lanes"][0])
	runner.lane_visual = float(runner.lane)
	runner.advance(0.02)
	ok = ok and runner.slipping and runner.crash_kind == 1
	runner.advance(1.7)
	ok = ok and not runner.running
	runner.revive()
	ok = ok and runner.running and not runner.slipping
	print("Service collision and revival: ", "PASS" if ok else "FAIL")
	runner.queue_free()
	await process_frame
	quit(0 if ok else 1)
