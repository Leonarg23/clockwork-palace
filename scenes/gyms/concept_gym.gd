# Concept test: one short corridor where the palace speaks in fragments.
# The player uses the beat ability, then catches random broadcaster clips and choices.
extends Node2D

const PlayerScript := preload("res://scenes/player.gd")
const PlatformScript := preload("res://scenes/world/platform.gd")
const BackdropScript := preload("res://scenes/world/backdrop.gd")
const PendulumScript := preload("res://scenes/world/pendulum.gd")
const BroadcasterZoneScript := preload("res://scenes/world/broadcaster.gd")
const AbilityScript := preload("res://scenes/systems/beat_ability.gd")
const DialScript := preload("res://scenes/ui/beat_dial.gd")
const CueScript := preload("res://scenes/ui/ability_cue.gd")
const CaptionScript := preload("res://scenes/ui/broadcast_caption.gd")
const ToneScript := preload("res://scenes/systems/proc_tone.gd")

const BEAT_PERIOD := 1.2
const PERFECT_WINDOW := 0.07
const SLOW_TIME := 1.3
const SLOW_PERFECT := 2.0
const SLOW_FACTOR := 0.3

var player: CharacterBody2D
var ability: Node
var caption: CanvasLayer

var _dial: Control
var _cue: Control
var _status: Label
var _flash_label: Label
var _tone: AudioStreamPlayer
var _beat_t := 0.0
var _slow_left := 0.0
var _flash_t := 0.0
var _choice_count := 0


func _ready() -> void:
	Metrics.completed = false
	Broadcaster.cancel_pending()
	Broadcaster.cancel_event()
	Broadcaster.set_seed(_initial_seed())
	_build_world()
	_build_systems()
	_build_hud()
	Broadcaster.schedule_event("e_bell", 3.0)
	Broadcaster.choice_made.connect(_on_choice_made)


func _build_world() -> void:
	for layer_index in range(3):
		var layer := BackdropScript.new()
		layer.layer = layer_index
		add_child(layer)

	var floor_body := PlatformScript.new()
	floor_body.setup(Vector2(1400, 40))
	floor_body.position = Vector2(640, 660)
	add_child(floor_body)

	for pos in [Vector2(420, 545), Vector2(900, 545)]:
		var ledge := PlatformScript.new()
		ledge.setup(Vector2(220, 20))
		ledge.position = pos
		add_child(ledge)

	var pendulum := PendulumScript.new()
	pendulum.position = Vector2(660, 390)
	pendulum.length = 190.0
	pendulum.hit.connect(_respawn)
	add_child(pendulum)

	var zone_a := BroadcasterZoneScript.new()
	zone_a.pool_id = "corridor"
	zone_a.radius = 70.0
	zone_a.position = Vector2(420, 600)
	add_child(zone_a)

	var zone_b := BroadcasterZoneScript.new()
	zone_b.pool_id = "bell"
	zone_b.radius = 70.0
	zone_b.position = Vector2(900, 600)
	add_child(zone_b)

	player = PlayerScript.new()
	player.position = Vector2(150, 600)
	player.add_to_group("player")
	add_child(player)


func _build_systems() -> void:
	ability = AbilityScript.new()
	ability.cooldown = 0.35
	ability.beat_period = BEAT_PERIOD
	ability.perfect_window = PERFECT_WINDOW
	add_child(ability)
	ability.pressed.connect(_on_ability_pressed)
	ability.blocked.connect(_on_ability_blocked)

	_tone = AudioStreamPlayer.new()
	_tone.volume_db = -16.0
	add_child(_tone)

	caption = CaptionScript.new()
	add_child(caption)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	_status = Label.new()
	_status.position = Vector2(20, 14)
	_status.add_theme_font_size_override("font_size", 16)
	_status.add_theme_color_override("font_color", Color("#d8c39b"))
	layer.add_child(_status)

	_dial = DialScript.new()
	_dial.position = Vector2(592, 8)
	_dial.custom_minimum_size = Vector2(96, 96)
	_dial.size = Vector2(96, 96)
	_dial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_dial)

	_cue = CueScript.new()
	_cue.position = Vector2(700, 8)
	layer.add_child(_cue)

	_flash_label = Label.new()
	_flash_label.position = Vector2(500, 120)
	_flash_label.add_theme_font_size_override("font_size", 28)
	_flash_label.add_theme_color_override("font_color", Color("#e8c77a"))
	_flash_label.visible = false
	layer.add_child(_flash_label)


func _physics_process(delta: float) -> void:
	ability.tick(delta, _beat_t)
	if _slow_left > 0.0:
		_slow_left = maxf(_slow_left - delta, 0.0)
		if _slow_left <= 0.0:
			_set_world_slow(1.0)
	_beat_t += delta
	var phase: float = fmod(_beat_t, BEAT_PERIOD) / BEAT_PERIOD
	_dial.set_state(phase, phase <= PERFECT_WINDOW / BEAT_PERIOD, 1, 1, false)
	_dial.set_cooldown(ability.cooldown_left, ability.cooldown)
	if player != null and player.global_position.y > 900.0:
		_respawn()
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()


func _process(delta: float) -> void:
	if _flash_t > 0.0:
		_flash_t -= delta
		if _flash_t <= 0.0:
			_flash_label.visible = false
	var status := Broadcaster.get_status()
	_status.text = "R Shift / X — такт  1 / A и 2 / B — выбор\n" + \
		"Услышано: %d   Последнее: %s   Выборы: %d" % [
			int(status.get("seen", 0)),
			str(status.get("last_clip", "")),
			_choice_count,
		]


func _on_ability_pressed(info: Dictionary) -> void:
	var perfect: bool = info.get("perfect", false)
	if _slow_left > 0.0:
		ability.refund()
		_cue.show_cue("active")
		_tone.stream = ToneScript.reject()
		_tone.play()
		_flash("УЖЕ АКТИВНО")
		return
	_slow_left = SLOW_PERFECT if perfect else SLOW_TIME
	_set_world_slow(SLOW_FACTOR)
	_cue.show_cue("perfect" if perfect else "press")
	_tone.stream = ToneScript.bell() if perfect else ToneScript.tick()
	_tone.play()
	_flash("ИДЕАЛЬНО" if perfect else "ЗАМЕДЛЕНИЕ")


func _on_ability_blocked(reason: String, left: float) -> void:
	if reason != "cooldown":
		return
	_cue.show_cue("cooldown", clampf(left / ability.cooldown, 0.0, 1.0))
	if left > 0.12:
		_tone.stream = ToneScript.reject()
		_tone.play()


func _set_world_slow(factor: float) -> void:
	get_tree().call_group("timed", "set_slow", factor)


func _flash(text: String) -> void:
	_flash_label.text = text
	_flash_label.visible = true
	_flash_t = 0.7


func _respawn() -> void:
	if player == null:
		return
	player.global_position = Vector2(150, 600)
	player.velocity = Vector2.ZERO
	_slow_left = 0.0
	_set_world_slow(1.0)
	ability.reset()


func _on_choice_made(_event_id: String, _index: int, _next_id: String) -> void:
	_choice_count += 1
	Metrics.completed = true


func _initial_seed() -> int:
	var args := OS.get_cmdline_user_args()
	for i in range(args.size()):
		var arg: String = args[i]
		if arg.begins_with("--seed="):
			return int(arg.get_slice("=", 1))
		if arg == "--seed" and i + 1 < args.size():
			return int(args[i + 1])
	return Time.get_ticks_msec()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("#1b120c"))
	for i in range(6):
		var x := 180.0 + i * 190.0
		draw_rect(Rect2(x, 60, 26, 600), Color("#2a1e15"))
		draw_line(Vector2(x + 13, 0), Vector2(x + 13, 90), Color("#c99a4e").darkened(0.6), 2.0)
