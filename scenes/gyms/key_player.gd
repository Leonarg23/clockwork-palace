# M03 — key player. E — wind the key (charge). S — attack. Only attacks after wind.
extends Node2D

var charged := 0.0


func _ready() -> void:
	var wind := InputEventKey.new()
	wind.keycode = KEY_W
	_add("wind", wind)
	var attack := InputEventKey.new()
	attack.keycode = KEY_S
	_add("attack", attack)


func _add(name: String, ev: InputEventKey) -> void:
	if not InputMap.has_action(name):
		InputMap.add_action(name)
	InputMap.action_add_event(name, ev)


func _process(delta: float) -> void:
	if InputMap.has_action("wind"):
		if Input.is_action_pressed("wind"):
			charged = min(charged + delta * 5, 0.2)
		else:
			charged = 0.0
	if Input.is_action_just_pressed("attack") and charged > 0.05:
		charged = 0.0


func _draw() -> void:
	draw_rect(Rect2(700, 640, 40, 40), Color("#c99a4e"))
