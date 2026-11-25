extends Node2D

var speed := 200.0

func _process(delta: float) -> void:
	var d := 0.0
	if Input.is_action_pressed("move_left"):
		d -= 1.0
	if Input.is_action_pressed("move_right"):
		d += 1.0
	translate(Vector2(d * speed * delta, 0.0))
