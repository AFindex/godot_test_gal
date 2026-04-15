extends Node

signal preferences_changed(preferences: Dictionary)
signal backlog_changed(entries: Array)
signal variables_changed(variables: Dictionary)

const PREFERENCES_PATH := "user://gal_preferences.json"
const DEFAULT_PREFERENCES := {
	"auto_mode": false,
	"skip_mode": false,
	"text_speed": 0.025,
}

var story_variables: Dictionary = {}
var backlog: Array = []
var preferences: Dictionary = DEFAULT_PREFERENCES.duplicate(true)
var save_meta: Dictionary = {
	"last_slot": 0,
}


func _ready() -> void:
	_load_preferences()
	emit_signal("preferences_changed", preferences.duplicate(true))
	emit_signal("backlog_changed", backlog.duplicate(true))
	emit_signal("variables_changed", story_variables.duplicate(true))


func reset_story_state() -> void:
	story_variables.clear()
	backlog.clear()
	emit_signal("variables_changed", story_variables.duplicate(true))
	emit_signal("backlog_changed", backlog.duplicate(true))


func mutate_variable(name: String, value: Variant, operation: String = "assign") -> void:
	var current: Variant = story_variables.get(name)
	match operation:
		"add":
			story_variables[name] = float(current if current != null else 0.0) + float(value)
		"toggle":
			story_variables[name] = not bool(current)
		_:
			story_variables[name] = value
	emit_signal("variables_changed", story_variables.duplicate(true))


func get_variable(name: String, default_value: Variant = null) -> Variant:
	return story_variables.get(name, default_value)


func evaluate_condition(command: Dictionary) -> bool:
	var variable_name := String(command.get("variable", ""))
	var value: Variant = story_variables.get(variable_name)
	if command.has("equals") and command.get("equals") != null:
		return value == command.get("equals")
	if command.has("not_equals") and command.get("not_equals") != null:
		return value != command.get("not_equals")
	if bool(command.get("truthy", false)):
		return bool(value)
	return bool(value)


func set_preference(name: String, value: Variant) -> void:
	preferences[name] = value
	if name == "auto_mode" and bool(value):
		preferences["skip_mode"] = false
	if name == "skip_mode" and bool(value):
		preferences["auto_mode"] = false
	_save_preferences()
	emit_signal("preferences_changed", preferences.duplicate(true))


func set_text_speed(value: float) -> void:
	preferences["text_speed"] = clampf(value, 0.005, 0.08)
	_save_preferences()
	emit_signal("preferences_changed", preferences.duplicate(true))


func record_backlog_entry(cursor_key: String, speaker: String, text: String) -> void:
	if text.is_empty():
		return
	if not backlog.is_empty() and String(backlog.back().get("cursor", "")) == cursor_key:
		return
	backlog.append({
		"cursor": cursor_key,
		"speaker": speaker,
		"text": text,
	})
	emit_signal("backlog_changed", backlog.duplicate(true))


func export_state() -> Dictionary:
	return {
		"variables": story_variables.duplicate(true),
		"backlog": backlog.duplicate(true),
		"save_meta": save_meta.duplicate(true),
	}


func apply_snapshot(snapshot: Dictionary) -> void:
	story_variables = Dictionary(snapshot.get("variables", {})).duplicate(true)
	backlog = Array(snapshot.get("backlog", [])).duplicate(true)
	save_meta = Dictionary(snapshot.get("save_meta", {"last_slot": 0})).duplicate(true)
	emit_signal("variables_changed", story_variables.duplicate(true))
	emit_signal("backlog_changed", backlog.duplicate(true))
	emit_signal("preferences_changed", preferences.duplicate(true))


func apply_preferences_from_settings(settings: Dictionary) -> void:
	var merged_preferences := DEFAULT_PREFERENCES.duplicate(true)
	merged_preferences.merge(Dictionary(settings), true)
	preferences = merged_preferences
	if bool(preferences.get("auto_mode", false)):
		preferences["skip_mode"] = false
	if bool(preferences.get("skip_mode", false)):
		preferences["auto_mode"] = false
	_save_preferences()
	emit_signal("preferences_changed", preferences.duplicate(true))


func _load_preferences() -> void:
	if not FileAccess.file_exists(PREFERENCES_PATH):
		preferences = DEFAULT_PREFERENCES.duplicate(true)
		return

	var file := FileAccess.open(PREFERENCES_PATH, FileAccess.READ)
	if file == null:
		preferences = DEFAULT_PREFERENCES.duplicate(true)
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	var merged_preferences := DEFAULT_PREFERENCES.duplicate(true)
	if typeof(parsed) == TYPE_DICTIONARY:
		merged_preferences.merge(Dictionary(parsed), true)
	if bool(merged_preferences.get("auto_mode", false)):
		merged_preferences["skip_mode"] = false
	if bool(merged_preferences.get("skip_mode", false)):
		merged_preferences["auto_mode"] = false
	preferences = merged_preferences


func _save_preferences() -> void:
	var file := FileAccess.open(PREFERENCES_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Unable to write preferences file: %s" % PREFERENCES_PATH)
		return
	file.store_string(JSON.stringify(preferences, "\t"))
