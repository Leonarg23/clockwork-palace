extends Node2D

var speed := 200.0


func _ready() -> void:
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = "Clockwork Palace - Hello, mechanic"
	add_child(label)
	var a := InputEventKey.new()
	a.keycode = KEY_A
	_add_event("move_left", a)
	var d := InputEventKey.new()
	d.keycode = KEY_D
	_add_event("move_right", d)


func _add_event(name: String, ev: InputEventKey) -> void:
	if not InputMap.has_action(name):
		InputMap.add_action(name)
	InputMap.action_add_event(name, ev)


func _process(delta: float) -> void:
	var dir := 0.0
	if Input.is_action_pressed("move_left"):
		dir -= 1.0
	if Input.is_action_pressed("move_right"):
		dir += 1.0
	translate(Vector2(dir * speed * delta, 0.0))
