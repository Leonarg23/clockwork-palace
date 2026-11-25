# M04 gym — the hook: H pulls the player to a point ~600 px to the right (max length 3.5 "units").
extends Node2D

const Player := preload("res://scenes/gyms/hook_player.gd")
var _p: Node2D = null


func _ready() -> void:
	_p = Player.new()
	add_child(_p)
	_p.position = Vector2(80, 420)


func _draw() -> void:
	draw_rect(Rect2(0, 600, 1600, 100), Color("#2b1d13"))