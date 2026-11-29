# A speaking part of the palace: a vent, a pipe, a mechanism in the wall.
# No NPC dialogue tree, just a short fragment when the player gets close.
extends Area2D

@export var pool_id := "corridor"
@export var trigger_cooldown := 8.0
@export var radius := 56.0

var last_request := ""

var _left := 0.0
var _pulse := 0.0


func _ready() -> void:
	var shape := CircleShape2D.new()
	shape.radius = radius
	var cs := CollisionShape2D.new()
	cs.shape = shape
	add_child(cs)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_left = maxf(_left - delta, 0.0)
	_pulse = maxf(_pulse - delta, 0.0)
	queue_redraw()


func request() -> String:
	_left = trigger_cooldown
	_pulse = 1.0
	last_request = Broadcaster.request(pool_id)
	return last_request


func _on_body_entered(body: Node2D) -> void:
	if _left <= 0.0 and body.is_in_group("player"):
		request()


func _draw() -> void:
	var brass := Color("#c99a4e")
	var dark := Color("#2b1d13")
	draw_rect(Rect2(-48, -18, 96, 36), dark)
	draw_rect(Rect2(-48, -18, 96, 4), brass.darkened(0.35))
	for i in range(4):
		var x := -34.0 + i * 22.0
		draw_rect(Rect2(x, -10, 8, 20), brass.darkened(0.2))
	draw_circle(Vector2(0, -26), 10, dark)
	var glow := 0.25 + _pulse * 0.75
	draw_arc(Vector2(0, -26), 14.0, 0.0, TAU * glow, 24,
		Color(brass.r, brass.g, brass.b, 0.35 + _pulse * 0.65), 2.0)
	if _pulse > 0.0:
		draw_circle(Vector2(0, -26), 4.0 + _pulse * 3.0,
			Color(brass.r, brass.g, brass.b, _pulse))
