# Broadcasters: unseen clips, saved progress, light branching and random events.
extends "res://addons/gut/test.gd"

const ToneScript := preload("res://scenes/systems/proc_tone.gd")

const TEST_SAVE := "user://clockwork_palace/test_seen.json"


func before_each() -> void:
	Broadcaster.set_save_path(TEST_SAVE)
	Broadcaster.reset_seen()
	Broadcaster.set_seed(7)
	Broadcaster.cancel_event()
	Broadcaster.cancel_pending()


func after_each() -> void:
	Broadcaster.cancel_pending()
	Broadcaster.cancel_event()
	Broadcaster.reset_seen()


func test_picks_unseen_clips_from_a_pool() -> void:
	var first := Broadcaster.request("corridor")
	var second := Broadcaster.request("corridor")
	var third := Broadcaster.request("corridor")
	assert_ne(first, second, "second clip is different")
	assert_ne(first, third, "third clip is different")
	assert_ne(second, third, "clips do not repeat while unseen ones remain")
	assert_eq(Broadcaster.seen.size(), 3, "played clips are marked as heard")


func test_seen_clips_are_saved_and_reloaded() -> void:
	var id := Broadcaster.request("bell")
	assert_ne(id, "", "a clip was played")
	assert_true(Broadcaster.save_seen(), "seen set is written")
	assert_true(FileAccess.file_exists(TEST_SAVE), "save file exists")
	var file := FileAccess.open(TEST_SAVE, FileAccess.READ)
	var text := file.get_as_text()
	file.close()
	assert_true(text.contains(id), "save file contains the clip id")
	Broadcaster.seen.clear()
	Broadcaster.load_seen()
	assert_true(Broadcaster.seen.has(id), "seen set survives a reload")


func test_choice_changes_the_next_fragment() -> void:
	Broadcaster.trigger_event("e_bell")
	assert_true(Broadcaster.choice_pending, "the event asks for a choice")
	var first := Broadcaster.choose(0)
	assert_eq(first, "bell_answer", "first branch plays its own clip")
	Broadcaster.trigger_event("e_bell")
	var second := Broadcaster.choose(1)
	assert_eq(second, "bell_silence", "second branch plays a different clip")
	assert_ne(first, second, "choices lead to different fragments")


func test_random_event_respects_its_gap() -> void:
	Broadcaster.schedule_event("e_bell", 0.5)
	Broadcaster.step(0.4)
	assert_eq(Broadcaster.event_count, 0, "event waits for its timer")
	Broadcaster.step(0.2)
	assert_eq(Broadcaster.event_count, 1, "event fires when due")
	Broadcaster.choose(0)
	var count := Broadcaster.event_count
	Broadcaster.step(9.0)
	assert_eq(Broadcaster.event_count, count, "no repeat before min_gap")
	Broadcaster.step(8.0)
	assert_gt(Broadcaster.event_count, count, "event repeats after the gap")


func test_placeholder_audio_stream_is_created() -> void:
	var stream := ToneScript.make_tone(440.0, 0.05, 0.3)
	assert_true(stream is AudioStreamWAV, "tone is a WAV stream")
	assert_gt(stream.data.size(), 0, "tone has samples")
