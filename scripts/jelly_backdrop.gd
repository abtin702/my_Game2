extends Node2D

# Redesigned sunlit Jellyfish Fields layered backdrop (low draw cost, vibrant cartoon palette).

func _draw() -> void:
	# Bright turquoise-to-aqua underwater sky gradient.
	var top := Color("#179cd1")
	var mid := Color("#3bc2dc")
	var bot := Color("#88ebdf")
	for i in range(30):
		var t := float(i) / 29.0
		var col := top.lerp(mid, t * 2.0) if t < 0.5 else mid.lerp(bot, (t - 0.5) * 2.0)
		draw_rect(Rect2(0, float(i) * 18.0, 960, 19.0), col)

	# Sunlit caustic shafts streaming from the surface.
	for i in range(5):
		var x := 45.0 + float(i) * 200.0
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(x, 0),
				Vector2(x + 58, 0),
				Vector2(x + 210, 260),
				Vector2(x + 75, 260)
			]),
			Color(0.92, 1.0, 0.96, 0.12)
		)

	# Classic cartoon flower clouds in the sky.
	for f: Vector3 in [Vector3(92, 54, 23), Vector3(315, 76, 17), Vector3(580, 44, 20), Vector3(845, 72, 24)]:
		var flower := PackedVector2Array()
		for k in range(56):
			var a := float(k) * TAU / 55.0
			var r: float = f.z * (0.70 + 0.30 * cos(5.0 * a))
			flower.append(Vector2(f.x + cos(a) * r, f.y + sin(a) * r))
		draw_polyline(flower, Color(1.0, 1.0, 0.94, 0.52), 2.8, true)

	# Distant tiny jellyfish silhouettes drifting high above the hills.
	for j in [Vector2(215, 108), Vector2(735, 96)]:
		draw_arc(j, 11.0, PI, TAU, 14, Color("#ff9bd2", 0.58), 6.0, true)
		draw_circle(j + Vector2(0, 1), 10.5, Color("#ffb8e0", 0.48), true, -1, true)
		for t in [-6, 0, 6]:
			draw_line(j + Vector2(t, 4), j + Vector2(t + 2, 18), Color("#ff8ac9", 0.45), 1.8, true)

	# Layered sunlit rolling hills (cool-far to warm-near for crisp depth).
	var far_hills := PackedVector2Array([
		Vector2(0, 200), Vector2(0, 134), Vector2(115, 98), Vector2(245, 140),
		Vector2(385, 94), Vector2(520, 136), Vector2(675, 92), Vector2(825, 134),
		Vector2(960, 106), Vector2(960, 200)
	])
	draw_colored_polygon(far_hills, Color("#49a89d"))

	var mid_hills := PackedVector2Array([
		Vector2(0, 210), Vector2(0, 156), Vector2(95, 128), Vector2(210, 162),
		Vector2(345, 122), Vector2(495, 158), Vector2(640, 120), Vector2(790, 158),
		Vector2(960, 130), Vector2(960, 210)
	])
	draw_colored_polygon(mid_hills, Color("#62c287"))

	# Vibrant sunlit meadow floor.
	for i in range(22):
		var y := 168.0 + float(i) * 17.5
		draw_rect(Rect2(0, y, 960, 18.5), Color("#6acb79").lerp(Color("#3b9963"), float(i) / 21.0))

	# Crisp cartoon sea flowers & meadow speckles scattered on the ground edges.
	for i in range(26):
		var fx := fmod(float(i * 157 + 21), 960.0)
		var fy := 196.0 + fmod(float(i * 93 + 17), 320.0)
		if fx > 210.0 and fx < 750.0:
			continue
		var petal := Color("#ff87c3") if i % 3 == 0 else (Color("#ffd859") if i % 3 == 1 else Color("#9bf0ff"))
		draw_circle(Vector2(fx, fy), 6.0, petal, true, -1, true)
		draw_circle(Vector2(fx, fy), 2.6, Color("#fff5c2"), true, -1, true)

	# Rising background bubbles.
	for i in range(24):
		var p := Vector2(18 + (i * 149) % 925, 12 + (i * 67) % 135)
		var r := 2.5 + float(i % 4) * 1.4
		draw_arc(p, r, 0, TAU, 12, Color(0.92, 1.0, 1.0, 0.42), 1.6, true)
