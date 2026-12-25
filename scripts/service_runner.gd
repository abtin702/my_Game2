extends Node2D

signal finished
signal failed
signal progress_changed(value: int)
signal sound(which: String)
signal pre_last_customer

const Backdrop := preload("res://scripts/service_backdrop.gd")
const HERO := preload("res://assets/sponge_character.png")
const TRAY := preload("res://assets/service_tray.svg")
const CUSTOMERS := preload("res://assets/service_customers.svg")
const BARREL := preload("res://assets/service_barrel.svg")
const SAUCE := preload("res://assets/service_sauce.svg")
const BOOTH := preload("res://assets/service_booth.svg")
const KRABS := preload("res://assets/mr_krabs.png")
const DURATION := 135.0
const START_SPEED := 1450.0
const TOP_SPEED := 3600.0
const TOTAL := 10
const LINES := [
	"مرسی باب!", "آخ، بالاخره اومد!", "خیلی دیر کردی!", "به‌به، چه بویی!",
	"نوشابه‌ام خنکه؟", "دستت درد نکنه!", "داشتم از گشنگی می‌مردم!",
	"این همون سفارشه؟ عالیه!", "سیب‌زمینی‌ها رو دوست دارم!", "ممنون، خسته نباشی!"
]
const END_LINE := "آقای خرچنگ\nباب‌اسفنجی، امروز خوب کار کردی. برو کمی استراحت کن. شنیدم پلانکتون نقشه‌ی فرمول را دارد!"

var scenery := Backdrop.new()
var rng := RandomNumberGenerator.new()
var running := false
var slipping := false
var slip_time := 0.0
var crash_kind := 1
var elapsed := 0.0
var distance := 0.0
var speed := START_SPEED
var lane := 1
var lane_visual := 1.0
var hazards: Array = []
var customers: Array = []
var hazard_index := 0
var next_hazard_time := 3.0
var safe_lane := 1
var finish_time := -1.0
var speech := ""
var speech_left := 0.0
var last_customer := -1
var serve_flash := 0.0
var low_quality := false
var unused_lines: Array = []
var pre_last_customer_shown := false

func _ready() -> void:
	add_child(scenery)
	scenery.show_behind_parent = true
	visible = false

func speed_at(t: float) -> float:
	return lerpf(START_SPEED, TOP_SPEED, pow(clampf(t / DURATION, 0, 1), 0.70))

func distance_at(t: float) -> float:
	var u := clampf(t / DURATION, 0, 1)
	return START_SPEED*minf(t, DURATION) + (TOP_SPEED-START_SPEED)*DURATION*pow(u, 1.70)/1.70 + TOP_SPEED*maxf(0, t-DURATION)

func begin() -> void:
	rng.randomize()
	elapsed = 0
	distance = 0
	speed = START_SPEED
	lane = 1
	lane_visual = 1
	slipping = false
	slip_time = 0
	crash_kind = 1
	finish_time = -1
	speech = ""
	speech_left = 0
	serve_flash = 0
	last_customer = -1
	hazard_index = 0
	next_hazard_time = 3
	safe_lane = 1
	hazards.clear()
	customers.clear()
	unused_lines = LINES.duplicate()
	unused_lines.shuffle()
	pre_last_customer_shown = false
	for i in range(TOTAL):
		customers.append({"t":10.0+i*30.5+rng.randf_range(-2, 2), "lane":rng.randi_range(0, 2), "served":false, "look":i})
	fill_hazards(12)
	running = true
	visible = true
	progress_changed.emit(0)
	queue_redraw()

func fill_hazards(until: float) -> void:
	while next_hazard_time < until:
		var t := next_hazard_time
		var clear := true
		for customer in customers:
			if not customer["served"] and absf(float(customer["t"])-t) < 1.8: clear = false
		if clear:
			var choices: Array[int] = []
			for l in range(3):
				if absi(l-safe_lane) <= 1: choices.append(l)
			safe_lane = choices[rng.randi_range(0, choices.size()-1)]
			var blocked: Array[int] = []
			for l in range(3):
				if l != safe_lane: blocked.append(l)
			if rng.randf() > 0.46: blocked.remove_at(rng.randi_range(0, 1))
			var kinds: Array[int] = []
			for l in blocked:
				kinds.append(rng.randi_range(0, 1))
			hazards.append({"t":t, "d":distance_at(t), "lanes":blocked, "kinds":kinds})
		var difficulty := clampf(t / DURATION, 0, 1)
		next_hazard_time += rng.randf_range(lerpf(0.65, 0.46, difficulty), lerpf(1.35, 0.96, difficulty))

func end() -> void:
	running = false
	visible = false

func resume_after_cutscene() -> void:
	if not slipping and finish_time < 0:
		running = true
		queue_redraw()

func steer(which: String) -> void:
	if not running or slipping or finish_time >= 0: return
	if which == "left": lane = maxi(0, lane-1)
	if which == "right": lane = mini(2, lane+1)

func served_count() -> int:
	var count := 0
	for customer in customers:
		if customer["served"]: count += 1
	return count

func relocate(customer: Dictionary) -> void:
	var t := maxf(elapsed+rng.randf_range(12, 19), next_hazard_time+3)
	while true:
		var clear := true
		for other in customers:
			if other != customer and not other["served"] and absf(float(other["t"])-t) < 2: clear = false
		if clear: break
		t += 0.4
	customer["t"] = t
	customer["lane"] = rng.randi_range(0, 2)
	fill_hazards(t+3)

func advance(delta: float) -> void:
	if not running: return
	if slipping:
		slip_time += delta
		queue_redraw()
		if slip_time >= 1.6:
			running = false
			failed.emit()
		return
	speech_left = maxf(0, speech_left-delta)
	serve_flash = maxf(0, serve_flash-delta)
	if finish_time >= 0 and elapsed >= finish_time:
		serve_flash = 0
		if speech_left <= 0:
			running = false
			progress_changed.emit(100)
			finished.emit()
		queue_redraw()
		return
	var previous := elapsed
	elapsed += delta
	speed = speed_at(elapsed)
	distance = distance_at(elapsed)
	lane_visual = move_toward(lane_visual, 0.55, 3*delta) if finish_time >= 0 else move_toward(lane_visual, float(lane), 12*delta)
	fill_hazards(elapsed+8)
	if not pre_last_customer_shown and served_count() >= TOTAL - 1:
		for customer in customers:
			if not customer["served"] and elapsed >= float(customer["t"]) - 0.9:
				pre_last_customer_shown = true
				running = false
				pre_last_customer.emit()
				queue_redraw()
				return
	while hazard_index < hazards.size() and float(hazards[hazard_index]["t"]) < previous:
		hazard_index += 1
	if finish_time < 0:
		for i in range(hazard_index, mini(hazard_index+4, hazards.size())):
			var h: Dictionary = hazards[i]
			if float(h["t"]) > elapsed: break
			if h["lanes"].has(roundi(lane_visual)):
				var j: int = h["lanes"].find(roundi(lane_visual))
				crash_kind = int(h["kinds"][j])
				slipping = true
				slip_time = 0
				speech = "باب‌اسفنجی روی زمین لیز خورد!" if crash_kind == 1 else "باب‌اسفنجی به بشکه برخورد کرد!"
				speech_left = 1.6
				sound.emit("bad")
				queue_redraw()
				return
	for i in range(customers.size()):
		var customer: Dictionary = customers[i]
		if customer["served"]: continue
		if absf(elapsed-float(customer["t"])) < 0.18 and absf(lane_visual-float(customer["lane"])) < 0.55:
			customer["served"] = true
			last_customer = i
			serve_flash = 0.6
			if unused_lines.is_empty():
				unused_lines = LINES.duplicate()
				unused_lines.shuffle()
			speech = str(unused_lines.pop_back())
			speech_left = rng.randf_range(2.4, 3.3)
			sound.emit("good")
		elif elapsed > float(customer["t"])+0.18:
			relocate(customer)
	if elapsed >= DURATION and served_count() == TOTAL and finish_time < 0:
		finish_time = elapsed+4
	if finish_time >= 0 and elapsed >= finish_time:
		speech = END_LINE
		speech_left = 9
		sound.emit("good")
	progress_changed.emit(mini(99, int(elapsed/DURATION*100)))
	queue_redraw()

func revive() -> void:
	elapsed = maxf(0, elapsed-1.8)
	distance = distance_at(elapsed)
	hazard_index = 0
	while hazard_index < hazards.size() and float(hazards[hazard_index]["t"]) < elapsed:
		hazard_index += 1
	slipping = false
	slip_time = 0
	speech_left = 0
	running = true
	queue_redraw()

func scale_at(z: float) -> float:
	return 1.0/(1.0+maxf(z, 0)/550.0)

func project_lane(l: float, z: float) -> Vector2:
	var s := scale_at(z)
	return Vector2(480+(l-1)*210*s, 142+345*s)

func _draw() -> void:
	draw_floor()
	var offset := fmod(distance, 850.0)
	for i in range(6, -1, -1):
		if low_quality and i%2 == 0: continue
		var z := i*850.0+180-offset
		if z < 0: continue
		var s := scale_at(z)
		for l in [-1.7, 3.7]:
			var p := project_lane(l, z)
			if p.x+100*s < 0 or p.x-100*s > 960: continue
			draw_texture_rect(BOOTH, Rect2(p+Vector2(-105,-105)*s, Vector2(210,138)*s), false)
	for customer in customers:
		if customer["served"]: continue
		var z := distance_at(float(customer["t"]))-distance
		if z < -90 or z > speed*4: continue
		var s := scale_at(z)
		var p := project_lane(float(customer["lane"]), z)
		var look := int(customer["look"])
		var visual_scale := s * lerpf(1.0, 1.5, clampf(z/2400, 0, 1))
		draw_texture_rect_region(CUSTOMERS, Rect2(p+Vector2(-54,-116)*visual_scale, Vector2(108,121)*visual_scale), Rect2((look%5)*170, floori(look/5.0)*190, 170, 190))
	for i in range(mini(hazard_index+5, hazards.size()-1), hazard_index-1, -1):
		var h: Dictionary = hazards[i]
		var lead := float(h["t"])-elapsed
		if lead < -0.15 or lead > 0.95 or (finish_time >= 0 and float(h["t"]) > finish_time-4): continue
		var z := float(h["d"])-distance
		for j in range(h["lanes"].size()):
			draw_hazard(project_lane(float(h["lanes"][j]), z), scale_at(z), int(h["kinds"][j]), lead)
	if finish_time >= 0:
		var z := distance_at(finish_time)-distance
		var s := scale_at(z)
		var p := project_lane(1, z)
		draw_texture_rect(KRABS, Rect2(p+Vector2(-66,-132)*s, Vector2(132,132)*s), false)
	draw_hero()

func draw_floor() -> void:
	var seams := PackedVector2Array()
	var grain := PackedVector2Array()
	for plank in range(9):
		var left := -1.25+plank*0.5
		seams.append(project_lane(left, 3300))
		seams.append(project_lane(left, 0))
		var shift := fmod(distance+float(plank%2)*155, 310)
		var cell := floori((distance+float(plank%2)*155)/310)
		for i in range(11, -1, -1):
			var z := i*310.0-shift
			if z < 0: continue
			seams.append(project_lane(left, z))
			seams.append(project_lane(left+0.5, z))
			if not low_quality:
				var n := fposmod(sin(float((cell+i)*71+plank*113))*43758.5, 1)
				var l := left+0.10+n*0.29
				grain.append(project_lane(l, z+45))
				grain.append(project_lane(l+0.02, z+135+n*55))
	if seams.size() > 0: draw_multiline(seams, Color("#244c42"), 2.0, true)
	if grain.size() > 0: draw_multiline(grain, Color(0.55, 0.86, 0.76, 0.28), 1.6, true)
	draw_line(project_lane(-0.75, 3300), project_lane(-0.75, 0), Color("#f2d28a"), 3.6, true)
	draw_line(project_lane(2.75, 3300), project_lane(2.75, 0), Color("#f2d28a"), 3.6, true)

func draw_hazard(p: Vector2, s: float, kind: int, lead: float) -> void:
	if kind == 1:
		draw_set_transform(p, 0, Vector2(1, 0.30))
		draw_circle(Vector2.ZERO, 48*s, Color(1.0, 0.45, 0.35, 0.22), true, -1, true)
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(SAUCE, Rect2(p+Vector2(-50,-18)*s, Vector2(100,33)*s), false)
	else:
		var urgency := 1.0 - clampf(lead / 0.95, 0.0, 1.0)
		var ring_col := Color("#ffd859").lerp(Color("#ff5b5b"), urgency)
		draw_set_transform(p, 0, Vector2(1, 0.27))
		draw_circle(Vector2.ZERO, 44*s, Color(0.08, 0.16, 0.13, 0.62), true, -1, true)
		if not low_quality:
			draw_arc(Vector2.ZERO, 48*s*(0.90+0.14*sin(elapsed*16.0)), 0, TAU, 22, Color(ring_col.r, ring_col.g, ring_col.b, 0.72), maxf(1.8, 4.2*s), true)
		draw_set_transform(Vector2.ZERO)
		var rise := clampf((0.62-lead)/0.42, 0, 1)
		if rise <= 0: return
		draw_set_transform(p+Vector2(0,-40*s), (1-rise)*0.6)
		draw_texture_rect(BARREL, Rect2(-34*s,-52*s,68*s,84*s), false)
		draw_set_transform(Vector2.ZERO)

func draw_hero() -> void:
	var p := Vector2(480+(lane_visual-1)*210, 487)
	# Grounded contact shadow beneath SpongeBob.
	draw_set_transform(Vector2(p.x, 492), 0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, 46.0, Color(0.05, 0.14, 0.12, 0.44), true, -1, true)
	draw_set_transform(Vector2.ZERO)
	var bob := absf(sin(elapsed*16.0))*6.5 if not slipping else 0.0
	var steer_amt := clampf(absf(lane_visual - float(lane)), 0.0, 1.0)
	var tilt := clampf((lane_visual-float(lane))*0.13, -0.14, 0.14)
	if slipping:
		tilt = sin(slip_time*13)*0.55+slip_time*1.8 if crash_kind == 1 else sin(slip_time*22)*0.45
	var sx := 1.0 + steer_amt * 0.07 if not slipping else 1.0
	var sy := 1.0 - steer_amt * 0.06 if not slipping else 1.0
	draw_set_transform(p+Vector2(0,-bob), tilt, Vector2(sx, sy))
	draw_texture_rect(HERO, Rect2(-52,-142,104,142), false)
	if served_count() < TOTAL:
		draw_texture_rect(TRAY, Rect2(10,-93,86,48), false)
	draw_set_transform(Vector2.ZERO)
	if serve_flash > 0 and last_customer >= 0:
		var customer: Dictionary = customers[last_customer]
		var flash_pos := project_lane(float(customer["lane"]), 0)
		draw_arc(flash_pos-Vector2(0, 40), 30+(0.6-serve_flash)*55, 0, TAU, 24, Color(1.0, 0.88, 0.35, serve_flash), 4.5, true)
