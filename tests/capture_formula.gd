extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_intro(load("res://scripts/catalog.gd").EPISODES[3])
	app.start_episode()
	var runner = app.world.formula_runner
	for i in range(8): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/formula-room.png")
	runner.phase = 1
	runner.scene_time = 0.1
	runner.caption = "چام باکت! آقای خرچنگ آنجا را منفجر کرد."
	runner.queue_redraw()
	for i in range(3): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/formula-chum.png")
	runner.scene_time = 1.5
	runner.caption = "چام باکت! آقای خرچنگ آنجا را منفجر کرد."
	runner.queue_redraw()
	for i in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/formula-explosion.png")
	runner.phase = 2
	runner.elapsed = runner.HALF+10
	runner.distance = runner.distance_at(runner.elapsed)
	runner.speed = runner.speed_at(runner.elapsed)
	runner.caption = ""
	runner.queue_redraw()
	for i in range(8): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/formula-city.png")
	runner.phase = 3
	runner.scene_time = 4
	runner.caption = "پلیس‌ها پلانکتون را دستبند زدند و آقای خرچنگ فرمول را پس گرفت."
	runner.queue_redraw()
	for i in range(4): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/formula-end.png")
	app.queue_free()
	quit()
