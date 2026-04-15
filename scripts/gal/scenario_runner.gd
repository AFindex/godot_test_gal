extends Node

signal scenario_finished

var _session
var _ui_controller
var _presentation_director
var _scenario: Dictionary = {}
var _scenario_path := ""
var _scenario_id := ""
var _current_label := ""
var _current_index := 0
var _waiting_for_choice := false
var _waiting_for_advance := false
var _current_line: Dictionary = {}
var _current_choices: Array = []
var _auto_elapsed := 0.0
var _auto_pending := false
var _runtime_active := true


func setup(session_ref, ui_controller_ref, presentation_director_ref) -> void:
	_session = session_ref
	_ui_controller = ui_controller_ref
	_presentation_director = presentation_director_ref
	set_process(true)


func start_scenario(path: String) -> void:
	_runtime_active = true
	_session.reset_story_state()
	var loader_script = load("res://scripts/gal/scenario_loader.gd")
	_scenario_path = path
	_scenario = loader_script.load_scenario(path)
	_scenario_id = String(_scenario.get("id", path.get_file().get_basename()))
	_current_label = String(_scenario.get("start", ""))
	_current_index = 0
	_waiting_for_choice = false
	_waiting_for_advance = false
	_current_line.clear()
	_current_choices.clear()
	_auto_elapsed = 0.0
	await _run_until_pause()


func restore_snapshot(snapshot: Dictionary) -> void:
	_runtime_active = true
	var loader_script = load("res://scripts/gal/scenario_loader.gd")
	_scenario_path = String(snapshot.get("scenario_path", _scenario_path))
	_scenario = loader_script.load_scenario(_scenario_path)
	_scenario_id = String(snapshot.get("scenario_id", _scenario.get("id", "")))
	_current_label = String(snapshot.get("current_label", _scenario.get("start", "")))
	_current_index = int(snapshot.get("current_index", 0))
	_waiting_for_choice = false
	_waiting_for_advance = false
	_current_line.clear()
	_current_choices.clear()
	_auto_elapsed = 0.0
	_auto_pending = false
	_presentation_director.restore_visual_state(Dictionary(snapshot.get("visual_state", {})))
	await _replay_current_state()


func handle_advance() -> void:
	if not _runtime_active:
		return
	if _waiting_for_choice:
		return
	if not _waiting_for_advance:
		return
	if _ui_controller.is_revealing():
		_ui_controller.complete_reveal()
		return

	_waiting_for_advance = false
	_current_index += 1
	_auto_elapsed = 0.0
	await _run_until_pause()


func select_choice(target: String) -> void:
	if not _runtime_active:
		return
	if not _waiting_for_choice:
		return
	_waiting_for_choice = false
	_ui_controller.hide_choices()
	_jump_to(target)
	await _run_until_pause()


func build_save_snapshot() -> Dictionary:
	var snapshot: Dictionary = _session.export_state()
	snapshot.merge({
		"version": 1,
		"scenario_id": _scenario_id,
		"scenario_path": _scenario_path,
		"current_label": _current_label,
		"current_index": _current_index,
		"speaker": String(_current_line.get("speaker", "")),
		"preview_text": String(_current_line.get("text", "")),
		"visual_state": _presentation_director.get_visual_state(),
	}, true)
	return snapshot


func get_cursor_key() -> String:
	return "%s:%s:%d" % [_scenario_id, _current_label, _current_index]


func _process(delta: float) -> void:
	if not _runtime_active:
		_auto_elapsed = 0.0
		_auto_pending = false
		return
	if not _waiting_for_advance:
		_auto_elapsed = 0.0
		_auto_pending = false
		return
	if _ui_controller.is_revealing():
		_auto_elapsed = 0.0
		return

	var skip_mode := bool(_session.preferences.get("skip_mode", false))
	var auto_mode := bool(_session.preferences.get("auto_mode", false))
	if not skip_mode and not auto_mode:
		_auto_elapsed = 0.0
		_auto_pending = false
		return

	var wait_time := 0.08 if skip_mode else clampf(float(String(_current_line.get("text", "")).length()) * 0.03, 0.9, 2.4)
	_auto_elapsed += delta
	if _auto_elapsed >= wait_time and not _auto_pending:
		_auto_pending = true
		call_deferred("_auto_advance")


func _auto_advance() -> void:
	_auto_pending = false
	if _waiting_for_advance and not _ui_controller.is_revealing():
		handle_advance()


func set_runtime_active(active: bool) -> void:
	_runtime_active = active
	if not active:
		_auto_elapsed = 0.0
		_auto_pending = false


func _run_until_pause() -> void:
	while true:
		var commands := _commands_for_label(_current_label)
		if commands.is_empty():
			emit_signal("scenario_finished")
			return
		if _current_index >= commands.size():
			emit_signal("scenario_finished")
			return

		var command: Dictionary = commands[_current_index]
		match String(command.get("type", "")):
			"say":
				_current_line = command.duplicate(true)
				_waiting_for_advance = true
				_auto_elapsed = 0.0
				_ui_controller.show_dialogue(
					String(command.get("speaker", "")),
					String(command.get("text", "")),
					bool(_session.preferences.get("skip_mode", false))
				)
				var speaker_slot := String(command.get("speaker_slot", ""))
				if not speaker_slot.is_empty():
					_presentation_director.set_speaker_focus(speaker_slot)
				return
			"choice":
				_waiting_for_choice = true
				_current_choices = Array(command.get("choices", [])).duplicate(true)
				_ui_controller.show_choices(_current_choices)
				return
			"jump":
				_jump_to(String(command.get("target", "")))
			"set":
				_session.mutate_variable(
					String(command.get("variable", "")),
					command.get("value"),
					String(command.get("operation", "assign"))
				)
				_current_index += 1
			"if":
				var condition_met: bool = _session.evaluate_condition(command)
				var target := String(command.get("target", "")) if condition_met else String(command.get("else_target", ""))
				if not target.is_empty():
					_jump_to(target)
				else:
					_current_index += 1
			"bg", "sprite", "effect", "music":
				await _presentation_director.execute_command(command)
				_current_index += 1
			"note":
				_current_index += 1
			_:
				_current_index += 1


func _replay_current_state() -> void:
	var commands := _commands_for_label(_current_label)
	if commands.is_empty() or _current_index >= commands.size():
		emit_signal("scenario_finished")
		return

	var command: Dictionary = commands[_current_index]
	match String(command.get("type", "")):
		"say":
			_current_line = command.duplicate(true)
			_waiting_for_advance = true
			_ui_controller.show_dialogue(
				String(command.get("speaker", "")),
				String(command.get("text", "")),
				true
			)
			var speaker_slot := String(command.get("speaker_slot", ""))
			if not speaker_slot.is_empty():
				_presentation_director.set_speaker_focus(speaker_slot)
		"choice":
			_waiting_for_choice = true
			_current_choices = Array(command.get("choices", [])).duplicate(true)
			_ui_controller.show_choices(_current_choices)
		_:
			await _run_until_pause()


func _commands_for_label(label_name: String) -> Array:
	return Array(Dictionary(_scenario.get("labels", {})).get(label_name, []))


func _jump_to(target: String) -> void:
	if target.is_empty():
		_current_index += 1
		return
	_current_label = target
	_current_index = 0
