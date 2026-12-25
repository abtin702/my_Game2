extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var app = load("res://main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.show_intro(load("res://scripts/catalog.gd").EPISODES[3])
	app.start_episode()
	app.world.active = false
	var formula = app.world.formula_runner
	formula.phase = 2
	formula.elapsed = formula.HALF+12
	formula.distance = formula.distance_at(formula.elapsed)
	formula.queue_redraw()
	for i in range(5): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/city-formula-new.png")
	app.show_intro(load("res://scripts/catalog.gd").EPISODES[0])
	app.start_episode()
	app.world.active = false
	var boat = app.world.boat_runner
	boat.distance = boat.CITY_START+2500
	boat.scenery.set_city(true)
	boat.queue_redraw()
	for i in range(5): await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.testdata/city-boat-new.png")
	app.queue_free()
	quit()
