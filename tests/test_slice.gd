# Slice logic: the broken bridge comes back when the world is rewound (M02).
extends "res://addons/gut/test.gd"


func _tiles_of(level: Node) -> Array:
	var tiles := []
	for child in level.get_children():
		var script: Script = child.get_script()
		if script and script.resource_path.ends_with("bridge_tile.gd"):
			tiles.append(child)
	return tiles


func test_bridge_restores_on_rewind() -> void:
	var level: Node = load("res://scenes/level_01.tscn").instantiate()
	add_child(level)
	await wait_physics_frames(5)
	var tiles := _tiles_of(level)
	assert_eq(tiles.size(), 4, "four bridge tiles")
	assert_true(tiles[1].fallen, "tile 1 starts fallen")
	assert_true(tiles[3].fallen, "tile 3 starts fallen")

	Input.action_press("rewind")
	await wait_physics_frames(45)
	Input.action_release("rewind")
	await wait_physics_frames(2)

	assert_false(tiles[1].fallen, "tile 1 restored by rewind")
	assert_false(tiles[3].fallen, "tile 3 restored by rewind")
	level.queue_free()
