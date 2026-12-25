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
	# Water and light are painted once. The road and scenery move separately.
	var top := Color("#55b5bb") if city_mode else Color("#176385")
	var bottom := Color("#397fae") if city_mode else Color("#77c9c4")
	for i in range(40):
		var y := float(i) * 13.5
		draw_rect(Rect2(0, y, 960, 14), top.lerp(bottom, float(i)/39.0))
	for i in range(5):
		var x := float(60 + i * 205)
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x+35, 0), Vector2(x+180, 260), Vector2(x+85, 260)]), Color(0.7, 0.95, 0.85, 0.09))
	for center in [Vector2(95, 49), Vector2(365, 66), Vector2(680, 38), Vector2(880, 85)]:
		var flower := PackedVector2Array()
		for i in range(101):
			var a := i*TAU/100
			var r := 19*(0.72+0.28*cos(5*a))
			flower.append(center+Vector2(cos(a),sin(a))*r)
		draw_polyline(flower, Color(0.59, 0.85, 0.79, 0.55), 2, true)
	# Distant seabed and low buildings.
	var hills := PackedVector2Array([Vector2(0, 174), Vector2(0, 140), Vector2(85, 121), Vector2(162, 145), Vector2(250, 116), Vector2(340, 141), Vector2(440, 121), Vector2(550, 143), Vector2(670, 118), Vector2(775, 140), Vector2(860, 119), Vector2(960, 139), Vector2(960, 190)])
	draw_colored_polygon(hills, Color("#4b999c"))
	if city_mode:
		for i in range(16):
			var x := float(i*69-25)
			var h := float(32+(i*47)%48)
			draw_texture_rect(CITY_TOWERS[i%3], Rect2(x, 170-h, h*0.78, h), false, Color("#a6c2c3"))
	else:
		for i in range(17):
			var x := float(i*63-10)
			var h := float(15+(i*29)%38)
			draw_rect(Rect2(x, 151-h, 24, h), Color("#579fa3"))
			draw_arc(Vector2(x+12, 151-h), 11, PI, TAU, 12, Color("#67b0ad"), 3, true)
		for x in [42.0, 282.0, 642.0, 878.0]:
			var h := 22.0 + fmod(x, 13.0)
			draw_rect(Rect2(x, 157-h, 34, h), Color("#67a9a9"))
			draw_circle(Vector2(x+17, 157-h), 17, Color("#72b3af"), true, -1, true)
			draw_rect(Rect2(x-2, 155-h, 38, 4), Color("#528f99"))
			for k in range(3):
				draw_circle(Vector2(x+7+k*10, 149), 2.5, Color("#417e8b"), true, -1, true)
	# Bubbles and faint caustics.
	for i in range(32):
		var p := Vector2(12+(i*137)%935, 12+(i*73)%126)
		draw_arc(p, 2+i%4, 0, TAU, 12, Color(0.77, 0.96, 0.91, 0.30), 1.4, true)
	for i in range(24):
		var y := 172.0+i*16.0
		draw_rect(Rect2(0, y, 960, 17), Color("#70b5a8").lerp(Color("#47928d"), float(i)/23))
	# Seabed detail is static and is drawn only once.
	for i in range(145):
		var p := Vector2(float((i*137+23)%960), float(190+(i*83)%350))
		draw_circle(p, 1.5+float(i%3), Color(0.20,0.48,0.46,0.27), true, -1, true)
	for i in range(28):
		var p := Vector2(float((i*173+31)%960), float(205+(i*71)%320))
		draw_arc(p, 7+float(i%5)*2, 0.15, 2.7, 10, Color(0.56,0.76,0.65,0.3), 1.5, true)
	for x in [18, 83, 145, 815, 881, 942]:
		var base := Vector2(x, 490-(x%4)*19)
		draw_line(base, base+Vector2(-9,-32), Color("#40917f"), 6, true)
		draw_line(base+Vector2(-5,-16), base+Vector2(-22,-29), Color("#4b9e86"), 5, true)
		draw_line(base, base+Vector2(12,-25), Color("#63aa8c"), 5, true)
		draw_circle(base+Vector2(12,-25), 4, Color("#91c29b"), true, -1, true)
	# The asphalt and curb stay fixed in perspective.
	draw_colored_polygon(PackedVector2Array([project_lane(-0.77, 3400), project_lane(2.77, 3400), Vector2(927, 540), Vector2(33, 540)]), Color("#b6c6b6"))
	draw_colored_polygon(PackedVector2Array([project_lane(-0.67, 3400), project_lane(2.67, 3400), Vector2(900, 540), Vector2(60, 540)]), Color("#414e59"))
	draw_colored_polygon(PackedVector2Array([project_lane(-0.63, 3400), project_lane(2.63, 3400), Vector2(886, 540), Vector2(74, 540)]), Color("#515d66"))
	for edge in [-0.58, 2.58]:
		draw_line(project_lane(edge, 3400), project_lane(edge, 0), Color("#e0d9b8"), 3, true)
		draw_line(project_lane(edge, 0), Vector2(480+(edge-1)*260, 540), Color("#e0d9b8"), 4, true)

func project_lane(l: float, z: float) -> Vector2:
	var s := 1.0/(1.0+maxf(z, 0)/550.0)
	return Vector2(480 + (l-1.0)*210*s, 142+345*s)
