extends RefCounted

const SAVE_PATH := "user://progress.cfg"
var save_path := SAVE_PATH
var completed: Dictionary = {}
var settings: Dictionary = {"quality": 0, "music": 0.45, "effects": 0.7, "buttons": false, "large_text": false, "reduced_motion": false}

func load_data() -> void:
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return
	completed = config.get_value("game", "completed", {})
	var saved: Dictionary = config.get_value("game", "settings", {})
	for key in settings:
		if saved.has(key):
			settings[key] = saved[key]

func save_data() -> void:
	# Preserve episodes completed in another running instance.
	var previous := ConfigFile.new()
	if previous.load(save_path) == OK:
		var disk_completed: Dictionary = previous.get_value("game", "completed", {})
		for id in disk_completed:
			if disk_completed[id]: completed[id] = true
	var config := ConfigFile.new()
	config.set_value("game", "completed", completed)
	config.set_value("game", "settings", settings)
	config.save(save_path)

func finish_episode(id: String) -> void:
	completed[id] = true
	save_data()

func is_finished(id: String) -> bool:
	return completed.get(id, false)

func chapter_one_done() -> bool:
	return is_finished("boat") and is_finished("jelly") and is_finished("kitchen")
