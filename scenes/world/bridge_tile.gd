# M02 — an aging platform: cracks, shakes, falls. Rewinding time brings it back up.
extends StaticBody2D

var size := Vector2(100, 24)
var origin := Vector2.ZERO
var fallen := false
var frozen := false
var slow := 1.0
var age := 0.0
var aging := false
var age_time := 1.8
var trigger_radius := 260.0

var _armed := false

var _cs: CollisionShape2D
var _vel := 0.0
var _flash := 0.0
var _rise_from := Vector2.ZERO
var _rise_t := 0.0
var _rising := false


func setup(p_size: Vector2) -> void:
	size = p_size
	_cs = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	_cs.shape = rect
	add_child(_cs)


func _ready() -> void:
	var sensor := Area2D.new()
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(size.x - 8.0, 24.0)
	cs.shape = rect
	cs.position = Vector2(0, -size.y * 0.5 - 8.0)
	sensor.add_child(cs)
	add_child(sensor)
	sensor.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not fallen and not _rising:
		_armed = true
		aging = true


func can_record() -> bool:
	return not fallen


func collapse() -> void:
	if fallen:
		return
	fallen = true
	aging = false
	_vel = 0.0
	if _cs:
		_cs.set_deferred("disabled", true)


func restore() -> void:
	fallen = false
	aging = false
	age = 0.0
	frozen = false
	_vel = 0.0
	_armed = false
	if global_position.distance_to(origin) < 4.0:
		global_position = origin
		if _cs:
			_cs.set_deferred("disabled", false)
		_flash = 0.4
		queue_redraw()
		return
	_rise_from = global_position
	_rise_t = 0.0
	_rising = true
	if _cs:
		_cs.set_deferred("disabled", true)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(_flash - delta, 0.0)
		queue_redraw()
	if _rising:
		_rise_t += delta
		var k := minf(_rise_t / 0.35, 1.0)
		var e := 1.0 - pow(1.0 - k, 3.0)
		global_position = _rise_from.lerp(origin, e)
		if k >= 1.0:
			_rising = false
			global_position = origin
			if _cs:
				_cs.set_deferred("disabled", false)
			_flash = 0.5
		queue_redraw()
		return
	if frozen or fallen:
		return
	if not _armed and not _rising:
		var p := get_tree().get_first_node_in_group("player") as Node2D
		if p and absf(p.global_position.x - global_position.x) < trigger_radius:
			_armed = true
			aging = true
	if aging and age < 1.0:
		age = minf(age + delta * slow / age_time, 1.0)
		queue_redraw()
		if age >= 1.0:
			collapse()


func _draw() -> void:
	if fallen:
		var off := origin - global_position
		draw_rect(Rect2(-size * 0.5 + off, size), Color(0.85, 0.75, 0.5, 0.22), false, 2.0)
		return

	var shake := Vector2(sin(Time.get_ticks_msec() * 0.06) * age * 2.5, 0.0)
	draw_set_transform(shake, 0.0, Vector2.ONE)
	draw_rect(Rect2(-size * 0.5, size), Color("#3b2a1d").darkened(age * 0.35))
	draw_rect(Rect2(Vector2(-size.x * 0.5, -size.y * 0.5), Vector2(size.x, 4)), Color("#c99a4e"))
	draw_rect(Rect2(-4, -size.y * 0.5 + 5, 8, 8), Color("#2b1d13"))
	if age > 0.12:
		var a := clampf((age - 0.12) / 0.88, 0.0, 1.0)
		var crack := Color(0.04, 0.02, 0.01, a)
		var top := -size.y * 0.5
		var bottom := size.y * 0.5
		draw_line(Vector2(-size.x * 0.32, top), Vector2(-size.x * 0.12, bottom), crack, 2.0)
		draw_line(Vector2(-size.x * 0.12, bottom), Vector2(size.x * 0.02, top), crack, 2.0)
		draw_line(Vector2(size.x * 0.18, top), Vector2(size.x * 0.34, bottom), crack, 2.0)
	if _flash > 0.0:
		var f := _flash / 0.5
		var grow := Vector2(6, 6) * f
		draw_rect(Rect2(-size * 0.5 - grow, size + grow * 2.0), Color(0.9, 0.8, 0.5, f * 0.8), false, 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
