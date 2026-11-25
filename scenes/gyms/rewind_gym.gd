# M02 gym — rewind. Player moves with A/D; press R to restart, Z for rewind (hold).
extends Node2D

const Player := preload("res://scenes/gyms/player_gym.gd")


func _ready() -> void:
	add_child(Player.new())
	var r := InputEventKey.new()
	r.keycode = KEY_R
	var z := InputEventKey.new()
	z.keycode = KEY_Z


func _process(delta: float) -> void:
	pass


func _draw() -> void:
	draw_rect(Rect2(0, 600, 1600, 100), Color("#2b1d13"))
