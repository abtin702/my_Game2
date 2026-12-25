extends SceneTree

func _initialize() -> void:
	call_deferred("benchmark")

func benchmark() -> void:
	var runner = load("res://scripts/jelly_runner.gd").new()
	root.add_child(runner)
	for low in [false, true]:
		runner.low_quality = low
		runner.begin()
		var start := Time.get_ticks_usec()
		var previous := start
		var samples: Array[float] = []
		while Time.get_ticks_usec()-start < 5000000:
			await process_frame
			var now := Time.get_ticks_usec()
			var dt := float(now-previous)/1000000.0
			previous = now
			if runner.shocked: runner.revive()
			if runner.hazard_index < runner.hazards.size():
				var h: Dictionary = runner.hazards[runner.hazard_index]
				if h["lanes"].has(int(runner.lane)):
					for l in range(3):
						if not h["lanes"].has(l):
							runner.lane = l
							runner.lane_visual = float(l)
							break
			runner.advance(minf(dt, 0.05))
			if now-start > 1000000: samples.append(dt*1000)
		var total := 0.0
		for ms in samples: total += ms
		print("Jelly benchmark low=", low, " frames=", samples.size(), " avg_ms=", snappedf(total/maxi(1, samples.size()), 0.1))
	runner.queue_free()
	await process_frame
	quit()
