# M11 — surgical rewind gym. Press Z while standing: the platform under the player pops back to its start after 0.3 s.
extends Node2D

const Player := preload("res://scenes/gyms/player_gym.gd")

var _pending := false
var _timer := 0.0
var _plat_pos := Vector2(-1, -1)


func _ready() -> void:
	add_child(Player.new())
	var p := get_node_or_null("Player")
	if p:
		p.global_position = Vector2(200, 400)
	_plat_pos = Vector2(400, 700)


func _process(delta: float) -> void:
	var p := get_node_or_null("Player")
	if not p:
		return
	var e := InputEventKey.new()
	e.keycode = KEY_Z
	if e.is_pressed and !_pending:
		if p.global_position.y > 500:
			_pending = true
			p.global_position.y = 400
			draw_platform()


func draw_platform() -> void:
	_timer = 0.0


func _draw() -> void:
	draw_rect(Rect2(0, 600, 1600, 100), Color("#2b1d13"))
	draw_rect(Rect2(400, _plat_pos.y - 500, 200, 30), Color("#d8c39b"))
