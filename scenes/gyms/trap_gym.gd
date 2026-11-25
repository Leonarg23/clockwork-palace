# M07 gym — traps. An armed trap glyph on the ground, triggered by the player passing.
extends Node2D


func _process(delta: float) -> void:
	var p := get_node_or_null("Player")
	if not p:
		return
	if p.global_position.y > 300:
		draw_rect(Rect2(700, 560, 90, 30), Color("#4a3828"))
		draw_rect(Rect2(715, 580, 60, 10), Color("#ff0000"))
	draw_rect(Rect2(0, 600, 1600, 100), Color("#2b1d13"))
