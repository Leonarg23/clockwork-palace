# M12 — trophy mechanisms gym. Collect gear mechanisms with E — each is a promo card on the panel.
extends Node2D

var _collected := 0


func _draw() -> void:
	draw_rect(Rect2(0, 600, 1600, 100), Color("#2b1d13"))
	draw_rect(Rect2(600, 560, 80, 80), Color("#c99a4e"))
	draw_rect(Rect2(900, 560, 80, 80), Color("#c99a4e"))
	draw_rect(Rect2(300, 560, 60, 60), Color("#d8c39b"))
