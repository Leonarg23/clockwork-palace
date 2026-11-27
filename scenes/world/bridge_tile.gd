# M02 — a bridge tile: falls when the palace winds down, comes back when the world is rewound.
extends StaticBody2D

var size := Vector2(100, 24)
var origin := Vector2.ZERO
var fallen := false
var frozen := false

var _cs: CollisionShape2D
var _vel := 0.0


func setup(p_size: Vector2) -> void:
	size = p_size
	_cs = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	_cs.shape = rect
	add_child(_cs)


func collapse() -> void:
	if fallen:
		return
	fallen = true
	_vel = 0.0
	if _cs:
		_cs.set_deferred("disabled", true)


func can_record() -> bool:
	return not fallen


func restore() -> void:
	fallen = false
	frozen = false
	_vel = 0.0
	global_position = origin
	if _cs:
		_cs.set_deferred("disabled", false)


func _physics_process(delta: float) -> void:
	if frozen or not fallen:
		return
	_vel += 1600.0 * delta
	position.y += _vel * delta


func _draw() -> void:
	draw_rect(Rect2(-size * 0.5, size), Color("#3b2a1d"))
	draw_rect(Rect2(Vector2(-size.x * 0.5, -size.y * 0.5), Vector2(size.x, 4)), Color("#c99a4e"))
	draw_rect(Rect2(-4, -size.y * 0.5 + 5, 8, 8), Color("#2b1d13"))
