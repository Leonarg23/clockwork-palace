# Vertical slice level_01: platforming (M01), world rewind (M02), checkpoints (M08),
# aging platforms, time slow/stop on the beat (M13), a fork with a reward.
extends Node2D

const PlayerScript := preload("res://scenes/player.gd")
const PlatformScript := preload("res://scenes/world/platform.gd")
const TileScript := preload("res://scenes/world/bridge_tile.gd")
const CheckpointScript := preload("res://scenes/world/checkpoint.gd")
const GoalScript := preload("res://scenes/world/goal.gd")
const PendulumScript := preload("res://scenes/world/pendulum.gd")
const TrophyScript := preload("res://scenes/world/trophy.gd")
const PickupScript := preload("res://scenes/world/ability_pickup.gd")
const BackdropScript := preload("res://scenes/world/backdrop.gd")
const DialScript := preload("res://scenes/ui/beat_dial.gd")
const AbilityScript := preload("res://scenes/systems/beat_ability.gd")
const CueScript := preload("res://scenes/ui/ability_cue.gd")
const ToneScript := preload("res://scenes/systems/proc_tone.gd")

const MAX_REWIND := 2.25
const ENERGY_PER_CHARGE := 0.75
const REWIND_SPEED := 4
const HISTORY_FRAMES := 240
const FALL_Y := 1000.0
const BEAT_PERIOD := 1.2
const PERFECT_WINDOW := 0.07

const START_CHARGES := 2
const SLOW_TIME := 1.3
const SLOW_PERFECT := 2.0
const SLOW_FACTOR := 0.3
const STOP_TIME := 0.7
const STOP_PERFECT := 1.4
const TOTAL_SECRETS := 2

const SOLIDS := [
	Rect2(0, 680, 760, 80),
	Rect2(960, 680, 620, 80),
	Rect2(1850, 680, 820, 80),
	Rect2(2870, 680, 900, 80),
	Rect2(4190, 680, 1710, 80),
	Rect2(180, 580, 150, 20),
	Rect2(400, 500, 130, 20),
	Rect2(620, 420, 120, 20),
	Rect2(1020, 560, 160, 20),
	Rect2(1240, 470, 140, 20),
	Rect2(1460, 560, 140, 20),
	Rect2(1950, 550, 180, 20),
	Rect2(2200, 450, 160, 20),
	Rect2(2430, 550, 160, 20),
	Rect2(2950, 560, 170, 20),
	Rect2(3200, 460, 150, 20),
	Rect2(3420, 560, 150, 20),
	Rect2(5260, 590, 100, 20),
	Rect2(5380, 500, 100, 20),
	Rect2(5500, 410, 110, 20),
	Rect2(5620, 320, 120, 20),
]

var player: CharacterBody2D
var respawn_point := Vector2(100.0, 600.0)

var _energy := MAX_REWIND
var _rewinding := false
var _rewind_held := false
var _rewindables: Array = []
var _history: Array = []
var _tiles: Array = []

var _beat_t := 0.0
var _charges := START_CHARGES
var _max_charges := START_CHARGES
var _power_tier := 1
var _ability: Node
var _cue: Control
var _tone: AudioStreamPlayer
var _frozen := false
var _freeze_left := 0.0
var _slow_left := 0.0
var _world_slow := 1.0

var _secrets := 0
var _done := false
var _hud: Label
var _end_label: Label
var _flash_label: Label
var _flash_t := 0.0
var _dial: Control
var _layer: CanvasLayer
var _tint: ColorRect


func _ready() -> void:
	_add_parallax()
	_build_level()
	_spawn_player()
	_build_hud()
	_ability = AbilityScript.new()
	add_child(_ability)
	_ability.pressed.connect(_on_ability_pressed)
	_ability.blocked.connect(_on_ability_blocked)
	_tone = AudioStreamPlayer.new()
	_tone.volume_db = -16.0
	add_child(_tone)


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
		_add_tile(Vector2(3820 + i * 106, 660), Vector2(100, 24), 2.4, 300.0)
	_add_tile(Vector2(860, 660), Vector2(120, 24), 2.2, 220.0)
	_add_tile(Vector2(1715, 660), Vector2(180, 24), 2.2, 240.0)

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
		Vector2(280, 640), Vector2(1950, 640), Vector2(2980, 640),
		Vector2(3650, 640), Vector2(4300, 640)
	]
	for i in range(cps.size()):
		var c := CheckpointScript.new()
		c.position = cps[i]
		add_child(c)
		c.touched.connect(_on_checkpoint)

	_add_pendulum(Vector2(4620, 470), 1.2, 1.1, 0.0)
	_add_pendulum(Vector2(4900, 470), 0.95, 1.15, 0.0)
	_add_pendulum(Vector2(5080, 470), 1.15, 1.0, 0.3)
	_add_pendulum(Vector2(5300, 470), 1.1, 1.05, 0.55)

	var charge := PickupScript.new()
	charge.kind = "charge"
	charge.position = Vector2(5180, 620)
	add_child(charge)
	charge.granted.connect(_on_pickup)

	var stop := PickupScript.new()
	stop.kind = "stop"
	stop.position = Vector2(5680, 288)
	add_child(stop)
	stop.granted.connect(_on_pickup)

	var t1 := TrophyScript.new()
	t1.position = Vector2(680, 388)
	add_child(t1)
	t1.collected.connect(_on_trophy)

	var t2 := TrophyScript.new()
	t2.position = Vector2(5740, 288)
	add_child(t2)
	t2.collected.connect(_on_trophy)

	var g := GoalScript.new()
	g.position = Vector2(5850, 680)
	add_child(g)
	g.reached.connect(_on_goal)

	_add_hint("Мост обрушен.\nTab — откат", Vector2(3560, 520))
	_add_hint("Shift — замедление", Vector2(4480, 600))
	_add_hint("Развилка:\nвверх за наградой", Vector2(5240, 560))


func _add_tile(at: Vector2, tile_size: Vector2, age_time: float, radius: float) -> void:
	var t := TileScript.new()
	t.setup(tile_size)
	t.position = at
	add_child(t)
	t.origin = t.position
	t.age_time = age_time
	t.trigger_radius = radius
	_rewindables.append(t)
	_history.append([])
	_tiles.append(t)


func _add_pendulum(at: Vector2, period: float, arc: float, offset: float) -> void:
	var p := PendulumScript.new()
	p.position = at
	p.period = period
	p.arc = arc
	p.phase_offset = offset
	add_child(p)
	p.hit.connect(_respawn)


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
	_layer = CanvasLayer.new()
	add_child(_layer)

	_tint = ColorRect.new()
	_tint.color = Color(0.45, 0.7, 0.62, 0.1)
	_tint.position = Vector2.ZERO
	_tint.size = Vector2(1280, 720)
	_tint.visible = false
	_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_tint)

	_hud = Label.new()
	_hud.position = Vector2(20, 14)
	_hud.add_theme_font_size_override("font_size", 16)
	_hud.add_theme_color_override("font_color", Color("#d8c39b"))
	_layer.add_child(_hud)

	_dial = DialScript.new()
	_dial.position = Vector2(592, 8)
	_dial.custom_minimum_size = Vector2(96, 96)
	_dial.size = Vector2(96, 96)
	_dial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_dial)

	_cue = CueScript.new()
	_cue.position = Vector2(700, 8)
	_layer.add_child(_cue)

	_flash_label = Label.new()
	_flash_label.position = Vector2(520, 120)
	_flash_label.add_theme_font_size_override("font_size", 28)
	_flash_label.add_theme_color_override("font_color", Color("#e8c77a"))
	_flash_label.visible = false
	_layer.add_child(_flash_label)

	_end_label = Label.new()
	_end_label.position = Vector2(400, 220)
	_end_label.add_theme_font_size_override("font_size", 40)
	_end_label.add_theme_color_override("font_color", Color("#e8c77a"))
	_end_label.visible = false
	_layer.add_child(_end_label)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


func _physics_process(delta: float) -> void:
	if _done:
		return
	_tick_power(delta)
	_tick_rewind(delta)
	if not _rewinding:
		_record_history()
	_check_fall()


func _process(delta: float) -> void:
	if _hud == null:
		return
	var phase := fmod(_beat_t, BEAT_PERIOD) / BEAT_PERIOD
	var dist := minf(phase, 1.0 - phase) * BEAT_PERIOD
	_dial.call("set_state", phase, dist <= PERFECT_WINDOW, _charges, _max_charges, _frozen)
	_dial.call("set_cooldown", _ability.cooldown_left, _ability.cooldown)
	_tint.visible = _frozen or _slow_left > 0.0
	if _frozen:
		_tint.color = Color(0.45, 0.7, 0.62, 0.1)
	elif _slow_left > 0.0:
		_tint.color = Color(0.35, 0.55, 0.75, 0.08)
	var power := "замедление" if _power_tier == 1 else "стоп времени"
	var line_one := "A/D — идти   Space — прыжок   R — заново   Геймпад: X — абилка, LB — откат"
	var line_two := "Tab — откат %s   R Shift — %s %s   Секреты: %d/%d" % [
		_pips(int(ceil(_energy / ENERGY_PER_CHARGE)), 3),
		power,
		_pips(_charges, _max_charges),
		_secrets,
		TOTAL_SECRETS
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


func _tick_power(delta: float) -> void:
	_ability.tick(delta, _beat_t)
	if _frozen:
		_freeze_left -= delta
		if _freeze_left <= 0.0:
			_frozen = false
			get_tree().call_group("timed", "set_frozen", false)
			_apply_tile_freeze()
	if _slow_left > 0.0:
		_slow_left = maxf(_slow_left - delta, 0.0)
		if _slow_left <= 0.0:
			_set_world_slow(1.0)
	if not _frozen:
		_beat_t += delta


func _on_ability_pressed(info: Dictionary) -> void:
	var perfect: bool = info.get("perfect", false)
	if _charges <= 0:
		_ability.refund()
		_cue.show_cue("blocked")
		_tone.stream = ToneScript.reject()
		_tone.play()
		_flash("НЕТ ЗАРЯДА")
		return
	if _frozen or _slow_left > 0.0:
		_ability.refund()
		_cue.show_cue("blocked")
		_tone.stream = ToneScript.reject()
		_tone.play()
		_flash("УЖЕ АКТИВНО")
		return
	_do_stop(perfect)
	_cue.show_cue("perfect" if perfect else ("stop" if _power_tier == 2 else "press"))
	_tone.stream = ToneScript.bell() if perfect else ToneScript.tick()
	_tone.play()


func _on_ability_blocked(reason: String, left: float) -> void:
	if reason != "cooldown":
		return
	_cue.show_cue("cooldown", clampf(left / _ability.cooldown, 0.0, 1.0))
	if left > 0.12:
		_tone.stream = ToneScript.reject()
		_tone.play()


func _do_stop(perfect: bool) -> void:
	_charges -= 1
	if perfect:
		_charges = mini(_charges + 1, _max_charges)
	if _power_tier == 1:
		_slow_left = SLOW_PERFECT if perfect else SLOW_TIME
		_set_world_slow(SLOW_FACTOR)
		_flash("ИДЕАЛЬНО" if perfect else "ЗАМЕДЛЕНИЕ")
	else:
		_frozen = true
		_freeze_left = STOP_PERFECT if perfect else STOP_TIME
		get_tree().call_group("timed", "set_frozen", true)
		_apply_tile_freeze()
		_flash("ИДЕАЛЬНО" if perfect else "СТОП")


func _set_world_slow(factor: float) -> void:
	_world_slow = factor
	get_tree().call_group("timed", "set_slow", factor)
	for t in _tiles:
		t.slow = factor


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
		_seed_tile_paths()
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


func _seed_tile_paths() -> void:
	for i in range(_tiles.size()):
		var t: Node = _tiles[i]
		if not t.fallen:
			continue
		var arr: Array = _history[i]
		arr.clear()
		var cur: Vector2 = t.global_position
		for k in range(60):
			var f := float(k) / 59.0
			arr.append(t.origin.lerp(cur, f))


func _stop_rewind() -> void:
	_rewinding = false
	for t in _tiles:
		if t.fallen and t.global_position.y < t.origin.y + 300.0:
			t.restore()
	_apply_tile_freeze()


func _has_history() -> bool:
	for arr in _history:
		if arr.size() > 1:
			return true
	return false


func _check_fall() -> void:
	if player.global_position.y < FALL_Y:
		return
	_respawn()


func _respawn() -> void:
	player.global_position = respawn_point
	player.velocity = Vector2.ZERO
	_energy = MAX_REWIND
	_charges = _max_charges
	_ability.reset()
	_frozen = false
	_freeze_left = 0.0
	_slow_left = 0.0
	_set_world_slow(1.0)
	get_tree().call_group("timed", "set_frozen", false)
	for t in _tiles:
		t.restore()
	_apply_tile_freeze()


func _on_checkpoint(at: Vector2) -> void:
	respawn_point = at + Vector2(0, -20)
	_energy = MAX_REWIND
	_charges = _max_charges
	_ability.reset()


func _on_trophy() -> void:
	_secrets += 1
	_flash("СЕКРЕТ %d/%d" % [_secrets, TOTAL_SECRETS])


func _on_pickup(kind: String) -> void:
	_ability.reset()
	if kind == "charge":
		_max_charges += 1
		_charges = _max_charges
		_flash("+1 ЗАРЯД")
	else:
		_power_tier = 2
		_flash("ПОЛНЫЙ СТОП")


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
