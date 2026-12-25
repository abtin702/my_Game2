extends Node2D

signal finished
signal failed
signal progress_changed(value: int)
signal sound(which: String)

const Backdrop := preload("res://scripts/jelly_backdrop.gd")
const HERO := preload("res://assets/sponge_character.png")
const PATRICK := preload("res://assets/jelly_patrick.svg")
const JELLY := preload("res://assets/field_jelly.svg")
const ELECTRIC := preload("res://assets/electric_jelly.svg")
const SHELL := preload("res://assets/field_shell.svg")
const PLANTS := preload("res://assets/jelly_plants.svg")
const DURATION := 135.0
const START_SPEED := 1050.0
const TOP_SPEED := 2650.0
const TOTAL := 9

var scenery := Backdrop.new()
var rng := RandomNumberGenerator.new()
var running := false
var shocked := false
var shock_time := 0.0
var elapsed := 0.0
var distance := 0.0
var speed := START_SPEED
var lane := 1
var lane_visual := 1.0
var hazards: Array = []
var jellies: Array = []
var plants: Array = []
var hazard_index := 0
var next_hazard_time := 3.0
var safe_lane := 1
var finish_time := -1.0
var low_quality := false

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
	shocked = false
	shock_time = 0
	finish_time = -1
	hazard_index = 0
	next_hazard_time = 3
	safe_lane = 1
	hazards.clear()
	jellies.clear()
	plants.clear()
	for i in range(TOTAL):
		var t := 24.0 + i*32.0 + rng.randf_range(-3, 3)
		jellies.append({"t":t, "lane":rng.randi_range(0, 2), "collected":false})
	fill_hazards(12)
	for i in range(2200):
		var plant_type := 0 if rng.randf() < 0.55 else rng.randi_range(1, 2)
		plants.append([plant_type, rng.randf_range(1.0, 2.0), rng.randf_range(2.0, 3.4)])
	running = true
	visible = true
	progress_changed.emit(0)
	queue_redraw()

func fill_hazards(until: float) -> void:
	while next_hazard_time < until:
		var t := next_hazard_time
		var clear := true
		for jelly in jellies:
			if not jelly["collected"] and absf(float(jelly["t"])-t) < 1.8:
				clear = false
		if clear:
			var choices: Array[int] = []
			for l in range(3):
				if absi(l-safe_lane) <= 1: choices.append(l)
			safe_lane = choices[rng.randi_range(0, choices.size()-1)]
			var blocked: Array[int] = []
			for l in range(3):
				if l != safe_lane: blocked.append(l)
			if rng.randf() > 0.46:
				blocked.remove_at(rng.randi_range(0, 1))
			var kinds: Array[int] = []
			for l in blocked:
				kinds.append(rng.randi_range(0, 2))
			hazards.append({"t":t, "d":distance_at(t), "lanes":blocked, "kinds":kinds})
		var difficulty := clampf(t / DURATION, 0, 1)
		next_hazard_time += rng.randf_range(lerpf(0.85, 0.55, difficulty), lerpf(1.65, 1.18, difficulty))

func end() -> void:
	running = false
	visible = false

func steer(which: String) -> void:
	if not running or shocked: return
	if which == "left": lane = maxi(0, lane-1)
	if which == "right": lane = mini(2, lane+1)

func count_collected() -> int:
	var count := 0
	for jelly in jellies:
		if jelly["collected"]: count += 1
	return count

func relocate(jelly: Dictionary) -> void:
	var t := maxf(elapsed + rng.randf_range(12, 18), next_hazard_time+3)
	while true:
		var clear := true
		for other in jellies:
			if other != jelly and not other["collected"] and absf(float(other["t"])-t) < 2:
				clear = false
		if clear: break
		t += 0.4
	jelly["t"] = t
	jelly["lane"] = rng.randi_range(0, 2)
	fill_hazards(t+3)

func advance(delta: float) -> void:
	if not running: return
	if shocked:
		shock_time += delta
		queue_redraw()
		if shock_time >= 1.5:
			running = false
			failed.emit()
		return
	var previous := elapsed
	elapsed += delta
	speed = speed_at(elapsed)
	distance = distance_at(elapsed)
	lane_visual = move_toward(lane_visual, float(lane), 12*delta)
	fill_hazards(elapsed+8)
	while hazard_index < hazards.size() and float(hazards[hazard_index]["t"]) < previous:
		hazard_index += 1
	if finish_time < 0:
		for i in range(hazard_index, mini(hazard_index+4, hazards.size())):
			var h: Dictionary = hazards[i]
			if float(h["t"]) > elapsed: break
			if h["lanes"].has(roundi(lane_visual)):
				shocked = true
				shock_time = 0
				sound.emit("electric")
				queue_redraw()
				return
	for jelly in jellies:
		if jelly["collected"]: continue
		if absf(elapsed-float(jelly["t"])) < 0.18 and absf(lane_visual-float(jelly["lane"])) < 0.55:
			jelly["collected"] = true
			sound.emit("good")
		elif elapsed > float(jelly["t"])+0.18:
			relocate(jelly)
	if elapsed >= DURATION and count_collected() == TOTAL and finish_time < 0:
		finish_time = elapsed+4
	progress_changed.emit(mini(99, int(elapsed/DURATION*100)))
	if finish_time >= 0 and elapsed >= finish_time:
		running = false
		progress_changed.emit(100)
		finished.emit()
	queue_redraw()

func revive() -> void:
	elapsed = maxf(0, elapsed-1.8)
	distance = distance_at(elapsed)
	hazard_index = 0
	while hazard_index < hazards.size() and float(hazards[hazard_index]["t"]) < elapsed:
		hazard_index += 1
	shocked = false
	shock_time = 0
	running = true
	queue_redraw()

func project_lane(l: float, z: float) -> Vector2:
	var s := scale_at(z)
	var bend := sin((distance+maxf(z, 0))/4800.0)*65*minf(maxf(z, 0)/1000, 1)
	return Vector2(480+(l-1)*210*s+bend, 142+345*s)

func scale_at(z: float) -> float:
	return 1.0/(1.0+maxf(z, 0)/550.0)

func _draw() -> void:
	draw_trail()
	var cell := floori(distance/500)
	for i in range(9, -1, -1):
		var index := posmod(cell+i, plants.size())
		var data: Array = plants[index]
		var z := i*500.0+150-fmod(distance, 500.0)
		if z < 0: continue
		var s := scale_at(z)
		for side in [-1, 1]:
			if low_quality and i%2 == 0: continue
			var p := project_lane(1+side*float(data[2]), z)
			draw_texture_rect_region(PLANTS, Rect2(p+Vector2(-65,-130)*s*float(data[1]), Vector2(130,130)*s*float(data[1])), Rect2(int(data[0])*160, 0, 160, 160))
			if not low_quality and z+220 >= 0:
				var q := project_lane(1+side*(float(data[2])+0.35), z+220)
				var qs := scale_at(z+220)*float(data[1])*0.75
				draw_texture_rect_region(PLANTS, Rect2(q+Vector2(-65,-130)*qs, Vector2(130,130)*qs), Rect2(0, 0, 160, 160))
	for i in range(mini(hazard_index+5, hazards.size()-1), hazard_index-1, -1):
		var h: Dictionary = hazards[i]
		var lead := float(h["t"])-elapsed
		if lead < -0.15 or lead > 0.95 or (finish_time >= 0 and float(h["t"]) > finish_time-4): continue
		var z := float(h["d"])-distance
		for j in range(h["lanes"].size()):
			draw_hazard(project_lane(float(h["lanes"][j]), z), scale_at(z), int(h["kinds"][j]), lead)
	for jelly in jellies:
		if jelly["collected"]: continue
		var z := distance_at(float(jelly["t"]))-distance
		if z < -90 or z > speed*4: continue
		var s := scale_at(z)
		var p := project_lane(float(jelly["lane"]), z)
		var visible_scale := s * lerpf(1.0, 1.65, clampf(z/2400, 0, 1))
		p.y -= (26+sin(elapsed*4.2+float(jelly["t"]))*6)*s
		draw_set_transform(p+Vector2(0, 26*s), 0, Vector2(1, 0.30))
		draw_circle(Vector2.ZERO, 36*s, Color("#ffd859", 0.36), true, -1, true)
		draw_arc(Vector2.ZERO, 40*s*(0.92+0.12*sin(elapsed*8.0)), 0, TAU, 20, Color("#fff3a6", 0.72), maxf(1.5, 3.0*s), true)
		draw_set_transform(Vector2.ZERO)
		draw_circle(p-Vector2(0, 10*s), 26*visible_scale, Color("#ff9bd2", 0.22), true, -1, true)
		draw_texture_rect(JELLY, Rect2(p+Vector2(-29,-47)*visible_scale, Vector2(58,69)*visible_scale), false)
	if finish_time >= 0:
		var z := distance_at(finish_time)-distance
		var s := scale_at(z)
		var p := project_lane(1, z)
		draw_texture_rect(PATRICK, Rect2(p+Vector2(-50,-115)*s, Vector2(100,115)*s), false)
	draw_hero()
	if shocked:
		draw_rect(Rect2(0, 0, 960, 540), Color(0.80, 0.72, 1.0, 0.20+0.14*absf(sin(shock_time*32))))

func draw_trail() -> void:
	draw_trail_layer(-0.92, 2.92, Color("#2f7a4d"))
	draw_trail_layer(-0.84, 2.84, Color("#4db86a"))
	draw_trail_layer(-0.71, 2.71, Color("#e8d392"))
	draw_trail_layer(-0.61, 2.61, Color("#b9d47d"))
	var offset := fmod(distance, 110.0)
	var marks := PackedVector2Array()
	for i in range(16, -1, -1):
		var z := i*110.0-offset
		if z < 0: continue
		var cell := floori((distance+z)/110)
		for j in range(5):
			var n := fposmod(sin(float(cell*31+j*97))*43758.5453, 1.0)
			var p := project_lane(-0.48+n*2.96, z)
			var s := scale_at(z)
			marks.append(p)
			marks.append(p+Vector2(5+n*10, -2)*s)
	if marks.size() > 0: draw_multiline(marks, Color("#8aad5f"), 2.2, true)

func draw_trail_layer(left: float, right: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(16, -1, -1):
		points.append(project_lane(left, i*375.0))
	points.append(Vector2(480+(left-1)*260, 540))
	points.append(Vector2(480+(right-1)*260, 540))
	for i in range(17):
		points.append(project_lane(right, i*375.0))
	draw_colored_polygon(points, color)

func draw_hazard(p: Vector2, s: float, kind: int, lead: float) -> void:
	var urgency := 1.0 - clampf(lead / 0.95, 0.0, 1.0)
	var ring_col := Color("#ffd859").lerp(Color("#ff5b5b"), urgency)
	draw_set_transform(p, 0, Vector2(1, 0.28))
	draw_circle(Vector2.ZERO, 40*s, Color(0.10, 0.22, 0.18, 0.62), true, -1, true)
	if not low_quality:
		draw_arc(Vector2.ZERO, 44*s*(0.90+0.15*sin(elapsed*16.0)), 0, TAU, 22, Color(ring_col.r, ring_col.g, ring_col.b, 0.72), maxf(1.8, 4.2*s), true)
	draw_set_transform(Vector2.ZERO)
	if kind == 2:
		p.y -= (24+sin(elapsed*6)*6)*s
		draw_set_transform(p, 0, Vector2(1, 0.65))
		draw_circle(Vector2.ZERO, 38*s, Color("#b98cff", 0.26), true, -1, true)
		draw_arc(Vector2.ZERO, 36*s*(0.92+0.14*sin(elapsed*18.0)), 0, TAU, 20, Color("#fff28c", 0.55), maxf(1.5, 2.8*s), true)
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(ELECTRIC, Rect2(p+Vector2(-30,-48)*s, Vector2(60,70)*s), false)
	else:
		var rise := clampf((0.58-lead)/0.38, 0, 1)
		if rise <= 0: return
		var lift := (1-rise)*230*s if kind == 0 else 0.0
		var sink := clampf((lead+0.12)/0.38, 0.12, 1) if lead < 0.26 else 1.0
		var h := 66*s*sink*(rise if kind == 1 else 1.0)
		draw_texture_rect(SHELL, Rect2(p+Vector2(-40*s,-h-lift), Vector2(80*s,h)), false)

func draw_hero() -> void:
	var p := Vector2(480+(lane_visual-1)*210, 487)
	# Grounded contact shadow beneath SpongeBob.
	draw_set_transform(Vector2(p.x, 492), 0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, 44.0, Color(0.06, 0.18, 0.12, 0.42), true, -1, true)
	draw_set_transform(Vector2.ZERO)
	# Energetic meadow foot puffs behind SpongeBob.
	if not low_quality and not shocked:
		for k in range(2):
			var t := fmod(elapsed * 3.8 + float(k) * 0.5, 1.0)
			var bx := p.x + (-18.0 if k == 0 else 18.0)
			var by := 486.0 + t * 18.0
			draw_circle(Vector2(bx, by), lerpf(4.0, 9.0, t), Color(0.95, 0.98, 0.85, (1.0 - t) * 0.42), true, -1, true)
	var bob := absf(sin(elapsed*15.5))*7.0 if not shocked else 0.0
	var steer_amt := clampf(absf(lane_visual - float(lane)), 0.0, 1.0)
	var tilt := sin(shock_time*48)*0.16 if shocked else clampf((lane_visual-float(lane))*0.13, -0.14, 0.14)
	var sx := 1.0 + steer_amt * 0.07 if not shocked else 1.0 + sin(shock_time*42)*0.05
	var sy := 1.0 - steer_amt * 0.06 if not shocked else 1.0 - sin(shock_time*42)*0.05
	draw_set_transform(p+Vector2(0,-bob), tilt, Vector2(sx, sy))
	draw_texture_rect(HERO, Rect2(-52,-142,104,142), false, Color("#c7c9f5") if shocked else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	if shocked:
		for i in range(6):
			var a := shock_time*18+i*TAU/6
			var q := p+Vector2(cos(a)*48, -68+sin(a)*60)
			draw_line(q, q+Vector2(9,-11), Color("#ffe96b"), 3.5, true)
