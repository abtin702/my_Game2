extends Node2D

signal finished
signal failed
signal progress_changed(value: int)
signal sound(which: String)

const Backdrop := preload("res://scripts/boat_backdrop.gd")
const FONT := preload("res://assets/fonts/Vazirmatn-Regular.ttf")
const TOWER := preload("res://assets/boat_school_tower.svg")
const BOAT := preload("res://assets/sponge_boat_empty.svg")
const SPONGE := preload("res://assets/sponge_character.png")
const REEF := preload("res://assets/reef_cluster.svg")
const ANCHOR := preload("res://assets/falling_anchor.svg")
const HAZARDS := preload("res://assets/road_hazards.svg")
const INDUSTRIAL := preload("res://assets/road_industrial.svg")
const PUFF := preload("res://assets/puff_passenger.svg")
const PUFF_ANGRY := preload("res://assets/puff_angry.svg")
const SCHOOL := preload("res://assets/driving_school.svg")
const PARKED := [preload("res://assets/boatmobile_parked_0.svg"), preload("res://assets/boatmobile_parked_1.svg"), preload("res://assets/boatmobile_parked_2.svg")]
const CITY := [
	preload("res://assets/bikini_house_0.svg"),
	preload("res://assets/bikini_tower_0.svg"),
	preload("res://assets/bikini_office.svg"),
	preload("res://assets/bikini_tower_1.svg"),
	preload("res://assets/bikini_house_1.svg")
]
const LAMP := preload("res://assets/city_lamp.svg")
const PEOPLE := preload("res://assets/city_people.svg")
const COURSE := 255000.0
const FIRST := 1250.0
const CITY_START := COURSE * 0.20
const CITY_BLOCK := 620.0
const START_SPEED := 1050.0
const TOP_SPEED := 2650.0
const PUFF_LINES := [
	["باب‌اسفنجی! تو رد شدی!", "گواهینامه‌ات رفت مرخصی، خودت هم برو دنبالش!"],
	["باب‌اسفنجی! مردود شدی!", "فرمان رو با قاشق هم می‌شه بهتر چرخوند!"],
	["باب‌اسفنجی! تو رد شدی!", "آسفالت از دست فرمونت درخواست مرخصی داد!"],
	["باب‌اسفنجی! مردود شدی!", "حتی گری هم با این فرمون از ماشین پیاده می‌شد!"],
	["باب‌اسفنجی! تو رد شدی!", "لنگر گفت بگیر کنار، تو رفتی توی دلش!"],
	["باب‌اسفنجی! مردود شدی!", "تبریک! تنها کسی هستی که پارکینگ ازش می‌ترسه!"],
	["باب‌اسفنجی! تو رد شدی!", "بوق بزن عزیزم، شاید دیوار راه رو باز کنه!"],
	["باب‌اسفنجی! مردود شدی!", "فکر کنم باید با قایق تمرینیِ وان شروع کنیم!"]
]
var scenery := Backdrop.new()
var running := false
var crashing := false
var crash_time := 0.0
var distance := 0.0
var speed := START_SPEED
var lane := 1
var lane_visual := 1.0
var lane_vel := 0.0
var obstacles: Array = []
var crash_line := 0
var low_quality := false
var reduced_motion := false
var city_blocks: Array = []
var city_clock := 0.0
var wake_clock := 0.0

func _ready() -> void:
	add_child(scenery)
	# Draw the fixed scenery behind this node's moving elements.
	scenery.show_behind_parent = true
	visible = false

func begin() -> void:
	distance = 0
	speed = START_SPEED
	lane = 1
	lane_visual = 1
	lane_vel = 0.0
	crash_time = 0
	city_clock = 0
	wake_clock = 0
	crashing = false
	running = true
	visible = true
	scenery.set_quality(low_quality)
	scenery.set_city(false)
	scenery.set_motion(0)
	obstacles.clear()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var d := FIRST
	var safe_lane := rng.randi_range(0, 2)
	var i := 0
	while d < COURSE - 1200:
		var difficulty := clampf(d / (COURSE * 0.65), 0, 1)
		if i > 0:
			# Consecutive safe lanes are at most one lane apart.
			var choices: Array[int] = []
			for l in range(3):
				if absi(l - safe_lane) <= 1: choices.append(l)
			safe_lane = choices[rng.randi_range(0, choices.size() - 1)]
		var blocked: Array = []
		if i == 0:
			for l in range(3):
				if l != safe_lane: blocked.append(l)
		elif rng.randf() < lerpf(0.30, 0.78, difficulty):
			for l in range(3):
				if l != safe_lane: blocked.append(l)
		else:
			var other := (safe_lane + rng.randi_range(1, 2)) % 3
			blocked = [other]
		var types: Array[int] = []
		for l in blocked:
			types.append(rng.randi_range(0, 4))
		obstacles.append({"d":d, "lanes":blocked, "types":types, "safe":safe_lane, "warning":rng.randf_range(0.76, 1.02)})
		# Vary the interval while keeping adjacent safe lanes reachable.
		d += speed_at(d) * rng.randf_range(lerpf(0.84, 0.55, difficulty), lerpf(1.22, 0.96, difficulty))
		i += 1
	city_blocks.clear()
	for block in range(ceili((COURSE - CITY_START + 6000) / CITY_BLOCK)):
		var sides: Array = []
		for side in range(2):
			sides.append({"building":rng.randi_range(0, 4), "height":rng.randf_range(0.78, 1.28),
				"tint":Color.from_hsv(rng.randf_range(0.08, 0.56), rng.randf_range(0.04, 0.20), 1.0),
				"people":rng.randi_range(1, 4), "phase":rng.randf_range(0, 6.28), "car":rng.randf() < 0.6,
				"width":rng.randf_range(0.82, 1.22), "setback":rng.randf_range(-0.2, 0.18)})
		city_blocks.append(sides)
	progress_changed.emit(0)
	queue_redraw()

func end() -> void:
	running = false
	visible = false

func steer(which: String) -> void:
	if not running or crashing: return
	if which == "left": lane = maxi(0, lane - 1)
	if which == "right": lane = mini(2, lane + 1)

func speed_at(travel: float) -> float:
	return lerpf(START_SPEED, TOP_SPEED, pow(clampf(travel / COURSE, 0, 1), 0.70))

func first_at_or_after(travel: float) -> int:
	var lo := 0
	var hi := obstacles.size()
	while lo < hi:
		var mid := (lo + hi) / 2
		if float(obstacles[mid]["d"]) < travel:
			lo = mid + 1
		else:
			hi = mid
	return lo

func advance(delta: float) -> void:
	if not running: return
	if crashing:
		crash_time += delta
		queue_redraw()
		if crash_time >= 4.2:
			running = false
			failed.emit()
		return
	speed = speed_at(distance)
	city_clock += delta
	wake_clock += delta * (speed / START_SPEED)
	var previous := distance
	distance += speed * delta
	scenery.set_city(distance >= CITY_START)
	scenery.set_motion(distance)
	var prev_visual := lane_visual
	lane_visual = move_toward(lane_visual, float(lane), 13.0 * delta)
	if delta > 0.0:
		lane_vel = lerpf(lane_vel, (lane_visual - prev_visual) / delta, minf(1.0, delta * 14.0))
	var first := first_at_or_after(previous - 20)
	var last := mini(obstacles.size() - 1, first_at_or_after(distance + 21))
	for i in range(first, last + 1):
		var h: Dictionary = obstacles[i]
		if previous <= float(h["d"]) + 20 and distance >= float(h["d"]) - 20:
			for blocked_lane in h["lanes"]:
				if absf(lane_visual - float(blocked_lane)) < 0.58:
					crashing = true
					crash_time = 0
					crash_line = (i + int(distance / 37)) % PUFF_LINES.size()
					sound.emit("bad")
					queue_redraw()
					return
	progress_changed.emit(mini(100, int(distance / COURSE * 100.0)))
	if distance >= COURSE:
		running = false
		finished.emit()
	queue_redraw()

func revive() -> void:
	# Give the player time to see the obstacle again at high speeds.
	distance = maxf(0, distance - speed * 1.6)
	scenery.set_city(distance >= CITY_START)
	crashing = false
	crash_time = 0
	lane_vel = 0.0
	running = true
	queue_redraw()

func project_lane(l: float, z: float) -> Vector2:
	var s := 1.0 / (1.0 + maxf(z, 0) / 550.0)
	return Vector2(480 + (l - 1.0) * 210 * s, 142 + 345 * s)

func scale_at(z: float) -> float:
	return 1.0 / (1.0 + maxf(z, 0) / 550.0)

func poly(points: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)

func round_box(r: Rect2, color: Color, radius: float) -> void:
	var c := clampf(radius, 0, minf(r.size.x, r.size.y) * 0.5)
	if c < 0.5:
		draw_rect(r, color)
		return
	draw_rect(Rect2(r.position + Vector2(c, 0), Vector2(r.size.x - 2 * c, r.size.y)), color)
	draw_rect(Rect2(r.position + Vector2(0, c), Vector2(r.size.x, r.size.y - 2 * c)), color)
	for p in [r.position + Vector2(c, c), r.position + Vector2(r.size.x - c, c), r.position + Vector2(c, r.size.y - c), r.end - Vector2(c, c)]:
		draw_circle(p, c, color, true, -1, true)

func _draw() -> void:
	# Brief impact shake on crash (disabled when reduced_motion is active).
	var shake := Vector2.ZERO
	if crashing and not reduced_motion and crash_time < 0.38:
		var amp := (1.0 - crash_time / 0.38) * 9.0
		shake = Vector2(sin(crash_time * 72.0) * amp, cos(crash_time * 61.0) * amp * 0.7)
	draw_set_transform(shake)

	draw_road()
	# Roadside locations are drawn from far to near.
	var offset := fmod(distance, 1500.0)
	for i in range(4, -1, -1):
		var z := float(i) * 1500.0 + 150.0 - offset
		if z + 850 >= 0 and distance + z + 850 < CITY_START:
			var tower_z := z + 850
			var ts := scale_at(tower_z)
			draw_tower(project_lane(-1.98, tower_z), ts, true)
			draw_tower(project_lane(3.98, tower_z + 120), scale_at(tower_z + 120), false)
		if z >= -480 and distance + z < CITY_START:
			var left_school := int(floor((distance + z) / 1500.0)) % 2 == 0
			draw_school_area(z, left_school)
			if not low_quality and z + 470 >= 0:
				var reef_z := z + 470
				var rs := scale_at(reef_z)
				draw_reef(project_lane(3.62 if left_school else -1.62, reef_z), rs * 1.35)
	if distance > CITY_START - 6000:
		draw_city()
	var nearest := first_at_or_after(distance - 1)
	var farthest := mini(obstacles.size() - 1, first_at_or_after(distance + speed * 1.1))
	for i in range(farthest, nearest - 1, -1):
		var h: Dictionary = obstacles[i]
		var z: float = float(h["d"]) - distance
		if z < -1: continue
		var lead := maxf(0, z) / maxf(speed, 1)
		if lead > float(h["warning"]): continue
		for j in range(h["lanes"].size()):
			draw_dynamic_hazard(project_lane(float(h["lanes"][j]), z), scale_at(z), int(h["types"][j]), lead, float(h["warning"]))
	draw_boat()
	draw_set_transform(Vector2.ZERO)
	if crashing:
		draw_puff_message()

func side_lane(l: float, left: bool) -> float:
	return l if left else 2.0 - l

func draw_city() -> void:
	var current := maxi(0, floori((distance - CITY_START) / CITY_BLOCK))
	var first := maxi(0, current - 2)
	var last := mini(city_blocks.size() - 1, current + 6)
	var near_z := maxf(0, CITY_START - distance)
	if near_z >= 3900: return
	var far_z := 3900.0
	for side in range(2):
		var curb := side_lane(-0.74, side == 0)
		var back := side_lane(-3.25, side == 0)
		poly([project_lane(curb, near_z), project_lane(back, near_z), project_lane(back, far_z), project_lane(curb, far_z)], Color("#b5b28a"))
		draw_line(project_lane(curb, near_z), project_lane(curb, far_z), Color("#b7b9a2"), 4, true)
	# Group matching textures to reduce draw calls.
	for layer in range(4):
		for block in range(last, first - 1, -1):
			var z := CITY_START + block * CITY_BLOCK - distance
			if z < -CITY_BLOCK or z > 3900: continue
			for side in range(2):
				draw_city_block(z, side == 0, city_blocks[block][side], layer)

func draw_city_block(z: float, left: bool, info: Dictionary, layer: int) -> void:
	if layer == 0:
		draw_city_building(z, left, info)
		return
	if layer == 1:
		var lamp_z := z + 390
		if lamp_z >= 0:
			var s := scale_at(lamp_z)
			var p := project_lane(side_lane(-0.88, left), lamp_z)
			if s >= 0.22 and p.x > -30 and p.x < 990:
				draw_texture_rect(LAMP, Rect2(p + Vector2(-20, -110) * s, Vector2(40, 110) * s), false)
		return
	if layer == 2:
		if bool(info["car"]) and z + 180 >= 0:
			var s := scale_at(z + 180)
			var p := project_lane(side_lane(-1.05, left), z + 180)
			if s >= 0.22 and p.x > -60 and p.x < 1020:
				draw_texture_rect(PARKED[int(info["building"]) % 3], Rect2(p + Vector2(-55, -34) * s, Vector2(110, 62) * s), false)
		return
	var count: int = mini(int(info["people"]), 2) if low_quality else int(info["people"])
	for k in range(count):
		var phase: float = city_clock * 1.15 + float(info["phase"]) + k * 1.9
		var person_z := z + 50 + k * 145 + sin(phase) * 35
		if person_z < 0: continue
		var s := scale_at(person_z)
		if s < 0.22: continue
		var p := project_lane(side_lane(-1.29, left), person_z)
		if p.x < -30 or p.x > 990: continue
		p.y -= absf(sin(phase * 4)) * 1.8 * s
		var person_type := (int(info["building"]) + k) % 3
		var frame := 0 if sin(phase * 4) < 0 else 1
		draw_texture_rect_region(PEOPLE, Rect2(p + Vector2(-13, -49) * s, Vector2(26, 50) * s), Rect2((person_type * 2 + frame) * 60, 0, 60, 100))

func draw_city_building(z: float, left: bool, info: Dictionary) -> void:
	var building_z := z + 330
	if building_z >= 0:
		var s := scale_at(building_z)
		var base := project_lane(side_lane(-1.85 + float(info["setback"]), left), building_z)
		var height: float = float(info["height"])
		var kind := int(info["building"])
		var width := (310.0 if kind in [0, 4] else 325.0) * float(info["width"])
		var tall := (245.0 if kind in [0, 4] else 380.0) * height
		if base.x + width * s / 2 < 0 or base.x - width * s / 2 > 960: return
		draw_texture_rect(CITY[int(info["building"])], Rect2(base + Vector2(-width / 2, -tall) * s, Vector2(width, tall) * s), false, info["tint"])

func draw_school_area(z: float, left: bool) -> void:
	# Parking bays sit between the road and the school.
	var a := side_lane(-0.80, left)
	var b := side_lane(-2.55, left)
	poly([project_lane(a, maxf(0, z)), project_lane(b, maxf(0, z)), project_lane(b, z + 480), project_lane(a, z + 480)], Color("#475b60"))
	for k in range(5):
		var bay_z := z + k * 95.0
		if bay_z < 0: continue
		draw_line(project_lane(a, bay_z), project_lane(b, bay_z), Color("#e0d9b8"), maxf(1, 3 * scale_at(bay_z)), true)
	if z + 290 >= 0:
		var base := project_lane(side_lane(-2.35, left), z + 290)
		var size := scale_at(z + 290)
		draw_texture_rect(SCHOOL, Rect2(base + Vector2(-200, -310) * size, Vector2(400, 310) * size), false)
		if size > 0.35:
			var sign_pos := base + Vector2(-115, -159) * size
			draw_rect(Rect2(sign_pos, Vector2(230, 32) * size), Color("#f6d897"))
			draw_string(FONT, sign_pos + Vector2(0, 23) * size, "مدرسه رانندگی", HORIZONTAL_ALIGNMENT_CENTER, 230 * size, maxi(10, int(21 * size)), Color("#234958"))
	for k in range(3, -1, -1):
		var car_z := z + 45 + k * 95.0
		if car_z < 0: continue
		var s := scale_at(car_z)
		var p := project_lane(side_lane(-1.40, left), car_z)
		draw_texture_rect(PARKED[k % 3], Rect2(p + Vector2(-58, -36) * s, Vector2(116, 65) * s), false)

func draw_reef(base: Vector2, s: float) -> void:
	draw_texture_rect(REEF, Rect2(base + Vector2(-78 * s, -82 * s), Vector2(156 * s, 82 * s)), false)

func draw_road() -> void:
	# Only the dashed lane markings need to move.
	var offset := fmod(distance, 130.0)
	var marks: Array[PackedVector2Array] = [PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]
	for i in range(11, -1, -1):
		var z := i * 130.0 - offset
		if z < 0: continue
		for l in [0.5, 1.5]:
			var a := project_lane(l, z)
			var b := project_lane(l, z + 62)
			var group := 2 if z < 180 else (1 if z < 620 else 0)
			marks[group].append(a)
			marks[group].append(b)
		if not low_quality and i % 2 == 0:
			var s := scale_at(z)
			var p := project_lane(0.1 if i % 4 == 0 else 1.9, z)
			draw_line(p, p + Vector2(9 * s, 2 * s), Color(0.2, 0.25, 0.29, 0.28), 2 * s, true)
	for group in range(3):
		if marks[group].size() > 0:
			draw_multiline(marks[group], Color("#f6eed9"), [1.8, 3.2, 5.2][group], false)
	# Foreground dashes extend toward the viewer.
	for l in [0.5, 1.5]:
		draw_line(project_lane(l, 0), Vector2(480 + (l - 1) * 260, 540), Color("#f6eed9"), 5.2, true)
	if not low_quality and speed > 560:
		var strength := clampf((speed - 560) / 490, 0, 1)
		for i in range(6):
			var z := fmod(distance * 1.25 + i * 137.0, 820.0)
			var l := -0.57 if i % 2 == 0 else 2.57
			var a := project_lane(l, z)
			var b := project_lane(l, z + 42 + strength * 60)
			draw_line(a, b, Color(0.86, 0.96, 0.94, 0.18 * strength), 2.2 * scale_at(z))

func draw_tower(base: Vector2, s: float, left: bool) -> void:
	draw_texture_rect(TOWER, Rect2(base.x - 58 * s, base.y - 270 * s, 116 * s, 270 * s), false)
	if not low_quality and s > 0.45:
		var sign_x := -1.0 if left else 1.0
		for k in range(3):
			var p := base + Vector2(sign_x * (55 + k * 11), -k * 7) * s
			draw_line(p, p + Vector2(sign_x * 4, -20) * s, Color("#bb7776"), 4 * s, true)

func draw_barrier(p: Vector2, s: float, kind: int, rise: float) -> void:
	if kind >= 3:
		draw_texture_rect_region(INDUSTRIAL, Rect2(p + Vector2(-38 * s, -94 * s * rise), Vector2(76 * s, 98 * s * rise)), Rect2((kind - 3) * 128, 0, 128, 192))
		return
	var cell := 0 if kind == 0 else 128
	draw_texture_rect_region(HAZARDS, Rect2(p + Vector2(-38 * s, -94 * s * rise), Vector2(76 * s, 98 * s * rise)), Rect2(cell, 0, 128, 192))

func draw_dynamic_hazard(p: Vector2, s: float, kind: int, lead: float, warning_time: float) -> void:
	# The shadow + pulsing warning ring arrive shortly before the obstacle.
	var warning := clampf((warning_time - lead) / 0.14, 0, 1)
	var urgency := 1.0 - clampf(lead / maxf(warning_time, 0.01), 0.0, 1.0)
	var pulse := 1.0 if reduced_motion else (0.88 + 0.18 * sin(city_clock * 16.0))
	draw_set_transform(p, 0, Vector2(1, 0.27))
	draw_circle(Vector2.ZERO, 44 * s, Color(0.08, 0.14, 0.18, 0.62 * warning), true, -1, true)
	if warning > 0.1 and not low_quality:
		var ring_col := Color("#ffd859").lerp(Color("#ff6352"), urgency)
		ring_col.a = 0.72 * warning
		draw_arc(Vector2.ZERO, 48 * s * pulse, 0, TAU, 24, ring_col, maxf(2.0, 5.0 * s), true)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect_region(HAZARDS, Rect2(p + Vector2(-38, -11) * s, Vector2(76, 22) * s), Rect2(256, 0, 128, 192), Color(1, 1, 1, warning))
	if kind == 2:
		var fall := clampf((warning_time * 0.68 - lead) / (warning_time * 0.54), 0, 1)
		if fall <= 0: return
		var eased := fall * fall
		var lift := (1 - eased) * 280 * s
		var anchor_pos := p + Vector2(0, -lift)
		draw_texture_rect(ANCHOR, Rect2(anchor_pos + Vector2(-30, -82) * s, Vector2(60, 82) * s), false)
		if not low_quality and fall < 1:
			draw_line(anchor_pos + Vector2(0, -90) * s, anchor_pos + Vector2(0, -120) * s, Color(0.75, 0.9, 0.86, 0.7), 3 * s)
	else:
		var rise := clampf((warning_time * 0.78 - lead) / (warning_time * 0.62), 0, 1)
		if rise <= 0: return
		var eased := 1.0 - pow(1.0 - rise, 3)
		draw_barrier(p, s, kind, maxf(0.03, eased))

func draw_boat() -> void:
	var x := 480 + (lane_visual - 1) * 210
	var bob := 0.0 if (reduced_motion or crashing) else sin(wake_clock * 9.5) * 2.4
	var p := Vector2(x, 475 + bob)

	# Grounded contact shadow beneath the boatmobile.
	draw_set_transform(Vector2(x, 513), 0, Vector2(1.0, 0.20))
	draw_circle(Vector2.ZERO, 92.0, Color(0.04, 0.11, 0.16, 0.42), true, -1, true)
	draw_set_transform(Vector2.ZERO)

	# Animated water wake & exhaust bubbles behind the boat.
	if not low_quality:
		var speed_factor := clampf(speed / TOP_SPEED, 0.4, 1.0)
		for dx in [-44, -20, 20, 44]:
			var wave := 0.0 if reduced_motion else sin(wake_clock * 14.0 + float(dx)) * 5.0
			draw_line(p + Vector2(dx, 35), p + Vector2(dx * 1.32, 54 + wave), Color(0.76, 0.96, 0.93, 0.42), 2.5, true)
		if not reduced_motion and not crashing:
			for k in range(3):
				var t := fmod(wake_clock * 2.4 + float(k) * 0.33, 1.0)
				var bx := p.x + (k - 1) * 14.0 - lane_vel * 1.6 * t
				var by := p.y + 34.0 + t * 26.0 * speed_factor
				var br := lerpf(4.5, 9.0, t)
				draw_arc(Vector2(bx, by), br, 0, TAU, 10, Color(0.85, 0.99, 1.0, (1.0 - t) * 0.55), 1.6, true)

	# Dynamic lean/tilt & subtle squash-and-stretch on lane changes.
	var steer_mag := clampf(absf(lane_vel) / 13.0, 0.0, 1.0)
	var tilt := clampf((lane_visual - float(lane)) * 0.13, -0.14, 0.14) if not reduced_motion else clampf((lane_visual - float(lane)) * 0.06, -0.06, 0.06)
	var sx := 1.0 + steer_mag * 0.055 if not reduced_motion else 1.0
	var sy := 1.0 - steer_mag * 0.045 if not reduced_motion else 1.0
	draw_set_transform(p, tilt, Vector2(sx, sy))
	draw_texture_rect(BOAT, Rect2(Vector2(-96, -75), Vector2(192, 123)), false)

	# SpongeBob head gently bobs in sync with engine vibration.
	var sponge_bob := 0.0 if (reduced_motion or crashing) else sin(wake_clock * 11.0 + 0.6) * 2.0
	draw_texture_rect_region(SPONGE, Rect2(-48, -64 + sponge_bob, 47, 49), Rect2(0, 0, 237, 240))
	draw_arc(Vector2(1, -15), 8, 0, TAU, 18, Color("#604839"), 3, true)
	draw_set_transform(Vector2.ZERO)

	# Mrs. Puff + comic impact ring when crashing.
	var inflation := minf(1, crash_time * 3.0) if crashing else 0.0
	var puff_pos := p + Vector2(33, -29 - inflation * 28)
	if crashing and inflation > 0.05:
		var burst_r := 30.0 + inflation * 58.0
		draw_arc(puff_pos, burst_r, 0, TAU, 24, Color(1.0, 0.85, 0.35, 0.55 * (1.0 - minf(1.0, crash_time * 0.45))), 4.0, true)
	draw_puff(puff_pos, 20 + inflation * 29)

func draw_puff(p: Vector2, r: float) -> void:
	draw_texture_rect(PUFF_ANGRY if crashing else PUFF, Rect2(p - Vector2.ONE * r * 1.35, Vector2.ONE * r * 2.7), false)

func draw_puff_message() -> void:
	var lines: Array = PUFF_LINES[crash_line]
	var box := Rect2(142, 148, 676, 98)
	# Crisp cartoon border + tail speech bubble.
	round_box(Rect2(box.position - Vector2(4, 4), box.size + Vector2(8, 10)), Color("#0a2433"), 20)
	round_box(box, Color("#143f54"), 17)
	var tip_x := clampf(480 + (lane_visual - 1) * 210 + 33, 180, 780)
	poly([Vector2(tip_x - 16, 244), Vector2(tip_x + 16, 244), Vector2(tip_x, 270)], Color("#0a2433"))
	poly([Vector2(tip_x - 12, 242), Vector2(tip_x + 12, 242), Vector2(tip_x, 263)], Color("#143f54"))
	draw_string(FONT, Vector2(160, 184), lines[0], HORIZONTAL_ALIGNMENT_CENTER, 640, 24, Color("#ffd859"))
	draw_string(FONT, Vector2(160, 222), lines[1], HORIZONTAL_ALIGNMENT_CENTER, 640, 19, Color("#f4fbf8"))
