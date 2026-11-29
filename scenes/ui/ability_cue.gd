# Immediate visual answer to an ability press: ring + short label.
extends Control

const DURATION := 0.55

var last_cue := ""

var _kind := ""
var _left := 0.0
var _strength := 1.0
var _label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(96, 110)
	size = Vector2(96, 110)
	_label = Label.new()
	_label.position = Vector2(-30, 76)
	_label.add_theme_font_size_override("font_size", 16)
	_label.add_theme_color_override("font_color", Color("#e8c77a"))
	add_child(_label)


func show_cue(kind: String, strength: float = 1.0) -> void:
	last_cue = kind
	_kind = kind
	_left = DURATION
	_strength = clampf(strength, 0.0, 1.0)
	_label.text = _text_for(kind)
	_label.add_theme_color_override("font_color", _color_for(kind))
	queue_redraw()


func _process(delta: float) -> void:
	if _left <= 0.0:
		return
	_left = maxf(_left - delta, 0.0)
	if _left <= 0.0:
		_label.text = ""
	queue_redraw()


func _draw() -> void:
	if _left <= 0.0:
		return
	var f: float = _left / DURATION
	var col := _color_for(_kind)
	col.a = f * 0.9
	var c := Vector2(48, 48)
	var radius := 15.0 + (1.0 - f) * 28.0 * _strength
	draw_arc(c, radius, 0.0, TAU, 32, col, 3.0 + 3.0 * f)
	draw_arc(c, radius + 5.0, -PI * 0.5, -PI * 0.5 + TAU * f, 24, col, 2.0)


func _color_for(kind: String) -> Color:
	if kind == "perfect":
		return Color("#f2d27b")
	if kind == "blocked" or kind == "active":
		return Color("#c45545")
	if kind == "cooldown":
		return Color("#8a7560")
	if kind == "stop":
		return Color("#8fd0c8")
	return Color("#b9c9e8")


func _text_for(kind: String) -> String:
	if kind == "perfect":
		return "ИДЕАЛЬНО"
	if kind == "blocked":
		return "НЕТ ЗАРЯДА"
	if kind == "active":
		return "УЖЕ АКТИВНО"
	if kind == "cooldown":
		return "ПЕРЕЗАРЯДКА"
	if kind == "stop":
		return "СТОП"
	return "ЗАМЕДЛЕНИЕ"
