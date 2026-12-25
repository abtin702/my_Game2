extends Node2D

const ASPHALT := preload("res://assets/asphalt.gdshader")
const GRAIN := preload("res://assets/asphalt_grain.svg")
const CITY_TOWERS := [preload("res://assets/bikini_tower_0.svg"), preload("res://assets/bikini_office.svg"), preload("res://assets/bikini_tower_1.svg")]
var road_grain := Polygon2D.new()
var grain_material := ShaderMaterial.new()
var city_mode := false

func _ready() -> void:
	road_grain.polygon = PackedVector2Array([project_lane(-0.63, 3400), project_lane(2.63, 3400), Vector2(886, 540), Vector2(74, 540)])
	grain_material.shader = ASPHALT
	grain_material.set_shader_parameter("grain_tex", GRAIN)
	road_grain.material = grain_material
	add_child(road_grain)

func set_motion(travel: float) -> void:
	if road_grain.visible:
		grain_material.set_shader_parameter("travel", travel)

func set_quality(low: bool) -> void:
	road_grain.visible = not low

func set_city(enabled: bool) -> void:
	if city_mode == enabled: return
	city_mode = enabled
	queue_redraw()

func _draw() -> void:
	# Vibrant sunlit daytime Bikini Bottom sky gradient.
	var top := Color("#169bd1") if city_mode else Color("#128bc4")
	var mid := Color("#46c8e0") if city_mode else Color("#3fc0dc")
	var bottom := Color("#9beee4") if city_mode else Color("#8ee8dc")
	for i in range(40):
		var t := float(i) / 39.0
		var col := top.lerp(mid, t * 2.0) if t < 0.5 else mid.lerp(bottom, (t - 0.5) * 2.0)
		draw_rect(Rect2(0, float(i) * 13.5, 960, 14.5), col)
	for i in range(5):
		var x := float(52 + i * 205)
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 56, 0), Vector2(x + 205, 250), Vector2(x + 85, 250)]), Color(0.92, 1.0, 0.96, 0.13))
	for center in [Vector2(98, 52), Vector2(362, 68), Vector2(680, 44), Vector2(878, 86)]:
		var flower := PackedVector2Array()
		for i in range(65):
			var a := i * TAU / 64.0
			var r := 21.0 * (0.70 + 0.30 * cos(5.0 * a))
			flower.append(center + Vector2(cos(a), sin(a)) * r)
		draw_polyline(flower, Color(0.92, 1.0, 0.95, 0.58), 2.8, true)
	# Distant seabed hills (soft contrast for depth separation).
	var hills := PackedVector2Array([Vector2(0, 174), Vector2(0, 140), Vector2(85, 121), Vector2(162, 145), Vector2(250, 116), Vector2(340, 141), Vector2(440, 121), Vector2(550, 143), Vector2(670, 118), Vector2(775, 140), Vector2(860, 119), Vector2(960, 139), Vector2(960, 190)])
	draw_colored_polygon(hills, Color("#4ea8ad"))
	if city_mode:
		for i in range(16):
			var x := float(i * 69 - 25)
			var h := float(32 + (i * 47) % 48)
			draw_texture_rect(CITY_TOWERS[i % 3], Rect2(x, 170 - h, h * 0.78, h), false, Color("#bad8d9"))
	else:
		for i in range(17):
			var x := float(i * 63 - 10)
			var h := float(15 + (i * 29) % 38)
			draw_rect(Rect2(x, 151 - h, 24, h), Color("#5cb0b5"))
			draw_arc(Vector2(x + 12, 151 - h), 11, PI, TAU, 12, Color("#76c9c4"), 3, true)
		for x in [42.0, 282.0, 642.0, 878.0]:
			var h := 22.0 + fmod(x, 13.0)
			draw_rect(Rect2(x, 157 - h, 34, h), Color("#6cb9bc"))
			draw_circle(Vector2(x + 17, 157 - h), 17, Color("#80c9c6"), true, -1, true)
			draw_rect(Rect2(x - 2, 155 - h, 38, 4), Color("#569ba8"))
			for k in range(3):
				draw_circle(Vector2(x + 7 + k * 10, 149), 2.5, Color("#448899"), true, -1, true)
	# Crisp underwater bubbles.
	for i in range(28):
		var p := Vector2(12 + (i * 137) % 935, 12 + (i * 73) % 122)
		var r := 2.2 + float(i % 4)
		draw_arc(p, r, 0, TAU, 12, Color(0.90, 1.0, 0.99, 0.42), 1.6, true)
	# Warm sunlit sandy seabed gradient (makes the dark asphalt road pop!).
	for i in range(24):
		var y := 172.0 + i * 16.0
		draw_rect(Rect2(0, y, 960, 17), Color("#b4d9a2").lerp(Color("#69b092"), float(i) / 23.0))
	# Seabed pebbles & gentle sand ripples.
	for i in range(130):
		var p := Vector2(float((i * 137 + 23) % 960), float(190 + (i * 83) % 350))
		draw_circle(p, 1.5 + float(i % 3), Color(0.32, 0.56, 0.42, 0.24), true, -1, true)
	for i in range(24):
		var p := Vector2(float((i * 173 + 31) % 960), float(205 + (i * 71) % 320))
		draw_arc(p, 7 + float(i % 5) * 2, 0.15, 2.7, 10, Color(0.76, 0.90, 0.72, 0.36), 1.6, true)
	for x in [18, 83, 145, 815, 881, 942]:
		var base := Vector2(x, 490 - (x % 4) * 19)
		draw_line(base, base + Vector2(-9, -32), Color("#268572"), 8, true)
		draw_line(base + Vector2(-5, -16), base + Vector2(-22, -29), Color("#3ba889"), 6, true)
		draw_line(base, base + Vector2(12, -25), Color("#58c499"), 6, true)
		draw_circle(base + Vector2(12, -25), 5.0, Color("#a3e3aa"), true, -1, true)
	# Crisp cartoon curb & high-contrast asphalt road.
	draw_colored_polygon(PackedVector2Array([project_lane(-0.80, 3400), project_lane(2.80, 3400), Vector2(932, 540), Vector2(28, 540)]), Color("#13303d"))
	draw_colored_polygon(PackedVector2Array([project_lane(-0.76, 3400), project_lane(2.76, 3400), Vector2(924, 540), Vector2(36, 540)]), Color("#f0ebd0"))
	draw_colored_polygon(PackedVector2Array([project_lane(-0.67, 3400), project_lane(2.67, 3400), Vector2(900, 540), Vector2(60, 540)]), Color("#31404c"))
	draw_colored_polygon(PackedVector2Array([project_lane(-0.63, 3400), project_lane(2.63, 3400), Vector2(886, 540), Vector2(74, 540)]), Color("#44525e"))
	for edge in [-0.58, 2.58]:
		draw_line(project_lane(edge, 3400), project_lane(edge, 0), Color("#fff5d4"), 3.4, true)
		draw_line(project_lane(edge, 0), Vector2(480 + (edge - 1.0) * 260, 540), Color("#fff5d4"), 4.6, true)

func project_lane(l: float, z: float) -> Vector2:
	var s := 1.0 / (1.0 + maxf(z, 0) / 550.0)
	return Vector2(480 + (l - 1.0) * 210 * s, 142 + 345 * s)
