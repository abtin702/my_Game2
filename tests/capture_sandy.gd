extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_intro(load("res://scripts/catalog.gd").EPISODES[5])
	app.start_episode()
	app.world.active = false
	var runner = app.world.sandy_runner
	for i in range(5): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/sandy-intro.png")
	runner.intro_time = 12
	runner.caption = ""
	runner.elapsed = 45
	runner.distance = runner.distance_at(45)
	runner.hazard_index = 0
	while float(runner.hazards[runner.hazard_index]["t"]) < 45:
		runner.hazard_index += 1
	runner.elapsed = float(runner.hazards[runner.hazard_index]["t"])-0.25
	runner.distance = runner.distance_at(runner.elapsed)
	runner.queue_redraw()
	for i in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/sandy-grass.png")
	runner.phase = 3
	runner.scene_time = 1
	runner.caption = "پلیس‌ها کارن را دستگیر کردند!"
	runner.queue_redraw()
	for i in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/sandy-finale.png")
	app.queue_free()
	quit()
