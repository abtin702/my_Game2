extends Node2D

const SPONGE := preload("res://assets/sponge_character.png")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#10364a"))
	for i in range(24):
		var y := float(i) * 24
		draw_rect(Rect2(0, y, 960, 24), Color("#16495a").lerp(Color("#102b43"), y/540.0))
	for i in range(28):
		var x := fmod(float(i * 83 + 17), 960.0)
		var y := fmod(float(i * 127 + 31), 510.0)
		draw_arc(Vector2(x, y), 3 + i%5, 0, TAU, 20, Color(0.55, 0.88, 0.89, 0.24), 1.5, true)
	# A simple illustrated underwater skyline.
	for i in range(9):
		var x := i * 75 - 30
		var h := 65 + (i * 43) % 115
		draw_rect(Rect2(x, 430-h, 62, h), Color("#205568"))
		draw_arc(Vector2(x+31, 430-h), 30, PI, TAU, 24, Color("#286275"), 8, true)
		for j in range(3):
			draw_circle(Vector2(x+16+j*15, 450-h), 4, Color("#57999d"), true, -1, true)
	draw_rect(Rect2(0, 430, 960, 110), Color("#174253"))
	# Shared SpongeBob artwork on the title screen.
	draw_circle(Vector2(265, 300), 114, Color(0.26, 0.72, 0.72, 0.13), true, -1, true)
	draw_texture_rect(SPONGE, Rect2(190, 186, 150, 218), false)
