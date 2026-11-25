# M10 — boss gym. A great clock: 6 gears that must be pushed with the key; the player must find the order.
extends Node2D


func _process(delta: float) -> void:
	pass


func _draw() -> void:
	draw_rect(Rect2(0, 300, 1600, 600), Color("#4a3828"))
	for i in range(6):
		draw_rect(Rect2(100 + i * 230, 430, 60, 60), Color("#c99a4e"))
	draw_rect(Rect2(800, 200, 320, 80), Color("#2f6f6a"))
