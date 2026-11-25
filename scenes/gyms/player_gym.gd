# M02 gym — the player, a moving obstacle, the rewind.
extends Node2D


func _ready() -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_A
	_add("move_left", e)
	var d := InputEventKey.new()
	d.keycode = KEY_D
	_add("move_right", d)


func _add(name: String, ev: InputEventKey) -> void:
	if not InputMap.has_action(name):
		InputMap.add_action(name)
	InputMap.action_add_event(name, ev)


func _process(delta: float) -> void:
	var dir := 0.0
	if Input.is_action_pressed("move_left"):
		dir -= 1.0
	if Input.is_action_pressed("move_right"):
		dir += 1.0
	translate(Vector2(dir * 350.0 * delta, 0.0))


func _draw() -> void:
	draw_rect(Rect2(-20, -20, 40, 40), Color("#1a1009"))
