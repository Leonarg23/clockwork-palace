# Metrics — the agent reads this via capture.gd; studioigor phase 4/5/6 use it.
extends Node

var completed := false
var frames := 0


func _process(_delta: float) -> void:
	frames += 1


func to_dict() -> Dictionary:
	return {"completed": completed, "frames": frames}
