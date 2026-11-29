# Main menu: title and one way in.
extends Node2D


func _ready() -> void:
	var title := Label.new()
	title.text = "CLOCKWORK PALACE"
	title.position = Vector2(330, 190)
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color("#d8c39b"))
	add_child(title)

	var sub := Label.new()
	sub.text = "Заводной Дворец"
	sub.position = Vector2(470, 290)
	sub.add_theme_font_size_override("font_size", 28)
	sub.add_theme_color_override("font_color", Color("#c99a4e"))
	add_child(sub)

	var hint := Label.new()
	hint.text = "Space — демо   C / Y — тест концепции"
	hint.position = Vector2(540, 470)
	hint.add_theme_font_size_override("font_size", 22)
	hint.add_theme_color_override("font_color", Color("#d8c39b"))
	add_child(hint)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key := event as InputEventKey
		if key.keycode == KEY_SPACE or key.keycode == KEY_ENTER:
			get_tree().change_scene_to_file("res://scenes/level_01.tscn")
		elif key.keycode == KEY_C:
			get_tree().change_scene_to_file("res://scenes/gyms/concept_gym.tscn")
	elif event is InputEventJoypadButton and event.pressed:
		var button := event as InputEventJoypadButton
		if button.button_index == JOY_BUTTON_A:
			get_tree().change_scene_to_file("res://scenes/level_01.tscn")
		elif button.button_index == JOY_BUTTON_Y:
			get_tree().change_scene_to_file("res://scenes/gyms/concept_gym.tscn")


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("#1b120c"))
	draw_rect(Rect2(0, 0, 1280, 320), Color("#241a12"))
	for i in range(5):
		var x := 80.0 + i * 280.0
		draw_rect(Rect2(x, 150, 70, 500), Color("#2a1e15"))
	draw_circle(Vector2(640, 360), 300, Color("#2f2318"))
	draw_circle(Vector2(640, 360), 250, Color("#241a12"))
	draw_circle(Vector2(640, 360), 210, Color("#1b120c"))
	draw_rect(Rect2(300, 520, 680, 3), Color("#c99a4e").darkened(0.3))
