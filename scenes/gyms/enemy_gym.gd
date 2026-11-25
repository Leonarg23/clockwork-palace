# M06 — enemy gym: two enemies of different rules; player tries to dodge.
extends Node2D

const Player := preload("res://scenes/gyms/player_gym.gd")
const EnemyA := preload("res://scenes/gyms/enemy_a.gd")


func _ready() -> void:
	add_child(Player.new())
	for i in range(2):
		var e := EnemyA.new()
		e.global_position = Vector2(150 + i * 450, 420)
		add_child(e)


func _draw() -> void:
	draw_rect(Rect2(0, 600, 1600, 100), Color("#2b1d13"))
