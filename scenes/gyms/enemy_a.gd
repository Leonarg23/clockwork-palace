# M06 gym — enemy rules. Two enemies with different rules, moving paths. Gym reads: dodge, not kill.
extends Node2D

var _dir := 1.0
var _timer := 0.0


func _process(delta: float) -> void:
	_timer += delta
	translate(Vector2(_dir * 180.0 * delta, 0.0))
	if _timer > 1.0 or global_position.x > 900:
		_dir = -_dir
		_timer = 0.0


func _draw() -> void:
	draw_rect(Rect2(global_position.x - 30, global_position.y - 10, 60, 20), Color("#4a3828"))
