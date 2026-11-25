# Main menu — in the game's style, minimal: title, Play opens the level.
extends Control

const LEVEL := "res://scenes/level_01.tscn"


func _input(event: InputEvent) -> void:
	if event is not InputEventKey or not event.pressed:
		return
	if Input.is_action_pressed("menu_confirm"):
		call_deferred("_open_level")


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1600, 720), Color("#2b1d13"))
	draw_rect(Rect2(560, 150, 500, 120), Color("#d8c39b"))
