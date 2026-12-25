extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	var runner = load("res://scripts/formula_runner.gd").new()
	root.add_child(runner)
	runner.begin()
	var saw_explosion := false
	var saw_city := false
	var saw_arrest := false
	for frame in range(25000):
		if runner.hazard_index < runner.hazards.size():
			var h: Dictionary = runner.hazards[runner.hazard_index]
			if float(h["t"])-runner.elapsed < 0.70 and float(h["t"]) >= runner.elapsed and h["lanes"].has(int(runner.lane)):
				for l in range(3):
					if not h["lanes"].has(l):
						runner.lane = l
						break
		runner.advance(1.0/60)
		saw_explosion = saw_explosion or runner.phase == 1
		saw_city = saw_city or runner.phase == 2
		saw_arrest = saw_arrest or runner.phase == 3
		if runner.crashing or not runner.running: break
	var ok: bool = not runner.crashing and not runner.running and saw_explosion and saw_city and saw_arrest and runner.elapsed == runner.DURATION
	print("Formula simulation: ", "PASS" if ok else "FAIL", " time=", runner.elapsed)
	runner.queue_free()
	await process_frame
	quit(0 if ok else 1)
