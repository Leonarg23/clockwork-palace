# A solid ledge: collision box plus its drawn face.
extends StaticBody2D

var size := Vector2(200, 22)


func setup(p_size: Vector2) -> void:
	size = p_size
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	cs.shape = rect
	add_child(cs)


func _draw() -> void:
	draw_rect(Rect2(-size * 0.5, size), Color("#3b2a1d"))
	var lip := Vector2(-size.x * 0.5, -size.y * 0.5)
	draw_rect(Rect2(lip, Vector2(size.x, 4)), Color("#c99a4e").darkened(0.25))
	var foot := Vector2(-size.x * 0.5, size.y * 0.5 - 3)
	draw_rect(Rect2(foot, Vector2(size.x, 3)), Color("#2b1d13"))
