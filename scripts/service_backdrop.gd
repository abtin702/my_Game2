extends Node2D

# Redesigned warm cartoon Krusty Krab interior backdrop.

func _draw() -> void:
	# Warm wooden upper wall gradient so the dining room feels bright & cozy.
	var wall_top := Color("#c49a68")
	var wall_bot := Color("#9c7246")
	for i in range(18):
		var t := float(i) / 17.0
		draw_rect(Rect2(0, float(i) * 11.0, 960, 12.0), wall_top.lerp(wall_bot, t))

	# Dark cartoon timber ceiling beam.
	draw_rect(Rect2(0, 0, 960, 56), Color("#593a24"))
	draw_rect(Rect2(0, 54, 960, 5), Color("#2d1a0e"))

	# Vertical wood slat lines across the back wall.
	for x in range(0, 961, 48):
		draw_line(Vector2(x, 58), Vector2(x, 186), Color("#734f30", 0.55), 2.0)

	# Bright ocean porthole windows showing glowing blue water.
	for wx in [135.0, 295.0, 665.0, 825.0]:
		var center := Vector2(wx, 122)
		draw_circle(center, 42.0, Color("#2b190d"), true, -1, true)
		draw_circle(center, 37.0, Color("#8b6239"), true, -1, true)
		draw_circle(center, 29.0, Color("#20a4d4"), true, -1, true)
		draw_arc(center + Vector2(-6, -6), 14.0, PI, PI * 1.65, 10, Color(0.85, 0.99, 1.0, 0.6), 3.0, true)
		draw_circle(center + Vector2(9, 10), 4.0, Color(0.85, 0.99, 1.0, 0.55), true, -1, true)
		draw_line(center + Vector2(-29, 0), center + Vector2(29, 0), Color("#2b190d"), 3.0)
		draw_line(center + Vector2(0, -29), center + Vector2(0, 29), Color("#2b190d"), 3.0)

	# Iconic purple arched swinging double doors at the far horizon center.
	var door_rect := Rect2(414, 92, 132, 92)
	draw_rect(Rect2(door_rect.position - Vector2(6, 4), door_rect.size + Vector2(12, 6)), Color("#2b190d"))
	draw_rect(door_rect, Color("#8b5da6"))
	draw_rect(Rect2(422, 100, 54, 78), Color("#a474bf"))
	draw_rect(Rect2(484, 100, 54, 78), Color("#a474bf"))
	draw_line(Vector2(480, 92), Vector2(480, 184), Color("#2b190d"), 4.0)
	for px in [449.0, 511.0]:
		draw_circle(Vector2(px, 128), 11.0, Color("#35b8dc"), true, -1, true)
		draw_arc(Vector2(px, 128), 11.0, 0, TAU, 16, Color("#2b190d"), 2.5, true)

	# Sunny orange-gold Krusty Krab menu banner sign above the doors.
	draw_rect(Rect2(398, 60, 164, 28), Color("#2b190d"))
	draw_rect(Rect2(401, 63, 158, 22), Color("#ff9c38"))
	draw_rect(Rect2(404, 66, 152, 6), Color("#ffd36e"))

	# Nautical baseboard molding separating wall from floor.
	draw_rect(Rect2(0, 178, 960, 12), Color("#3c2414"))
	draw_rect(Rect2(0, 180, 960, 5), Color("#6e472c"))

	# Rich green-teal Krusty Krab plank floor gradient (classic cartoon colors!).
	var fl_top := Color("#4f8f7b")
	var fl_bot := Color("#2f6356")
	for i in range(24):
		var y := 188.0 + float(i) * 15.0
		draw_rect(Rect2(0, y, 960, 16.0), fl_top.lerp(fl_bot, float(i) / 23.0))

	# Warm overhead light cones on the dining floor.
	for lx in [215.0, 480.0, 745.0]:
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(lx - 26, 56),
				Vector2(lx + 26, 56),
				Vector2(lx + 110, 320),
				Vector2(lx - 110, 320)
			]),
			Color(1.0, 0.90, 0.62, 0.08)
		)
