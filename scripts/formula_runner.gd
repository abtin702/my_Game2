extends Node2D

signal finished
signal failed
signal progress_changed(value: int)
signal sound(which: String)

const ROOM := preload("res://assets/formula_restaurant.svg")
const CITY := preload("res://assets/formula_city.svg")
const HERO := preload("res://assets/plankton_reference.png")
const SCROLL := preload("res://assets/formula_scroll.svg")
const WALKER := preload("res://assets/formula_walker.svg")
const BARREL := preload("res://assets/service_barrel.svg")
const GUM := preload("res://assets/formula_gum.svg")
const CARS := [preload("res://assets/boatmobile_0.svg"), preload("res://assets/boatmobile_1.svg"), preload("res://assets/boatmobile_2.svg")]
const PARKED_CARS := [preload("res://assets/boatmobile_parked_0.svg"), preload("res://assets/boatmobile_parked_1.svg"), preload("res://assets/boatmobile_parked_2.svg")]
const CHUM := preload("res://assets/formula_chum.svg")
const POLICE := preload("res://assets/formula_police.svg")
const KRABS := preload("res://assets/mr_krabs.png")
const BOOTH := preload("res://assets/formula_table.svg")
const DINER := preload("res://assets/service_customers.svg")
const TRAY := preload("res://assets/service_tray.svg")
const BUILDINGS := [preload("res://assets/bikini_house_0.svg"), preload("res://assets/bikini_tower_0.svg"), preload("res://assets/bikini_office.svg"), preload("res://assets/bikini_tower_1.svg"), preload("res://assets/bikini_house_1.svg")]
const DURATION := 145.0
const HALF := DURATION/2
const START_SPEED := 1600.0
const TOP_SPEED := 4100.0

var rng := RandomNumberGenerator.new()
var running := false
var crashing := false
var crash_time := 0.0
var elapsed := 0.0
var distance := 0.0
var speed := START_SPEED
var lane := 1
var lane_visual := 1.0
var phase := 0 # 0 restaurant, 1 explosion, 2 city, 3 arrest
var scene_time := 0.0
var hazards: Array = []
var hazard_index := 0
var scenery: Array = []
var caption := ""
var low_quality := false

func _ready() -> void:
	visible = false

func speed_at(t: float) -> float:
	return lerpf(START_SPEED, TOP_SPEED, pow(clampf(t/DURATION, 0, 1), 0.70))

func distance_at(t: float) -> float:
	var u := clampf(t/DURATION, 0, 1)
	return START_SPEED*minf(t, DURATION)+(TOP_SPEED-START_SPEED)*DURATION*pow(u, 1.70)/1.70+TOP_SPEED*maxf(0, t-DURATION)

func begin() -> void:
	rng.randomize()
	elapsed = 0
	distance = 0
	speed = START_SPEED
	lane = 1
	lane_visual = 1
	phase = 0
	scene_time = 0
	crash_time = 0
	crashing = false
	caption = ""
	hazard_index = 0
	hazards.clear()
	scenery.clear()
	var t := 3.0
	var safe := 1
	while t < DURATION-3:
		if absf(t-HALF) > 3:
			var choices: Array[int] = []
			for l in range(3):
				if absi(l-safe) <= 1: choices.append(l)
			safe = choices[rng.randi_range(0, choices.size()-1)]
			var blocked: Array[int] = []
			for l in range(3):
				if l != safe: blocked.append(l)
			if rng.randf() > 0.25: blocked.remove_at(rng.randi_range(0, 1))
			var kinds: Array[int] = []
			for l in blocked:
				kinds.append(rng.randi_range(0, 1) if t < HALF else rng.randi_range(2, 3))
			hazards.append({"t":t, "d":distance_at(t), "lanes":blocked, "kinds":kinds,
				"from":rng.randi_range(0, 2), "warning":rng.randf_range(0.82, 1.05)})
		var difficulty := t/DURATION
		t += rng.randf_range(lerpf(0.72, 0.50, difficulty), lerpf(1.38, 0.98, difficulty))
	for i in range(2800):
		scenery.append({"kind":rng.randi_range(0, 4), "height":rng.randf_range(0.85, 1.3),
			"look":rng.randi_range(0, 9), "tint":Color.from_hsv(rng.randf_range(0.08, 0.55), 0.13, 1)})
	running = true
	visible = true
	progress_changed.emit(0)
	queue_redraw()

func end() -> void:
	running = false
	visible = false

func steer(which: String) -> void:
	if not running or crashing or phase in [1, 3]: return
	if which == "left": lane = maxi(0, lane-1)
	if which == "right": lane = mini(2, lane+1)

func advance(delta: float) -> void:
	if not running: return
	if crashing:
		crash_time += delta
		queue_redraw()
		if crash_time >= 1.6:
			running = false
			failed.emit()
		return
	if phase in [1, 3]:
		scene_time += delta
		if phase == 1 and scene_time >= 4.5:
			phase = 2
			scene_time = 0
			lane = 1
			lane_visual = 1
			caption = ""
		elif phase == 3 and scene_time >= 8:
			running = false
			progress_changed.emit(100)
			finished.emit()
		queue_redraw()
		return
	var previous := elapsed
	elapsed = minf(DURATION, elapsed+delta)
	speed = speed_at(elapsed)
	distance = distance_at(elapsed)
	lane_visual = move_toward(lane_visual, float(lane), 12*delta)
	while hazard_index < hazards.size() and float(hazards[hazard_index]["t"]) < previous:
		hazard_index += 1
	for i in range(hazard_index, mini(hazard_index+4, hazards.size())):
		var h: Dictionary = hazards[i]
		if float(h["t"]) > elapsed: break
		if h["lanes"].has(roundi(lane_visual)):
			crashing = true
			crash_time = 0
			caption = "فرمول از دست پلانکتون افتاد!"
			sound.emit("bad")
			queue_redraw()
			return
	if phase == 0 and elapsed >= HALF:
		phase = 1
		scene_time = 0
		caption = "آقای خرچنگ چام باکت را منفجر کرد!"
		sound.emit("boom")
	elif phase == 2 and elapsed >= DURATION:
		phase = 3
		scene_time = 0
		caption = "پلیس‌ها پلانکتون را دستبند زدند و آقای خرچنگ فرمول را پس گرفت."
		sound.emit("good")
	progress_changed.emit(mini(99, int(elapsed/DURATION*100)))
	queue_redraw()

func revive() -> void:
	elapsed = maxf(0, elapsed-2)
	distance = distance_at(elapsed)
	hazard_index = 0
	while hazard_index < hazards.size() and float(hazards[hazard_index]["t"]) < elapsed:
		hazard_index += 1
	crashing = false
	crash_time = 0
	caption = ""
	running = true
	queue_redraw()

func scale_at(z: float) -> float:
	return 1.0/(1.0+maxf(z, 0)/550.0)

func project_lane(l: float, z: float) -> Vector2:
	var s := scale_at(z)
	return Vector2(480+(l-1)*210*s, 142+345*s)

func _draw() -> void:
	draw_texture_rect(CITY if phase != 0 else ROOM, Rect2(0, 0, 960, 540), false)
	if phase == 1:
		draw_explosion()
		return
	if phase == 3:
		draw_arrest()
		return
	if phase >= 2: draw_city()
	else: draw_restaurant()
	for i in range(mini(hazard_index+5, hazards.size()-1), hazard_index-1, -1):
		var h: Dictionary = hazards[i]
		var lead := float(h["t"])-elapsed
		if lead < -0.15 or lead > float(h["warning"]): continue
		var z := float(h["d"])-distance
		for j in range(h["lanes"].size()):
			draw_obstacle(float(h["lanes"][j]), z, int(h["kinds"][j]), lead, float(h["warning"]), int(h["from"]))
	draw_actor(Vector2(480+(lane_visual-1)*210, 487))

func draw_restaurant() -> void:
	# The painted room is the backdrop. Only the floor and the wall join get depth detail.
	draw_colored_polygon(PackedVector2Array([Vector2(0,0), Vector2(960,0), Vector2(960,150),
		Vector2(480,118), Vector2(0,150)]), Color(1.0, 0.82, 0.55, 0.05))
	var join := PackedVector2Array()
	for i in range(11):
		join.append(project_lane(-1.7+i*0.6, 2400))
	for i in range(10, -1, -1):
		join.append(project_lane(-1.7+i*0.6, 1500))
	draw_colored_polygon(join, Color(0.03, 0.06, 0.04, 0.10))
	var wood_colors := [Color("#7d9a66"), Color("#6f8c58"), Color("#83a06b"), Color("#75925e")]
	var grain := PackedVector2Array()
	for plank in range(9):
		var left := -1.2+plank*0.5
		draw_colored_polygon(PackedVector2Array([project_lane(left,2600), project_lane(left+0.5,2600),
			project_lane(left+0.5,0), project_lane(left,0)]), wood_colors[plank%4])
		if not low_quality:
			for j in range(9):
				var z := j*240.0-fmod(distance,240)
				if z < 0: continue
				var n := fposmod(sin(float(floori(distance/240)+j)*31+plank*19)*43758.5, 1)
				var lane_edge := left+0.07+n*0.30
				grain.append(project_lane(lane_edge,z))
				grain.append(project_lane(lane_edge+0.012,z+70+n*60))
	if grain.size() > 0: draw_multiline(grain, Color("#5b7749"), 1.5, false)
	var seams := PackedVector2Array()
	var nails := PackedVector2Array()
	for plank in range(9):
		var l := -1.2+plank*0.5
		seams.append(project_lane(l, 2600))
		seams.append(project_lane(l, 0))
		var offset := fmod(distance+float(plank%2)*155, 310)
		for i in range(11, -1, -1):
			var z := i*310.0-offset
			if z < 0: continue
			seams.append(project_lane(l, z))
			seams.append(project_lane(l+0.5, z))
			var p := project_lane(l+0.07, z+12)
			var s := scale_at(z)
			nails.append(p)
			nails.append(p+Vector2(3, -1)*s)
	if seams.size() > 0: draw_multiline(seams, Color("#557141"), 1.5, false)
	if nails.size() > 0: draw_multiline(nails, Color("#b1b19a"), 3, false)
	var offset := fmod(distance, 900)
	var cell := floori(distance/900)
	for i in range(6, -1, -1):
		if low_quality and i%2 == 0: continue
		var z := i*900.0+170-offset
		if z < 0: continue
		var s := scale_at(z)
		if low_quality and s < 0.22: continue
		for side in [-1, 1]:
			var data: Dictionary = scenery[posmod((cell+i)*2+(0 if side < 0 else 1), scenery.size())]
			var p := project_lane(1+side*2.15, z)
			if p.x+110*s < 0 or p.x-110*s > 960: continue
			var look := int(data["look"])
			draw_texture_rect_region(DINER, Rect2(p+Vector2(-64,-136)*s, Vector2(128,140)*s), Rect2((look%5)*170, floori(look/5.0)*190, 170, 190))
			draw_texture_rect(BOOTH, Rect2(p+Vector2(-110,-75)*s, Vector2(220,110)*s), false)
			draw_texture_rect(TRAY, Rect2(p+Vector2(-27,-41)*s, Vector2(54,30)*s), false)
			if not low_quality:
				var bite: float = (sin(elapsed*2.2+i+side)+1)*0.5
				draw_texture_rect_region(TRAY, Rect2(p+Vector2(-13,-31-bite*29)*s, Vector2(24,18)*s), Rect2(18,36,59,45))

func draw_city() -> void:
	for i in range(13):
		var h := float(44+(i*37)%42)
		draw_texture_rect(BUILDINGS[1+i%3], Rect2(i*82-42, 190-h, h*0.8, h), false, Color("#a5c5c6"))
	draw_colored_polygon(PackedVector2Array([project_lane(-0.78, 3300), project_lane(2.78, 3300),
		Vector2(943, 540), Vector2(17, 540)]), Color("#515e64"))
	for side in [-1, 1]:
		var curb: float = 1.0+float(side)*1.78
		var back: float = 1.0+float(side)*4.2
		draw_colored_polygon(PackedVector2Array([project_lane(curb, 3300), project_lane(back, 3300), project_lane(back, 0), project_lane(curb, 0)]), Color("#b5b28a"))
		draw_line(project_lane(curb, 3300), project_lane(curb, 0), Color("#c1bba0"), 4, true)
	var offset := fmod(distance, 130)
	var lines := PackedVector2Array()
	for i in range(25, -1, -1):
		var z := i*130.0-offset
		if z < 0: continue
		for l in [0.5, 1.5]:
			lines.append(project_lane(l, z))
			lines.append(project_lane(l, z+58))
	if lines.size() > 0: draw_multiline(lines, Color("#fff3cf"), 3.2, false)
	if not low_quality:
		var grain := PackedVector2Array()
		var grain_cell := floori(distance/100)
		for i in range(18):
			var z := i*100.0-fmod(distance, 100)
			if z < 0: continue
			for j in range(4):
				var n := fposmod(sin(float((grain_cell+i)*37+j*83))*43758.5, 1)
				var p := project_lane(-0.55+n*3.1, z)
				grain.append(p)
				grain.append(p+Vector2(7,-1)*scale_at(z))
		if grain.size() > 0: draw_multiline(grain, Color("#647075"), 2, true)
	var cell := floori(distance/650)
	for i in range(6, -1, -1):
		var z := i*650.0+220-fmod(distance, 650)
		if z < 0: continue
		var s := scale_at(z)
		if low_quality and s < 0.23: continue
		for side in range(2):
			var data: Dictionary = scenery[posmod((cell+i)*2+side, scenery.size())]
			var p := project_lane(-0.9 if side == 0 else 2.9, z)
			var size: float = float(data["height"])
			var kind := int(data["kind"])
			var tall := 245.0 if kind in [0, 4] else 380.0
			var wide := 310.0 if kind in [0, 4] else 325.0
			draw_texture_rect(BUILDINGS[kind], Rect2(p+Vector2(-wide/2,-tall)*s*size, Vector2(wide,tall)*s*size), false, data["tint"])
			if int(data["kind"]) >= 2:
				var car := project_lane(-0.72 if side == 0 else 2.72, z+70)
				draw_texture_rect(PARKED_CARS[posmod(cell+i+side, 3)], Rect2(car+Vector2(-54,-33)*s, Vector2(108,61)*s), false)

func draw_obstacle(l: float, z: float, kind: int, lead: float, warning: float, from: int) -> void:
	var s := scale_at(z)
	var p := project_lane(l, z)
	if kind == 3:
		draw_texture_rect(GUM, Rect2(p+Vector2(-54,-18)*s, Vector2(108,36)*s), false)
		return
	var urgency := 1.0 - clampf(lead / maxf(warning, 0.01), 0.0, 1.0)
	var ring_col := Color("#ffd859").lerp(Color("#ff5b5b"), urgency)
	draw_set_transform(p, 0, Vector2(1, 0.28))
	draw_circle(Vector2.ZERO, (64 if kind == 1 else 42)*s, Color(0.08, 0.14, 0.16, 0.62), true, -1, true)
	if not low_quality:
		draw_arc(Vector2.ZERO, (68 if kind == 1 else 46)*s*(0.90+0.14*sin(elapsed*17.0)), 0, TAU, 22, Color(ring_col.r, ring_col.g, ring_col.b, 0.72), maxf(1.8, 4.2*s), true)
	draw_set_transform(Vector2.ZERO)
	if kind == 0:
		draw_set_transform(p-Vector2(0, 32*s), (warning-lead)*4)
		draw_texture_rect(BARREL, Rect2(-35*s,-45*s,70*s,85*s), false)
		draw_set_transform(Vector2.ZERO)
	elif kind == 1:
		var walk_l := lerpf(float(from), l, clampf((warning-lead)/(warning*0.78), 0, 1))
		p = project_lane(walk_l, z)
		var bob := sin(elapsed*13)*2*s
		draw_texture_rect(WALKER, Rect2(p+Vector2(-59,-175)*s+Vector2(0,bob), Vector2(118,175)*s), false)
	else:
		draw_texture_rect(CARS[posmod(from, 3)], Rect2(p+Vector2(-80,-75)*s, Vector2(160,90)*s), false)

func draw_actor(p: Vector2) -> void:
	# Grounded contact shadow beneath Plankton.
	draw_set_transform(Vector2(p.x, p.y + 4), 0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, 24.0, Color(0.05, 0.14, 0.16, 0.45), true, -1, true)
	draw_set_transform(Vector2.ZERO)
	# High-speed comic dash puffs behind Plankton.
	if not low_quality and not crashing:
		for k in range(2):
			var t := fmod(elapsed * 4.5 + float(k) * 0.5, 1.0)
			draw_circle(Vector2(p.x + (-10.0 if k == 0 else 10.0), p.y + t * 14.0), lerpf(3.0, 7.5, t), Color(0.92, 0.99, 0.96, (1.0 - t) * 0.48), true, -1, true)
	var bob := absf(sin(elapsed*19.0))*5.5 if not crashing else 0.0
	var steer_amt := clampf(absf(lane_visual - float(lane)), 0.0, 1.0)
	var tilt := clampf((lane_visual-float(lane))*0.16, -0.18, 0.18) if not crashing else crash_time*3.2
	var sx := 1.0 + steer_amt * 0.09 if not crashing else 1.0
	var sy := 1.0 - steer_amt * 0.08 if not crashing else 1.0
	draw_set_transform(p+Vector2(0,-bob), tilt, Vector2(sx, sy))
	draw_texture_rect(HERO, Rect2(-29,-74,58,74), false)
	if not crashing:
		draw_texture_rect(SCROLL, Rect2(12,-43,26,32), false)
	draw_set_transform(Vector2.ZERO)
	if crashing:
		draw_texture_rect(SCROLL, Rect2(p.x+25+crash_time*44, p.y-52-crash_time*35+crash_time*crash_time*20, 26, 32), false)

func draw_explosion() -> void:
	var u := clampf(scene_time/4.5, 0, 1)
	draw_city()
	draw_texture_rect(CHUM, Rect2(300, 112, 360, 300), false)
	draw_string(ThemeDB.fallback_font, Vector2(394, 293), "CHUM", HORIZONTAL_ALIGNMENT_CENTER, 172, 21, Color("#e75d4b"))
	draw_string(ThemeDB.fallback_font, Vector2(394, 313), "BUCKET", HORIZONTAL_ALIGNMENT_CENTER, 172, 21, Color("#e75d4b"))
	if scene_time < 1.8:
		draw_texture_rect(KRABS, Rect2(675, 245, 140, 140), false)
	if scene_time > 0.95:
		var burst := minf(1, (scene_time-0.95)*2)
		var flash := PackedVector2Array()
		for i in range(32):
			var a := i*TAU/32
			var r := (124 if i%2 == 0 else 66)*burst
			flash.append(Vector2(480+cos(a)*r, 255+sin(a)*r*0.78))
		draw_colored_polygon(flash, Color("#ff6a3d"))
		var inner_flash := PackedVector2Array()
		for i in range(24):
			var a := i*TAU/24
			var r := (84 if i%2 == 0 else 48)*burst
			inner_flash.append(Vector2(480+cos(a)*r, 255+sin(a)*r*0.78))
		draw_colored_polygon(inner_flash, Color("#ffd859"))
		draw_circle(Vector2(480, 255), 42*burst, Color("#fff8cc"), true, -1, true)
		for i in range(26):
			var a := i*TAU/26
			var r := (35+(i*37)%120)*burst
			var p := Vector2(480+cos(a)*r, 255+sin(a)*r*0.65-scene_time*12)
			var size := (13+i%5*4)*burst*minf(1, (scene_time-0.95)*0.8)
			draw_circle(p, size, Color("#796f65") if i%3 else Color("#bd8053"), true, -1, true)
			draw_circle(p-Vector2(3, 5), size*0.67, Color("#9b8e7c") if i%3 else Color("#e0a76a"), true, -1, true)
		draw_rect(Rect2(0, 0, 960, 540), Color(1,0.78,0.48,maxf(0, 0.35-scene_time*0.13)))
	draw_actor(Vector2(300+u*720, 487))

func draw_arrest() -> void:
	draw_texture_rect(CITY, Rect2(0, 0, 960, 540), false)
	draw_city()
	draw_texture_rect(POLICE, Rect2(345, 298, 115, 165), false)
	draw_texture_rect(POLICE, Rect2(500, 298, 115, 165), false, Color("#c1d9cb"))
	draw_texture_rect(HERO, Rect2(452, 405, 55, 75), false)
	# Cuffs and the recovered scroll are visible in the final scene.
	draw_arc(Vector2(460, 450), 7, 0, TAU, 18, Color("#cad1c6"), 3, true)
	draw_arc(Vector2(500, 450), 7, 0, TAU, 18, Color("#cad1c6"), 3, true)
	draw_line(Vector2(467, 450), Vector2(493, 450), Color("#cad1c6"), 2, true)
	var reach := clampf((scene_time-1.5)/3, 0, 1)
	draw_texture_rect(KRABS, Rect2(635, 300, 150, 150), false)
	draw_texture_rect(SCROLL, Rect2(475+reach*215, 403-sin(reach*PI)*70, 27, 34), false)
