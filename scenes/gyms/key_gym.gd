# M03 gym — the key: E winds the key (charge), S attacks.
extends Node2D

const Player := preload("res://scenes/gyms/key_player.gd")


func _ready() -> void:
	add_child(Player.new())


func _draw() -> void:
	draw_rect(Rect2(0, 600, 1600, 100), Color("#2b1d13"))
	draw_rect(Rect2(80, 560, 320, 60), Color("#d8c39b"))
