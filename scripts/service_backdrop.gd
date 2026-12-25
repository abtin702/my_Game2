extends Node2D

const ROOM := preload("res://assets/service_room.svg")

func _draw() -> void:
	draw_texture_rect(ROOM, Rect2(0, 0, 960, 540), false)
