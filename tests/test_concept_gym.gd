# The separate concept scene: ability feedback plus broadcasters in one short corridor.
extends "res://addons/gut/test.gd"

const GymScene := preload("res://scenes/gyms/concept_gym.tscn")
const TEST_SAVE := "user://clockwork_palace/test_gym_seen.json"


func before_each() -> void:
	Broadcaster.set_save_path(TEST_SAVE)
	Broadcaster.reset_seen()
	Broadcaster.cancel_event()
	Broadcaster.cancel_pending()
	Metrics.completed = false
	Input.action_release("stop")


func after_each() -> void:
	Broadcaster.cancel_event()
	Broadcaster.cancel_pending()
	Broadcaster.reset_seen()


func _nodes_with(root: Node, suffix: String) -> Array:
	var found := []
	for child in root.get_children():
		var script: Script = child.get_script()
		if script and script.resource_path.ends_with(suffix):
			found.append(child)
		found.append_array(_nodes_with(child, suffix))
	return found


func test_gym_builds_the_concept_segment() -> void:
	var gym: Node = GymScene.instantiate()
	add_child(gym)
	await wait_physics_frames(3)
	assert_eq(_nodes_with(gym, "player.gd").size(), 1, "one player")
	assert_eq(_nodes_with(gym, "beat_ability.gd").size(), 1, "one ability input layer")
	assert_eq(_nodes_with(gym, "beat_dial.gd").size(), 1, "beat dial")
	assert_eq(_nodes_with(gym, "ability_cue.gd").size(), 1, "ability feedback cue")
	assert_eq(_nodes_with(gym, "broadcast_caption.gd").size(), 1, "broadcast captions")
	assert_eq(_nodes_with(gym, "broadcaster.gd").size(), 2, "two broadcaster zones")
	gym.queue_free()


func test_gym_shows_feedback_on_ability_press() -> void:
	var gym: Node = GymScene.instantiate()
	add_child(gym)
	await wait_physics_frames(2)
	Input.action_press("stop")
	await wait_physics_frames(2)
	Input.action_release("stop")
	var cue: Object = _nodes_with(gym, "ability_cue.gd")[0]
	assert_true(["press", "perfect"].has(str(cue.get("last_cue"))), "press produces a cue")
	assert_gt(gym.ability.cooldown_left, 0.0, "press starts the cooldown")
	gym.queue_free()


func test_gym_marks_completed_after_a_choice() -> void:
	var gym: Node = GymScene.instantiate()
	add_child(gym)
	await wait_physics_frames(2)
	assert_false(Metrics.completed, "not completed before a choice")
	Broadcaster.trigger_event("e_bell")
	Broadcaster.choose(0)
	assert_true(Metrics.completed, "a choice completes the concept test")
	gym.queue_free()
