extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_intro(load("res://scripts/catalog.gd").EPISODES[2])
	app.start_episode()
	var runner = app.world.service_runner
	runner.elapsed = float(runner.customers[0]["t"])-2.4
	runner.distance = runner.distance_at(runner.elapsed)
	runner.speed = runner.speed_at(runner.elapsed)
	runner.lane = int(runner.customers[0]["lane"])
	runner.lane_visual = float(runner.lane)
	runner.fill_hazards(runner.elapsed+8)
	runner.queue_redraw()
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/service.png")
	runner.finish_time = runner.elapsed+0.02
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/krabs.png")
	app.queue_free()
	quit()
