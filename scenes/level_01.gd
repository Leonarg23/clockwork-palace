# Vertical slice level_01: movement (M01), world rewind (M02), checkpoints (M08).
extends Node2D

const PlayerScript := preload("res://scenes/player.gd")
const PlatformScript := preload("res://scenes/world/platform.gd")
const TileScript := preload("res://scenes/world/bridge_tile.gd")
const CheckpointScript := preload("res://scenes/world/checkpoint.gd")
const GoalScript := preload("res://scenes/world/goal.gd")

const MAX_ENERGY := 2.25
const ENERGY_PER_CHARGE := 0.75
const REWIND_SPEED := 4
const HISTORY_FRAMES := 240
const FALL_Y := 1000.0

const SOLIDS := [
	Rect2(0, 680, 1100, 80),
	Rect2(1300, 680, 900, 80),
	Rect2(2400, 680, 800, 80),
	Rect2(3620, 680, 1400, 80),
	Rect2(420, 540, 200, 22),
	Rect2(760, 450, 160, 22),
	Rect2(1450, 540, 200, 22),
	Rect2(1750, 430, 160, 22),
	Rect2(2500, 540, 220, 22),
	Rect2(2850, 440, 160, 22),
]

var player: CharacterBody2D
var respawn_point := Vector2(120.0, 600.0)

var _energy := MAX_ENERGY
var _rewinding := false
var _rewind_held := false
var _rewindables: Array = []
var _history: Array = []
var _tiles: Array = []
var _bridge_timer := -1.0
var _bridge_index := 0
var _done := false
var _hud: Label
var _end_label: Label


func _ready() -> void:
	_register_inputs()
	_build_level()
	_spawn_player()
	_build_hud()


func _register_inputs() -> void:
	var actions: Array = ["move_left", "move_right", "jump", "rewind", "restart"]
	var keys: Array = [KEY_A, KEY_D, KEY_SPACE, KEY_TAB, KEY_R]
	for i in range(actions.size()):
		var action_name: String = actions[i]
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		var e := InputEventKey.new()
		e.keycode = keys[i]
		InputMap.action_add_event(action_name, e)


func _build_level() -> void:
	for r in SOLIDS:
		var p := PlatformScript.new()
		p.setup(r.size)
		p.position = r.position + r.size * 0.5
		add_child(p)

	for i in range(4):
		var t := TileScript.new()
		t.setup(Vector2(100, 24))
		t.position = Vector2(3250 + i * 106, 660)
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

	var cps := [Vector2(300, 640), Vector2(1500, 640), Vector2(2700, 640)]
	for i in range(cps.size()):
		var c := CheckpointScript.new()
		c.position = cps[i]
		add_child(c)
		c.touched.connect(_on_checkpoint)

	var g := GoalScript.new()
	g.position = Vector2(4800, 680)
	add_child(g)
	g.reached.connect(_on_goal)

	var hint := Label.new()
	hint.text = "Tab — откат"
	hint.position = Vector2(3060, 540)
	hint.add_theme_font_size_override("font_size", 22)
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
	_hud = Label.new()
	_hud.position = Vector2(24, 16)
	_hud.add_theme_font_size_override("font_size", 18)
	_hud.add_theme_color_override("font_color", Color("#d8c39b"))
	layer.add_child(_hud)
	_end_label = Label.new()
	_end_label.position = Vector2(430, 240)
	_end_label.add_theme_font_size_override("font_size", 34)
	_end_label.add_theme_color_override("font_color", Color("#e8c77a"))
	_end_label.visible = false
	layer.add_child(_end_label)


func _physics_process(delta: float) -> void:
	if _done:
		return
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
		return
	_tick_rewind(delta)
	if not _rewinding:
		_record_history()
		_tick_bridge(delta)
	_check_fall()


func _process(_delta: float) -> void:
	var charges := int(ceil(_energy / ENERGY_PER_CHARGE))
	var pips := ""
	for i in range(3):
		if i < charges:
			pips += "●"
		else:
			pips += "○"
	_hud.text = "A/D — идти    Space — прыжок    Tab — откат    R — заново\nОткат: %s" % pips


func _record_history() -> void:
	for i in range(_rewindables.size()):
		var arr: Array = _history[i]
		arr.append(_rewindables[i].global_position)
		if arr.size() > HISTORY_FRAMES:
			arr.pop_front()


func _tick_rewind(delta: float) -> void:
	var pressed := Input.is_action_pressed("rewind")
	if pressed and not _rewind_held and _energy > 0.0 and _has_history():
		_rewinding = true
		for t in _tiles:
			t.frozen = true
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
		t.frozen = false
		if t.fallen and t.global_position.y < t.origin.y + 300.0:
			t.restore()
			restored = true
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
	player.global_position = respawn_point
	player.velocity = Vector2.ZERO
	_energy = MAX_ENERGY
	for t in _tiles:
		t.restore()
	_bridge_timer = 3.0
	_bridge_index = 0


func _on_checkpoint(at: Vector2) -> void:
	respawn_point = at + Vector2(0, -20)
	_energy = MAX_ENERGY


func _on_goal() -> void:
	_done = true
	player.control_locked = true
	_end_label.text = "КОНЕЦ СЛАЙСА\nR — заново"
	_end_label.visible = true


func _draw() -> void:
	draw_rect(Rect2(0, 0, 5200, 720), Color("#1b120c"))
	draw_rect(Rect2(0, 0, 5200, 320), Color("#241a12"))
	for i in range(14):
		var x := 120.0 + i * 360.0
		draw_rect(Rect2(x, 180, 90, 500), Color("#2a1e15"))
		draw_rect(Rect2(x - 12, 168, 114, 14), Color("#3b2a1d"))
	for i in range(6):
		var sx := 200.0 + i * 800.0
		var shaft := PackedVector2Array([
			Vector2(sx, 0), Vector2(sx + 120, 0), Vector2(sx + 300, 720), Vector2(sx + 120, 720)
		])
		draw_colored_polygon(shaft, Color(0.85, 0.75, 0.5, 0.04))
	for i in range(3):
		draw_circle(Vector2(700 + i * 1700, 150), 90, Color("#2f2318"))
		draw_circle(Vector2(700 + i * 1700, 150), 60, Color("#241a12"))
