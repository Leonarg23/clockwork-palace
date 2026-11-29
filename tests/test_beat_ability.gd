# M13 input layer: Right Shift only, gamepad X, edge detection and cooldown.
extends "res://addons/gut/test.gd"

const AbilityScript := preload("res://scenes/systems/beat_ability.gd")
const CueScript := preload("res://scenes/ui/ability_cue.gd")

var _pressed: Array = []
var _blocked: Array = []


func _reset_signals() -> void:
	_pressed.clear()
	_blocked.clear()
	Input.action_release("stop")


func _on_pressed(info: Dictionary) -> void:
	_pressed.append(info)


func _on_blocked(reason: String, left: float) -> void:
	_blocked.append({"reason": reason, "left": left})


func test_right_shift_and_gamepad_are_bound() -> void:
	var events := InputMap.action_get_events("stop")
	var has_right_shift := false
	var has_left_shift := false
	var has_pad_x := false
	for event in events:
		if event is InputEventKey:
			var key := event as InputEventKey
			if key.keycode == KEY_SHIFT:
				if key.location == KEY_LOCATION_RIGHT:
					has_right_shift = true
				else:
					has_left_shift = true
		elif event is InputEventJoypadButton:
			var button := event as InputEventJoypadButton
			if button.button_index == JOY_BUTTON_X:
				has_pad_x = true
	assert_true(has_right_shift, "Right Shift activates the beat power")
	assert_false(has_left_shift, "plain Shift does not activate it")
	assert_true(has_pad_x, "gamepad X activates the beat power")


func test_first_press_emits_pressed_and_starts_cooldown() -> void:
	_reset_signals()
	var ability := AbilityScript.new()
	add_child(ability)
	ability.pressed.connect(_on_pressed)
	ability.blocked.connect(_on_blocked)
	Input.action_press("stop")
	ability.tick(0.016, 0.0)
	assert_eq(_pressed.size(), 1, "one press emits once")
	assert_true(bool(_pressed[0].get("perfect", false)), "beat zero is a perfect press")
	assert_gt(ability.cooldown_left, 0.0, "cooldown starts")
	Input.action_release("stop")
	ability.queue_free()


func test_second_press_during_cooldown_is_blocked() -> void:
	_reset_signals()
	var ability := AbilityScript.new()
	add_child(ability)
	ability.pressed.connect(_on_pressed)
	ability.blocked.connect(_on_blocked)
	Input.action_press("stop")
	ability.tick(0.016, 0.0)
	Input.action_release("stop")
	ability.tick(0.05, 0.1)
	Input.action_press("stop")
	ability.tick(0.016, 0.1)
	assert_eq(_pressed.size(), 1, "no second accepted press")
	assert_eq(_blocked.size(), 1, "the blocked press is reported")
	assert_eq(str(_blocked[0].get("reason", "")), "cooldown", "blocked by cooldown")
	Input.action_release("stop")
	ability.queue_free()


func test_holding_does_not_refire() -> void:
	_reset_signals()
	var ability := AbilityScript.new()
	add_child(ability)
	ability.pressed.connect(_on_pressed)
	ability.blocked.connect(_on_blocked)
	Input.action_press("stop")
	ability.tick(0.016, 0.0)
	ability.tick(0.4, 0.4)
	assert_eq(_pressed.size(), 1, "holding through cooldown does not refire")
	Input.action_release("stop")
	ability.tick(0.016, 0.5)
	Input.action_press("stop")
	ability.tick(0.016, 0.5)
	assert_eq(_pressed.size(), 2, "a fresh press works again")
	Input.action_release("stop")
	ability.queue_free()


func test_cue_records_last_kind() -> void:
	var cue := CueScript.new()
	add_child(cue)
	cue.show_cue("perfect")
	assert_eq(cue.last_cue, "perfect", "cue exposes the last feedback kind")
	cue.show_cue("cooldown")
	assert_eq(cue.last_cue, "cooldown", "cue updates on rejection")
	cue.queue_free()
