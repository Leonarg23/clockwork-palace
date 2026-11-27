# A secret trophy mechanism: one of the gears that make the palace worth exploring.
extends Area2D

signal collected

var _taken := false


func _ready() -> void:
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 24.0
	cs.shape = circle
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _taken or not body.is_in_group("player"):
		return
	_taken = true
	collected.emit()
	queue_redraw()


func _draw() -> void:
	var col := Color("#6b5a44") if _taken else Color("#e8c77a")
	for i in range(8):
		var a := TAU * float(i) / 8.0
		draw_line(Vector2(cos(a), sin(a)) * 14, Vector2(cos(a), sin(a)) * 22, col, 4)
	draw_circle(Vector2.ZERO, 14, col)
	draw_circle(Vector2.ZERO, 6, Color("#1b120c"))
