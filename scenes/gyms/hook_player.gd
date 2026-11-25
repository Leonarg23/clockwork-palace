# M04 — hook player. Hold H (hook) — the player is pulled along the target's axis; releases on hit.
extends Node2D

const HOOK := "hook"
var hook_t := -1.0
var target_pos := Vector2(-1, -1)
var grabbed := false


func _ready() -> void:
	var h := InputEventKey.new()
	h.keycode = KEY_H
	_add(HOOK, h)


func _add(name: String, ev: InputEventKey) -> void:
	if not InputMap.has_action(name):
		InputMap.add_action(name)
	InputMap.action_add_event(name, ev)


func _process(delta: float) -> void:
	if InputMap.has_action("use_hook"):
		if Input.is_action_just_pressed("use_hook"):
			if !grabbed:
				grabbed = true
				target_pos = global_position + Vector2(600, 0)
		elif Input.is_action_just_released("use_hook"):
			grabbed = false
		if grabbed and target_pos != Vector2(-1, -1):
			global_position = global_position.move_toward(target_pos, 600.0 * delta)


func _draw() -> void:
	if grabbed and target_pos != Vector2(-1, -1):
		draw_line(global_position, target_pos, Color("#2f6f6a"), 2.0)
	draw_rect(Rect2(global_position.x - 15, global_position.y - 30, 30, 40), Color("#1a1009"))
