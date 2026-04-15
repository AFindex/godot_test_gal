extends Node

const SAVE_DIR := "user://gal_saves"
const SLOT_COUNT := 6
const QUICK_SAVE_PATH := "user://gal_quick.save"
const GalText = preload("res://scripts/gal/gal_text.gd")


func setup() -> void:
	_ensure_directory()


func save_slot(slot: int, snapshot: Dictionary) -> Dictionary:
	_ensure_directory()
	var payload := snapshot.duplicate(true)
	payload["slot"] = slot
	payload["saved_at_unix"] = Time.get_unix_time_from_system()
	var file := FileAccess.open(_slot_path(slot), FileAccess.WRITE)
	if file == null:
		return {}
	file.store_string(JSON.stringify(payload, "\t"))
	return payload


func load_slot(slot: int, silent: bool = true) -> Dictionary:
	var path := _slot_path(slot)
	if not FileAccess.file_exists(path):
		if not silent:
			push_warning("Save slot %d does not exist" % slot)
		return {}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}

	return Dictionary(parsed)


func save_quick(snapshot: Dictionary) -> Dictionary:
	var payload := snapshot.duplicate(true)
	payload["slot"] = 0
	payload["saved_at_unix"] = Time.get_unix_time_from_system()
	payload["save_kind"] = "quick"
	var file := FileAccess.open(QUICK_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return {}
	file.store_string(JSON.stringify(payload, "\t"))
	return payload


func load_quick() -> Dictionary:
	if not FileAccess.file_exists(QUICK_SAVE_PATH):
		return {}

	var file := FileAccess.open(QUICK_SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}

	return Dictionary(parsed)


func list_slots() -> Array:
	_ensure_directory()
	var slots: Array = []
	for slot in range(1, SLOT_COUNT + 1):
		var data := load_slot(slot)
		if data.is_empty():
			slots.append({
				"slot": slot,
				"empty": true,
				"label": GalText.slot_empty(slot),
			})
			continue

		var preview_speaker := String(data.get("speaker", ""))
		var preview_text := String(data.get("preview_text", "继续阅读")).strip_edges()
		var label := GalText.slot_label(
			slot,
			preview_speaker,
			preview_text,
			int(data.get("saved_at_unix", 0))
		)
		slots.append({
			"slot": slot,
			"empty": false,
			"label": label,
			"data": data,
		})
	return slots


func has_any_slots() -> bool:
	for slot in range(1, SLOT_COUNT + 1):
		if not load_slot(slot).is_empty():
			return true
	return false


func has_quick_save() -> bool:
	return not load_quick().is_empty()


func get_slot_data(slot: int) -> Dictionary:
	return load_slot(slot)


func get_continue_slot_data(preferred_slot: int = 0) -> Dictionary:
	if preferred_slot > 0:
		var preferred := load_slot(preferred_slot)
		if not preferred.is_empty():
			return preferred

	var latest_slot: Dictionary = {}
	var latest_unix := -1
	for slot in range(1, SLOT_COUNT + 1):
		var data := load_slot(slot)
		if data.is_empty():
			continue
		var saved_at := int(data.get("saved_at_unix", 0))
		if saved_at > latest_unix:
			latest_unix = saved_at
			latest_slot = data

	return latest_slot


func _ensure_directory() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)


func _slot_path(slot: int) -> String:
	return "%s/slot_%02d.save" % [SAVE_DIR, slot]
