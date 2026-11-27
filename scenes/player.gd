# M01 — movement: run, jump, coyote time, jump buffer, variable jump height.
extends CharacterBody2D

const SPEED := 320.0
const ACCEL := 2400.0
const FRICTION := 2800.0
const GRAVITY := 1900.0
const MAX_FALL := 1200.0
const JUMP_SPEED := -640.0
const COYOTE := 0.12
const BUFFER := 0.12

var control_locked := false

var _coyote := 0.0
var _buffer := 0.0
var _facing := 1.0


func _ready() -> void:
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(26, 46)
	cs.shape = rect
	add_child(cs)
	var cam := Camera2D.new()
	cam.position = Vector2(0, -80)
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = 6000
	cam.limit_bottom = 720
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 9.0
	add_child(cam)
	cam.make_current()


func _physics_process(delta: float) -> void:
	var dir := 0.0
	if not control_locked:
		if Input.is_action_pressed("move_left"):
			dir -= 1.0
		if Input.is_action_pressed("move_right"):
			dir += 1.0
	if dir != 0.0:
		_facing = dir
		velocity.x = move_toward(velocity.x, dir * SPEED, ACCEL * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	if is_on_floor():
		_coyote = COYOTE
	else:
		_coyote = maxf(_coyote - delta, 0.0)

	if not control_locked and Input.is_action_just_pressed("jump"):
		_buffer = BUFFER
	else:
		_buffer = maxf(_buffer - delta, 0.0)

	if _buffer > 0.0 and _coyote > 0.0:
		velocity.y = JUMP_SPEED
		_buffer = 0.0
		_coyote = 0.0

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.45

	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	move_and_slide()
	queue_redraw()


func _draw() -> void:
	var coat := Color("#1a1009")
	var brass := Color("#c99a4e")
	draw_rect(Rect2(-13, -23, 26, 46), coat)
	draw_rect(Rect2(-13, -12, 26, 3), brass.darkened(0.45))
	var bx := -8.0 * _facing
	draw_rect(Rect2(bx - 4, -19, 8, 5), Color("#8a3b2e"))
	draw_rect(Rect2(bx - 5, -5, 10, 6), brass)
	draw_rect(Rect2(-9, -34, 18, 12), coat)
	draw_rect(Rect2(-4 + 5.0 * _facing, -29, 5, 3), Color("#d8c39b"))
