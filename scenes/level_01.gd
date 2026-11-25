# Vertical slice — level_01. The level floor, checkpoints and the player (M01 movement, M02 rewind, M08 checkpoints).
extends Node2D

const Player := preload("res://scenes/gyms/player_gym.gd")
const Checkpoint := preload("res://scenes/checkpoint.gd")


func _ready() -> void:
	_add_inputs()
	_spawn_player()
	_spawn_checkpoints()


func _spawn_player() -> void:
	var p := Player.new()
	p.global_position = Vector2(80, 400)
	add_child(p)


func _spawn_checkpoints() -> void:
	for i in range(3):
		var c := Checkpoint.new()
		c.global_position = Vector2(300 + i * 500, 680)
		add_child(c)


func _add_inputs() -> void:
	var actions: Array = ["move_left", "move_right", "wind", "attack", "menu_confirm"]
	var keys: Array = [KEY_A, KEY_D, KEY_W, KEY_S, KEY_P]
	for i in range(actions.size()):
		var action_name: String = actions[i]
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		var e := InputEventKey.new()
		e.keycode = keys[i]
		InputMap.action_add_event(action_name, e)


func _draw() -> void:
	draw_rect(Rect2(0, 720, 1600, 20), Color("#2b1d13"))
	draw_rect(Rect2(0, 700, 1600, 20), Color("#4a3828"))
	for i in range(20):
		draw_rect(Rect2(i * 80 + 600, 640, 40, 60), Color("#2f6f6a"))
