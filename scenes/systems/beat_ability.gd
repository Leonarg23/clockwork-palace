# M13 input layer: one press per edge, a short cooldown, and perfect-beat detection.
# The level still owns charges and the slow/stop state.
extends Node

signal pressed(info: Dictionary)
signal blocked(reason: String, left: float)

@export var cooldown := 0.35
@export var beat_period := 1.2
@export var perfect_window := 0.07

var cooldown_left := 0.0

var _held := false


func tick(delta: float, beat_t: float) -> void:
	cooldown_left = maxf(cooldown_left - delta, 0.0)
	var down := Input.is_action_pressed("stop")
	if down and not _held:
		if cooldown_left > 0.0:
			blocked.emit("cooldown", cooldown_left)
		else:
			cooldown_left = cooldown
			var phase: float = fmod(beat_t, beat_period) / beat_period
			var dist: float = minf(phase, 1.0 - phase) * beat_period
			pressed.emit({
				"perfect": dist <= perfect_window,
				"phase": phase,
			})
	_held = down


func reset() -> void:
	cooldown_left = 0.0
	_held = false


func refund() -> void:
	cooldown_left = 0.0
