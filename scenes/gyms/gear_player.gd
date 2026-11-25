# M05 — gear player. Hold G — carry the gear. Only one gear at a time, pickup is drop.
extends Node2D

const PICKUP := "pickup"


func _ready() -> void:
	var p := InputEventKey.new()
	p.keycode = KEY_G
	_add("gear", p)


func _add(name: String, ev: InputEventKey) -> void:
	if not InputMap.has_action(name):
		InputMap.add_action(name)
	InputMap.action_add_event(name, ev)


func _draw() -> void:
	draw_rect(Rect2(700, 640, 40, 40), Color("#c99a4e"))
