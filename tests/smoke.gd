extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run_tests")

func check(condition: bool, description: String) -> void:
	if not condition:
		failures += 1
		push_error(description)

func run_tests() -> void:
	var app = load("res://main.tscn").instantiate()
	app.progress.save_path = "user://smoke_test_progress.cfg"
	root.add_child(app)
	await process_frame
	app.progress.completed.clear()
	app.show_settings()
	check(app.page == "settings", "Settings opens")
	app.show_tutorial()
	check(app.page == "tutorial", "Tutorial opens")
	app.show_chapters()
	check(app.page == "chapters", "Chapter selection opens")
	check(not app.progress.chapter_one_done(), "Chapter two starts locked")
	var catalog = load("res://scripts/catalog.gd")
	for i in range(3):
		app.show_intro(catalog.EPISODES[i])
		await process_frame
		for control in app.ui.get_children():
			if control is Label and control.text == catalog.EPISODES[i]["intro"]:
				check(control.size.x <= 491, "Intro text stays inside its panel")
		app.start_episode()
		var w = app.world
		check(w.active, "Episode starts")
		if w.mode == "boat":
			var runner = w.boat_runner
			runner.advance(1.0)
			runner.advance(0.1)
			check(runner.speed > runner.START_SPEED, "Boat accelerates")
			check(runner.speed_at(runner.COURSE) == runner.TOP_SPEED, "Maximum speed reached")
			var double_blocks := 0
			for h in runner.obstacles:
				if h["lanes"].size() == 2: double_blocks += 1
			check(double_blocks > 50, "Later encounters include double blocks")
			check(runner.speed_at(runner.COURSE*0.8) > runner.speed_at(runner.COURSE*0.4), "Speed grows late in the course")
			check(runner.CITY_START == runner.COURSE*0.2, "City begins at 20 percent")
			var last_safe := 1
			for h in runner.obstacles:
				check(not h["lanes"].has(h["safe"]), "Safe lane is open")
				check(absi(int(h["safe"])-last_safe) <= 1, "Safe lanes remain reachable")
				last_safe = int(h["safe"])
			var first_layout := str(runner.obstacles)
			runner.begin()
			check(str(runner.obstacles) != first_layout, "Encounters change on retry")
			runner.distance = runner.FIRST
			runner.lane_visual = float(runner.obstacles[0]["lanes"][0])
			runner.advance(0.0)
			check(runner.crashing, "Boat collision starts Puff scene")
			runner.advance(4.3)
			check(app.page == "failed", "Puff scene ends at failure screen")
			app.preview_revive()
			check(runner.running and not runner.crashing, "Boat revival works")
			runner.distance = runner.COURSE
			runner.advance(0.0)
		elif w.mode == "jelly":
			var runner = w.jelly_runner
			check(runner.jellies.size() == 9, "Nine jelly collectibles")
			for jelly in runner.jellies: jelly["collected"] = true
			runner.elapsed = runner.DURATION
			runner.distance = runner.distance_at(runner.elapsed)
			runner.advance(0.0)
			check(runner.finish_time >= runner.DURATION, "Patrick waits at the finish")
			runner.advance(4.1)
		elif w.mode == "service":
			var runner = w.service_runner
			check(runner.customers.size() == 10, "Ten customer orders")
			for customer in runner.customers: customer["served"] = true
			runner.elapsed = runner.DURATION-1
			runner.distance = runner.distance_at(runner.elapsed)
			runner.advance(0.0)
			check(runner.finish_time < 0, "Service cannot finish before the target duration")
			runner.elapsed = runner.DURATION
			runner.advance(0.0)
			check(runner.finish_time >= runner.DURATION, "Krabs arrives after the target duration")
			runner.advance(4.1)
			runner.advance(9.1)
		else:
			for p in w.goals:
				w.player = p
				w.target = p
				w.process_walk(1.0 if w.mode == "kitchen" else 0.0)
			w.player = w.exit_point
			w.target = w.player
			w.process_walk(0.0)
		check(app.progress.is_finished(catalog.EPISODES[i]["id"]), "Episode completion saved")
	check(app.progress.chapter_one_done(), "Chapter one unlock condition")
	app.preview_unlock = true
	app.show_chapters()
	app.show_intro(catalog.EPISODES[3])
	app.start_episode()
	app.pause_game()
	check(not app.world.active, "Pause stops world")
	app.resume_game()
	check(app.world.active, "Resume starts world")
	var formula = app.world.formula_runner
	var h: Dictionary = formula.hazards[0]
	formula.elapsed = float(h["t"])-0.01
	formula.distance = formula.distance_at(formula.elapsed)
	formula.lane = int(h["lanes"][0])
	formula.lane_visual = float(formula.lane)
	formula.advance(0.02)
	formula.advance(1.7)
	check(app.page == "failed", "Formula collision triggers failure")
	app.preview_revive()
	check(app.world.active and app.revived, "Preview revival resumes once")
	formula.elapsed = formula.HALF
	formula.phase = 1
	formula.scene_time = 0
	formula.advance(4.6)
	check(formula.phase == 2, "Explosion transitions to city")
	formula.elapsed = formula.DURATION-0.01
	formula.hazard_index = formula.hazards.size()
	formula.advance(0.02)
	check(formula.phase == 3, "Arrest scene starts")
	formula.advance(8.1)
	check(app.progress.is_finished("escape1"), "Chase completion saved")
	app.queue_free()
	await process_frame
	print("Smoke tests: ", "PASS" if failures == 0 else "FAIL", " (", failures, " failures)")
	quit(0 if failures == 0 else 1)
