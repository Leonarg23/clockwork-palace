# The beat dial: the hand passes the notch every BEAT_PERIOD. Press on the notch for a perfect stop.
extends Control

var _phase := 0.0
var _perfect := false
var _charges := 2
var _max_charges := 2
var _frozen := false


func set_state(phase: float, perfect: bool, charges: int, max_charges: int, frozen: bool) -> void:
	_phase = phase
	_perfect = perfect
	_charges = charges
	_max_charges = max_charges
	_frozen = frozen
	queue_redraw()


func _draw() -> void:
	var c := Vector2(48, 48)
	draw_circle(c, 38, Color(0.08, 0.05, 0.03, 0.85))
	draw_arc(c, 38, 0.0, TAU, 48, Color("#4a3828"), 2.0)
	if _perfect:
		draw_arc(c, 38, -PI / 2.0 - 0.3, -PI / 2.0 + 0.3, 12, Color("#e8c77a"), 5.0)
	draw_circle(c + Vector2(0, -38), 4, Color("#e8c77a"))
	var ang := -PI / 2.0 + _phase * TAU
	var hand_col := Color("#8fd0c8") if _frozen else Color("#e8c77a")
	draw_line(c, c + Vector2(cos(ang), sin(ang)) * 28, hand_col, 3)
	draw_circle(c, 4, Color("#d8c39b"))
	for i in range(_max_charges):
		var col := Color("#e8c77a") if i < _charges else Color("#4a3828")
		draw_circle(Vector2(34 + i * 14, 88), 4, col)
