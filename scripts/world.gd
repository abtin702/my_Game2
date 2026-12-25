extends Node2D

const BoatRunner := preload("res://scripts/boat_runner.gd")
const JellyRunner := preload("res://scripts/jelly_runner.gd")
const ServiceRunner := preload("res://scripts/service_runner.gd")
const FormulaRunner := preload("res://scripts/formula_runner.gd")
const PrisonRunner := preload("res://scripts/prison_runner.gd")
const SandyRunner := preload("res://scripts/sandy_runner.gd")
const SPONGE := preload("res://assets/sponge_character.png")
const PLANKTON := preload("res://assets/plankton_reference.png")
var boat_runner := BoatRunner.new()
var jelly_runner := JellyRunner.new()
var service_runner := ServiceRunner.new()
var formula_runner := FormulaRunner.new()
var prison_runner := PrisonRunner.new()
var sandy_runner := SandyRunner.new()

signal finished
signal failed
signal message(text: String)
signal progress_changed(current: int, total: int)
signal sound(which: String)

const SIZE := Vector2(1800, 1080)
const CENTER := Vector2(480, 270)
const WALLS := [
	Rect2(330, 100, 160, 125), Rect2(480, 790, 180, 125),
	Rect2(690, 150, 145, 130), Rect2(830, 800, 170, 140),
	Rect2(1020, 90, 180, 140), Rect2(1180, 760, 160, 155),
	Rect2(1390, 140, 180, 130), Rect2(1510, 820, 150, 120),
	Rect2(520, 465, 65, 125), Rect2(850, 330, 65, 115),
	Rect2(1150, 555, 70, 120), Rect2(1490, 450, 75, 120)
]
var active := false
var mode := ""
var player := Vector2.ZERO
var target := Vector2.ZERO
var touch_screen := Vector2.ZERO
var held := false
var touch_index := -1
var swipe_start := Vector2.ZERO
var virtual_axis := Vector2.ZERO
var goals: Array = []
var collected: Array = []
var goal_index := 0
var exit_point := Vector2(1630, 540)
var facing := Vector2.RIGHT
var elapsed := 0.0
var low_quality := false
var lane := 1
var lane_visual := 1.0
var jump := 0.0
var slide := 0.0
var distance := 0.0
var hazards: Array = []
var finish_distance := 0.0
var plants: Array = []
var hits := 0
var hit_cooldown := 0.0
var episode_id := ""
var station_time := 0.0
var boat_velocity := Vector2.ZERO
var revive_countdown := 0.0
var revive_ramp := 0.0

func _ready() -> void:
	add_child(boat_runner)
	add_child(jelly_runner)
	add_child(service_runner)
	add_child(formula_runner)
	add_child(prison_runner)
	add_child(sandy_runner)
	sandy_runner.finished.connect(func(): active = false; finished.emit())
	sandy_runner.failed.connect(func(): active = false; failed.emit())
	sandy_runner.progress_changed.connect(func(value: int): progress_changed.emit(value, 100))
	sandy_runner.sound.connect(func(which: String): sound.emit(which))
	prison_runner.finished.connect(func(): active = false; finished.emit())
	prison_runner.failed.connect(func(): active = false; failed.emit())
	prison_runner.progress_changed.connect(func(value: int): progress_changed.emit(value, 100))
	prison_runner.sound.connect(func(which: String): sound.emit(which))
	formula_runner.finished.connect(func(): active = false; finished.emit())
	formula_runner.failed.connect(func(): active = false; failed.emit())
	formula_runner.progress_changed.connect(func(value: int): progress_changed.emit(value, 100))
	formula_runner.sound.connect(func(which: String): sound.emit(which))
	service_runner.finished.connect(func(): active = false; finished.emit())
	service_runner.failed.connect(func(): active = false; failed.emit())
	service_runner.progress_changed.connect(func(value: int): progress_changed.emit(value, 100))
	service_runner.sound.connect(func(which: String): sound.emit(which))
	jelly_runner.finished.connect(func(): active = false; finished.emit())
	jelly_runner.failed.connect(func(): active = false; failed.emit())
	jelly_runner.progress_changed.connect(func(value: int): progress_changed.emit(value, 100))
	jelly_runner.sound.connect(func(which: String): sound.emit(which))
	boat_runner.finished.connect(func(): active = false; finished.emit())
	boat_runner.failed.connect(func(): active = false; failed.emit())
	boat_runner.progress_changed.connect(func(value: int): progress_changed.emit(value, 100))
	boat_runner.sound.connect(func(which: String): sound.emit(which))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7342
	for i in range(120):
		var p := Vector2(rng.randf_range(20, 1780), rng.randf_range(20, 1060))
		if p.y < 90 or p.y > 990:
			plants.append([p, rng.randf_range(0.55, 1.25)])
	visible = false

func start(kind: String, id: String) -> void:
	sandy_runner.end()
	prison_runner.end()
	revive_countdown = 0
	revive_ramp = 0
	boat_runner.end()
	jelly_runner.end()
	service_runner.end()
	formula_runner.end()
	episode_id = id
	mode = kind
	active = true
	visible = true
	position = Vector2.ZERO
	player = Vector2(150, 540)
	target = player
	held = false
	touch_index = -1
	virtual_axis = Vector2.ZERO
	goal_index = 0
	collected = []
	elapsed = 0.0
	hits = 0
	hit_cooldown = 0
	station_time = 0
	boat_velocity = Vector2.ZERO
	facing = Vector2.RIGHT
	match mode:
		"boat":
			goals = []
			boat_runner.low_quality = low_quality
			boat_runner.begin()
		"jelly":
			goals = []
			jelly_runner.low_quality = low_quality
			jelly_runner.begin()
		"service":
			goals = []
			service_runner.low_quality = low_quality
			service_runner.begin()
		"formula":
			goals = []
			formula_runner.low_quality = low_quality
			formula_runner.begin()
		"prison":
			goals = []
			prison_runner.low_quality = low_quality
			prison_runner.begin()
		"sandy":
			goals = []
			sandy_runner.low_quality = low_quality
			sandy_runner.begin()
		"kitchen":
			goals = [Vector2(390, 400), Vector2(730, 640), Vector2(1030, 360), Vector2(1370, 620)]
		"chase":
			goals = []
			lane = 1
			lane_visual = 1.0
			jump = 0.0
			slide = 0.0
			distance = 0.0
			hazards = []
			var seed_offset := 0
			if episode_id == "escape2":
				seed_offset = 1
			elif episode_id == "escape3":
				seed_offset = 2
			for i in range(16):
				var hazard_lane := (i * 2 + seed_offset) % 3
				var kind_name := "low" if i % 3 != 1 else "high"
				hazards.append({"d": 480.0 + i * 240.0, "lane": hazard_lane, "kind": kind_name, "passed": false})
			finish_distance = 480.0 + 16 * 240.0 + 220.0
	progress_changed.emit(0, 100 if mode in ["chase", "boat", "jelly", "service", "formula", "prison", "sandy"] else goals.size()+1)
	queue_redraw()

func stop() -> void:
	sandy_runner.end()
	prison_runner.end()
	boat_runner.end()
	jelly_runner.end()
	service_runner.end()
	formula_runner.end()
	active = false
	visible = false
	held = false
	virtual_axis = Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventScreenTouch:
		if event.pressed and touch_index == -1:
			touch_index = event.index
			held = true
			touch_screen = event.position
			swipe_start = event.position
			if mode not in ["chase", "boat", "jelly", "service", "formula", "prison", "sandy"]:
				target = event.position - position
		elif not event.pressed and event.index == touch_index:
			if mode in ["chase", "boat", "jelly", "service", "formula", "prison", "sandy"]:
				apply_swipe(event.position - swipe_start)
			held = false
			touch_index = -1
	elif event is InputEventScreenDrag and event.index == touch_index:
		touch_screen = event.position
		if mode not in ["chase", "boat", "jelly", "service", "formula", "prison", "sandy"]:
			target = event.position - position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != -1:
		if event.pressed:
			held = true
			touch_screen = event.position
			swipe_start = event.position
			if mode not in ["chase", "boat", "jelly", "service", "formula", "prison", "sandy"]:
				target = event.position - position
		else:
			if held and mode in ["chase", "boat", "jelly", "service", "formula", "prison", "sandy"]:
				apply_swipe(event.position - swipe_start)
			held = false
	elif event is InputEventMouseMotion and held and event.device != -1:
		touch_screen = event.position
		if mode not in ["chase", "boat", "jelly", "service", "formula", "prison", "sandy"]:
			target = event.position - position
	elif event is InputEventKey and event.pressed and not event.echo and mode in ["chase", "boat", "jelly", "service", "formula", "prison", "sandy"]:
		match event.keycode:
			KEY_LEFT, KEY_A: action("left")
			KEY_RIGHT, KEY_D: action("right")
			KEY_UP, KEY_W, KEY_SPACE: action("up")
			KEY_DOWN, KEY_S: action("down")

func apply_swipe(delta: Vector2) -> void:
	if delta.length() < 32:
		return
	if absf(delta.x) > absf(delta.y):
		action("right" if delta.x > 0 else "left")
	else:
		action("down" if delta.y > 0 else "up")

func action(which: String) -> void:
	if not active:
		return
	if mode == "boat":
		boat_runner.steer(which)
		return
	if mode == "jelly":
		jelly_runner.steer(which)
		return
	if mode == "service":
		service_runner.steer(which)
		return
	if mode == "formula":
		formula_runner.steer(which)
		return
	if mode == "prison":
		prison_runner.steer(which)
		return
	if mode == "sandy":
		sandy_runner.steer(which)
		return
	if mode == "chase":
		match which:
			"left": lane = maxi(0, lane - 1)
			"right": lane = mini(2, lane + 1)
			"up":
				if jump <= 0 and slide <= 0: jump = 0.72
			"down":
				if slide <= 0 and jump <= 0: slide = 0.72

func begin_revival() -> void:
	revive_countdown = 3.0
	revive_ramp = 2.0

func _physics_process(delta: float) -> void:
	if not active:
		return
	if revive_countdown > 0:
		revive_countdown = maxf(0, revive_countdown-delta)
		return
	if revive_ramp > 0:
		var step := minf(delta, revive_ramp)
		var fraction := (2.0-revive_ramp+step*0.5)/2.0
		revive_ramp = maxf(0, revive_ramp-step)
		delta = step*fraction + (delta-step)
	elapsed += delta
	if mode == "boat":
		boat_runner.advance(delta)
		return
	if mode == "jelly":
		jelly_runner.advance(delta)
		return
	if mode == "service":
		service_runner.advance(delta)
		return
	if mode == "formula":
		formula_runner.advance(delta)
		return
	if mode == "prison":
		prison_runner.advance(delta)
		return
	if mode == "sandy":
		sandy_runner.advance(delta)
		return
	if mode == "chase":
		process_chase(delta)
	else:
		process_walk(delta)
	queue_redraw()

func process_walk(delta: float) -> void:
	hit_cooldown = maxf(0, hit_cooldown - delta)
	var keys := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): keys.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): keys.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): keys.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): keys.y += 1
	keys += virtual_axis
	if held:
		target = touch_screen - position
	var direction := keys.normalized() if keys.length() > 0.1 else player.direction_to(target)
	if keys.length() <= 0.1 and player.distance_to(target) < 9:
		direction = Vector2.ZERO
	if direction.length() > 0.1:
		facing = direction
	var speed := 245.0 if mode == "boat" else 230.0
	var velocity := direction * speed
	if mode == "boat":
		boat_velocity = boat_velocity.move_toward(velocity, 520.0 * delta)
		velocity = boat_velocity
	var next := player + velocity * delta
	next = next.clamp(Vector2(24, 24), SIZE - Vector2(24, 24))
	var old := player
	player.x = next.x
	if collides(player): player.x = old.x
	player.y = next.y
	if collides(player): player.y = old.y
	if mode == "boat" and direction.length() > 0 and player.distance_to(old) < speed * delta * 0.35 and hit_cooldown <= 0:
		hits += 1
		hit_cooldown = 1.1
		sound.emit("bad")
		message.emit("برخورد با مانع " + str(hits) + " از ۳")
		if hits >= 3:
			active = false
			failed.emit()
			return
	if keys.length() > 0.1:
		target = player
	position = CENTER - player
	position.x = clampf(position.x, 960 - SIZE.x, 0)
	position.y = clampf(position.y, 540 - SIZE.y, 0)
	if mode == "jelly":
		for i in range(goals.size()):
			if not collected.has(i) and player.distance_to(jelly_position(i)) < 42:
				collected.append(i)
				sound.emit("good")
				progress_changed.emit(collected.size(), goals.size() + 1)
	elif mode == "kitchen":
		if goal_index < goals.size() and player.distance_to(goals[goal_index]) < 42:
			station_time += delta
			if station_time >= 0.9:
				goal_index += 1
				station_time = 0
				sound.emit("good")
				progress_changed.emit(goal_index, goals.size() + 1)
		else:
			station_time = 0
	else:
		if goal_index < goals.size() and player.distance_to(goals[goal_index]) < 45:
			goal_index += 1
			sound.emit("good")
			progress_changed.emit(goal_index, goals.size() + 1)
	var all_done: bool = collected.size() == goals.size() if mode == "jelly" else goal_index == goals.size()
	if all_done and player.distance_to(exit_point) < 48:
		active = false
		finished.emit()

func collides(p: Vector2) -> bool:
	for wall in WALLS:
		if wall.grow(15).has_point(p):
			return true
	return false

func jelly_position(i: int) -> Vector2:
	return Vector2(goals[i]) + Vector2(sin(elapsed * 1.6 + i) * 13, cos(elapsed * 1.2 + i) * 10)

func process_chase(delta: float) -> void:
	distance += 265.0 * delta
	lane_visual = move_toward(lane_visual, float(lane), 9.0 * delta)
	jump = maxf(0.0, jump - delta)
	slide = maxf(0.0, slide - delta)
	for h in hazards:
		if not h["passed"] and absf(float(h["d"]) - distance) < 28:
			if absf(lane_visual - float(h["lane"])) < 0.55:
				var safe: bool = jump > 0 if h["kind"] == "low" else slide > 0
				if not safe:
					active = false
					sound.emit("bad")
					failed.emit()
					return
			h["passed"] = true
	progress_changed.emit(mini(100, int(distance / finish_distance * 100)), 100)
	if distance >= finish_distance:
		active = false
		finished.emit()

func rounded(rect: Rect2, color: Color, radius: float) -> void:
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	draw_rect(Rect2(rect.position + Vector2(r, 0), Vector2(rect.size.x - r * 2, rect.size.y)), color)
	draw_rect(Rect2(rect.position + Vector2(0, r), Vector2(rect.size.x, rect.size.y - r * 2)), color)
	for corner in [rect.position + Vector2(r, r), rect.position + Vector2(rect.size.x-r, r), rect.position + Vector2(r, rect.size.y-r), rect.end - Vector2(r, r)]:
		draw_circle(corner, r, color, true, -1, true)

func _draw() -> void:
	if mode in ["boat", "jelly", "service", "formula", "prison", "sandy"]:
		return
	if mode == "chase":
		draw_chase()
		return
	var floor_color := Color("#216d79")
	if mode == "kitchen": floor_color = Color("#91754d")
	if mode == "jelly": floor_color = Color("#327e78")
	draw_rect(Rect2(Vector2.ZERO, SIZE), floor_color)
	if not low_quality:
		for x in range(60, 1800, 130):
			for y in range(75, 1080, 115):
				var ripple := Vector2(x + (y % 39), y)
				draw_arc(ripple, 19, 0.25, 2.45, 16, Color(0.65, 0.9, 0.82, 0.12), 2, true)
				draw_arc(ripple + Vector2(12, -9), 12, 0.2, 2.2, 12, Color(0.65, 0.9, 0.82, 0.09), 2, true)
		for i in range(55):
			var p := Vector2(35 + (i*173)%1730, 35 + (i*97)%1010)
			if not Rect2(-position, Vector2(960, 540)).grow(30).has_point(p): continue
			draw_circle(p, 5 + i%5, Color(0.14, 0.33, 0.34, 0.36), true, -1, true)
			if mode != "kitchen":
				draw_line(p, p+Vector2(-7, -13), Color(0.36, 0.68, 0.53, 0.6), 3, true)
				draw_line(p, p+Vector2(7, -10), Color(0.45, 0.73, 0.55, 0.6), 3, true)
	var grid := Color(0.8, 0.95, 0.89, 0.08)
	for x in range(0, 1801, 80):
		draw_line(Vector2(x, 0), Vector2(x, 1080), grid, 1)
	for y in range(0, 1081, 80):
		draw_line(Vector2(0, y), Vector2(1800, y), grid, 1)
	draw_rect(Rect2(0, 495, 1800, 90), Color(0.65, 0.85, 0.77, 0.11))
	if not low_quality:
		for plant in plants:
			var p: Vector2 = plant[0]
			var s: float = plant[1]
			draw_line(p, p + Vector2(-9, -27) * s, Color("#53aa87"), 4, true)
			draw_line(p, p + Vector2(10, -20) * s, Color("#73bd8d"), 4, true)
	for wall in WALLS:
		draw_rect(Rect2(wall.position + Vector2(7, 9), wall.size), Color(0.02, 0.1, 0.13, 0.35))
		rounded(wall, Color("#405e69"), 14)
		rounded(wall.grow(-8), Color("#71939a"), 10)
		draw_line(wall.position + Vector2(20, 20), wall.position + Vector2(wall.size.x - 20, 20), Color("#a6c2bf"), 3, true)
		for j in range(mini(3, int((wall.size.x-20)/38))):
			var window: Vector2 = wall.position + Vector2(28 + j * 38, wall.size.y * 0.55)
			draw_circle(window, 10, Color("#456b77"), true, -1, true)
			draw_circle(window, 6, Color("#9fc9bd"), true, -1, true)
	for i in range(goals.size()):
		if collected.has(i) or (mode != "jelly" and i < goal_index):
			continue
		var p: Vector2 = jelly_position(i) if mode == "jelly" else goals[i]
		if mode == "jelly":
			draw_circle(p + Vector2(0, -6), 22, Color("#e8a7dd"), true, -1, true)
			for j in range(3):
				draw_line(p + Vector2((j-1)*10, 5), p + Vector2((j-1)*12, 24), Color("#e8a7dd"), 3, true)
		elif mode == "kitchen":
			rounded(Rect2(p-Vector2(29, 24), Vector2(58, 48)), Color("#583f32"), 9)
			rounded(Rect2(p-Vector2(25, 20), Vector2(50, 40)), Color("#d5a967"), 7)
			draw_circle(p, 11, Color("#6a8460"), true, -1, true)
			if i == goal_index and station_time > 0:
				draw_arc(p, 30, -PI/2, -PI/2 + TAU*minf(1, station_time/0.9), 32, Color("#8de2b5"), 4, true)
		else:
			draw_circle(p, 28, Color("#e8b65b"), true, -1, true)
			draw_circle(p, 18, Color("#4b747a"), true, -1, true)
			draw_circle(p, 7, Color("#fce2a2"), true, -1, true)
	draw_circle(exit_point, 34, Color("#75ddad"), true, -1, true)
	draw_circle(exit_point, 23, Color("#286a65"), true, -1, true)
	draw_line(exit_point + Vector2(-10, 0), exit_point + Vector2(10, 0), Color.WHITE, 4, true)
	draw_line(exit_point + Vector2(2, -8), exit_point + Vector2(10, 0), Color.WHITE, 4, true)
	draw_line(exit_point + Vector2(2, 8), exit_point + Vector2(10, 0), Color.WHITE, 4, true)
	if mode == "boat":
		draw_set_transform(player, facing.angle(), Vector2.ONE)
		draw_colored_polygon(PackedVector2Array([Vector2(39, 0), Vector2(17, -23), Vector2(-30, -20), Vector2(-30, 20), Vector2(17, 23)]), Color("#e6bc68"))
		draw_colored_polygon(PackedVector2Array([Vector2(27, 0), Vector2(12, -16), Vector2(-22, -14), Vector2(-22, 14), Vector2(12, 16)]), Color("#416b79"))
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	draw_actor(player, false)
	if hit_cooldown > 0:
		draw_arc(player, 34, 0, TAU, 32, Color("#f68c72"), 3, true)
	draw_guide()

func draw_guide() -> void:
	var destination := exit_point
	if mode == "jelly":
		for i in range(goals.size()):
			if not collected.has(i):
				destination = goals[i]
				break
	elif goal_index < goals.size():
		destination = goals[goal_index]
	var screen_goal := destination + position
	var safe := screen_goal.clamp(Vector2(32, 80), Vector2(928, 455))
	if screen_goal.distance_to(safe) > 2:
		var p := safe - position
		var dir := (destination - player).normalized()
		var side := dir.orthogonal()
		draw_circle(p, 16, Color("#214c59"), true, -1, true)
		draw_colored_polygon(PackedVector2Array([p+dir*11, p-dir*7+side*7, p-dir*4, p-dir*7-side*7]), Color("#f2cc76"))

func draw_actor(p: Vector2, plankton: bool) -> void:
	draw_circle(p + Vector2(0, 16), 24, Color(0.02, 0.08, 0.1, 0.4), true, -1, true)
	if plankton:
		draw_texture_rect(PLANKTON, Rect2(p - Vector2(18, 46), Vector2(36, 46)), false)
	else:
		draw_texture_rect(SPONGE, Rect2(p-Vector2(23,36), Vector2(46,66)), false)

func project_point(track_lane: float, z: float) -> Vector2:
	var s := 1.0 / (1.0 + maxf(0, z) / 230.0)
	return Vector2(480 + (track_lane - 1.0) * 170.0 * s, 145 + 340 * s)

func draw_chase() -> void:
	var sky := Color("#18536a")
	if episode_id == "escape2": sky = Color("#40576b")
	if episode_id == "escape3": sky = Color("#235f6e")
	draw_rect(Rect2(0, 0, 960, 540), sky)
	draw_rect(Rect2(0, 145, 960, 395), Color("#2d747e"))
	draw_circle(Vector2(720, 72), 40, Color("#58a5a7"), true, -1, true)
	for i in range(12):
		var x := float(i*89 - 25)
		var h := float(14 + (i*37)%42)
		draw_rect(Rect2(x, 145-h, 38, h), Color("#276678"))
		draw_arc(Vector2(x+19, 145-h), 18, PI, TAU, 16, Color("#377f88"), 4, true)
	if not low_quality:
		for i in range(32):
			var x := float((i*137+34)%960)
			var y := float(165+(i*79)%365)
			if x < 170 or x > 790:
				draw_arc(Vector2(x, y), 9, 0.1, 2.8, 12, Color(0.55, 0.85, 0.74, 0.24), 2, true)
	var far_left := project_point(-0.65, 2600)
	var far_right := project_point(2.65, 2600)
	var near_left := Vector2(190, 540)
	var near_right := Vector2(770, 540)
	draw_colored_polygon(PackedVector2Array([far_left, far_right, near_right, near_left]), Color("#526c73"))
	for track in [-0.5, 0.5, 1.5, 2.5]:
		draw_line(project_point(track, 2600), project_point(track, 0), Color("#b2c7ba"), 2, true)
	var offset := fmod(distance, 85.0)
	for i in range(26, -1, -1):
		var z := i * 85.0 - offset
		if z < 0: continue
		draw_line(project_point(-0.5, z), project_point(2.5, z), Color("#718c8d"), 2, true)
	for i in range(hazards.size()-1, -1, -1):
		var h: Dictionary = hazards[i]
		var z: float = float(h["d"]) - distance
		if z < 0 or z > 2200: continue
		var s := 1.0 / (1.0 + z / 230.0)
		var p := project_point(float(h["lane"]), z)
		var height := 42.0 * s if h["kind"] == "low" else 25.0 * s
		var width := 68.0 * s
		var bottom := p.y if h["kind"] == "low" else p.y - 42.0 * s
		rounded(Rect2(p.x-width/2, bottom-height, width, height), Color("#b76d42"), 5*s)
		draw_line(Vector2(p.x-width/2+3*s, bottom-height/2), Vector2(p.x+width/2-3*s, bottom-height/2), Color("#f1bf6d"), 4*s, true)
	var actor := project_point(lane_visual, 0)
	if jump > 0:
		actor.y -= sin((1.0-jump/0.72)*PI) * 65
	if slide > 0:
		actor.y += 10
	draw_plankton_back(actor)

func draw_plankton_back(p: Vector2) -> void:
	draw_circle(p + Vector2(0, 10), 25, Color(0.02, 0.1, 0.13, 0.45), true, -1, true)
	draw_texture_rect(PLANKTON, Rect2(p - Vector2(21, 54), Vector2(42, 54)), false)
