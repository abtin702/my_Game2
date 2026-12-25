extends SceneTree

func _initialize() -> void:
	call_deferred("benchmark")

func benchmark() -> void:
	var runner = load("res://scripts/boat_runner.gd").new()
	root.add_child(runner)
	runner.begin()
	for scenario in ["open", "city", "city_low"]:
		runner.low_quality = scenario == "city_low"
		runner.begin()
		if scenario != "open":
			runner.distance = runner.CITY_START + 5000
		var start := Time.get_ticks_usec()
		var previous := start
		var samples: Array[float] = []
		while Time.get_ticks_usec() - start < 5000000:
			await process_frame
			var now := Time.get_ticks_usec()
			var dt := float(now-previous)/1000000.0
			previous = now
			var index: int = runner.first_at_or_after(runner.distance-25)
			if index < runner.obstacles.size() and runner.obstacles[index]["lanes"].has(int(runner.lane)):
				for lane in range(3):
					if not runner.obstacles[index]["lanes"].has(lane):
						runner.lane = lane
						runner.lane_visual = float(lane)
						break
			runner.advance(minf(dt, 0.05))
			if now-start > 1000000: samples.append(dt*1000)
		samples.sort()
		var total := 0.0
		for ms in samples: total += ms
		var average := total/maxi(1, samples.size())
		var p95: float = samples[mini(samples.size()-1, int(samples.size()*0.95))] if not samples.is_empty() else 0.0
		print("Boat benchmark ", scenario, " frames=", samples.size(), " avg_ms=", snappedf(average, 0.1), " p95_ms=", snappedf(p95, 0.1))
	runner.end()
	runner.queue_free()
	await process_frame
	quit()
