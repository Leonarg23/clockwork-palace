# M08 — checkpoint: touching it sets the respawn point and refills rewind charges.
extends Area2D

signal touched(at: Vector2)

var active := false


func _ready() -> void:
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(56, 90)
	cs.shape = rect
	cs.position = Vector2(0, -45)
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if not active:
		active = true
		queue_redraw()
	touched.emit(global_position)


func _draw() -> void:
	var col := Color("#d8c39b") if active else Color("#6b5a44")
	draw_rect(Rect2(-3, -70, 6, 70), col)
	draw_rect(Rect2(-14, -78, 28, 12), col)
	draw_rect(Rect2(-20, -6, 40, 6), Color("#2b1d13"))
	if active:
		draw_circle(Vector2(0, -74), 5, Color("#e8c77a"))
