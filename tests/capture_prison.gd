extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_intro(load("res://scripts/catalog.gd").EPISODES[4])
	app.start_episode()
	var runner = app.world.prison_runner
	for i in range(5): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/prison-intro.png")
	app.world.active = false
	runner.intro_left = 0
	runner.exit_left = 0
	runner.crashing = false
	runner.caption = ""
	runner.elapsed = 36.0
	runner.distance = runner.distance_at(36)
	runner.hazard_index = 0
	while float(runner.hazards[runner.hazard_index]["t"]) < 36.0:
		runner.hazard_index += 1
	runner.elapsed = float(runner.hazards[runner.hazard_index]["t"])-0.3
	runner.distance = runner.distance_at(runner.elapsed)
	runner.queue_redraw()
	for i in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/prison-hall.png")
	runner.phase = 2
	runner.elapsed = runner.HALF+10
	runner.distance = runner.distance_at(runner.elapsed)
	runner.queue_redraw()
	for i in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/prison-city.png")
	runner.phase = 3
	runner.scene_time = 1
	runner.caption = "آه پلانکتون، بالاخره اومدی! من برات اینجارو تعمیر کردم. بیا بریم تو."
	runner.queue_redraw()
	for i in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/prison-karen.png")
	app.queue_free()
	quit()
