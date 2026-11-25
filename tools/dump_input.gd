extends SceneTree

func _init():
	var acts = InputMap.get_actions()
	print("InputMap actions: ", acts)
	quit()
