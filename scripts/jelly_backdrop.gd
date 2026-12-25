extends Node2D

const FIELD := preload("res://assets/jelly_fields.svg")

func _draw() -> void:
	draw_texture_rect(FIELD, Rect2(0, 0, 960, 540), false)
