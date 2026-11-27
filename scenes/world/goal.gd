# The great clock: the end of the slice.
extends Area2D

signal reached

var _hit := false


func _ready() -> void:
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(90, 200)
	cs.shape = rect
	cs.position = Vector2(0, -100)
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _hit or not body.is_in_group("player"):
		return
	_hit = true
	reached.emit()


func _draw() -> void:
	draw_rect(Rect2(-46, -210, 92, 210), Color("#4a3828"))
	draw_circle(Vector2(0, -150), 38, Color("#c99a4e"))
	draw_circle(Vector2(0, -150), 30, Color("#2b1d13"))
	draw_line(Vector2(0, -150), Vector2(0, -172), Color("#e8c77a"), 3)
	draw_line(Vector2(0, -150), Vector2(14, -150), Color("#e8c77a"), 3)
	draw_rect(Rect2(-8, -40, 16, 40), Color("#2b1d13"))
