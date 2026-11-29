# Indirect storytelling: short clips from the palace, random events, light branching.
# The player hears fragments in a random order; some are missed between runs.
extends Node

signal clip_started(id: String, speaker: String, text: String, duration: float)
signal choice_requested(event_id: String, prompt: String, options: Array)
signal choice_made(event_id: String, index: int, next_id: String)

const ToneScript := preload("res://scenes/systems/proc_tone.gd")

const DATA_PATH := "res://data/broadcasts.json"
const DEFAULT_SAVE_PATH := "user://clockwork_palace/broadcast_seen.json"

var clips: Dictionary = {}
var events: Dictionary = {}
var seen: Dictionary = {}
var last_clip_id := ""
var last_event_id := ""
var event_count := 0
var choice_pending := false

var _save_path := DEFAULT_SAVE_PATH
var _rng := RandomNumberGenerator.new()
var _audio: AudioStreamPlayer
var _event_id := ""
var _event_left := 0.0
var _chains: Array = []
var _pending_event_id := ""
var _pending_clip_id := ""
var _pending_options: Array = []


func _ready() -> void:
	_rng.seed = Time.get_ticks_msec()
	_audio = AudioStreamPlayer.new()
	_audio.volume_db = -18.0
	add_child(_audio)
	load_data()
	load_seen()


func _process(delta: float) -> void:
	step(delta)


func load_data() -> bool:
	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_warning("Broadcaster: missing %s" % DATA_PATH)
		return false
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Broadcaster: invalid broadcast data")
		return false
	var root := parsed as Dictionary
	clips.clear()
	events.clear()
	for raw in root.get("clips", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var clip := raw as Dictionary
		var id := str(clip.get("id", ""))
		if id != "":
			clips[id] = clip
	for raw_event in root.get("events", []):
		if typeof(raw_event) != TYPE_DICTIONARY:
			continue
		var event := raw_event as Dictionary
		var id := str(event.get("id", ""))
		if id != "":
			events[id] = event
	return true


func set_seed(value: int) -> void:
	_rng.seed = value


func set_save_path(path: String) -> void:
	_save_path = path


func get_save_path() -> String:
	return _save_path


func mark_seen(id: String) -> void:
	if id == "" or seen.has(id):
		return
	seen[id] = true
	save_seen()


func load_seen() -> void:
	if not FileAccess.file_exists(_save_path):
		return
	var file := FileAccess.open(_save_path, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	for key in (parsed as Dictionary).keys():
		seen[str(key)] = true


func save_seen() -> bool:
	var global_path := ProjectSettings.globalize_path(_save_path)
	var dir_path := global_path.get_base_dir()
	if dir_path != "" and not DirAccess.dir_exists_absolute(dir_path):
		DirAccess.make_dir_recursive_absolute(dir_path)
	var file := FileAccess.open(_save_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(seen, "  ") + "\n")
	file.close()
	return true


func reset_seen() -> void:
	seen.clear()
	last_clip_id = ""
	last_event_id = ""
	event_count = 0
	choice_pending = false
	_pending_event_id = ""
	_pending_clip_id = ""
	_pending_options.clear()
	_event_id = ""
	_event_left = 0.0
	_chains.clear()
	if FileAccess.file_exists(_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_save_path))


func request(pool_id: String) -> String:
	var ids := _collect_pool(pool_id)
	if ids.is_empty():
		return ""
	var unseen: Array[String] = []
	for id in ids:
		if not seen.has(id):
			unseen.append(id)
	var candidates := unseen if not unseen.is_empty() else ids
	return play_clip(_weighted_pick(candidates))


func play_clip(id: String) -> String:
	if not clips.has(id):
		return ""
	var clip := clips[id] as Dictionary
	last_clip_id = id
	mark_seen(id)
	var duration := float(clip.get("duration", 3.0))
	_play_tone(str(clip.get("tone", "hum")))
	clip_started.emit(id, str(clip.get("speaker", "")), str(clip.get("text", "")), duration)
	var options := _options_from(clip.get("choices", []))
	if not options.is_empty():
		_request_choices("clip:" + id, str(clip.get("prompt", "")), options, id)
		return id
	var next_id := str(clip.get("next", ""))
	if next_id != "":
		schedule_clip(next_id, float(clip.get("next_delay", 1.2)))
	return id


func schedule_clip(id: String, delay: float) -> void:
	if id == "":
		return
	_chains.append({"id": id, "left": maxf(delay, 0.0)})


func schedule_event(event_id: String, delay: float) -> void:
	if not events.has(event_id):
		return
	_event_id = event_id
	_event_left = maxf(delay, 0.01)


func cancel_event() -> void:
	_event_id = ""
	_event_left = 0.0


func cancel_pending() -> void:
	choice_pending = false
	_pending_event_id = ""
	_pending_clip_id = ""
	_pending_options.clear()


func trigger_event(event_id: String) -> String:
	if not events.has(event_id):
		return ""
	var event := events[event_id] as Dictionary
	event_count += 1
	last_event_id = event_id
	var clip_id := request(str(event.get("pool", "")))
	if clip_id == "":
		return ""
	var options := _options_from(event.get("choices", []))
	if options.is_empty():
		return clip_id
	_request_choices(event_id, str(event.get("prompt", "")), options, clip_id)
	var lo := maxf(float(event.get("min_gap", 10.0)), 0.1)
	var hi := maxf(float(event.get("max_gap", 18.0)), lo + 0.1)
	schedule_event(event_id, _rng.randf_range(lo, hi))
	return clip_id


func choose(index: int) -> String:
	if not choice_pending or index < 0 or index >= _pending_options.size():
		return ""
	var option := _pending_options[index] as Dictionary
	var next_id := str(option.get("next", ""))
	var event_id := _pending_event_id
	choice_pending = false
	_pending_options.clear()
	_pending_event_id = ""
	_pending_clip_id = ""
	choice_made.emit(event_id, index, next_id)
	if next_id == "":
		return ""
	if clips.has(next_id):
		return play_clip(next_id)
	if events.has(next_id):
		return trigger_event(next_id)
	return ""


func step(delta: float) -> void:
	for i in range(_chains.size() - 1, -1, -1):
		var item := _chains[i] as Dictionary
		item["left"] = float(item.get("left", 0.0)) - delta
		if float(item["left"]) <= 0.0:
			_chains.remove_at(i)
			play_clip(str(item.get("id", "")))
	if _event_id != "":
		_event_left -= delta
		if _event_left <= 0.0:
			var id := _event_id
			_event_id = ""
			trigger_event(id)


func get_status() -> Dictionary:
	return {
		"seen": seen.size(),
		"last_clip": last_clip_id,
		"last_event": last_event_id,
		"event_count": event_count,
		"choice_pending": choice_pending,
	}


func _collect_pool(pool_id: String) -> Array[String]:
	var ids: Array[String] = []
	for key in clips.keys():
		var clip := clips[key] as Dictionary
		if str(clip.get("pool", "")) == pool_id:
			ids.append(str(key))
	return ids


func _weighted_pick(ids: Array[String]) -> String:
	if ids.is_empty():
		return ""
	var total := 0.0
	for id in ids:
		var clip := clips[id] as Dictionary
		total += maxf(float(clip.get("weight", 1.0)), 0.0)
	if total <= 0.0:
		return ids[0]
	var roll := _rng.randf_range(0.0, total)
	var picked: String = ids[ids.size() - 1]
	for id in ids:
		var clip := clips[id] as Dictionary
		roll -= maxf(float(clip.get("weight", 1.0)), 0.0)
		if roll <= 0.0:
			picked = id
			break
	return picked


func _options_from(value: Variant) -> Array:
	var out: Array = []
	if typeof(value) != TYPE_ARRAY:
		return out
	for raw in value:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var data := raw as Dictionary
		var label := str(data.get("label", ""))
		if label != "":
			out.append({"label": label, "next": str(data.get("next", ""))})
	return out


func _request_choices(event_id: String, prompt: String, options: Array, clip_id: String) -> void:
	choice_pending = true
	_pending_event_id = event_id
	_pending_clip_id = clip_id
	_pending_options = options.duplicate(true)
	choice_requested.emit(event_id, prompt, _pending_options.duplicate(true))


func _play_tone(tone: String) -> void:
	if _audio == null:
		return
	match tone:
		"tick":
			_audio.stream = ToneScript.tick()
		"bell":
			_audio.stream = ToneScript.bell()
		"reject":
			_audio.stream = ToneScript.reject()
		"hum":
			_audio.stream = ToneScript.make_tone(180.0, 0.42, 0.14)
		"low":
			_audio.stream = ToneScript.make_tone(110.0, 0.55, 0.18)
		_:
			_audio.stream = ToneScript.make_tone(240.0, 0.25, 0.16)
	_audio.play()
