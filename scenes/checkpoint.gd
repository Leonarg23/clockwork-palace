# M08 checkpoint — the player respawns here without loss.
extends Node2D
var _touched := false


func _draw() -> void:
	draw_rect(Rect2(-15, -10, 30, 20), Color("#d8c39b"))
