extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	var runner = load("res://scripts/jelly_runner.gd").new()
	root.add_child(runner)
	runner.begin()
	runner.relocate(runner.jellies[0])
	assert(float(runner.jellies[0]["t"]) > 10)
	runner.begin()
	for frame in range(22000):
		var target: int = runner.lane
		for h in runner.hazards.slice(runner.hazard_index, mini(runner.hazard_index+2, runner.hazards.size())):
			if float(h["t"])-runner.elapsed < 0.70 and float(h["t"]) >= runner.elapsed:
				if h["lanes"].has(target):
					for l in range(3):
						if not h["lanes"].has(l):
							target = l
							break
				break
		for jelly in runner.jellies:
			if not jelly["collected"] and absf(float(jelly["t"])-runner.elapsed) < 1:
				target = int(jelly["lane"])
		runner.lane = target
		runner.advance(1.0/60)
		if not runner.running or runner.shocked: break
	var ok: bool = not runner.shocked and not runner.running and runner.elapsed >= runner.DURATION and runner.count_collected() == 9
	print("Jelly simulation: ", "PASS" if ok else "FAIL", " time=", runner.elapsed, " collected=", runner.count_collected())
	runner.queue_free()
	await process_frame
	quit(0 if ok else 1)
