extends SceneTree

func _initialize() -> void:
	call_deferred("run_test")

func run_test() -> void:
	var world = load("res://scripts/world.gd").new()
	root.add_child(world)
	world.start("formula", "escape1")
	world.formula_runner.hazards.clear()
	world.begin_revival()
	world._physics_process(1.0)
	assert(is_equal_approx(world.revive_countdown, 2.0))
	assert(is_zero_approx(world.formula_runner.elapsed))
	world._physics_process(2.0)
	assert(is_zero_approx(world.formula_runner.elapsed))
	world._physics_process(1.0)
	assert(is_equal_approx(world.formula_runner.elapsed, 0.25))
	world._physics_process(1.0)
	assert(is_equal_approx(world.formula_runner.elapsed, 1.0))
	world._physics_process(1.0)
	assert(is_equal_approx(world.formula_runner.elapsed, 2.0))
	print("Revival countdown and speed ramp: PASS")
	world.queue_free()
	quit()
