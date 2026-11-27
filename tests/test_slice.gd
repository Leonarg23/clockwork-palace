# Slice logic: the broken bridge comes back when the world is rewound (M02),
# the beat power starts as a slow and upgrades to a stop, perfect presses refund a charge (M13).
extends "res://addons/gut/test.gd"


func _nodes_with(level: Node, suffix: String) -> Array:
	var found := []
	for child in level.get_children():
		var script: Script = child.get_script()
		if script and script.resource_path.ends_with(suffix):
			found.append(child)
	return found


func test_bridge_restores_on_rewind() -> void:
	var level: Node = load("res://scenes/level_01.tscn").instantiate()
	add_child(level)
	await wait_physics_frames(5)
	var tiles := _nodes_with(level, "bridge_tile.gd")
	assert_eq(tiles.size(), 6, "four bridge tiles and two aging platforms")
	assert_true(tiles[1].fallen, "tile 1 starts fallen")
	assert_true(tiles[3].fallen, "tile 3 starts fallen")

	Input.action_press("rewind")
	await wait_physics_frames(45)
	Input.action_release("rewind")
	await wait_physics_frames(2)

	assert_false(tiles[1].fallen, "tile 1 restored by rewind")
	assert_false(tiles[3].fallen, "tile 3 restored by rewind")
	level.queue_free()


func test_aging_platform_falls_after_being_stepped_on() -> void:
	var level: Node = load("res://scenes/level_01.tscn").instantiate()
	add_child(level)
	await wait_physics_frames(3)
	var tiles := _nodes_with(level, "bridge_tile.gd")
	var aging: Node = tiles[5]
	assert_false(aging.fallen, "aging platform starts whole")
	aging.aging = true
	aging.age = 0.95
	await wait_physics_frames(20)
	assert_true(aging.fallen, "aging platform falls after its timer")
	level.queue_free()


func test_tier_one_slows_the_world() -> void:
	var level: Node = load("res://scenes/level_01.tscn").instantiate()
	add_child(level)
	await wait_physics_frames(2)
	assert_eq(level._power_tier, 1, "starts with the slow tier")
	Input.action_press("stop")
	await wait_physics_frames(2)
	Input.action_release("stop")
	assert_false(level._frozen, "tier one does not stop time")
	assert_gt(level._slow_left, 0.0, "tier one slows the world")
	assert_lt(level._world_slow, 1.0, "the world runs slower")
	level.queue_free()


func test_tier_two_stops_the_world() -> void:
	var level: Node = load("res://scenes/level_01.tscn").instantiate()
	add_child(level)
	await wait_physics_frames(3)
	level._power_tier = 2
	var pendulums := _nodes_with(level, "pendulum.gd")
	assert_eq(pendulums.size(), 4, "four pendulums")

	Input.action_press("stop")
	await wait_physics_frames(2)
	Input.action_release("stop")
	assert_true(level._frozen, "tier two stops time")
	var frozen_x: float = pendulums[0]._blade.position.x
	await wait_physics_frames(20)
	assert_almost_eq(pendulums[0]._blade.position.x, frozen_x, 0.01, "blade holds still while frozen")

	await wait_physics_frames(60)
	var moving_x: float = pendulums[0]._blade.position.x
	await wait_physics_frames(12)
	assert_ne(pendulums[0]._blade.position.x, moving_x, "blade moves again after the stop")
	level.queue_free()


func test_perfect_beat_refunds_charge() -> void:
	var level: Node = load("res://scenes/level_01.tscn").instantiate()
	add_child(level)
	await wait_physics_frames(2)
	level._power_tier = 2
	level._beat_t = 0.0
	Input.action_press("stop")
	await wait_physics_frames(1)
	Input.action_release("stop")
	assert_eq(level._charges, 2, "perfect press refunds the charge")
	assert_almost_eq(level._freeze_left, 1.4, 0.15, "perfect press freezes longer")
	level.queue_free()
