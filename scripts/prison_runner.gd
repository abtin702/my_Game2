extends "res://scripts/formula_runner.gd"

const HALL := preload("res://assets/prison_hall.svg")
const INMATES := [preload("res://assets/prison_inmate_0.svg"), preload("res://assets/prison_inmate_1.svg"), preload("res://assets/prison_inmate_2.svg")]
const OFFICERS := [preload("res://assets/prison_officer_0.svg"), preload("res://assets/prison_officer_1.svg"), preload("res://assets/prison_officer_2.svg")]
const KAREN := preload("res://assets/karen_character.png")
const KRUSTY := preload("res://assets/krusty_exterior.svg")
const MR_KRABS := preload("res://assets/mr_krabs.png")
const CHUM_REF := preload("res://assets/chum_reference.webp")
var intro_left := 10.0
var exit_left := 1.5

func speed_at(t: float) -> float:
	return lerpf(1750.0, 4450.0, pow(clampf(t/DURATION, 0, 1), 0.70))

func distance_at(t: float) -> float:
	var u := clampf(t/DURATION, 0, 1)
	return 1750.0*minf(t, DURATION)+2700.0*DURATION*pow(u, 1.70)/1.70+4450.0*maxf(0, t-DURATION)

func begin() -> void:
	super.begin()
	intro_left = 10
	exit_left = 1.5
	speed = speed_at(0)
	hazards.clear()
	var t := 3.0
	var safe := 1
	while t < DURATION-3:
		if absf(t-HALF) > 2:
			var choices: Array[int] = []
			for l in range(3):
				if absi(l-safe) <= 1: choices.append(l)
			safe = choices[rng.randi_range(0, choices.size()-1)]
			var blocked: Array[int] = []
			for l in range(3):
				if l != safe: blocked.append(l)
			if rng.randf() > 0.27: blocked.remove_at(rng.randi_range(0, 1))
			var kinds: Array[int] = []
			for l in blocked:
				kinds.append(rng.randi_range(0, 2) if t < HALF else rng.randi_range(2, 3))
			hazards.append({"t":t, "d":distance_at(t), "lanes":blocked, "kinds":kinds,
				"from":rng.randi_range(0, 2), "warning":rng.randf_range(0.56, 0.72) if t < HALF else rng.randf_range(0.75, 0.95)})
		t += rng.randf_range(0.53, 1.18)
	caption = "پلانکتون از سلولش بیرون خزید."

func steer(which: String) -> void:
	if intro_left > 0 or exit_left > 0: return
	super.steer(which)

func advance(delta: float) -> void:
	if not running: return
	if intro_left > 0:
		intro_left = maxf(0, intro_left-delta)
		if intro_left <= 0: caption = ""
		queue_redraw()
		return
	if exit_left > 0:
		exit_left = maxf(0, exit_left-delta)
		queue_redraw()
		return
	if crashing:
		crash_time += delta
		queue_redraw()
		if crash_time >= 1.6:
			running = false
			failed.emit()
		return
	if phase == 3:
		scene_time += delta
		if scene_time >= 6:
			caption = "آقای خرچنگ: وای نه! پلانکتون آزاد شد. الان چه نقشه‌ای دارد؟"
		if scene_time >= 12:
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
			caption = "پلانکتون به مانع خورد!"
			sound.emit("bad")
			queue_redraw()
			return
	if phase == 0 and elapsed >= HALF:
		phase = 2
		caption = "پلانکتون از زندان بیرون آمد و وارد شهر شد."
	elif phase == 2 and elapsed >= DURATION:
		phase = 3
		scene_time = 0
		caption = "کارن: پلانکتون، بالاخره اومدی! اینجا را برایت آماده کردم."
		sound.emit("good")
	elif phase == 2 and elapsed > HALF+6:
		caption = ""
	progress_changed.emit(mini(99, int(elapsed/DURATION*100)))
	queue_redraw()

func wall_point(side: int, z: float, height: float) -> Vector2:
	return project_lane(1+side*2.15, z)-Vector2(0, height*scale_at(z))

func draw_hall() -> void:
	draw_texture_rect(HALL, Rect2(0, 0, 960, 540), false)
	var offset := fmod(distance, 550)
	var cell := floori(distance/550)
	for i in range(7, -1, -1):
		var near_z := i*550.0-offset
		var far_z := near_z+510
		if far_z < 0: continue
		near_z = maxf(0, near_z)
		for side in [-1, 1]:
			var a := wall_point(side, near_z, 0)
			var b := wall_point(side, far_z, 0)
			var c := wall_point(side, far_z, 260)
			var d := wall_point(side, near_z, 260)
			draw_colored_polygon(PackedVector2Array([a,b,c,d]), Color("#527b90"))
			var n := cell+i+(0 if side < 0 else 2)
			var branch := posmod(n, 5) == 0
			var za := lerpf(near_z, far_z, 0.10)
			var zb := lerpf(near_z, far_z, 0.90)
			var bottom := 10.0
			var top := 222.0
			var mid := (za+zb)*0.5
			draw_colored_polygon(PackedVector2Array([wall_point(side,za,bottom),wall_point(side,zb,bottom),
				wall_point(side,zb,top),wall_point(side,za,top)]), Color("#243e50"))
			if not branch:
				var s := scale_at(mid)
				var p := wall_point(side, mid, 5)
				draw_texture_rect(INMATES[posmod(n, 3)], Rect2(p+Vector2(-55,-160)*s, Vector2(110,160)*s), false)
				for k in range(1, 7):
					var z := lerpf(za, zb, k/7.0)
					draw_line(wall_point(side,z,bottom), wall_point(side,z,top), Color("#a48847"), 7*scale_at(z), false)
					draw_line(wall_point(side,z,bottom), wall_point(side,z,top), Color("#d0b266"), 3*scale_at(z), false)
					if not low_quality and scale_at(z) > 0.30:
						for joint in [60.0, 153.0]:
							draw_circle(wall_point(side,z,joint), 4*scale_at(z), Color("#b69750"), true, -1, false)
				draw_line(wall_point(side,za,112), wall_point(side,zb,112), Color("#647f89"), 5*scale_at(mid), false)
			else:
				# Recessed passage with a visible floor and inner doorway.
				var a0 := wall_point(side,za,bottom)
				var b0 := wall_point(side,zb,bottom)
				var a1 := wall_point(side,za,top)
				var b1 := wall_point(side,zb,top)
				var inset := Vector2(-side*24, -12)*scale_at(mid)
				draw_colored_polygon(PackedVector2Array([a0,b0,b0+inset,a0+inset]), Color("#647d83"))
				draw_colored_polygon(PackedVector2Array([b0,b1,b1+inset,b0+inset]), Color("#385463"))
				draw_line(wall_point(side,za,top), wall_point(side,zb,top), Color("#9baaad"), 9*scale_at(za), false)
			draw_line(a,d,Color("#7895a5"),10*scale_at(near_z),false)
			draw_line(a,b,Color("#7895a5"),5*scale_at(near_z),false)
			draw_circle(wall_point(side,near_z,230), 4*scale_at(near_z), Color("#344f60"), true, -1, false)
	var seams := PackedVector2Array()
	for i in range(17):
		var z := i*180.0-fmod(distance, 180)
		if z < 0: continue
		seams.append(project_lane(-1.15,z))
		seams.append(project_lane(3.15,z))
	if seams.size() > 0: draw_multiline(seams, Color("#52696e"), 2, false)
	for lane_edge in [-0.8, 0.1, 1.0, 1.9, 2.8]:
		draw_line(project_lane(lane_edge,0), project_lane(lane_edge,3300), Color("#566d72"), 1.5, false)

func draw_plankton(p: Vector2) -> void:
	var bob := absf(sin(elapsed*17))*2 if intro_left <= 0 and not crashing else 0.0
	draw_set_transform(p-Vector2(0,bob), crash_time*3 if crashing else 0.0)
	draw_texture_rect(HERO, Rect2(-29,-73,58,73), false)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if phase == 3:
		draw_ending()
		return
	if intro_left > 0 or exit_left > 0:
		var opening := 1.0-exit_left/1.5 if intro_left <= 0 else 0.0
		draw_texture_rect(HALL, Rect2(0,0,960,540), false)
		draw_rect(Rect2(255,135,450,360), Color("#435c66"))
		draw_rect(Rect2(281,159,398,311), Color("#2e454f"))
		draw_plankton(Vector2(480+opening*130, 447+opening*35))
		for x in range(290, 682, 49):
			draw_line(Vector2(x+opening*400,160), Vector2(x+opening*400,470), Color("#81979a"), 8, false)
		draw_rect(Rect2(270,150,420,12), Color("#81979a"))
		draw_rect(Rect2(270,466,420,12), Color("#81979a"))
		return
	if phase == 0: draw_hall()
	else:
		draw_texture_rect(CITY, Rect2(0,0,960,540), false)
		draw_city()
	for i in range(mini(hazard_index+5,hazards.size()-1), hazard_index-1, -1):
		var h: Dictionary = hazards[i]
		var lead := float(h["t"])-elapsed
		if lead < -0.15 or lead > float(h["warning"]): continue
		var z := float(h["d"])-distance
		for j in range(h["lanes"].size()):
			var l := float(h["lanes"][j])
			var kind := int(h["kinds"][j])
			if phase == 0:
				var p := project_lane(l,z)
				var s := scale_at(z)
				draw_texture_rect(OFFICERS[kind], Rect2(p+Vector2(-62,-170)*s,Vector2(124,170)*s), false)
			else:
				draw_obstacle(l,z,kind,lead,float(h["warning"]),int(h["from"]))
	draw_plankton(Vector2(480+(lane_visual-1)*210,487))

func draw_ending() -> void:
	if scene_time < 6:
		draw_texture_rect(CHUM_REF, Rect2(0,0,960,540), false)
		draw_texture_rect(KAREN, Rect2(188, 246, 110, 217), false)
		draw_plankton(Vector2(365,470))
	else:
		draw_texture_rect(CITY, Rect2(0,0,960,540), false)
		draw_city()
		draw_texture_rect(KRUSTY, Rect2(260,100,440,305), false)
		draw_string(ThemeDB.fallback_font, Vector2(382,276), "Krusty Krab", HORIZONTAL_ALIGNMENT_CENTER, 195, 18, Color("#68412c"))
		draw_texture_rect(MR_KRABS, Rect2(410,320,150,150), false)
