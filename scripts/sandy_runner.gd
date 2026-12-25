extends "res://scripts/formula_runner.gd"

const WORKSHOP := preload("res://assets/sandy_workshop.svg")
const BENCH := preload("res://assets/sandy_workbench.svg")
const SANDY := preload("res://assets/sandy_reference.png")
const DEVICE := preload("res://assets/sandy_device.svg")
const GRASS := preload("res://assets/sandy_grass.svg")
const DOME := preload("res://assets/sandy_dome.svg")
const ACORN := preload("res://assets/sandy_acorn.svg")
const BALL := preload("res://assets/sandy_ball.svg")
const CLUMP := preload("res://assets/sandy_grass_clump.svg")
const SPONGE := preload("res://assets/sponge_character.png")
const CHUM_REF := preload("res://assets/chum_reference.webp")
const KAREN := preload("res://assets/karen_character.png")
const MR_KRABS := preload("res://assets/mr_krabs.png")
const OFFICER := preload("res://assets/prison_officer_0.svg")
const CITY_START := DURATION*0.45
var intro_time := 0.0
var blast_sent := false

func speed_at(t: float) -> float:
	return lerpf(1750.0, 4450.0, pow(clampf(t/DURATION, 0, 1), 0.70))

func distance_at(t: float) -> float:
	var u := clampf(t/DURATION, 0, 1)
	return 1750.0*minf(t,DURATION)+2700.0*DURATION*pow(u,1.70)/1.70+4450.0*maxf(0,t-DURATION)

func begin() -> void:
	super.begin()
	intro_time = 0
	blast_sent = false
	speed = speed_at(0)
	hazards.clear()
	var t := 3.0
	var safe := 1
	while t < DURATION-3:
		if absf(t-CITY_START) > 3:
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
				kinds.append(rng.randi_range(0,1) if t < CITY_START else rng.randi_range(2,3))
			hazards.append({"t":t, "d":distance_at(t), "lanes":blocked, "kinds":kinds,
				"from":rng.randi_range(0,2), "warning":rng.randf_range(0.72,0.95)})
		t += rng.randf_range(0.55,1.18)
	caption = "سندی: این دستگاه تازه را امروز امتحان می‌کنم، پلانکتون!"

func steer(which: String) -> void:
	if intro_time < 12: return
	super.steer(which)

func advance(delta: float) -> void:
	if not running: return
	if intro_time < 12:
		intro_time = minf(12, intro_time+delta)
		if intro_time < 2.5:
			caption = "سندی: این دستگاه تازه را امروز امتحان می‌کنم، پلانکتون!"
		elif intro_time < 5:
			caption = "پلانکتون: چه دستگاه جالبی، سندی!"
		elif intro_time < 8:
			caption = "سندی: یک لحظه صبر کن، الان برمی‌گردم."
		elif intro_time < 10:
			caption = "پلانکتون: حالا فرصت من است!"
		else:
			caption = "پلانکتون دستگاه را برداشت و فرار کرد."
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
		if scene_time >= 5 and not blast_sent:
			blast_sent = true
			sound.emit("boom")
			caption = "همه به پلانکتون خندیدند و چام باکت دوباره منفجر شد!"
		if scene_time >= 9:
			caption = "پلیس‌ها پلانکتون را با خود بردند."
		if scene_time >= 14:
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
			caption = "دستگاه از دست پلانکتون افتاد!"
			sound.emit("bad")
			queue_redraw()
			return
	if phase == 0 and elapsed >= CITY_START:
		phase = 2
		caption = "پلانکتون از چمن بیرون آمد و وارد شهر شد."
	elif phase == 2 and elapsed >= DURATION:
		phase = 3
		scene_time = 0
		caption = "باب‌اسفنجی، آقای خرچنگ و سندی آنجا هستند. پلیس‌ها به پلانکتون رسیدند!"
	elif phase == 2 and elapsed > CITY_START+6:
		caption = ""
	progress_changed.emit(mini(99, int(elapsed/DURATION*100)))
	queue_redraw()

func draw_intro() -> void:
	draw_texture_rect(WORKSHOP, Rect2(0,0,960,540), false)
	var sandy_x := 430.0-maxf(0,intro_time-5)*190
	if intro_time < 7.5:
		draw_sandy(Rect2(sandy_x-23, 46, 276, 331))
	var hero_x := 710.0
	if intro_time > 7.5:
		hero_x = lerpf(710, 234, clampf((intro_time-7.5)/2,0,1))
	if intro_time > 10:
		hero_x = lerpf(234, 1030, clampf((intro_time-10)/2,0,1))
	var hero_y := lerpf(246.0, 313.0, clampf((intro_time-7.5)/2,0,1))
	if intro_time < 7.5:
		draw_texture_rect(HERO, Rect2(hero_x-40, hero_y, 80, 100), false)
	draw_texture_rect(BENCH, Rect2(0,0,960,540), false)
	if intro_time < 9.5:
		draw_texture_rect(DEVICE, Rect2(95, 205, 166, 185), false)
	if intro_time >= 7.5:
		draw_texture_rect(HERO, Rect2(hero_x-34, hero_y, 68, 86), false)
	if intro_time >= 9.5:
		draw_texture_rect(DEVICE, Rect2(hero_x+8, 334, 57, 64), false)

func draw_grass() -> void:
	draw_texture_rect(GRASS, Rect2(0,0,960,540), false)
	var offset := fmod(distance, 3800)
	var cell := floori(distance/3800)
	for i in range(2,-1,-1):
		var z := i*3800.0+200-offset
		if z < 0: continue
		var s := scale_at(z)
		var side := -1 if posmod(cell+i,2) == 0 else 1
		var p := project_lane(1+side*2.7,z)
		draw_texture_rect(DOME, Rect2(p+Vector2(-170,-120)*s,Vector2(340,240)*s), false)
	var tufts := PackedVector2Array()
	var highlights := PackedVector2Array()
	var grass_cell := floori(distance/75)
	for i in range(26):
		var z := i*75.0-fmod(distance,75)
		if z < 0: continue
		for j in range(5 if low_quality else 10):
			var n := fposmod(sin(float((grass_cell+i)*37+j*71))*43758.5,1)
			var p := project_lane(-1.35+n*4.7,z)
			var s := scale_at(z)
			var strokes := tufts if j%2 == 0 else highlights
			strokes.append(p)
			strokes.append(p+Vector2(-5,-10)*s)
			strokes.append(p)
			strokes.append(p+Vector2(3,-12)*s)
		if i%6 == 0:
			for side in [-1,1]:
				var p := project_lane(1+side*2.35,z)
				var s := scale_at(z)
				draw_texture_rect(CLUMP,Rect2(p+Vector2(-50,-45)*s,Vector2(100,68)*s),false)
	if tufts.size() > 0: draw_multiline(tufts,Color("#347d39"),2,false)
	if highlights.size() > 0: draw_multiline(highlights,Color("#70a74b"),2,false)

func draw_garden_hazard(l: float, z: float, kind: int, lead: float, warning: float, from: int) -> void:
	var s := scale_at(z)
	var p := project_lane(l,z)
	draw_set_transform(p,0,Vector2(1,0.28))
	draw_circle(Vector2.ZERO,39*s,Color(0.16,0.29,0.14,0.5),true,-1,false)
	draw_set_transform(Vector2.ZERO)
	if kind == 0:
		var fall := pow(clampf(lead/warning,0,1),2)*220
		draw_texture_rect(ACORN,Rect2(p+Vector2(-37*s,-84*s-fall),Vector2(74,89)*s),false)
	else:
		var side := lerpf(float(from),l,clampf((warning-lead)/(warning*0.8),0,1))
		p = project_lane(side,z)
		draw_set_transform(p-Vector2(0,38*s),(warning-lead)*8)
		draw_texture_rect(BALL,Rect2(-39*s,-39*s,78*s,78*s),false)
		draw_set_transform(Vector2.ZERO)

func draw_hero_device(p: Vector2) -> void:
	var bob := absf(sin(elapsed*17))*2 if not crashing else 0.0
	draw_set_transform(p-Vector2(0,bob),crash_time*3 if crashing else 0.0)
	draw_texture_rect(HERO,Rect2(-29,-73,58,73),false)
	if not crashing: draw_texture_rect(DEVICE,Rect2(10,-49,39,44),false)
	draw_set_transform(Vector2.ZERO)
	if crashing:
		draw_texture_rect(DEVICE,Rect2(p.x+30+crash_time*40,p.y-49-crash_time*25+crash_time*crash_time*18,39,44),false)

func draw_sandy(rect: Rect2) -> void:
	var width := minf(rect.size.x, rect.size.y*float(SANDY.get_width())/SANDY.get_height())
	var height := width*float(SANDY.get_height())/SANDY.get_width()
	var aligned := Rect2(rect.position + Vector2((rect.size.x-width)*0.5, rect.size.y-height), Vector2(width,height))
	draw_texture_rect(SANDY, aligned, false)

func _draw() -> void:
	if intro_time < 12:
		draw_intro()
		return
	if phase == 3:
		draw_finale()
		return
	if phase == 0: draw_grass()
	else:
		draw_texture_rect(CITY,Rect2(0,0,960,540),false)
		draw_city()
	for i in range(mini(hazard_index+5,hazards.size()-1),hazard_index-1,-1):
		var h: Dictionary = hazards[i]
		var lead := float(h["t"])-elapsed
		if lead < -0.15 or lead > float(h["warning"]): continue
		var z := float(h["d"])-distance
		for j in range(h["lanes"].size()):
			var l := float(h["lanes"][j])
			var kind := int(h["kinds"][j])
			if phase == 0: draw_garden_hazard(l,z,kind,lead,float(h["warning"]),int(h["from"]))
			else: draw_obstacle(l,z,kind,lead,float(h["warning"]),int(h["from"]))
	draw_hero_device(Vector2(480+(lane_visual-1)*210,487))

func draw_finale() -> void:
	draw_texture_rect(CHUM_REF,Rect2(0,0,960,540),false)
	if scene_time >= 5:
		var smoke := minf(1, (scene_time-5)*1.5)
		for i in range(17):
			var x := 255+(i*43)%175
			var y := 170+(i*31)%120-maxf(0,scene_time-9)*3
			draw_circle(Vector2(x,y), (17+i%4*6)*smoke, Color("#777b75") if i%2 else Color("#96968b"), true, -1, true)
	var escort := clampf((scene_time-9)/5,0,1)*590
	var laugh := absf(sin(scene_time*9))*5 if scene_time >= 5 else 0.0
	draw_sandy(Rect2(14,266-laugh,155,223))
	draw_texture_rect(SPONGE,Rect2(157,337-laugh,95,137),false)
	draw_texture_rect(MR_KRABS,Rect2(260,331-laugh,145,145),false)
	draw_texture_rect(KAREN,Rect2(425,264,105,207),false)
	draw_texture_rect(OFFICER,Rect2(545,309,120,164),false)
	draw_arc(Vector2(516,397),9,0,TAU,18,Color("#c5d5d3"),3,true)
	draw_line(Vector2(524,397),Vector2(555,408),Color("#c5d5d3"),3,true)
	draw_texture_rect(OFFICER,Rect2(670+escort,308,120,165),false)
	draw_texture_rect(HERO,Rect2(765+escort,405,52,66),false)
	if scene_time >= 5 and scene_time < 9:
		var u := clampf((scene_time-5)/4,0,1)
		var flash := PackedVector2Array()
		for i in range(32):
			var a := i*TAU/32
			var r := (90 if i%2 == 0 else 50)*(0.5+u)
			flash.append(Vector2(340+cos(a)*r,220+sin(a)*r*0.75))
		draw_colored_polygon(flash,Color("#f1a459"))
		for i in range(18):
			var a := i*TAU/18
			var r := (35+(i*29)%80)*(0.6+u)
			draw_circle(Vector2(340+cos(a)*r,220+sin(a)*r*0.7-u*30),13+i%4*3,Color("#827b70"),true,-1,true)
