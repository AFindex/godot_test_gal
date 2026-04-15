extends Node

const SAVE_DIR := "user://gal_saves"
const SLOT_COUNT := 6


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


func list_slots() -> Array:
	_ensure_directory()
	var slots: Array = []
	for slot in range(1, SLOT_COUNT + 1):
		var data := load_slot(slot)
		if data.is_empty():
			slots.append({
				"slot": slot,
				"empty": true,
				"label": "Slot %d  Empty" % slot,
			})
			continue

		var preview_speaker := String(data.get("speaker", ""))
		var preview_text := String(data.get("preview_text", "Continue story")).strip_edges()
		if preview_text.length() > 44:
			preview_text = "%s..." % preview_text.substr(0, 44)
		var label := "Slot %d  %s%s" % [
			slot,
			("%s: " % preview_speaker) if not preview_speaker.is_empty() else "",
			preview_text,
		]
		slots.append({
			"slot": slot,
			"empty": false,
			"label": label,
			"data": data,
		})
	return slots


func _ensure_directory() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)


func _slot_path(slot: int) -> String:
	return "%s/slot_%02d.save" % [SAVE_DIR, slot]
