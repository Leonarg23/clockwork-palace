# A pickup: a charge (+1) or the next tier of the time power (slow -> stop).
extends Area2D

signal granted(kind: String)

var kind := "charge"
var _taken := false


func _ready() -> void:
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 22.0
	cs.shape = circle
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _taken or not body.is_in_group("player"):
		return
	_taken = true
	granted.emit(kind)
	queue_redraw()


func _draw() -> void:
	var col := Color("#6b5a44") if _taken else Color("#8fd0c8")
	draw_circle(Vector2.ZERO, 16, col)
	draw_circle(Vector2.ZERO, 9, Color("#1b120c"))
	draw_line(Vector2.ZERO, Vector2(0, -9), Color("#e8c77a"), 2.0)
	draw_line(Vector2.ZERO, Vector2(6, 0), Color("#e8c77a"), 2.0)
	if not _taken:
		draw_arc(Vector2.ZERO, 20, 0.0, TAU, 24, Color(0.56, 0.82, 0.78, 0.5), 2.0)
