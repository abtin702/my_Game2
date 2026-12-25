extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/home.png")
	app.show_intro(load("res://scripts/catalog.gd").EPISODES[0])
	app.start_episode()
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/boat.png")
	app.world.boat_runner.distance = app.world.boat_runner.FIRST
	app.world.boat_runner.lane_visual = float(app.world.boat_runner.obstacles[0]["lanes"][0])
	app.world.boat_runner.advance(0.0)
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/puff.png")
	app.world.boat_runner.crashing = false
	var runner = app.world.boat_runner
	var anchor_index := 0
	for i in range(1, runner.obstacles.size()):
		if runner.obstacles[i]["types"].has(2):
			anchor_index = i
			break
	runner.distance = float(runner.obstacles[anchor_index]["d"]) - runner.START_SPEED * 0.45
	runner.speed = runner.START_SPEED
	runner.lane = (int(runner.obstacles[anchor_index]["lanes"][0])+1)%3
	runner.lane_visual = float(runner.lane)
	app.world.boat_runner.queue_redraw()
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/anchor.png")
	runner.distance = runner.CITY_START + 2500
	runner.crashing = false
	runner.lane = 1
	runner.lane_visual = 1
	runner.queue_redraw()
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/city.png")
	app.show_intro(load("res://scripts/catalog.gd").EPISODES[3])
	app.start_episode()
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/chase.png")
	app.queue_free()
	quit()
