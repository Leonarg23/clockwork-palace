# Vertical slice level_01: platforming (M01), world rewind (M02), checkpoints (M08),
# time stop on the beat (M13), two secret trophy gears (M12).
extends Node2D

const PlayerScript := preload("res://scenes/player.gd")
const PlatformScript := preload("res://scenes/world/platform.gd")
const TileScript := preload("res://scenes/world/bridge_tile.gd")
const CheckpointScript := preload("res://scenes/world/checkpoint.gd")
const GoalScript := preload("res://scenes/world/goal.gd")
const PendulumScript := preload("res://scenes/world/pendulum.gd")
const TrophyScript := preload("res://scenes/world/trophy.gd")
const BackdropScript := preload("res://scenes/world/backdrop.gd")
const DialScript := preload("res://scenes/ui/beat_dial.gd")

const MAX_REWIND := 2.25
const ENERGY_PER_CHARGE := 0.75
const REWIND_SPEED := 4
const HISTORY_FRAMES := 240
const FALL_Y := 1000.0
const BEAT_PERIOD := 1.2
const PERFECT_WINDOW := 0.07
const FREEZE_NORMAL := 0.7
const FREEZE_PERFECT := 1.4
const MAX_STOPS := 3
const TOTAL_SECRETS := 2

const SOLIDS := [
	Rect2(0, 680, 760, 80),
	Rect2(960, 680, 620, 80),
	Rect2(1770, 680, 900, 80),
	Rect2(2870, 680, 900, 80),
	Rect2(4190, 680, 1500, 80),
	Rect2(180, 580, 150, 20),
	Rect2(400, 500, 130, 20),
	Rect2(620, 420, 120, 20),
	Rect2(1020, 560, 160, 20),
	Rect2(1240, 470, 140, 20),
	Rect2(1460, 560, 140, 20),
	Rect2(1900, 550, 180, 20),
	Rect2(2150, 450, 160, 20),
	Rect2(2380, 550, 160, 20),
	Rect2(2950, 560, 170, 20),
	Rect2(3200, 460, 150, 20),
	Rect2(3420, 560, 150, 20),
	Rect2(4400, 590, 100, 20),
	Rect2(4520, 500, 100, 20),
	Rect2(4640, 410, 120, 20),
]

var player: CharacterBody2D
var respawn_point := Vector2(100.0, 600.0)

var _energy := MAX_REWIND
var _rewinding := false
var _rewind_held := false
var _rewindables: Array = []
var _history: Array = []
var _tiles: Array = []
var _bridge_timer := -1.0
var _bridge_index := 0

var _beat_t := 0.0
var _stops := MAX_STOPS
var _stop_held := false
var _frozen := false
var _freeze_left := 0.0

var _secrets := 0
var _done := false
var _hud: Label
var _end_label: Label
var _flash_label: Label
var _flash_t := 0.0
var _dial: Control
var _tint: ColorRect


func _ready() -> void:
	_register_inputs()
	_add_parallax()
	_build_level()
	_spawn_player()
	_build_hud()


func _register_inputs() -> void:
	var actions: Array = ["move_left", "move_right", "jump", "rewind", "stop", "restart"]
	var keys: Array = [KEY_A, KEY_D, KEY_SPACE, KEY_TAB, KEY_SHIFT, KEY_R]
	for i in range(actions.size()):
		var action_name: String = actions[i]
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		var e := InputEventKey.new()
		e.keycode = keys[i]
		InputMap.action_add_event(action_name, e)


func _add_parallax() -> void:
	var specs := [[0.25, 0], [0.5, 1], [1.15, 2]]
	for s in specs:
		var par := Parallax2D.new()
		par.scroll_scale = Vector2(float(s[0]), float(s[0]))
		par.repeat_size = Vector2(1280, 0)
		var art := BackdropScript.new()
		art.layer = int(s[1])
		par.add_child(art)
		add_child(par)


func _build_level() -> void:
	for r in SOLIDS:
		var p := PlatformScript.new()
		p.setup(r.size)
		p.position = r.position + r.size * 0.5
		add_child(p)

	for i in range(4):
		var t := TileScript.new()
		t.setup(Vector2(100, 24))
		t.position = Vector2(3820 + i * 106, 660)
		add_child(t)
		t.origin = t.position
		_rewindables.append(t)
		_history.append([])
		_tiles.append(t)

	# the past of the bridge: it stood whole before the palace wound down
	for i in range(_rewindables.size()):
		var arr: Array = _history[i]
		var pos: Vector2 = _rewindables[i].global_position
		for _k in range(90):
			arr.append(pos)

	_tiles[1].global_position = _tiles[1].origin + Vector2(0, 700)
	_tiles[1].collapse()
	_tiles[3].global_position = _tiles[3].origin + Vector2(0, 700)
	_tiles[3].collapse()

	var cps := [
		Vector2(280, 640), Vector2(1850, 640), Vector2(2980, 640),
		Vector2(3650, 640), Vector2(4300, 640)
	]
	for i in range(cps.size()):
		var c := CheckpointScript.new()
		c.position = cps[i]
		add_child(c)
		c.touched.connect(_on_checkpoint)

	var p1 := PendulumScript.new()
	p1.position = Vector2(4880, 470)
	p1.period = 1.0
	p1.arc = 1.15
	add_child(p1)
	p1.hit.connect(_respawn)

	var p2 := PendulumScript.new()
	p2.position = Vector2(5120, 470)
	p2.period = 1.35
	p2.arc = 1.0
	p2.phase_offset = 0.4
	add_child(p2)
	p2.hit.connect(_respawn)

	var t1 := TrophyScript.new()
	t1.position = Vector2(680, 388)
	add_child(t1)
	t1.collected.connect(_on_trophy)

	var t2 := TrophyScript.new()
	t2.position = Vector2(4700, 378)
	add_child(t2)
	t2.collected.connect(_on_trophy)

	var g := GoalScript.new()
	g.position = Vector2(5500, 680)
	add_child(g)
	g.reached.connect(_on_goal)

	_add_hint("Мост обрушен.\nTab — откат", Vector2(3580, 520))
	_add_hint("Shift — стоп времени", Vector2(4760, 600))


func _add_hint(text: String, at: Vector2) -> void:
	var hint := Label.new()
	hint.text = text
	hint.position = at
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", Color("#e8c77a"))
	add_child(hint)


func _spawn_player() -> void:
	player = PlayerScript.new()
	player.add_to_group("player")
	player.global_position = respawn_point
	add_child(player)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	_tint = ColorRect.new()
	_tint.color = Color(0.45, 0.7, 0.62, 0.1)
	_tint.position = Vector2.ZERO
	_tint.size = Vector2(1280, 720)
	_tint.visible = false
	_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_tint)

	_hud = Label.new()
	_hud.position = Vector2(20, 14)
	_hud.add_theme_font_size_override("font_size", 16)
	_hud.add_theme_color_override("font_color", Color("#d8c39b"))
	layer.add_child(_hud)

	_dial = DialScript.new()
	_dial.position = Vector2(592, 8)
	_dial.custom_minimum_size = Vector2(96, 96)
	_dial.size = Vector2(96, 96)
	_dial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_dial)

	_flash_label = Label.new()
	_flash_label.position = Vector2(540, 120)
	_flash_label.add_theme_font_size_override("font_size", 28)
	_flash_label.add_theme_color_override("font_color", Color("#e8c77a"))
	_flash_label.visible = false
	layer.add_child(_flash_label)

	_end_label = Label.new()
	_end_label.position = Vector2(400, 220)
	_end_label.add_theme_font_size_override("font_size", 40)
	_end_label.add_theme_color_override("font_color", Color("#e8c77a"))
	_end_label.visible = false
	layer.add_child(_end_label)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


func _physics_process(delta: float) -> void:
	if _done:
		return
	_tick_beat(delta)
	_tick_freeze(delta)
	_tick_rewind(delta)
	if not _rewinding:
		_record_history()
		if not _frozen:
			_tick_bridge(delta)
	_check_fall()


func _process(delta: float) -> void:
	if _hud == null:
		return
	var phase := fmod(_beat_t, BEAT_PERIOD) / BEAT_PERIOD
	var dist := minf(phase, 1.0 - phase) * BEAT_PERIOD
	_dial.call("set_state", phase, dist <= PERFECT_WINDOW, _stops, _frozen)
	_tint.visible = _frozen
	var charges := int(ceil(_energy / ENERGY_PER_CHARGE))
	var line_one := "A/D — идти   Space — прыжок   R — заново"
	var line_two := "Tab — откат %s   Shift — стоп %s   Секреты: %d/%d" % [
		_pips(charges, 3), _pips(_stops, MAX_STOPS), _secrets, TOTAL_SECRETS
	]
	_hud.text = line_one + "\n" + line_two
	if _flash_t > 0.0:
		_flash_t -= delta
		if _flash_t <= 0.0:
			_flash_label.visible = false


func _pips(count: int, total: int) -> String:
	var out := ""
	for i in range(total):
		if i < count:
			out += "●"
		else:
			out += "○"
	return out


func _flash(text: String) -> void:
	_flash_label.text = text
	_flash_label.visible = true
	_flash_t = 0.7


func _tick_beat(delta: float) -> void:
	var pressed := Input.is_action_pressed("stop")
	if pressed and not _stop_held and _stops > 0 and not _frozen:
		_do_stop()
	_stop_held = pressed
	if not _frozen:
		_beat_t += delta


func _do_stop() -> void:
	var phase := fmod(_beat_t, BEAT_PERIOD) / BEAT_PERIOD
	var dist := minf(phase, 1.0 - phase) * BEAT_PERIOD
	var perfect := dist <= PERFECT_WINDOW
	_frozen = true
	_freeze_left = FREEZE_PERFECT if perfect else FREEZE_NORMAL
	_stops -= 1
	if perfect:
		_stops = mini(_stops + 1, MAX_STOPS)
		_flash("ИДЕАЛЬНО")
	else:
		_flash("СТОП")
	get_tree().call_group("timed", "set_frozen", true)
	_apply_tile_freeze()


func _tick_freeze(delta: float) -> void:
	if not _frozen:
		return
	_freeze_left -= delta
	if _freeze_left > 0.0:
		return
	_frozen = false
	get_tree().call_group("timed", "set_frozen", false)
	_apply_tile_freeze()


func _apply_tile_freeze() -> void:
	for t in _tiles:
		t.frozen = _rewinding or _frozen


func _record_history() -> void:
	for i in range(_rewindables.size()):
		var node: Node = _rewindables[i]
		if node.has_method("can_record") and not node.can_record():
			continue
		var arr: Array = _history[i]
		arr.append(node.global_position)
		if arr.size() > HISTORY_FRAMES:
			arr.pop_front()


func _tick_rewind(delta: float) -> void:
	var pressed := Input.is_action_pressed("rewind")
	if pressed and not _rewind_held and _energy > 0.0 and _has_history():
		_rewinding = true
		_apply_tile_freeze()
	_rewind_held = pressed
	if not _rewinding:
		return
	if not pressed or _energy <= 0.0 or not _has_history():
		_stop_rewind()
		return
	_energy = maxf(_energy - delta, 0.0)
	for _step in range(REWIND_SPEED):
		if not _has_history():
			break
		for i in range(_rewindables.size()):
			var arr: Array = _history[i]
			if arr.size() > 1:
				arr.pop_back()
				_rewindables[i].global_position = arr[arr.size() - 1]


func _stop_rewind() -> void:
	_rewinding = false
	var restored := false
	for t in _tiles:
		if t.fallen and t.global_position.y < t.origin.y + 300.0:
			t.restore()
			restored = true
	_apply_tile_freeze()
	if restored:
		_bridge_timer = 1.6
		_bridge_index = 0


func _has_history() -> bool:
	for arr in _history:
		if arr.size() > 1:
			return true
	return false


func _tick_bridge(delta: float) -> void:
	if _bridge_timer < 0.0:
		return
	_bridge_timer -= delta
	if _bridge_timer > 0.0:
		return
	if _bridge_index < _tiles.size():
		_tiles[_bridge_index].collapse()
		_bridge_index += 1
		_bridge_timer = 0.18
	else:
		_bridge_timer = -1.0


func _check_fall() -> void:
	if player.global_position.y < FALL_Y:
		return
	_respawn()


func _respawn() -> void:
	player.global_position = respawn_point
	player.velocity = Vector2.ZERO
	_energy = MAX_REWIND
	_stops = MAX_STOPS
	_frozen = false
	_freeze_left = 0.0
	get_tree().call_group("timed", "set_frozen", false)
	for t in _tiles:
		t.restore()
	_bridge_timer = 3.0
	_bridge_index = 0
	_apply_tile_freeze()


func _on_checkpoint(at: Vector2) -> void:
	respawn_point = at + Vector2(0, -20)
	_energy = MAX_REWIND
	_stops = MAX_STOPS


func _on_trophy() -> void:
	_secrets += 1
	_flash("СЕКРЕТ %d/%d" % [_secrets, TOTAL_SECRETS])


func _on_goal() -> void:
	_done = true
	player.control_locked = true
	_end_label.text = "КОНЕЦ СЛАЙСА\nR — заново"
	_end_label.visible = true


func _draw() -> void:
	draw_rect(Rect2(0, 0, 6000, 720), Color("#1b120c"))
	for i in range(8):
		var sx := 160.0 + i * 760.0
		var shaft := PackedVector2Array([
			Vector2(sx, 0), Vector2(sx + 130, 0), Vector2(sx + 330, 720), Vector2(sx + 130, 720)
		])
		draw_colored_polygon(shaft, Color(0.85, 0.75, 0.5, 0.035))
