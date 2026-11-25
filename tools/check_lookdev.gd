extends SceneTree

func _init():
	var err := change_scene_to_file("res://scenes/lookdev.tscn")
	print("change_scene_to_file err: ", err)
	print("current: ", get_root().get_child(0).name if get_root().get_child_count() else "none")
	quit()
