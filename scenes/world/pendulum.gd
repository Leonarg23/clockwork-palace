# A swinging blade: the palace's clock hand. Stops when time is stopped.
extends Node2D

signal hit

var length := 170.0
var period := 1.2
var arc := 1.1
var phase_offset := 0.0
var frozen := false
var slow := 1.0

var _t := 0.0
var _blade: Area2D


func _ready() -> void:
	add_to_group("timed")
	_blade = Area2D.new()
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 20.0
	cs.shape = circle
	_blade.add_child(cs)
	add_child(_blade)
	_blade.body_entered.connect(_on_body_entered)
	_update_blade()


func set_frozen(value: bool) -> void:
	frozen = value


func set_slow(factor: float) -> void:
	slow = factor


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		hit.emit()


func _physics_process(delta: float) -> void:
	if frozen:
		return
	_t += delta * slow
	_update_blade()


func _update_blade() -> void:
	var angle := sin((_t + phase_offset) * TAU / period) * arc
	_blade.position = Vector2(sin(angle), cos(angle)) * length
	queue_redraw()


func _draw() -> void:
	var angle := sin((_t + phase_offset) * TAU / period) * arc
	var tip := Vector2(sin(angle), cos(angle)) * length
	draw_line(Vector2.ZERO, tip, Color("#6b5a44"), 4)
	draw_circle(Vector2.ZERO, 8, Color("#c99a4e"))
	draw_circle(tip, 18, Color("#3b2a1d"))
	draw_circle(tip, 12, Color("#c99a4e"))
	draw_circle(tip, 5, Color("#1b120c"))
