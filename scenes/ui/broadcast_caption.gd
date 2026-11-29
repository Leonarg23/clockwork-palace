# Captions for broadcasters: a few words, short choices, never a dialogue box tree.
extends CanvasLayer

var last_text := ""
var last_prompt := ""

var _back: ColorRect
var _speaker: Label
var _body: Label
var _prompt: Label
var _options: Label
var _hint: Label

var _clip_left := 0.0
var _clip_duration := 1.0
var _option_count := 0


func _ready() -> void:
	layer = 10
	_back = ColorRect.new()
	_back.position = Vector2(250, 580)
	_back.size = Vector2(780, 104)
	_back.color = Color(0.08, 0.05, 0.03, 0.78)
	_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back.visible = false
	add_child(_back)

	_speaker = _make_label(Vector2(268, 590), 14, "#c99a4e")
	_body = _make_label(Vector2(268, 612), 22, "#e8d5ad")
	_prompt = _make_label(Vector2(268, 646), 16, "#8fd0c8")
	_options = _make_label(Vector2(268, 664), 15, "#d8c39b")
	_hint = _make_label(Vector2(900, 664), 14, "#8a7560")
	_hint.text = "1 / A   или   2 / B"
	_speaker.visible = false
	_body.visible = false
	_prompt.visible = false
	_options.visible = false
	_hint.visible = false

	Broadcaster.clip_started.connect(_on_clip_started)
	Broadcaster.choice_requested.connect(_on_choice_requested)
	Broadcaster.choice_made.connect(_on_choice_made)


func _process(delta: float) -> void:
	if _clip_left > 0.0:
		_clip_left = maxf(_clip_left - delta, 0.0)
		_back.visible = _clip_left > 0.0 or _option_count > 0
		_body.visible = _clip_left > 0.0
		_speaker.visible = _clip_left > 0.0
		if _clip_left <= 0.0 and _option_count == 0:
			_back.visible = false
	if _option_count > 0:
		if Input.is_action_just_pressed("choice_one"):
			Broadcaster.choose(0)
		elif Input.is_action_just_pressed("choice_two"):
			Broadcaster.choose(1)


func clear() -> void:
	_clip_left = 0.0
	_option_count = 0
	last_text = ""
	last_prompt = ""
	_back.visible = false
	_speaker.visible = false
	_body.visible = false
	_prompt.visible = false
	_options.visible = false
	_hint.visible = false
	_lock_player(false)


func _make_label(pos: Vector2, size: int, color: String) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color(color))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label


func _on_clip_started(_id: String, speaker: String, text: String, duration: float) -> void:
	last_text = text
	_speaker.text = speaker
	_body.text = text
	_clip_left = maxf(duration, 0.2)
	_clip_duration = maxf(duration, 0.2)
	_back.visible = true
	_speaker.visible = true
	_body.visible = true


func _on_choice_requested(_event_id: String, prompt: String, options: Array) -> void:
	last_prompt = prompt
	_prompt.text = prompt
	var lines := ""
	for i in range(options.size()):
		var data := options[i] as Dictionary
		var key := "A" if i == 0 else "B"
		lines += "%d / %s  %s" % [i + 1, key, str(data.get("label", ""))]
		if i < options.size() - 1:
			lines += "\n"
	_options.text = lines
	_option_count = options.size()
	_back.visible = true
	_prompt.visible = true
	_options.visible = true
	_hint.visible = true
	_lock_player(true)


func _on_choice_made(_event_id: String, _index: int, _next_id: String) -> void:
	last_prompt = ""
	_option_count = 0
	_prompt.visible = false
	_options.visible = false
	_hint.visible = false
	_lock_player(false)
	if _clip_left <= 0.0:
		_back.visible = false


func _lock_player(locked: bool) -> void:
	for node in get_tree().get_nodes_in_group("player"):
		if "control_locked" in node:
			node.set("control_locked", locked)
