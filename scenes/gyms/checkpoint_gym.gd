# M08 — checkpoints gym. 3 checkpoints along the path; player moves, presses R to restart and loses nothing on checkpoint.
extends Node2D

var _chk := 0


func _process(delta: float) -> void:
	if InputMap.has_action("move_right"):
		if Input.is_action_pressed("move_right"):
			global_position.x += 200.0 * delta


func _draw() -> void:
	draw_rect(Rect2(0, 600, 1600, 100), Color("#2b1d13"))
	for i in range(3):
		draw_rect(Rect2(400 + i * 600, 580, 10, 20), Color("#d8c39b"))
