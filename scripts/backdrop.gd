extends Node2D

const SPONGE := preload("res://assets/sponge_character.png")
const BOAT_ICON := preload("res://assets/ui/icon_boat.svg")

var reduced_motion := false
var clock := 0.0
var bubble_seeds: Array = []

func _ready() -> void:
	for i in range(22):
		bubble_seeds.append({
			"x": fmod(float(i * 97 + 29), 960.0),
			"y": fmod(float(i * 131 + 19), 540.0),
			"r": 4.0 + float(i % 5) * 2.8,
			"speed": 14.0 + float(i % 4) * 9.0,
			"phase": float(i) * 0.85
		})

func set_reduced_motion(enabled: bool) -> void:
	reduced_motion = enabled
	queue_redraw()

func _process(delta: float) -> void:
	if not visible or reduced_motion:
		return
	clock += delta
	queue_redraw()

func _draw() -> void:
	# Bright, cheerful underwater gradient inspired by Bikini Bottom daytime.
	var top_col := Color("#1692bd")
	var mid_col := Color("#146d96")
	var bot_col := Color("#0c4564")
	for i in range(28):
		var t := float(i) / 27.0
		var col := top_col.lerp(mid_col, t * 2.0) if t < 0.5 else mid_col.lerp(bot_col, (t - 0.5) * 2.0)
		draw_rect(Rect2(0, float(i) * 20.0, 960, 21.0), col)

	# Soft sunlit caustic shafts from the surface.
	for i in range(5):
		var sway := sin(clock * 0.55 + float(i) * 1.3) * 18.0 if not reduced_motion else 0.0
		var x := 40.0 + float(i) * 195.0 + sway
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(x, 0),
				Vector2(x + 56, 0),
				Vector2(x + 190, 440),
				Vector2(x + 65, 440)
			]),
			Color(0.75, 0.98, 0.96, 0.075)
		)

	# Classic cartoon underwater flower clouds (subtle so UI pops).
	for f: Vector3 in [Vector3(96, 72, 22), Vector3(368, 52, 18), Vector3(452, 134, 15), Vector3(882, 68, 20)]:
		var drift := sin(clock * 0.35 + f.x * 0.02) * 8.0 if not reduced_motion else 0.0
		var center := Vector2(f.x + drift, f.y)
		var flower := PackedVector2Array()
		for k in range(56):
			var a := float(k) * TAU / 55.0
			var r: float = f.z * (0.72 + 0.28 * cos(5.0 * a))
			flower.append(center + Vector2(cos(a), sin(a)) * r)
		draw_polyline(flower, Color(0.78, 0.97, 0.98, 0.28), 2.5, true)

	# Layered distant coral hills for depth.
	var far_hills := PackedVector2Array([
		Vector2(0, 460), Vector2(0, 360), Vector2(95, 322), Vector2(195, 368),
		Vector2(305, 316), Vector2(420, 355), Vector2(545, 326), Vector2(675, 360),
		Vector2(805, 318), Vector2(960, 350), Vector2(960, 460)
	])
	draw_colored_polygon(far_hills, Color("#125777"))

	# Stylized underwater skyline with soft contrast.
	for i in range(10):
		var x := float(i * 82 - 22)
		var h := float(72 + (i * 47) % 120)
		var base_y := 442.0
		draw_rect(Rect2(x, base_y - h, 56, h), Color("#196883"))
		draw_arc(Vector2(x + 28, base_y - h), 28, PI, TAU, 20, Color("#247c96"), 7, true)
		for j in range(3):
			draw_circle(Vector2(x + 14 + j * 14, base_y - h + 22), 4.0, Color("#73cfd1", 0.55), true, -1, true)

	# Foreground warm sandy seabed wave.
	var sand := PackedVector2Array([Vector2(0, 540), Vector2(0, 438)])
	for s in range(17):
		var sx := float(s) * 60.0
		var sy := 436.0 + sin(float(s) * 0.65) * 10.0
		sand.append(Vector2(sx, sy))
	sand.append(Vector2(960, 540))
	draw_colored_polygon(sand, Color("#1f6473"))
	var sand_rim := PackedVector2Array()
	for s in range(17):
		var sx := float(s) * 60.0
		var sy := 436.0 + sin(float(s) * 0.65) * 10.0
		sand_rim.append(Vector2(sx, sy))
	draw_polyline(sand_rim, Color("#49a8ad", 0.45), 3.0, true)

	# Animated swaying sea kelp on the left edge.
	for kx in [34.0, 68.0, 446.0]:
		var sway := sin(clock * 1.4 + kx * 0.1) * 10.0 if not reduced_motion else 0.0
		var base := Vector2(kx, 456)
		var tip := Vector2(kx + sway, 376 if kx != 446.0 else 396)
		var mid := Vector2(kx - sway * 0.4, 416)
		draw_polyline(PackedVector2Array([base, mid, tip]), Color("#1e7f74"), 9.0, true)
		draw_polyline(PackedVector2Array([base, mid, tip]), Color("#36b599"), 4.5, true)

	# Rising cartoon bubbles with crisp highlight rim.
	for b in bubble_seeds:
		var y := fmod(float(b["y"]) - clock * float(b["speed"]) + 540.0 * 10.0, 540.0) if not reduced_motion else float(b["y"])
		var x := float(b["x"]) + (sin(clock * 1.1 + float(b["phase"])) * 7.0 if not reduced_motion else 0.0)
		var r := float(b["r"])
		draw_circle(Vector2(x, y), r, Color(0.68, 0.96, 0.98, 0.10), true, -1, true)
		draw_arc(Vector2(x, y), r, 0, TAU, 16, Color(0.80, 0.98, 1.0, 0.38), 1.6, true)
		draw_arc(Vector2(x - r * 0.22, y - r * 0.22), r * 0.42, PI * 1.05, PI * 1.6, 8, Color(1, 1, 1, 0.55), 1.5, true)

	# Hero SpongeBob stage spotlight & gentle animated bobbing.
	var hero_center := Vector2(262, 326)
	var pulse := sin(clock * 1.8) * 6.0 if not reduced_motion else 0.0
	var bob := sin(clock * 2.2) * 5.0 if not reduced_motion else 0.0
	var tilt := sin(clock * 1.35) * 0.035 if not reduced_motion else 0.0

	draw_circle(hero_center, 128.0 + pulse, Color("#33c7d1", 0.14), true, -1, true)
	draw_circle(hero_center, 96.0 + pulse * 0.6, Color("#ffd859", 0.12), true, -1, true)
	draw_arc(hero_center, 108.0 + pulse * 0.4, 0, TAU, 48, Color("#8cecf0", 0.22), 2.5, true)

	# Grounded soft shadow beneath SpongeBob.
	draw_set_transform(Vector2(hero_center.x, 444), 0, Vector2(1.0, 0.24))
	draw_circle(Vector2.ZERO, 66.0 - bob * 1.2, Color(0.03, 0.13, 0.20, 0.45), true, -1, true)
	draw_set_transform(Vector2.ZERO)

	# Draw SpongeBob with crisp aspect ratio & gentle sway.
	var tex_size := SPONGE.get_size()
	var target_h := 228.0
	var target_w := target_h * (tex_size.x / maxf(tex_size.y, 1.0))
	draw_set_transform(Vector2(hero_center.x, hero_center.y + 8 + bob), tilt)
	draw_texture_rect(SPONGE, Rect2(-target_w * 0.5, -target_h * 0.5, target_w, target_h), false)
	draw_set_transform(Vector2.ZERO)

	# Tiny floating boat badge accent near the bottom-left of the hero stage.
	draw_texture_rect(BOAT_ICON, Rect2(118, 386 - bob * 0.5, 48, 48), false)
