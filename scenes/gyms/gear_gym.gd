# M05 gym — the gear: G picks it up/drops it, one gear on the player at a time.
extends Node2D

const Player := preload("res://scenes/gyms/gear_player.gd")
var _p: Node2D = null


func _ready() -> void:
	_p = Player.new()
	add_child(_p)
	_p.position = Vector2(80, 420)


func _draw() -> void:
	draw_rect(Rect2(0, 600, 1600, 100), Color("#2b1d13"))
